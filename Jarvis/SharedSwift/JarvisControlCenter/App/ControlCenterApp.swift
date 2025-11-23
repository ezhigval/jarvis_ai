import SwiftUI
import JarvisCore

@main
struct JarvisControlCenterApp: App {
    @StateObject private var context: ControlCenterContext

    init() {
        let env = JarvisEnvironment(
            config: .defaultWithOverrides(
                enableScreenAnalysis: false,
                enableDeveloperMode: true,
                enableDeviceBridge: true,
                enableDynamicConfig: true
            )
        )
        let core = CoreController(environment: env)
        let devStream = env.developerEvents?.stream()

        if let bridge = env.deviceBridge {
            bridge.attachCore(core)
            bridge.start()
        }

        _context = StateObject(wrappedValue: ControlCenterContext(
            environment: env,
            core: core,
            developerStream: devStream
        ))
    }

    var body: some Scene {
        WindowGroup {
            ControlCenterView()
                .environmentObject(context)
        }
    }
}


