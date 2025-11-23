import Foundation

public struct PendingCommand: Identifiable, Equatable {
    public let id: UUID
    public let description: String
    public let command: JarvisCommand
    public let createdAt: Date

    public init(
        id: UUID = UUID(),
        description: String,
        command: JarvisCommand,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.description = description
        self.command = command
        self.createdAt = createdAt
    }

    public static func == (lhs: PendingCommand, rhs: PendingCommand) -> Bool {
        return lhs.id == rhs.id
    }
}


