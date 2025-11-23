import Foundation

/// Протокол хранилища памяти Jarvis (факты, профиль, контекст).
public protocol MemoryStoreProtocol {
    func store(_ item: MemoryItem) async throws
    func fetchRelevantMemories(for embedding: [Float], limit: Int) async throws -> [MemoryItem]
    func updateUsage(for items: [MemoryItem]) async throws
    func pruneIfNeeded(maxItems: Int) async throws
    func allItemsCount() async throws -> Int
}

/// Простая in-memory реализация для начального этапа.
public actor InMemoryStore: MemoryStoreProtocol {
    private var items: [MemoryItem] = []

    public init() {}

    public func store(_ item: MemoryItem) async throws {
        items.append(item)
    }

    public func fetchRelevantMemories(for embedding: [Float], limit: Int) async throws -> [MemoryItem] {
        // Пока просто возвращаем последние N элементов без реального поиска по embedding.
        let slice = items.suffix(limit)
        return Array(slice)
    }

    public func updateUsage(for items: [MemoryItem]) async throws {
        let now = Date()
        let ids = Set(items.map { $0.id })
        self.items = self.items.map { existing in
            guard ids.contains(existing.id) else { return existing }
            var updated = existing
            updated.lastUsed = now
            return updated
        }
    }

    public func pruneIfNeeded(maxItems: Int) async throws {
        if items.count <= maxItems { return }
        // Наиболее простая политика: удаляем самые старые и наименее важные.
        let sorted = items.sorted {
            if $0.importance == $1.importance {
                return $0.lastUsed < $1.lastUsed
            }
            return $0.importance < $1.importance
        }
        items = Array(sorted.suffix(maxItems))
    }

    public func allItemsCount() async throws -> Int {
        items.count
    }
}
