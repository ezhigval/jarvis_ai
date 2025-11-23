import Foundation

#if canImport(MLX)
import MLX

public final class MLXLocalModel: LocalLLM {

    private let modelPath: String
    private var model: MLXModel?

    public init(modelPath: String) {
        self.modelPath = modelPath
    }

    public func loadModel() throws {
        self.model = try MLXModel.load(from: modelPath)
    }

    public func generate(
        prompt: String,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void,
        onError: @escaping (Error) -> Void
    ) {
        guard let model = model else {
            onError(NSError(domain: "MLXLocalModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "Model not loaded"]))
            return
        }

        Task.detached(priority: .userInitiated) {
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

public final class MLXLocalModel: LocalLLM {
    public init(modelPath: String) {}
    public func loadModel() throws {}
    public func generate(
        prompt: String,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void,
        onError: @escaping (Error) -> Void
    ) {
        onError(NSError(domain: "MLXLocalModel", code: 1, userInfo: [NSLocalizedDescriptionKey: "MLX not available"]))
    }
}

#endif


