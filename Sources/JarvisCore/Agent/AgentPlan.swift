import Foundation

public struct StepItem: Codable {
    public let step: Int
    public let action: String
    public let command: [String: AnyCodable]?
}

public struct AgentPlan: Codable {
    public let steps: [StepItem]
}


