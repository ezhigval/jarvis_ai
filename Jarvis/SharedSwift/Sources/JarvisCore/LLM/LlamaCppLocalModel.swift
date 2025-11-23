import Foundation

#if canImport(LlamaSwift)
import LlamaSwift

public final class LlamaCppLocalModel: LocalLLM {

    private let modelPath: String
    private var model: LlamaModel?

    public init(modelPath: String) {
        self.modelPath = modelPath
    }

    public func loadModel() throws {
        self.model = try LlamaModel(modelPath: modelPath)
    }

    public func generate(
        prompt: String,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void,
        onError: @escaping (Error) -> Void
    ) {
        guard let model else {
            onError(NSError(domain: "LlamaCppLocalModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "Model not loaded"]))
            return
        }

        Task.detached {
            do {
                for try await token in model.generateTokens(prompt: prompt) {
                    onToken(token)
                }
                onComplete()
            } catch {
                onError(error)
            }
        }
    }
}

#else

public final class LlamaCppLocalModel: LocalLLM {
    public init(modelPath: String) {}
    public func loadModel() throws {}
    public func generate(
        prompt: String,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void,
        onError: @escaping (Error) -> Void
    ) {
        onError(NSError(domain: "LlamaCppLocalModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "LlamaSwift not available"]))
    }
}

#endif


