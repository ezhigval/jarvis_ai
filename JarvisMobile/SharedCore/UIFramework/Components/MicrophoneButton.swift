import SwiftUI

public struct MicrophoneButton: View {
    public var isActive: Bool
    public var action: () -> Void

    public init(isActive: Bool, action: @escaping () -> Void) {
        self.isActive = isActive
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: isActive ? "mic.fill" : "mic")
                .font(.system(size: 18, weight: .medium))
                .padding(8)
                .background(Circle().fill(.thinMaterial))
        }
        .buttonStyle(.plain)
    }
}

