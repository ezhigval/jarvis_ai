import Foundation
import SwiftUI
import JarvisCore

public enum MobileMessageRole {
    case user
    case assistant
}

public struct MobileMessage: Identifiable {
    public let id: UUID
    public let role: MobileMessageRole
    public let text: String

    public init(id: UUID = UUID(), role: MobileMessageRole, text: String) {
        self.id = id
        self.role = role
        self.text = text
    }
}

@MainActor
public final class MobileChatViewModel: ObservableObject {
    @Published public var messages: [MobileMessage] = []
    @Published public var currentInput: String = ""

    private let core: CoreController

    public init(core: CoreController) {
        self.core = core
    }

    public func sendCurrentMessage() {
        let input = currentInput
        currentInput = ""

        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        messages.append(MobileMessage(role: .user, text: trimmed))

        if trimmed.hasPrefix("/agent ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }
            Task {
                let task = await core.runAgent(goal: goal)
                let text = "Agent completed: \(task.status.rawValue)"
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: text))
                }
            }
        } else if trimmed.hasPrefix("/smart ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }
            Task {
                let result = await core.routeAndExecute(goal: goal)
                let text: String
                switch result {
                case .local:
                    text = "Выполняю на этом устройстве."
                case .remote(let deviceState):
                    text = "Задача отправлена на устройство \(deviceState.device.name)."
                case .noSuitableDevice:
                    text = "Нет подходящих устройств."
                }
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: text))
                }
            }
        } else if trimmed.hasPrefix("/smart2 ") {
            let goal = String(trimmed.dropFirst(8)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }
            Task {
                let result = await core.routeAndExecuteV2(goal: goal)
                let text = result.messageForUser
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: text))
                }
            }
        } else if trimmed.hasPrefix("/dist ") {
            let goal = String(trimmed.dropFirst(6)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }
            Task {
                let steps = await core.runDistributedAgent(goal: goal)
                var lines: [String] = []
                lines.append("Distributed agent steps completed:")
                for step in steps {
                    let deviceName = step.assignedDevice.device.name
                    lines.append("\(step.stepIndex). \(step.description) — выполнено на \(deviceName)")
                }
                let text = lines.joined(separator: "\n")
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: text))
                }
            }
        } else if trimmed.hasPrefix("/dist4 ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }
            Task {
                let steps = await core.runDistributedAgentV4(goal: goal)
                var lines: [String] = []
                lines.append("Distributed Agent v4 finished. Summary:")
                for step in steps {
                    let deviceName = step.assignedDevice.device.name
                    let status = step.status.rawValue
                    lines.append("\(step.stepIndex). [\(status)] \(step.description) — device: \(deviceName)")
                }
                let text = lines.joined(separator: "\n")
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: text))
                }
            }
        } else {
            Task {
                let response = await core.handle(userInput: trimmed)
                await MainActor.run {
                    self.messages.append(MobileMessage(role: .assistant, text: response.assistantMessage))
                }
            }
        }
    }

    // MARK: - Overlay integration hooks

    public func openOverlay() {
        // Hook for future overlay wiring on mobile.
    }

    public func handleOverlayInput(_ text: String) {
        currentInput = text
        sendCurrentMessage()
    }
}

// MARK: - Shared Mobile Chat View

public struct MobileChatView: View {
    @ObservedObject private var viewModel: MobileChatViewModel

    public init(core: CoreController) {
        self.viewModel = MobileChatViewModel(core: core)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List(viewModel.messages) { msg in
                HStack {
                    switch msg.role {
                    case .user:
                        Spacer()
                        Text(msg.text)
                            .foregroundColor(.primary)
                    case .assistant:
                        Text(msg.text)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
            }

            HStack {
                TextField("Message", text: $viewModel.currentInput)
                Button("Send") {
                    viewModel.sendCurrentMessage()
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}


