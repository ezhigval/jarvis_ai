import Foundation
import JarvisCore

public final class MobileLLMClient: LLMClientProtocol {

    public init() {}

    public func complete(prompt: String) async throws -> LLMOutput {
        // Stub: echo implementation for now.
        return LLMOutput(text: "Echo: \(prompt)", commands: [])
    }
}

