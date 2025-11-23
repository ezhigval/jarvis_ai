import Foundation

public final class DynamicConfig {

    public private(set) var current: JarvisConfigBundle
    public var onUpdate: ((JarvisConfigBundle) -> Void)?

    private let loader: ConfigLoader
    private let syncEngine: ConfigSyncEngine
    private let logger: JarvisLogger

    public init(logger: JarvisLogger) {
        let store = ConfigStore(logger: logger)
        self.loader = ConfigLoader(store: store, logger: logger)
        self.syncEngine = ConfigSyncEngine(logger: logger)
        self.logger = logger

        // Загружаем локальный кеш.
        let local = loader.loadMergedDefault()
        self.current = local

        // Асинхронно подтягиваем последние настройки из облака.
        Task {
            await self.refreshFromCloud()
        }
    }

    private func refreshFromCloud() async {
        guard let remote = await syncEngine.fetchLatest() else { return }
        logger.configLoaded(remote.version)
        let merged = loader.updateIfNewer(remote)
        DispatchQueue.main.async {
            self.current = merged
            self.onUpdate?(merged)
        }
        logger.info("DynamicConfig: remote bundle applied, version=\(merged.version)")
    }

    public func pushCurrentToCloud() async {
        await syncEngine.push(bundle: current)
    }

    /// Локальное обновление конфигурации (используется UI).
    public func updateCurrent(_ bundle: JarvisConfigBundle) {
        current = bundle
        onUpdate?(bundle)
    }
}


