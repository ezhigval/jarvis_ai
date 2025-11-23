import Foundation

public protocol LocalLLM {
    func loadModel() throws
    func generate(
        prompt: String,
        onToken: @escaping (String) -> Void,
        onComplete: @escaping () -> Void,
        onError: @escaping (Error) -> Void
    )
}


