import Foundation
import JarvisCore

struct ChatMessage: Identifiable {
    enum Role {
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    let text: String
    let pendingCommands: [PendingCommand]

    init(id: UUID = UUID(), role: Role, text: String, pendingCommands: [PendingCommand] = []) {
        self.id = id
        self.role = role
        self.text = text
        self.pendingCommands = pendingCommands
    }
}

/// ViewModel для ChatView.
final class ChatViewModel: ObservableObject, VoiceEngineDelegate {
    @Published var messages: [ChatMessage] = []
    @Published var currentInput: String = ""
    @Published var isRecording: Bool = false

    private let coreController: CoreController
    let voice: VoiceEngine
    private let dynamicConfig: DynamicConfig?

    init(coreController: CoreController, environment: JarvisEnvironment) {
        self.coreController = coreController
        self.voice = environment.voice
        self.dynamicConfig = environment.dynamicConfig
        self.voice.delegate = self

        Task {
            do {
                let items = try await coreController.historyStore.recentMessages(limit: 200)
                await MainActor.run {
                    self.messages = items.map { msg in
                        ChatMessage(
                            role: msg.role == .user ? .user : .assistant,
                            text: msg.text
                        )
                    }
                }
            } catch {
                // На старте UI просто игнорируем ошибки истории, логика есть в Core.
            }
        }
    }

    func sendMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let userMessage = ChatMessage(role: .user, text: trimmed)
        messages.append(userMessage)

        Task {
            let response = await coreController.handle(userInput: trimmed)

            await MainActor.run {
                let assistantMessage = ChatMessage(
                    role: .assistant,
                    text: response.assistantMessage,
                    pendingCommands: response.pendingCommands
                )
                self.messages.append(assistantMessage)
                self.voice.speak(response.assistantMessage)
            }
        }
    }

    func sendCurrentMessage() {
        let input = currentInput
        currentInput = ""

        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if trimmed.hasPrefix("/config") {
            Task {
                let text: String
                if let bundle = dynamicConfig?.current {
                    var lines: [String] = []
                    lines.append("Config version: \(bundle.version)")
                    lines.append("Updated at: \(bundle.updatedAt)")
                    lines.append("Skills: \(bundle.skills.count)")
                    lines.append("Agent maxSteps=\(bundle.agent.maxSteps), retryLimit=\(bundle.agent.retryLimit)")
                    text = lines.joined(separator: "\n")
                } else {
                    text = "Dynamic config is disabled."
                }

                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }
        } else if trimmed.hasPrefix("/skills") {
            Task {
                let text: String
                if let bundle = dynamicConfig?.current {
                    let enabled = bundle.skills.filter { $0.enabled }
                    if enabled.isEmpty {
                        text = "Нет активных навыков."
                    } else {
                        var lines: [String] = []
                        lines.append("Включённые навыки:")
                        for skill in enabled {
                            lines.append("- \(skill.id): \(skill.description)")
                        }
                        text = lines.joined(separator: "\n")
                    }
                } else {
                    text = "Dynamic config is disabled."
                }

                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }
        } else if trimmed.hasPrefix("/remote ") {
            let goal = String(trimmed.dropFirst(8)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                await coreController.enqueueGoal(goal)
                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: "Задача отправлена на подходящее устройство."
                        )
                    )
                }
            }

        } else if trimmed.hasPrefix("/smart ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                let result = await coreController.routeAndExecute(goal: goal)
                await MainActor.run {
                    let text: String
                    switch result {
                    case .local:
                        text = "Выполняю на этом устройстве."
                    case .remote(let deviceState):
                        text = "Задача отправлена на устройство \(deviceState.device.name)."
                    case .noSuitableDevice:
                        text = "Нет подходящих устройств."
                    }
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }

        } else if trimmed.hasPrefix("/smart2 ") {
            let goal = String(trimmed.dropFirst(8)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                let result = await coreController.routeAndExecuteV2(goal: goal)
                let text = result.messageForUser
                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }

        } else if trimmed.hasPrefix("/agent ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                let task = await coreController.runAgent(goal: goal)
                let mode = coreController.config.mode
                let text: String

                switch mode {
                case .advisor:
                    text = "Я в режиме Советник, поэтому не выполняю команды. Итоговый статус: \(task.status)"
                case .assistant:
                    text = "Режим Ассистент: план и команды подготовлены, но не выполнены автоматически. Статус: \(task.status)"
                case .fullAccess:
                    text = "Agent completed: \(task.status.rawValue)"
                }

                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }

        } else if trimmed.hasPrefix("/dist ") {
            let goal = String(trimmed.dropFirst(6)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                let steps = await coreController.runDistributedAgent(goal: goal)
                var lines: [String] = []
                lines.append("Distributed agent steps completed:")
                for step in steps {
                    let deviceName = step.assignedDevice.device.name
                    lines.append("\(step.stepIndex). \(step.description) — выполнено на \(deviceName)")
                }
                let text = lines.joined(separator: "\n")

                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }
        } else if trimmed.hasPrefix("/dist4 ") {
            let goal = String(trimmed.dropFirst(7)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard goal.isEmpty == false else { return }

            Task {
                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: "Distributed Agent v4 started: \(goal)"
                        )
                    )
                }

                let steps = await coreController.runDistributedAgentV4(goal: goal)
                var lines: [String] = []
                lines.append("Distributed Agent v4 finished. Summary:")
                for step in steps {
                    let deviceName = step.assignedDevice.device.name
                    let status = step.status.rawValue
                    lines.append("\(step.stepIndex). [\(status)] \(step.description) — device: \(deviceName)")
                }
                let text = lines.joined(separator: "\n")

                await MainActor.run {
                    self.messages.append(
                        ChatMessage(
                            role: .assistant,
                            text: text
                        )
                    )
                }
            }
        } else {
            sendMessage(trimmed)
        }
    }

    /// Пример использования стримингового API CoreController.
    func stream(userInput: String) {
        Task {
            let events = await coreController.stream(userInput: userInput)
            var buffer = ""

            for await event in events {
                switch event {
                case .modelThinking(let token):
                    buffer += token
                case .finalAnswer(let text):
                    await MainActor.run {
                        let msg = ChatMessage(role: .assistant, text: text)
                        self.messages.append(msg)
                    }
                default:
                    break
                }
            }
        }
    }

    func approveCommand(_ id: UUID) {
        Task {
            await coreController.approveCommand(id: id)
        }
    }

    func rejectCommand(_ id: UUID) {
        Task {
            await coreController.rejectCommand(id: id)
        }
    }

    // MARK: - VoiceEngineDelegate

    func voiceEngineDidRecognize(text: String) {
        Task { @MainActor in
            self.sendMessage(text)
        }
    }

    func voiceEngineDidChangeState(isRecording: Bool) {
        Task { @MainActor in
            self.isRecording = isRecording
        }
    }
}


