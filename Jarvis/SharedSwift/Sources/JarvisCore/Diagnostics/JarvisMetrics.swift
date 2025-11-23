import Foundation

public struct JarvisMetrics {
    public init() {}

    public func measure<T>(_ name: String, _ block: () async throws -> T) async rethrows -> T {
        let start = Date()
        let result = try await block()
        let end = Date()
        let duration = end.timeIntervalSince(start)
        // TODO: в будущем можно сохранять/отправлять метрики.
        _ = (name, duration)
        return result
    }
}


