import Foundation
import SwiftUI

@MainActor
public final class SystemOverlayControllerV3: ObservableObject {
    @Published public var isVisible: Bool = false
    @Published public var mode: SystemOverlayMode = .search

    public init() {}

    public func show() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            isVisible = true
        }
    }

    public func hide() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
            isVisible = false
        }
    }

    public func toggle() {
        isVisible ? hide() : show()
    }

    public func present(mode: SystemOverlayMode) {
        self.mode = mode
        show()
    }
}

