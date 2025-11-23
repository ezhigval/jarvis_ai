import SwiftUI

public enum JarvisCardMaterial {
    case regular
    case thin
    case ultraThin

    var material: Material {
        switch self {
        case .regular: return .regularMaterial
        case .thin: return .thinMaterial
        case .ultraThin: return .ultraThinMaterial
        }
    }
}

public struct JarvisCard<Content: View>: View {
    private let material: JarvisCardMaterial
    private let content: () -> Content

    public init(material: JarvisCardMaterial = .regular, @ViewBuilder content: @escaping () -> Content) {
        self.material = material
        self.content = content
    }

    public var body: some View {
        BlurBackgroundView(material: material.material) {
            content()
                .padding(JarvisSpacing.m)
        }
        .cornerRadius(JarvisRadius.l)
        .shadow(color: Color.black.opacity(0.2), radius: 18, x: 0, y: 8)
    }
}

