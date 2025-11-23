import Foundation

public actor MemoryManager {
    private let store: MemoryStoreProtocol
    private let extractor: MemoryExtractorProtocol
    private let embeddings: EmbeddingsClientProtocol
    private let logger: JarvisLogger
    private let config: JarvisConfig
    private let cloudSync: CloudSyncEngine?

    public init(
        store: MemoryStoreProtocol,
        extractor: MemoryExtractorProtocol,
        embeddings: EmbeddingsClientProtocol,
        logger: JarvisLogger,
        config: JarvisConfig,
        cloudSync: CloudSyncEngine? = nil
    ) {
        self.store = store
        self.extractor = extractor
        self.embeddings = embeddings
        self.logger = logger
        self.config = config
        self.cloudSync = cloudSync
    }

    /// Вызывается после нового взаимодействия (user + assistant).
    public func processInteraction(
        userInput: String,
        assistantOutput: String
    ) async {
        let newMemories = await extractor.extractMemories(
            from: userInput,
            assistantOutput: assistantOutput
        )

        guard newMemories.isEmpty == false else { return }

        for item in newMemories {
            do {
                try await store.store(item)
                logger.info("MemoryManager: stored new memory: \(item.content)")
                if let cloudSync {
                    await cloudSync.save([item])
                }
            } catch {
                logger.error("MemoryManager: failed to store memory: \(error)")
            }
        }

        do {
            try await store.pruneIfNeeded(maxItems: config.maxMemoryItems)
        } catch {
            logger.error("MemoryManager: pruneIfNeeded error: \(error)")
        }
    }

    /// Обновление "важности" часто используемых воспоминаний.
    public func touch(memories: [MemoryItem]) async {
        do {
            try await store.updateUsage(for: memories)
        } catch {
            logger.error("MemoryManager: updateUsage error: \(error)")
        }
    }

    /// Получение релевантной памяти по запросу.
    public func relevantMemories(for userInput: String) async -> [MemoryItem] {
        do {
            let emb = try await embeddings.embedding(for: userInput)
            let items = try await store.fetchRelevantMemories(
                for: emb,
                limit: config.maxMemoryItems
            )
            return items
        } catch {
            logger.error("MemoryManager: relevantMemories error: \(error)")
            return []
        }
    }
}



