import SwiftUI
import JarvisCore
import JarvisSharedCore
import JarvisMobileEnv

struct MobileShellView: View {
    let core: CoreController

    var body: some View {
        MobileChatView(core: core)
    }
}


