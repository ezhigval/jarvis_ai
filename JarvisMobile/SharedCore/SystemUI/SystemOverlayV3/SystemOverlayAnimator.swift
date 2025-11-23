import SwiftUI

public struct SystemOverlayAnimator {
    public static func showAnimation(_ body: @escaping () -> Void) {
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86, blendDuration: 0.2)) {
            body()
        }
    }

    public static func hideAnimation(_ body: @escaping () -> Void) {
        withAnimation(.easeOut(duration: 0.18)) {
            body()
        }
    }
}

