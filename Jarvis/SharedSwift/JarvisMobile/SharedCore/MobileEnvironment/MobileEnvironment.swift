import Foundation
import JarvisCore

@MainActor
public final class MobileEnvironment: ObservableObject {
    public let core: CoreController
    public let jarvis: JarvisEnvironment
    public let dynamicConfig: DynamicConfig?
    public let developerStream: AsyncStream<DeveloperEvent>?
    public let voice: MobileVoiceEngineProtocol
    public let voiceActivities: VoiceActivityManager

    public init(config: JarvisConfig = .defaultWithOverrides(
        enableScreenAnalysis: false,
        enableDeveloperMode: true,
        enableDeviceBridge: true,
        enableDynamicConfig: true
    )) {
        let env = JarvisEnvironment(config: config)
        self.jarvis = env
        self.core = CoreController(environment: env)
        self.dynamicConfig = env.dynamicConfig
        self.developerStream = env.developerEvents?.stream()
        self.voice = MobileVoiceEngine()
        self.voiceActivities = VoiceActivityManager()

        if let bridge = env.deviceBridge {
            bridge.attachCore(core)
            bridge.start()
        }
    }

    deinit {
        jarvis.deviceBridge?.stop()
    }
}

