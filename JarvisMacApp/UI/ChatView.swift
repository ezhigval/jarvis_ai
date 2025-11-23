import SwiftUI
import JarvisCore

struct ChatView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(viewModel.messages) { message in
                        MessageView(
                            message: message,
                            onApprove: { id in viewModel.approveCommand(id) },
                            onReject: { id in viewModel.rejectCommand(id) }
                        )
                    }
                }
            }

            Divider()

            HStack {
                TextField("Type a message…", text: $viewModel.currentInput, onCommit: {
                    viewModel.sendCurrentMessage()
                })
                .textFieldStyle(.roundedBorder)

                Button(action: {
                    if viewModel.isRecording {
                        viewModel.voice.stopRecording()
                    } else {
                        try? viewModel.voice.startRecording()
                    }
                }) {
                    Image(systemName: viewModel.isRecording ? "mic.fill" : "mic")
                        .foregroundColor(viewModel.isRecording ? .red : .primary)
                }

                Button("Send") {
                    viewModel.sendCurrentMessage()
                }
                .keyboardShortcut(.return, modifiers: [.command])
            }
            .padding()
        }
        .frame(minWidth: 400, minHeight: 300)
    }
}

#Preview {
    ChatView(viewModel: ChatViewModel(coreController: CoreController(environment: JarvisEnvironment()),
                                      environment: JarvisEnvironment()))
}

