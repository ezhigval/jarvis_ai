import Foundation

/// Протокол клиента LLM. Позже будет реализован через локальный рантайм (например, llama.cpp/MLX).
public protocol LLMClientProtocol {
    func complete(prompt: String) async throws -> LLMOutput
}

/// Заглушка для LLM-клиента.
public struct StubLLMClient: LLMClientProtocol {
    public init() {}

    public func complete(prompt: String) async throws -> LLMOutput {
        return LLMOutput(
            text: "Echo: \(prompt)",
            commands: []
        )
    }
}

public struct StubLLMStreamingClient: LLMStreamingClientProtocol {
    public init() {}

    public func stream(prompt: String) async throws -> AsyncStream<String> {
        AsyncStream { continuation in
            continuation.yield("Echo token 1")
            continuation.yield("Echo token 2")
            continuation.finish()
        }
    }
}

