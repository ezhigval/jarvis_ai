import Foundation

public actor DistributedPlanner {

    private let llm: LLMClientProtocol
    private let promptBuilder: DistributedAgentPromptBuilder
    private let commandParser: CommandParser
    private let logger: JarvisLogger
    private let dev: DeveloperEventStream?

    public init(
        llm: LLMClientProtocol,
        promptBuilder: DistributedAgentPromptBuilder,
        commandParser: CommandParser,
        logger: JarvisLogger,
        developerEvents: DeveloperEventStream?
    ) {
        self.llm = llm
        self.promptBuilder = promptBuilder
        self.commandParser = commandParser
        self.logger = logger
        self.dev = developerEvents
    }

    public struct PlanResult {
        public let steps: [DistributedAgentStep]
        public let done: Bool
    }

    public func buildInitialPlan(
        goal: String,
        context: AgentContext,
        previousSteps: [DistributedAgentStep] = []
    ) async -> PlanResult {
        let prompt = promptBuilder.build(
            goal: goal,
            previousSteps: previousSteps,
            context: context
        )

        dev?.emit(.distPlanGenerated(text: prompt))

        let output: LLMOutput
        do {
            output = try await llm.complete(prompt: prompt)
        } catch {
            logger.error("DistributedPlanner: LLM error \(error.localizedDescription)")
            dev?.emit(.distError(message: "Planner LLM error: \(error.localizedDescription)"))
            return PlanResult(steps: [], done: false)
        }

        let text = output.text

        if text.contains("<DONE>") {
            return PlanResult(steps: [], done: true)
        }

        guard
            let start = text.range(of: "<PLAN>"),
            let end = text.range(of: "</PLAN>")
        else {
            logger.error("DistributedPlanner: no <PLAN> section in LLM output")
            dev?.emit(.distError(message: "No <PLAN> section in planner output"))
            return PlanResult(steps: [], done: false)
        }

        let jsonText = String(text[start.upperBound ..< end.lowerBound])
        guard let data = jsonText.data(using: .utf8) else {
            return PlanResult(steps: [], done: false)
        }

        struct StepDTO: Decodable {
            let stepIndex: Int?
            let stepDescription: String
            let parallelizable: Bool?
            let dependencies: [Int]?
            let commands: [[String: AnyCodable]]?
        }

        do {
            let rawSteps = try JSONDecoder().decode([StepDTO].self, from: data)
            var result: [DistributedAgentStep] = []
            var indexCounter = 1

            for dto in rawSteps {
                let idx = dto.stepIndex ?? indexCounter
                indexCounter += 1

                var commands: [JarvisCommand] = []
                if let cmdDicts = dto.commands {
                    for dict in cmdDicts {
                        if let cmd = commandParser.parse(from: dict) {
                            commands.append(cmd)
                        }
                    }
                }

                // В этот момент устройство ещё не выбрано; заполним временным dummy,
                // фактическое назначение будет сделано позже Distributor’ом.
                let dummyDevice = DeviceState(
                    id: "unknown",
                    device: DeviceIdentifier(id: "unknown", name: "unknown", type: .mac),
                    capabilities: DeviceCapabilities(
                        heavyLLM: false,
                        uiActions: false,
                        voiceInput: false,
                        fileOperations: false,
                        codingTasks: false
                    ),
                    online: false,
                    lastSeen: Date()
                )

                let step = DistributedAgentStep(
                    stepIndex: idx,
                    description: dto.stepDescription,
                    assignedDevice: dummyDevice,
                    commands: commands,
                    localExecution: false,
                    remoteExecution: false,
                    resultSummary: nil,
                    dependencies: dto.dependencies ?? [],
                    parallelizable: dto.parallelizable ?? false,
                    status: .pending,
                    errorMessage: nil
                )
                result.append(step)
            }

            return PlanResult(steps: result, done: false)
        } catch {
            logger.error("DistributedPlanner: JSON decode error \(error.localizedDescription)")
            dev?.emit(.distError(message: "Planner JSON decode error: \(error.localizedDescription)"))
            return PlanResult(steps: [], done: false)
        }
    }
}


