import Foundation

public struct StreamingPromptBuilder {
    public init() {}

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: можем использовать bundle.prompts.streamingPromptPrefix в будущем.
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }

    public func buildStreamingPrompt(
        userInput: String,
        memories: [MemoryItem],
        history: [JarvisMessage],
        systemContext: SystemContext?,
        screenContext: ScreenContext?
    ) -> String {
        var p = ""

        p += "You are Jarvis, respond token-by-token.\n"
        p += "Include agent reasoning but DO NOT output chain-of-thought explicitly.\n"
        p += "At the end output <COMMANDS>...</COMMANDS>.\n"

        if let systemContext = systemContext, systemContext.isEmpty == false {
            p += "\n\nCurrent system context:\n"
            if let bundleId = systemContext.activeAppBundleId {
                p += "- Active app bundle id: \(bundleId)\n"
            }
            if let title = systemContext.activeWindowTitle {
                p += "- Active window title: \(title)\n"
            }
        }

        if let screenContext = screenContext, screenContext.isEmpty == false {
            let maxChars = 4000
            let raw = screenContext.rawText
            let text = raw.count > maxChars ? String(raw.prefix(maxChars)) : raw

            p += "\n\nScreen context (\(screenContext.source)):\n"
            p += text
        }

        if memories.isEmpty == false {
            p += "\n\nRelevant memory:\n"
            for m in memories {
                p += "- \(m.content)\n"
            }
        }

        if history.isEmpty == false {
            p += "\n\nRecent conversation:\n"
            for msg in history {
                let roleLabel = (msg.role == .user) ? "User" : "Assistant"
                p += "\(roleLabel): \(msg.text)\n"
            }
        }

        p += "\n\nUser request:\n\(userInput)"

        return p
    }
}


