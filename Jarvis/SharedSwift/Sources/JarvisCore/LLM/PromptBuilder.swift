import Foundation

public struct PromptBuilder {
    public init() {}

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: шаблоны пока не используем, но оставляем точку расширения.
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        // v2: здесь можно использовать bundle.prompts и bundle.skills.
        _ = bundle
    }

    public func buildPrompt(
        userInput: String,
        memories: [MemoryItem],
        history: [JarvisMessage],
        systemContext: SystemContext?,
        screenContext: ScreenContext?,
        uiTree: UIElement?
    ) -> String {
        var prompt = ""

        // System
        prompt += """
        You are Jarvis, an AI assistant embedded into the OS. Always return two parts:
        1. Human-friendly assistant response.
        2. JSON array of commands as: <COMMANDS> [ ... ] </COMMANDS>
        Only valid JSON, no comments.

        You can output UI automation commands when appropriate:
        - clickUIElement(match)
        - inputText(match, value)
        - selectElement(match)
        - pressShortcut(key, flags)
        - scroll(dy)
        - hoverElement(match)

        Always wrap commands in <COMMANDS>...</COMMANDS>.
        """

        // System context
        if let systemContext = systemContext, systemContext.isEmpty == false {
            prompt += "\n\nCurrent system context:\n"

            if let bundleId = systemContext.activeAppBundleId {
                prompt += "- Active app bundle id: \(bundleId)\n"
            }

            if let title = systemContext.activeWindowTitle {
                prompt += "- Active window title: \(title)\n"
            }
        }

        // Screen context
        if let screenContext = screenContext, screenContext.isEmpty == false {
            let maxChars = 4000
            let raw = screenContext.rawText
            let text = raw.count > maxChars ? String(raw.prefix(maxChars)) : raw

            prompt += "\n\nScreen context (\(screenContext.source)):\n"
            prompt += text
        }

        // UI tree summary
        if let root = uiTree {
            let summary = summarizeUI(root, indent: 0, limit: 2000)
            if summary.isEmpty == false {
                prompt += "\n\nVisible UI elements:\n"
                prompt += summary
            }
        }

        // Memory
        if memories.isEmpty == false {
            prompt += "\n\nRelevant memory:\n"
            for m in memories {
                prompt += "- \(m.content)\n"
            }
        }

        // History
        if history.isEmpty == false {
            prompt += "\n\nRecent conversation:\n"
            for msg in history {
                let roleLabel = (msg.role == .user) ? "User" : "Assistant"
                prompt += "\(roleLabel): \(msg.text)\n"
            }
        }

        // User request
        prompt += "\n\nUser request:\n\(userInput)"

        // JSON schema
        prompt += """

        Valid commands you can return in JSON:

        {
          "type": "openApp",
          "bundleIdentifier": "com.apple.TextEdit"
        },
        {
          "type": "searchFiles",
          "query": "invoice",
          "ext": "pdf"
        },
        {
          "type": "analyzeFile",
          "path": "/Users/.../doc.pdf"
        }
        """

        return prompt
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

    // MARK: - Agent loop v2 prompt

    public func buildAgentLoopPromptV2(
        goal: String,
        steps: [AgentStep],
        context: AgentContext
    ) -> String {
        var s = ""

        // System context
        s += "<CONTEXT>\n"
        if let system = context.system, system.isEmpty == false {
            if let bundleId = system.activeAppBundleId {
                s += "- Active app bundle id: \(bundleId)\n"
            }
            if let title = system.activeWindowTitle {
                s += "- Active window title: \(title)\n"
            }
        }
        s += "</CONTEXT>\n\n"

        // Screen OCR
        s += "<SCREEN>\n"
        if let screen = context.screen {
            s += screen
        }
        s += "\n</SCREEN>\n\n"

        // UI tree summary
        s += "<UI>\n"
        if let ui = context.ui {
            s += describeUI(ui)
        } else {
            s += "None\n"
        }
        s += "</UI>\n\n"

        // Memories
        s += "<MEMORIES>\n"
        if context.memories.isEmpty == false {
            for m in context.memories {
                s += "- \(m.content)\n"
            }
        }
        s += "</MEMORIES>\n\n"

        // Goal
        s += "<GOAL>\n"
        s += goal
        s += "\n</GOAL>\n\n"

        // Previous result
        s += "<RESULT>\n"
        if let results = context.lastStepResults, results.isEmpty == false {
            for r in results {
                s += "- \(r)\n"
            }
        }
        s += "</RESULT>\n\n"

        // Instructions
        s += """
        Ты — автономный агент. Твоя задача — выполнить цель пошагово.
        На каждом цикле:

        1. Сначала помести рассуждение в тег <THOUGHT>.
        2. Затем выдай список команд в теге <COMMANDS> в формате JSON:
        [
          { "type": "...", "text": "...", "role": "...", "value": "...", "dy": ... },
          ...
        ]
        3. Если цель достигнута — выдай:
        <DONE>Готово</DONE>

        Правила:
        - Не выполняй команды в рассуждении.
        - Не выходи за пределы доступных команд.
        - Следи за состоянием UI и контекстом.
        """

        return s
    }

    // MARK: - Agent loop prompt

    public func buildAgentLoopPrompt(
        goal: String,
        steps: [AgentStep],
        context: AgentContext
    ) -> String {
        var s = ""
        s += "You are an autonomous agent. Your goal:\n\(goal)\n\n"

        s += "Previous steps:\n"
        for step in steps {
            s += "- Step \(step.index): thought=\(step.thought), result=\(step.resultSummary ?? "none")\n"
        }

        s += "\nContext:\n"
        s += "Screen:\n\(context.screen ?? "")\n\n"

        s += "UI Tree:\n"
        if let ui = context.ui {
            s += describeUI(ui)
        } else {
            s += "None\n"
        }

        s += "\nYour response MUST contain:\n"
        s += "<THOUGHT> your reasoning\n"
        s += "<COMMANDS>[ JSON commands ]</COMMANDS>\n"
        s += "Or <DONE> if task is completed."
        return s
    }

    private func describeUI(_ el: UIElement, indent: Int = 0) -> String {
        let pad = String(repeating: " ", count: indent)
        var s = "\(pad)- \(el.role ?? "") — \(el.title ?? "")\n"
        for child in el.children {
            s += describeUI(child, indent: indent + 2)
        }
        return s
    }
}


