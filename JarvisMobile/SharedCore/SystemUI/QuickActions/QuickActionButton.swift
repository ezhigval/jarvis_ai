import SwiftUI

public struct QuickActionButton: View {
    public let title: String
    public let systemImage: String
    public let action: () -> Void

    public init(title: String, systemImage: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(.thinMaterial))
                Text(title)
                    .font(.caption2)
            }
            .padding(6)
        }
        .buttonStyle(.plain)
    }
}

