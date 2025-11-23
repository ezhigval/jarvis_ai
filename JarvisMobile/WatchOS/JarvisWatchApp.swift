import SwiftUI
import JarvisCore
import JarvisMobile

@main
struct JarvisWatchApp: App {
    @StateObject private var mobile = MobileEnvironment()

    var body: some Scene {
        WindowGroup {
            WatchChatView()
                .environmentObject(mobile)
        }
    }
}

struct WatchChatView: View {
    @EnvironmentObject private var mobile: MobileEnvironment
    @StateObject private var viewModel: MobileChatViewModel

    init() {
        _viewModel = StateObject(wrappedValue: MobileChatViewModel(core: MobileEnvironment().core))
    }

    var body: some View {
        VStack {
            List(viewModel.messages) { msg in
                Text(msg.text)
            }
            Button("Send /agent help") {
                viewModel.currentInput = "/agent help"
                viewModel.sendCurrentMessage()
            }
        }
    }
}

