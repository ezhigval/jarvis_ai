import SwiftUI
import JarvisCore
import JarvisSharedCore

public struct SystemOverlayViewV3: View {
    @ObservedObject private var controller: SystemOverlayControllerV3
    @StateObject private var searchBarModel = JarvisSearchBarViewModel()
    @StateObject private var contextPanelManager = ContextPanelManager()
    @StateObject private var quickActionsEngine = QuickActionsEngine()

    private let core: CoreController

    public init(controller: SystemOverlayControllerV3, core: CoreController) {
        self.controller = controller
        _searchBarModel = StateObject(wrappedValue: JarvisSearchBarViewModel())
        _contextPanelManager = StateObject(wrappedValue: ContextPanelManager())
        _quickActionsEngine = StateObject(wrappedValue: QuickActionsEngine(config: nil))
        self.core = core
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()
                .onTapGesture {
                    controller.hide()
                }

            overlayPanel

            ContextPanel(manager: contextPanelManager)
                .ignoresSafeArea(edges: .bottom)
        }
        .transition(.opacity.combined(with: .scale(scale: 1.02)))
        .onAppear {
            searchBarModel.onSubmit = { query in
                Task {
                    _ = await core.handle(userInput: query)
                }
            }
        }
    }

    @ViewBuilder
    private var overlayPanel: some View {
        #if os(macOS)
        centerPanel
        #else
        bottomPanel
        #endif
    }

    private var centerPanel: some View {
        BlurBackgroundView(material: .ultraThinMaterial) {
            content
        }
        .frame(maxWidth: 600)
        .cornerRadius(20)
        .shadow(radius: 30)
        .padding(40)
    }

    private var bottomPanel: some View {
        VStack {
            Spacer()
            BlurBackgroundView(material: .thinMaterial) {
                content
            }
            .cornerRadius(24)
            .shadow(radius: 20)
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }

    private var content: some View {
        VStack(spacing: 12) {
            JarvisSearchBar(viewModel: searchBarModel)

            QuickActionsBar(engine: quickActionsEngine)

            MobileChatView(core: core)
                .frame(maxHeight: 260)
        }
        .padding()
    }
}

