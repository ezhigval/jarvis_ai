import Foundation
#if canImport(UIKit)
import UIKit
#endif

public enum HapticImpactStyle {
    case light
    case medium
    case heavy
}

public final class HapticsEngine {

    public static let shared = HapticsEngine()

    private init() {}

    public func impact(_ style: HapticImpactStyle) {
        #if canImport(UIKit)
        let feedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle
        switch style {
        case .light: feedbackStyle = .light
        case .medium: feedbackStyle = .medium
        case .heavy: feedbackStyle = .heavy
        }
        let generator = UIImpactFeedbackGenerator(style: feedbackStyle)
        generator.impactOccurred()
        #endif
    }
}

