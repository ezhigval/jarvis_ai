import Foundation

public protocol LLMStreamingClientProtocol {
    func stream(prompt: String) async throws -> AsyncStream<String>
}


