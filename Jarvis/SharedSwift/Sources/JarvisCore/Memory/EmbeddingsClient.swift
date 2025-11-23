import Foundation

/// Протокол клиента для работы с embeddings (RAG).
public protocol EmbeddingsClientProtocol {
    func embedding(for text: String) async throws -> [Float]
}

/// Заглушка клиента embeddings.
public struct StubEmbeddingsClient: EmbeddingsClientProtocol {
    public init() {}

    public func embedding(for text: String) async throws -> [Float] {
        // Простой псевдо-вектор для тестов.
        return text
            .utf8
            .map { Float($0 % 10) / 10.0 }
    }
}

