import Foundation

public final class TaskRouterV2 {

    public struct RouteResult {
        public let decision: DeviceSelectorV2.Decision
        public let messageForUser: String

        public init(decision: DeviceSelectorV2.Decision, messageForUser: String) {
            self.decision = decision
            self.messageForUser = messageForUser
        }
    }

    private let classifier: TaskClassifier
    private let selector: DeviceSelectorV2
    private let dialogue: RoutingDialogueEngine
    private weak var bridge: DeviceBridge?

    public init(
        classifier: TaskClassifier,
        selector: DeviceSelectorV2,
        dialogue: RoutingDialogueEngine,
        bridge: DeviceBridge?
    ) {
        self.classifier = classifier
        self.selector = selector
        self.dialogue = dialogue
        self.bridge = bridge
    }

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: конфиг может влиять на стратегию роутинга в будущем.
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }

    public func route(
        goal: String,
        localState: DeviceState,
        allStates: [DeviceState]
    ) async -> RouteResult {
        let taskType = classifier.classify(goal: goal)
        let decision = selector.choose(task: taskType, local: localState, all: allStates)

        // Если выбрано удалённое устройство — делаем отправку задачи.
        if let target = decision.device, target.id != localState.id {
            if let bridge = bridge {
                let capability: TaskEnvelope.CapabilityRequest?
                switch taskType {
                case .heavyLLM:
                    capability = .init(
                        requiresHeavyLLM: true,
                        requiresUIActions: false,
                        requiresCoding: false
                    )
                case .coding:
                    capability = .init(
                        requiresHeavyLLM: false,
                        requiresUIActions: false,
                        requiresCoding: true
                    )
                case .uiAutomation, .deviceControl:
                    capability = .init(
                        requiresHeavyLLM: false,
                        requiresUIActions: true,
                        requiresCoding: false
                    )
                case .simpleText, .unknown:
                    capability = nil
                }

                let envelope = TaskEnvelope(
                    goal: goal,
                    sourceDevice: localState.device,
                    targetCapability: capability
                )

                await bridge.sendTask(envelope)
            }
        }

        let message = dialogue.userFacingMessage(
            task: goal,
            decision: decision,
            local: localState
        )

        return RouteResult(decision: decision, messageForUser: message)
    }
}


