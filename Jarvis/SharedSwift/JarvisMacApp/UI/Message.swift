import SwiftUI
import JarvisCore

struct MessageView: View {
    let message: ChatMessage
    let onApprove: (UUID) -> Void
    let onReject: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top) {
                if message.role == .assistant {
                    Text("Jarvis:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(message.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                } else {
                    Spacer()
                    Text(message.text)
                        .frame(maxWidth: 300, alignment: .trailing)
                        .padding(8)
                        .background(Color.accentColor.opacity(0.15))
                        .cornerRadius(8)
                    Text("You:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if message.role == .assistant, !message.pendingCommands.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Предлагаемые действия:")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ForEach(message.pendingCommands) { cmd in
                        HStack {
                            Text("• \(cmd.description)")
                                .font(.caption)
                            Spacer()
                            Button("Выполнить") {
                                onApprove(cmd.id)
                            }
                            .buttonStyle(.borderedProminent)
                            .font(.caption2)

                            Button("Отмена") {
                                onReject(cmd.id)
                            }
                            .buttonStyle(.bordered)
                            .font(.caption2)
                        }
                    }
                }
                .padding(.leading, 40)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}

