import Foundation

#if os(macOS)
import AVFoundation
import Speech

public protocol VoiceEngineDelegate: AnyObject {
    func voiceEngineDidRecognize(text: String)
    func voiceEngineDidChangeState(isRecording: Bool)
}

public final class VoiceEngine: NSObject, ObservableObject {

    @Published public private(set) var isRecording: Bool = false

    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognizer: SFSpeechRecognizer?
    private var recognitionTask: SFSpeechRecognitionTask?

    private let synthesizer = AVSpeechSynthesizer()

    public weak var delegate: VoiceEngineDelegate?

    public override init() {
        super.init()
        self.recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ru-RU"))
    }

    // MARK: - Speech-to-Text

    public func startRecording() throws {
        let status = SFSpeechRecognizer.authorizationStatus()
        guard status == .authorized else {
            throw NSError(domain: "VoiceEngine", code: 1, userInfo: ["reason": "Speech not authorized: \(status.rawValue)"])
        }

        stopRecordingInternal()

        isRecording = true
        delegate?.voiceEngineDidChangeState(isRecording: true)

        let request = SFSpeechAudioBufferRecognitionRequest()
        self.request = request

        let input = audioEngine.inputNode
        let recordingFormat = input.outputFormat(forBus: 0)

        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        recognitionTask = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let text = result?.bestTranscription.formattedString,
               result?.isFinal == true {
                self.stopRecordingInternal()
                self.delegate?.voiceEngineDidRecognize(text: text)
            }

            if error != nil {
                self.stopRecordingInternal()
            }
        }
    }

    public func stopRecording() {
        stopRecordingInternal()
    }

    private func stopRecordingInternal() {
        if isRecording {
            isRecording = false
            delegate?.voiceEngineDidChangeState(isRecording: false)
        }

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil
    }

    // MARK: - Text-to-Speech

    public func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ru-RU")
        utterance.rate = 0.48
        synthesizer.speak(utterance)
    }
}

#else

public protocol VoiceEngineDelegate: AnyObject {
    func voiceEngineDidRecognize(text: String)
    func voiceEngineDidChangeState(isRecording: Bool)
}

public final class VoiceEngine: NSObject, ObservableObject {
    @Published public private(set) var isRecording: Bool = false
    public weak var delegate: VoiceEngineDelegate?

    public override init() {
        super.init()
    }

    public func startRecording() throws {
        // no-op on non-macOS
    }

    public func stopRecording() {
        // no-op
    }

    public func speak(_ text: String) {
        // no-op
    }
}

#endif


