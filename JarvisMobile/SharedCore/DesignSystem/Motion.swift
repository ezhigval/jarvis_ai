import SwiftUI

public enum JarvisMotion {
    public static let springFast = Animation.spring(response: 0.25, dampingFraction: 0.9, blendDuration: 0.2)
    public static let springMedium = Animation.spring(response: 0.36, dampingFraction: 0.88, blendDuration: 0.25)
    public static let springSmooth = Animation.spring(response: 0.5, dampingFraction: 0.85, blendDuration: 0.3)

    public static let fadeIn = Animation.easeIn(duration: 0.18)
    public static let fadeOut = Animation.easeOut(duration: 0.18)

    public static let scaleIn = Animation.spring(response: 0.32, dampingFraction: 0.9)
    public static let scaleOut = Animation.easeInOut(duration: 0.16)

    public static let slideUp = Animation.spring(response: 0.32, dampingFraction: 0.9)
    public static let slideDown = Animation.spring(response: 0.32, dampingFraction: 0.9)

    public static let slideInFromBottom = Animation.spring(response: 0.4, dampingFraction: 0.86, blendDuration: 0.2)
}

