import Foundation

public struct AgentTask: Codable, Sendable {
    public let id: UUID
    public let goal: String
    public var status: AgentTaskStatus
    public var steps: [AgentStep]

    public init(goal: String) {
        self.id = UUID()
        self.goal = goal
        self.status = .running
        self.steps = []
    }
}

public enum AgentTaskStatus: String, Codable, Sendable {
    case running
    case completed
    case failed
}


