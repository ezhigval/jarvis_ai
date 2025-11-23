import SwiftUI

public enum MaterialStyles {
    public static var card: Material { .thinMaterial }
    public static var overlay: Material { .ultraThinMaterial }
    public static var panel: Material { .regularMaterial }
}

public enum CornerRadiusTokens {
    public static let small: CGFloat = 10
    public static let medium: CGFloat = 16
    public static let large: CGFloat = 24
}

public enum PaddingTokens {
    public static let small: CGFloat = 6
    public static let medium: CGFloat = 12
    public static let large: CGFloat = 20
}

