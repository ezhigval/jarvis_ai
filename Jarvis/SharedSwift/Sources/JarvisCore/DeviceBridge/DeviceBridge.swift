import Foundation

public final class DeviceBridge {

    private let statePublisher: DeviceStatePublisher
    private let inbox: TaskInbox
    private let logger: JarvisLogger

    // CoreController держим как weak, чтобы избежать циклов.
    private weak var coreController: CoreController?

    private var tasksListener: Task<Void, Never>?
    private var statesListener: Task<Void, Never>?
    private let statesQueue = DispatchQueue(label: "jarvis.deviceBridge.states")
    private var knownStates: [DeviceState] = []

    public init(
        statePublisher: DeviceStatePublisher,
        inbox: TaskInbox,
        logger: JarvisLogger
    ) {
        self.statePublisher = statePublisher
        self.inbox = inbox
        self.logger = logger
    }

    public func attachCore(_ core: CoreController) {
        self.coreController = core
    }

    public func start() {
        statePublisher.start()

        tasksListener = Task {
            let stream = inbox.watch()
            for await envelope in stream {
                guard let core = coreController else { continue }
                logger.info("DeviceBridge: received remote task \(envelope.id) goal='\(envelope.goal)'")
                _ = await core.runAgent(goal: envelope.goal)
            }
        }

        statesListener = Task {
            let stream = await statePublisher.subscribeToStates()
            for await state in stream {
                self.statesQueue.async {
                    // Обновляем или добавляем состояние по device.id
                    if let idx = self.knownStates.firstIndex(where: { $0.device.id == state.device.id }) {
                        self.knownStates[idx] = state
                    } else {
                        self.knownStates.append(state)
                    }
                }
            }
        }
    }

    public func stop() {
        statePublisher.stop()
        tasksListener?.cancel()
        tasksListener = nil
        statesListener?.cancel()
        statesListener = nil
    }

    public func sendTask(_ task: TaskEnvelope) async {
        await inbox.send(task)
    }

    /// Локальный кэш известных устройств (кроме самого себя, т.к. DeviceStatePublisher сам фильтрует).
    public func getCachedStates() -> [DeviceState] {
        var snapshot: [DeviceState] = []
        statesQueue.sync {
            snapshot = knownStates
        }
        return snapshot
    }
}


