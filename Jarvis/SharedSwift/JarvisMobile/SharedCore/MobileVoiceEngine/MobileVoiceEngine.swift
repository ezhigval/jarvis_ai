import Foundation
import JarvisCore
#if canImport(AVFoundation) && (os(iOS) || os(watchOS))
import AVFoundation
#endif
#if canImport(Speech) && (os(iOS) || os(macOS))
import Speech
#endif

public protocol MobileVoiceEngineProtocol: AnyObject {
    var onAmplitudeUpdate: ((Double) -> Void)? { get set }
    var onTextRecognized: ((String) -> Void)? { get set }
    var isRecording: Bool { get }

    func startRecording() throws
    func stopRecording()
    func speak(_ text: String)
}

public final class MobileVoiceEngine: NSObject, MobileVoiceEngineProtocol {

    public var onAmplitudeUpdate: ((Double) -> Void)?
    public var onTextRecognized: ((String) -> Void)?
    public private(set) var isRecording: Bool = false

    #if canImport(AVFoundation) && canImport(Speech) && os(iOS)
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognizer: SFSpeechRecognizer?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let synthesizer = AVSpeechSynthesizer()
    #endif

    public override init() {
        super.init()
        #if canImport(Speech) && os(iOS)
        // Автовыбор системы: сначала ru-RU, иначе системная.
        if let ru = SFSpeechRecognizer(locale: Locale(identifier: "ru-RU")) {
            self.recognizer = ru
        } else {
            self.recognizer = SFSpeechRecognizer()
        }
        #endif
    }

    // MARK: - Recording

    public func startRecording() throws {
        #if canImport(AVFoundation) && canImport(Speech) && os(iOS)
        let status = SFSpeechRecognizer.authorizationStatus()
        guard status == .authorized else {
            throw NSError(domain: "MobileVoiceEngine", code: 1, userInfo: ["reason": "Speech not authorized: \(status.rawValue)"])
        }

        stopRecordingInternal()

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let request = SFSpeechAudioBufferRecognitionRequest()
        self.request = request

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self = self else { return }
            request.append(buffer)
            self.processAmplitude(buffer: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        isRecording = true

        recognitionTask = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let text = result?.bestTranscription.formattedString,
               result?.isFinal == true {
                self.stopRecordingInternal()
                self.onTextRecognized?(text)
            }

            if error != nil {
                self.stopRecordingInternal()
            }
        }
        #else
        // Заглушка для неподдерживаемых платформ.
        isRecording = true
        #endif
    }

    public func stopRecording() {
        #if canImport(AVFoundation) && canImport(Speech) && os(iOS)
        stopRecordingInternal()
        #else
        isRecording = false
        #endif
    }

    #if canImport(AVFoundation) && canImport(Speech) && os(iOS)
    private func stopRecordingInternal() {
        if isRecording {
            isRecording = false
        }

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionTask?.cancel()
        recognitionTask = nil
        request = nil

        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func processAmplitude(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameLength = Int(buffer.frameLength)
        if frameLength == 0 { return }

        var sum: Float = 0
        for i in 0..<frameLength {
            sum += abs(channelData[i])
        }
        let avg = sum / Float(frameLength)
        let amp = min(1.0, max(0.0, Double(avg) * 8.0))

        DispatchQueue.main.async { [weak self] in
            self?.onAmplitudeUpdate?(amp)
        }
    }
    #endif

    // MARK: - Text-to-Speech

    public func speak(_ text: String) {
        #if canImport(AVFoundation) && (os(iOS) || os(watchOS))
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ru-RU") ?? AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.48
        synthesizer.speak(utterance)
        #else
        _ = text
        #endif
    }
}

