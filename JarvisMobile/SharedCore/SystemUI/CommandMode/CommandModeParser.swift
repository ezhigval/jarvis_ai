import Foundation

public enum CommandModeIntent {
    case openApp(String)
    case summarizeScreen
    case agentGoal(String)
    case systemStub(String)
    case raw(String)
}

public struct CommandModeParser {

    public init() {}

    public func parse(_ text: String) -> CommandModeIntent {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return .raw("") }

        let lower = trimmed.lowercased()

        if lower.hasPrefix("open ") {
            let name = String(trimmed.dropFirst("open ".count))
            return .openApp(name)
        }

        if lower.hasPrefix("summarize this screen") || lower == "summarize screen" {
            return .summarizeScreen
        }

        if lower.hasPrefix("agent:") {
            let goal = String(trimmed.dropFirst("agent:".count)).trimmingCharacters(in: .whitespaces)
            return .agentGoal(goal)
        }

        if lower.hasPrefix("system:") {
            let cmd = String(trimmed.dropFirst("system:".count)).trimmingCharacters(in: .whitespaces)
            return .systemStub(cmd)
        }

        return .raw(trimmed)
    }
}

