import Foundation

public final class MobileVoiceUI {
    private let engine: MobileVoiceEngineProtocol

    public init(engine: MobileVoiceEngineProtocol) {
        self.engine = engine
    }

    public func start() {
        try? engine.startRecording()
    }

    public func stop() {
        engine.stopRecording()
    }
}

