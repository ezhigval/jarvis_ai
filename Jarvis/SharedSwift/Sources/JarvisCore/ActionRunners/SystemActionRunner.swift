import Foundation

#if os(macOS)
import AppKit
#endif

public struct SystemActionRunner: ActionRunner {
    private let logger: JarvisLogger
    private let metrics: JarvisMetrics

    public init(logger: JarvisLogger, metrics: JarvisMetrics) {
        self.logger = logger
        self.metrics = metrics
    }

    public func canHandle(_ command: JarvisCommand) -> Bool {
        switch command {
        case .openApp:
            return true
        default:
            return false
        }
    }

    public func handle(_ command: JarvisCommand) async throws {
        switch command {
        case .openApp(let bundleIdentifier):
            _ = try await metrics.measure("system.openApp") {
                await self.openApp(bundleIdentifier: bundleIdentifier)
            }
        default:
            break
        }
    }

    private func openApp(bundleIdentifier: String) async {
        #if os(macOS)
        let success = NSWorkspace.shared.launchApplication(
            withBundleIdentifier: bundleIdentifier,
            options: [.default],
            additionalEventParamDescriptor: nil,
            launchIdentifier: nil
        )

        if success {
            logger.info("SystemActionRunner: запущено приложение \(bundleIdentifier)")
        } else {
            logger.error("SystemActionRunner: не удалось запустить приложение \(bundleIdentifier)")
        }
        #else
        logger.error("SystemActionRunner: запуск приложений по bundle id поддерживается только на macOS")
        #endif
    }
}

