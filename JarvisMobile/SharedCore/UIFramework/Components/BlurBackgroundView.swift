import SwiftUI

public struct BlurBackgroundView<Content: View>: View {
    private let material: Material
    private let content: () -> Content

    public init(material: Material = .ultraThinMaterial, @ViewBuilder content: @escaping () -> Content) {
        self.material = material
        self.content = content
    }

    public var body: some View {
        ZStack {
            Rectangle()
                .fill(material)
                .ignoresSafeArea()
            content()
        }
    }
}

