import SwiftUI
import JarvisCore
import JarvisSharedCore

public struct JarvisOverlayView: View {
    @ObservedObject private var overlay: JarvisOverlayController
    private let core: CoreController

    @EnvironmentObject private var mobile: MobileEnvironment

    @StateObject private var searchModel = JarvisSearchBarViewModel()
    @State private var isRecording: Bool = false
    @State private var amplitude: Double = 0

    public init(overlay: JarvisOverlayController, core: CoreController) {
        self.overlay = overlay
        self.core = core
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.15)
                .ignoresSafeArea()
                .onTapGesture {
                    overlay.hide()
                }

            BlurBackgroundView(material: .ultraThinMaterial) {
                VStack(spacing: 12) {
                    JarvisSearchBar(
                        viewModel: searchModel,
                        showsMic: mobile.dynamicConfig?.current.voice.enableVoiceInput ?? true
                    ) {
                        toggleRecording()
                    }

                    JarvisWaveformV3(amplitude: amplitude)
                        .opacity(isRecording ? 1 : 0)

                    MobileChatView(core: core)
                        .frame(maxHeight: 260)
                }
                .padding()
                .frame(maxWidth: 600)
                .cornerRadius(24)
                .shadow(radius: 30)
                .padding(.horizontal, 24)
            }
        }
        .transition(.opacity.combined(with: .scale(scale: 1.03)))
        .onAppear {
            mobile.voice.onAmplitudeUpdate = { value in
                DispatchQueue.main.async {
                    self.amplitude = value
                }
            }
            mobile.voice.onTextRecognized = { text in
                DispatchQueue.main.async {
                    self.searchModel.text = text
                }
                mobile.voiceActivities.startVoiceActivity(initialText: text)
                Task {
                    _ = await core.handle(userInput: text)
                    mobile.voiceActivities.endActivity(success: true)
                }
            }
        }
    }

    private func toggleRecording() {
        if isRecording {
            mobile.voice.stopRecording()
            isRecording = false
        } else {
            do {
                try mobile.voice.startRecording()
                mobile.voiceActivities.startVoiceActivity(initialText: nil)
                isRecording = true
            } catch {
                isRecording = false
            }
        }
    }
}

