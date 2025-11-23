import Foundation
import SwiftUI
import JarvisCore

@MainActor
public final class ThemeManager: ObservableObject {
    @Published public var colorScheme: ColorScheme? = nil
    @Published public var accentColor: Color = .accentColor
    @Published public var blurMaterial: Material = .ultraThinMaterial

    public init() {}

    public func applySystem(_ scheme: ColorScheme) {
        colorScheme = scheme
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        // В v2 можно будет читать тему из DynamicConfig.
        _ = bundle
    }
}

