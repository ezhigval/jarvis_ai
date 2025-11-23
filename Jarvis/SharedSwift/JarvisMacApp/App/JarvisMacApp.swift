

import SwiftUI
import JarvisCore
import JarvisMobile

@main
struct JarvisMacApp: App {
    private let environment: JarvisEnvironment
    private let coreController: CoreController
    private let developerStream: AsyncStream<DeveloperEvent>?
    @StateObject private var overlayController = SystemOverlayControllerV3()

    init() {
        let env = JarvisEnvironment()
        self.environment = env
        let core = CoreController(environment: env)
        self.coreController = core
        self.developerStream = env.developerEvents?.stream()

        if let bridge = env.deviceBridge {
            bridge.attachCore(core)
            bridge.start()
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                VStack {
                    ChatView(viewModel: ChatViewModel(coreController: coreController, environment: environment))

                    if coreController.config.enableDeveloperMode, let stream = developerStream {
                        DeveloperConsoleView(stream: stream)
                            .frame(minHeight: 200)
                    }
                }

                if overlayController.isVisible {
                    SystemOverlayViewV3(controller: overlayController, core: coreController)
                        .zIndex(20)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSApplication.willBecomeActiveNotification)) { _ in
                // placeholder for future hotkey-based activation
            }
        }
        Settings {
            SettingsView(
                viewModel: SettingsViewModel(
                    coreController: coreController,
                    config: environment.config
                )
            )
        }
    }
}


