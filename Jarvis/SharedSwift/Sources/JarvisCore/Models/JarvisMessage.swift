import Foundation

public struct JarvisMessage: Identifiable, Codable, Equatable {
    public enum Role: String, Codable {
        case user
        case assistant
    }

    public let id: UUID
    public let role: Role
    public let text: String
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        role: Role,
        text: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.text = text
        self.timestamp = timestamp
    }
}


