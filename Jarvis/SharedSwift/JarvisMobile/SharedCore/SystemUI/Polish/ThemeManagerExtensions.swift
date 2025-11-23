import SwiftUI
import JarvisCore
import JarvisSharedCore

public extension ThemeManager {
    func apply(from config: JarvisConfigBundleV2?, systemScheme: ColorScheme?) {
        guard let scheme = systemScheme else { return }
        applySystem(scheme)
        if let bundle = config {
            applyConfigV2(bundle)
        }
    }
}

