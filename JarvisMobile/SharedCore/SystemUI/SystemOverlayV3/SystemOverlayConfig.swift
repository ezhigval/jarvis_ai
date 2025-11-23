import Foundation
import JarvisCore

public enum SystemOverlayMode: String {
    case search
    case chat
    case agent
}

public struct SystemOverlayConfig {
    public let overlayVersion: String // "v2" or "v3"

    public init(overlayVersion: String = "v2") {
        self.overlayVersion = overlayVersion
    }

    public static func from(_ bundle: JarvisConfigBundleV2) -> SystemOverlayConfig {
        let mode = bundle.agent.overlayMode
        return SystemOverlayConfig(overlayVersion: mode)
    }
}

