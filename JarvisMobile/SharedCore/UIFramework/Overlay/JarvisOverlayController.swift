import Foundation
import SwiftUI

@MainActor
public final class JarvisOverlayController: ObservableObject {
    @Published public var isVisible: Bool = false

    public init() {}

    public func show() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isVisible = true
        }
    }

    public func hide() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            isVisible = false
        }
    }
}

