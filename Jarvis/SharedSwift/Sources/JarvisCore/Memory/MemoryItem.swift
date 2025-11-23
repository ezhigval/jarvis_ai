import Foundation

public struct MemoryItem: Identifiable, Codable, Equatable {
    public enum MemoryType: String, Codable {
        case fact
        case project
        case preference
        case person
        case goal
        case note
        case other
    }

    public let id: UUID
    public let type: MemoryType
    public let content: String
    public let embedding: [Float]
    public var importance: Float
    public var lastUsed: Date
    public let createdAt: Date
    public let source: String?

    public init(
        id: UUID = UUID(),
        type: MemoryType,
        content: String,
        embedding: [Float],
        importance: Float = 1.0,
        lastUsed: Date = Date(),
        createdAt: Date = Date(),
        source: String? = nil
    ) {
        self.id = id
        self.type = type
        self.content = content
        self.embedding = embedding
        self.importance = importance
        self.lastUsed = lastUsed
        self.createdAt = createdAt
        self.source = source
    }
}



