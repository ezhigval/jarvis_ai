import SwiftUI

public enum AnimationPresets {
    public static let springFast = Animation.spring(response: 0.25, dampingFraction: 0.9, blendDuration: 0.2)
    public static let highlightFlash = Animation.easeInOut(duration: 0.18)
    public static let dissolve = Animation.easeOut(duration: 0.22)
}

