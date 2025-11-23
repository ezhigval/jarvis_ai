import Foundation

public final class ConfigLoader {

    private let store: ConfigStore
    private let logger: JarvisLogger

    public init(store: ConfigStore, logger: JarvisLogger) {
        self.store = store
        self.logger = logger
    }

    /// Загружает локальный конфиг, сливая его с дефолтами.
    public func loadMergedDefault() -> JarvisConfigBundle {
        let local = store.loadLocal()
        if let local {
            return local
        } else {
            let def = JarvisConfigBundle()
            store.saveLocal(bundle: def)
            return def
        }
    }

    /// Обновляет локальный кеш, если пришёл более свежий bundle.
    /// Возвращает актуальный конфиг.
    public func updateIfNewer(_ bundle: JarvisConfigBundle) -> JarvisConfigBundle {
        let current = store.loadLocal() ?? JarvisConfigBundle()

        guard bundle.version > current.version || bundle.updatedAt > current.updatedAt else {
            return current
        }

        // Проверяем подпись.
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(bundle)

            guard ConfigSignature.verifySignature(data: data, signature: bundle.signature) else {
                logger.configRejected("signature verification failed for v\(bundle.version)")
                if let backup = store.loadBackup() {
                    logger.configRollback(backup.version)
                    store.saveLocal(bundle: backup)
                    return backup
                }
                return current
            }
        } catch {
            logger.configRejected("encoding error: \(error.localizedDescription)")
            if let backup = store.loadBackup() {
                logger.configRollback(backup.version)
                store.saveLocal(bundle: backup)
                return backup
            }
            return current
        }

        logger.info("ConfigLoader: applying newer config bundle v\(bundle.version)")
        store.saveBackup(bundle: current)
        store.saveLocal(bundle: bundle)
        logger.configApplied(bundle.version)
        return bundle
    }
}


