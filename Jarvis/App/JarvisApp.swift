import SwiftUI
import JarvisCore
import JarvisSharedCore
import JarvisMobileEnv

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

