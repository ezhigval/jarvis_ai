import Foundation

public actor AgentSupervisor {

    private let llm: LLMStreamingClientProtocol
    private let parser: CommandParser
    private let promptBuilder: PromptBuilder
    private let dispatcher: ActionDispatcher
    private let logger: JarvisLogger
    private let mode: JarvisMode

    private var maxSteps = 15
    private var retryLimitPerStep = 2

    public init(
        llm: LLMStreamingClientProtocol,
        parser: CommandParser,
        promptBuilder: PromptBuilder,
        dispatcher: ActionDispatcher,
        logger: JarvisLogger,
        mode: JarvisMode
    ) {
        self.llm = llm
        self.parser = parser
        self.promptBuilder = promptBuilder
        self.dispatcher = dispatcher
        self.logger = logger
        self.mode = mode
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        maxSteps = bundle.agent.maxSteps
        retryLimitPerStep = bundle.agent.retryLimit
    }

    public func run(task: AgentTask, context: AgentContext) async -> AgentTask {
        var task = task
        var ctx = context

        stepLoop: for _ in 1...maxSteps {
            if task.status != .running { break }

            let prompt = promptBuilder.buildAgentLoopPromptV2(
                goal: task.goal,
                steps: task.steps,
                context: ctx
            )

            var collected = ""
            do {
                let stream = try await llm.stream(prompt: prompt)
                for await token in stream {
                    collected += token
                }
            } catch {
                logger.error("AgentSupervisor: LLM stream error \(error)")
                logger.agentError("LLM stream error: \(error)")
                task.status = .failed
                break
            }

            if collected.contains("<DONE>") {
                task.status = .completed
                break
            }

            guard let thoughtRange = collected.range(of: "<THOUGHT>") else {
                logger.error("AgentSupervisor: No <THOUGHT> tag found")
                logger.agentError("No <THOUGHT> tag found in agent response")
                task.status = .failed
                break
            }

            let thought = String(
                collected[thoughtRange.upperBound...]
                    .split(separator: "<")
                    .first ?? ""
            )
            logger.agentThought(thought)

            let commands = parser.parseCommandArray(from: collected)

            let stepIndex = task.steps.count + 1
            logger.agentStepStart(step: stepIndex, description: "Commands count: \(commands.count)")

            var results: [String] = []

            // 6. Выполнение или эмиссия команд в зависимости от режима.
            switch mode {
            case .advisor:
                if commands.isEmpty {
                    results.append("advisor mode — no commands proposed")
                } else {
                    let desc = commands.map { $0.description }.joined(separator: "; ")
                    results.append("advisor mode — commands not executed; suggested: \(desc)")
                    logger.agentError("Blocked by mode=advisor commands=\(desc)")
                }

            case .assistant:
                if commands.isEmpty {
                    results.append("assistant mode — no commands proposed")
                } else {
                    let desc = commands.map { $0.description }.joined(separator: "; ")
                    results.append("assistant mode — commands proposed as pending; count: \(commands.count)")
                    logger.agentError("Blocked by mode=assistant commands=\(desc)")
                }

            case .fullAccess:
                for command in commands {
                    var attempt = 0
                    var success = false
                    var lastError: String?

                    while attempt < retryLimitPerStep && success == false {
                        do {
                            try await dispatcher.dispatch(command)
                            let msg = "ok: \(command.description)"
                            results.append(msg)
                            success = true
                        } catch let error as AgentCommandError {
                            let errText: String
                            switch error {
                            case .permissionDenied(let msg):
                                errText = msg
                                // Не считаем это фатальным падением цикла.
                            case .noRunner(let msg),
                                 .executionFailed(let msg):
                                errText = msg
                            }
                            lastError = errText
                            logger.error("AgentSupervisor: command error \(errText)")
                            logger.agentError("Command error on attempt \(attempt + 1): \(errText)")
                            attempt += 1
                        } catch {
                            let errText = error.localizedDescription
                            lastError = errText
                            logger.error("AgentSupervisor: command error \(errText)")
                            logger.agentError("Command error on attempt \(attempt + 1): \(errText)")
                            attempt += 1
                        }
                    }

                    if success == false {
                        results.append("error: \(lastError ?? "unknown error")")
                    }
                }
            }

            let summary = results.joined(separator: " | ")
            logger.agentStepFinish(step: stepIndex, output: summary)

            var step = AgentStep(
                index: stepIndex,
                thought: thought,
                command: commands.first
            )
            step = step.withResult(summary)
            task.steps.append(step)

            // Обновляем контекст для следующей итерации.
            ctx.lastStepResults = results
        }

        if task.status == .running {
            task.status = .failed
        }

        return task
    }
}


