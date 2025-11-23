import Foundation

public struct TaskAgentResult {
    public let text: String
    public let commandsNeedingConfirmation: [JarvisCommand]
}

public actor TaskAgent {

    private let environment: JarvisEnvironment
    private let stepExecutor: StepExecutor
    private let planParser: AgentPlanParser

    public init(environment: JarvisEnvironment) {
        self.environment = environment
        self.stepExecutor = StepExecutor(environment: environment)
        self.planParser = AgentPlanParser()
    }

    public func runTask(
        userInput: String,
        memories: [MemoryItem],
        history: [JarvisMessage],
        systemContext: SystemContext?,
        screenContext: ScreenContext?,
        uiTree: UIElement?
    ) async -> TaskAgentResult {

        // 1. Построить промпт агента
        let planPrompt = buildPlanPrompt(
            userInput: userInput,
            memories: memories,
            history: history,
            systemContext: systemContext,
            screenContext: screenContext,
            uiTree: uiTree
        )

        environment.developerEvents?.emit(.prompt(text: planPrompt))

        // 2. Запросить план у LLM
        let planOutput: LLMOutput
        do {
            planOutput = try await environment.llmClient.complete(prompt: planPrompt)
        } catch {
            environment.developerEvents?.emit(.error(message: "Не удалось сформировать план: \(error)"))
            return TaskAgentResult(
                text: "Не удалось сформировать план: \(error)",
                commandsNeedingConfirmation: []
            )
        }

        // 3. Извлечь план
        environment.developerEvents?.emit(.agentPlan(text: planOutput.text))

        guard let plan = planParser.extractPlan(from: planOutput.text) else {
            return TaskAgentResult(
                text: "Модель не смогла составить план действий.",
                commandsNeedingConfirmation: []
            )
        }

        // 4. Выполнить шаги
        var finalOutput = "Начинаю выполнение:\n"
        var pending: [JarvisCommand] = []

        for step in plan.steps.sorted(by: { $0.step < $1.step }) {
            guard let rawCommand = step.command,
                  let command = environment.commandParser.parse(from: rawCommand)
            else {
                continue
            }

            environment.developerEvents?.emit(.agentStepStart(step: step.step, description: step.action))
            let result = await stepExecutor.execute(command: command)
            environment.developerEvents?.emit(.agentStepFinish(step: step.step, output: result.output))
            finalOutput += "Шаг \(step.step): \(result.output)\n"

            if result.commands.isEmpty == false {
                pending.append(contentsOf: result.commands)
            }
        }

        return TaskAgentResult(text: finalOutput, commandsNeedingConfirmation: pending)
    }

    private func buildPlanPrompt(
        userInput: String,
        memories: [MemoryItem],
        history: [JarvisMessage],
        systemContext: SystemContext?,
        screenContext: ScreenContext?,
        uiTree: UIElement?
    ) -> String {
        // Упрощённый планировочный промпт.
        var p = """
        You must create a step-by-step plan to fulfill the user's request.
        Respond ONLY with:

        <PLAN>
        [ JSON array of { step, action, command } ]
        </PLAN>

        <THOUGHTS> hidden reasoning here </THOUGHTS>

        User request: \(userInput)
        """

        if let systemContext = systemContext, systemContext.isEmpty == false {
            p += "\n\nCurrent system context:\n"

            if let bundleId = systemContext.activeAppBundleId {
                p += "- Active app bundle id: \(bundleId)\n"
            }

            if let title = systemContext.activeWindowTitle {
                p += "- Active window title: \(title)\n"
            }
        }

        if memories.isEmpty == false {
            p += "\n\nRelevant memory:\n"
            for m in memories {
                p += "- \(m.content)\n"
            }
        }

        if let screenContext = screenContext, screenContext.isEmpty == false {
            let maxChars = 4000
            let raw = screenContext.rawText
            let text = raw.count > maxChars ? String(raw.prefix(maxChars)) : raw

            p += "\n\nScreen context (\(screenContext.source)):\n"
            p += text
        }

        if let root = uiTree {
            let summary = summarizeUI(root, indent: 0, limit: 2000)
            if summary.isEmpty == false {
                p += "\n\nVisible UI elements:\n"
                p += summary
            }
        }

        if history.isEmpty == false {
            p += "\n\nRecent conversation:\n"
            for msg in history {
                let roleLabel = (msg.role == .user) ? "User" : "Assistant"
                p += "\(roleLabel): \(msg.text)\n"
            }
        }

        return p
    }

    private func summarizeUI(_ el: UIElement, indent: Int, limit: Int) -> String {
        var remaining = limit

        func helper(_ element: UIElement, _ indent: Int, _ remainingIn: inout Int) -> String {
            if remainingIn <= 0 { return "" }
            let pad = String(repeating: " ", count: indent)
            let line = "\(pad)- \(element.role ?? ""): \(element.title ?? "")\n"
            remainingIn -= line.count
            if remainingIn <= 0 { return "" }

            var result = line
            for child in element.children {
                let childText = helper(child, indent + 2, &remainingIn)
                if childText.isEmpty { break }
                result += childText
            }
            return result
        }

        return helper(el, indent, &remaining)
    }
}


