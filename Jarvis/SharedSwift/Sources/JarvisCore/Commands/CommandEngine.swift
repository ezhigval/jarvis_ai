import Foundation

public protocol CommandEngineProtocol {
    func extractCommands(from assistantOutput: String) async -> [JarvisCommand]
}

public struct StubCommandEngine: CommandEngineProtocol {
    public init() {}

    public func extractCommands(from assistantOutput: String) async -> [JarvisCommand] {
        // Пока не парсим, возвращаем пустой список.
        return []
    }
}

