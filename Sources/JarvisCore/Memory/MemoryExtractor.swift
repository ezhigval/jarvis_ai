import Foundation

public protocol MemoryExtractorProtocol {
    func extractMemories(from userInput: String, assistantOutput: String) async -> [MemoryItem]
    func applyConfig(_ bundle: JarvisConfigBundle)
    func applyConfigV2(_ bundle: JarvisConfigBundleV2)
}

public struct SimpleMemoryExtractor: MemoryExtractorProtocol {
    private let embeddings: EmbeddingsClientProtocol

    public init(embeddings: EmbeddingsClientProtocol) {
        self.embeddings = embeddings
    }

    public func extractMemories(from userInput: String, assistantOutput: String) async -> [MemoryItem] {
        let lower = userInput.lowercased()

        // Поддерживаем простые фразы:
        // "запомни, что ...", "запомни ...", "remember that ...", "remember ..."
        let triggers = ["запомни, что", "запомни ", "remember that", "remember "]

        guard let trigger = triggers.first(where: { lower.contains($0) }) else {
            return []
        }

        guard let range = lower.range(of: trigger) else { return [] }
        let startIndex = range.upperBound
        let rawContent = userInput[startIndex...].trimmingCharacters(in: .whitespacesAndNewlines)

        guard rawContent.isEmpty == false else { return [] }

        let embedding: [Float]
        do {
            embedding = try await embeddings.embedding(for: String(rawContent))
        } catch {
            return []
        }

        let item = MemoryItem(
            type: .fact,
            content: String(rawContent),
            embedding: embedding,
            importance: 1.5,
            lastUsed: Date(),
            createdAt: Date(),
            source: "chat"
        )

        return [item]
    }

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: динамическая конфигурация не влияет на поведение SimpleMemoryExtractor.
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }
}

