import Foundation

public final class DeveloperEventStream {
    private var continuation: AsyncStream<DeveloperEvent>.Continuation?

    public init() {}

    public func stream() -> AsyncStream<DeveloperEvent> {
        AsyncStream { continuation in
            self.continuation = continuation
        }
    }

    public func emit(_ event: DeveloperEvent) {
        continuation?.yield(event)
    }

    public func finish() {
        continuation?.finish()
    }
}



