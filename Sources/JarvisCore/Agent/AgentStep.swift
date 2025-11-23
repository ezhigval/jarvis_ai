import Foundation

public struct AgentStep: Codable, Sendable {
    public let index: Int
    public let thought: String
    public let command: JarvisCommand?
    public let resultSummary: String?

    public init(index: Int, thought: String, command: JarvisCommand?) {
        self.index = index
        self.thought = thought
        self.command = command
        self.resultSummary = nil
    }

    public init(index: Int, thought: String, command: JarvisCommand?, resultSummary: String?) {
        self.index = index
        self.thought = thought
        self.command = command
        self.resultSummary = resultSummary
    }

    public func withResult(_ summary: String) -> AgentStep {
        AgentStep(index: index, thought: thought, command: command, resultSummary: summary)
    }

    // MARK: - Codable (игнорируем JarvisCommand при кодировании/декодировании)

    private enum CodingKeys: String, CodingKey {
        case index
        case thought
        case resultSummary
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        index = try container.decode(Int.self, forKey: .index)
        thought = try container.decode(String.self, forKey: .thought)
        resultSummary = try container.decodeIfPresent(String.self, forKey: .resultSummary)
        command = nil
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(thought, forKey: .thought)
        try container.encodeIfPresent(resultSummary, forKey: .resultSummary)
    }
}


