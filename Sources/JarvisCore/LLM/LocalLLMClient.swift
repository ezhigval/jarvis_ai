import Foundation

public final class LocalLLMClient: LLMClientProtocol, LLMStreamingClientProtocol {
    private let local: LocalLLM
    private let logger: JarvisLogger

    public init(local: LocalLLM, logger: JarvisLogger) {
        self.local = local
        self.logger = logger
    }

    public func complete(prompt: String) async throws -> LLMOutput {
        let stream = try await stream(prompt: prompt)
        var collected = ""
        for await token in stream {
            collected += token
        }
        return LLMOutput(text: collected, commands: [])
    }

    public func stream(prompt: String) async throws -> AsyncStream<String> {
        AsyncStream { continuation in
            self.local.generate(
                prompt: prompt,
                onToken: { token in
                    continuation.yield(token)
                },
                onComplete: {
                    continuation.finish()
                },
                onError: { error in
                    self.logger.error("LocalLLM error: \(error.localizedDescription)")
                    continuation.finish()
                }
            )
        }
    }
}


