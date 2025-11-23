import SwiftUI
import JarvisCore
import JarvisMobile

@main
struct JarvisiPadApp: App {
    @StateObject private var mobile = MobileEnvironment()
    @StateObject private var overlay = JarvisOverlayController()
    @StateObject private var onboarding = OnboardingManager()
    @StateObject private var gestureEngine = GestureEngine()

    var body: some Scene {
        WindowGroup {
            NavigationSplitView {
                SidebarView()
                    .environmentObject(mobile)
            } detail: {
                ZStack {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Device: iPad")
                            Spacer()
                            Text("Config v\(mobile.dynamicConfig?.current.version ?? 0)")
                        }
                        .font(.footnote)
                        .padding(.horizontal)

                        MobileChatView(core: mobile.core)
                    }
                    .contentShape(Rectangle())
                    .gestureEngine(gestureEngine)

                    if overlay.isVisible {
                        JarvisOverlayView(overlay: overlay, core: mobile.core)
                            .zIndex(10)
                    }

                    if onboarding.state.isCompleted == false {
                        OnboardingView(manager: onboarding)
                            .zIndex(20)
                    }
                }
                .onAppear {
                    gestureEngine.openOverlay = { overlay.show() }
                    gestureEngine.closeOverlay = { overlay.hide() }
                }
            }
            .environmentObject(mobile)
        }
    }
}

struct SidebarView: View {
    var body: some View {
        List {
            Text("Chat")
            Text("Settings")
            Text("Devices")
        }
    }
}

