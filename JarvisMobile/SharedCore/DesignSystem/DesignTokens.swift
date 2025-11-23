import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public enum JarvisSpacing {
    public static let xxs: CGFloat = 2
    public static let xs: CGFloat = 4
    public static let s: CGFloat = 8
    public static let m: CGFloat = 12
    public static let l: CGFloat = 16
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32
    public static let xxxl: CGFloat = 40
}

public enum JarvisRadius {
    public static let s: CGFloat = 8
    public static let m: CGFloat = 12
    public static let l: CGFloat = 20
    public static let xl: CGFloat = 32
}

public enum JarvisTypography {
    public static var title1: Font { .system(size: 28, weight: .bold, design: .default) }
    public static var title2: Font { .system(size: 22, weight: .semibold, design: .default) }
    public static var headline: Font { .headline }
    public static var body: Font { .body }
    public static var subheadline: Font { .subheadline }
    public static var caption: Font { .caption }
}

public struct JarvisColors {
    public static func primary(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white : Color.black
    }

    public static func secondary(_ scheme: ColorScheme) -> Color {
        Color.secondary
    }

    public static func background(_ scheme: ColorScheme) -> Color {
        #if canImport(UIKit)
        return scheme == .dark ? Color.black : Color(UIColor.systemBackground)
        #else
        return scheme == .dark ? Color.black : Color.white
        #endif
    }

    public static func overlayBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.black.opacity(0.5) : Color.black.opacity(0.15)
    }

    public static func stroke(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.2) : Color.black.opacity(0.08)
    }

    public static func accentColor(_ scheme: ColorScheme) -> Color {
        Color.accentColor
    }

    public static func dangerColor(_ scheme: ColorScheme) -> Color {
        Color.red
    }

    public static func successColor(_ scheme: ColorScheme) -> Color {
        Color.green
    }

    public static func label(_ scheme: ColorScheme) -> Color {
        Color.primary
    }

    public static func secondaryLabel(_ scheme: ColorScheme) -> Color {
        Color.secondary
    }

    public static func tertiaryLabel(_ scheme: ColorScheme) -> Color {
        Color.secondary.opacity(0.7)
    }
}

