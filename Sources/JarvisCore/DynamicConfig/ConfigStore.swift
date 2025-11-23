import Foundation

public final class ConfigStore {

    private let logger: JarvisLogger?

    public init(logger: JarvisLogger? = nil) {
        self.logger = logger
    }

    private func configURL() -> URL? {
        guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = appSupport.appendingPathComponent(JarvisConfigKeys.localDirectoryName, isDirectory: true)
        return dir.appendingPathComponent(JarvisConfigKeys.localFileName)
    }

    public func loadLocal() -> JarvisConfigBundle? {
        guard let url = configURL() else { return nil }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(JarvisConfigBundle.self, from: data)
        } catch {
            logger?.error("ConfigStore: failed to load local config: \(error.localizedDescription)")
            return nil
        }
    }

    public func saveLocal(bundle: JarvisConfigBundle) {
        guard let url = configURL() else { return }

        do {
            let dir = url.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(bundle)
            try data.write(to: url, options: .atomic)
        } catch {
            logger?.error("ConfigStore: failed to save local config: \(error.localizedDescription)")
        }
    }

    public func getCurrentConfig() -> JarvisConfigBundle {
        if let local = loadLocal() {
            return local
        } else {
            let def = JarvisConfigBundle()
            saveLocal(bundle: def)
            return def
        }
    }

    // MARK: - Backup (rollback)

    private func backupURL() -> URL? {
        guard let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = appSupport.appendingPathComponent(JarvisConfigKeys.localDirectoryName, isDirectory: true)
        return dir.appendingPathComponent(JarvisConfigKeys.backupFileName)
    }

    public func saveBackup(bundle: JarvisConfigBundle) {
        guard let url = backupURL() else { return }

        do {
            let dir = url.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(bundle)
            try data.write(to: url, options: .atomic)
        } catch {
            logger?.error("ConfigStore: failed to save backup config: \(error.localizedDescription)")
        }
    }

    public func loadBackup() -> JarvisConfigBundle? {
        guard let url = backupURL() else { return nil }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(JarvisConfigBundle.self, from: data)
        } catch {
            logger?.error("ConfigStore: failed to load backup config: \(error.localizedDescription)")
            return nil
        }
    }
}


