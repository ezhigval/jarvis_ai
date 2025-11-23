import Foundation

/// Протокол менеджера синхронизации (локально + iCloud).
public protocol SyncManagerProtocol {
    func scheduleSync() async
}

/// Заглушка менеджера синхронизации.
public struct NoOpSyncManager: SyncManagerProtocol {
    public init() {}

    public func scheduleSync() async {
        // no-op
    }
}

