import Foundation
import UniformTypeIdentifiers

public struct FilesActionRunner: ActionRunner {
    private let logger: JarvisLogger
    private let metrics: JarvisMetrics

    public init(logger: JarvisLogger, metrics: JarvisMetrics) {
        self.logger = logger
        self.metrics = metrics
    }

    public func canHandle(_ command: JarvisCommand) -> Bool {
        switch command {
        case .searchFiles, .analyzeFile:
            return true
        default:
            return false
        }
    }

    public func handle(_ command: JarvisCommand) async throws {
        switch command {
        case .searchFiles(let query):
            _ = try await metrics.measure("files.search") {
                await self.handleSearchFiles(query: query)
            }
        case .analyzeFile(let path):
            _ = try await metrics.measure("files.analyze") {
                await self.handleAnalyzeFile(path: path)
            }
        default:
            break
        }
    }

    // MARK: - Private

    private func handleSearchFiles(query: String) async {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let lowercasedQuery = query.lowercased()

        let urls = searchFiles(query: lowercasedQuery, in: home)
        logger.info("FilesActionRunner: найдено \(urls.count) файлов для запроса '\(query)'")

        let preview = urls.prefix(10).map { $0.path }
        if !preview.isEmpty {
            logger.debug("FilesActionRunner: первые результаты:\n\(preview.joined(separator: "\n"))")
        }
    }

    private func handleAnalyzeFile(path: String) async {
        let url = URL(fileURLWithPath: path)
        let fileManager = FileManager.default

        guard fileManager.fileExists(atPath: url.path) else {
            logger.error("FilesActionRunner: файл не существует по пути \(url.path)")
            return
        }

        let info = metadata(for: url)
        logger.info("FilesActionRunner: метаданные файла \(url.path) — \(info)")
    }

    /// Рекурсивный поиск файлов по домашнему каталогу.
    /// Ограничение: не более 300 результатов.
    private func searchFiles(query: String, in directory: URL) -> [URL] {
        var results: [URL] = []
        let fileManager = FileManager.default

        guard let enumerator = fileManager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isRegularFileKey, .nameKey, .isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else {
            return []
        }

        for case let fileURL as URL in enumerator {
            if results.count >= 300 {
                break
            }

            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.isRegularFileKey, .nameKey, .isDirectoryKey])
                if resourceValues.isDirectory == true {
                    continue
                }

                guard resourceValues.isRegularFile == true else { continue }

                let name = resourceValues.name?.lowercased() ?? fileURL.lastPathComponent.lowercased()
                let ext = fileURL.pathExtension.lowercased()

                if name.contains(query) || ext.contains(query) {
                    results.append(fileURL)
                }
            } catch {
                continue
            }
        }

        return results
    }

    private func metadata(for file: URL) -> [String: Any] {
        var result: [String: Any] = ["path": file.path]
        let fileManager = FileManager.default

        if let attrs = try? fileManager.attributesOfItem(atPath: file.path) {
            if let size = attrs[.size] as? NSNumber {
                result["size"] = size.int64Value
            }
            if let created = attrs[.creationDate] as? Date {
                result["createdAt"] = created
            }
            if let modified = attrs[.modificationDate] as? Date {
                result["modifiedAt"] = modified
            }
        }

        if let values = try? file.resourceValues(forKeys: [.contentTypeKey]) {
            if let type = values.contentType {
                result["utType"] = type.identifier
            }
        }

        return result
    }
}

