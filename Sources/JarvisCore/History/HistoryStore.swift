import Foundation

/// Протокол хранилища истории запросов и действий.
public protocol HistoryStoreProtocol {
    func append(message: JarvisMessage) async throws
    func recentMessages(limit: Int) async throws -> [JarvisMessage]
}

/// Простая in-memory реализация для начального этапа.
public actor InMemoryHistoryStore: HistoryStoreProtocol {
    private var storage: [JarvisMessage] = []

    public init() {}

    public func append(message: JarvisMessage) async throws {
        storage.append(message)
    }

    public func recentMessages(limit: Int) async throws -> [JarvisMessage] {
        let slice = storage.suffix(limit)
        return Array(slice)
    }
}

