import SwiftUI
import JarvisCore
import JarvisMobile

@main
struct JarvisiOSApp: App {
    @StateObject private var mobile = MobileEnvironment()
    @StateObject private var overlay = JarvisOverlayController()
    @StateObject private var onboarding = OnboardingManager()
    @StateObject private var gestureEngine = GestureEngine()

    var body: some Scene {
        WindowGroup {
            ZStack {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Device: iPhone")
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
            .environmentObject(mobile)
        }
    }
}
