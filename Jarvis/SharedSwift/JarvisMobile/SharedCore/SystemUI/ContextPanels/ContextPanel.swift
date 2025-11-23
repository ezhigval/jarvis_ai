import SwiftUI
import JarvisSharedCore

public struct ContextPanel: View {
    @ObservedObject public var manager: ContextPanelManager

    public init(manager: ContextPanelManager) {
        self.manager = manager
    }

    public var body: some View {
        Group {
            if let _ = manager.activePanel, manager.items.isEmpty == false {
                VStack {
                    Spacer()
                    BlurBackgroundView(material: .thinMaterial) {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(manager.items) { item in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.subheadline.bold())
                                    if let subtitle = item.subtitle {
                                        Text(subtitle)
                                            .font(.footnote)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 4)
                            }
                        }
                        .padding(12)
                    }
                    .cornerRadius(18)
                    .shadow(radius: 12)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: manager.activePanel != nil)
    }
}

