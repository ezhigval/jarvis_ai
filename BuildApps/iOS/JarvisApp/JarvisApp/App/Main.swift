import SwiftUI
import JarvisCore
import JarvisMobile
import JarvisMobileIOS

@main
struct JarvisApp: App {
    @StateObject private var mobile = MobileEnvironment()

    var body: some Scene {
        WindowGroup {
            MobileShellView(core: mobile.core)
                .environmentObject(mobile)
        }
    }
}

struct MobileShellView: View {
    let core: CoreController

    var body: some View {
        MobileChatView(core: core)
    }
}

