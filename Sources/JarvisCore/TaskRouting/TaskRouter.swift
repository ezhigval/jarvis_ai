import Foundation

public enum TaskRouteResult {
    case local
    case remote(DeviceState)
    case noSuitableDevice
}

public final class TaskRouter {

    private let classifier: TaskClassifier
    private let selector: DeviceSelector
    private weak var bridge: DeviceBridge?

    public init(
        classifier: TaskClassifier,
        selector: DeviceSelector,
        bridge: DeviceBridge?
    ) {
        self.classifier = classifier
        self.selector = selector
        self.bridge = bridge
    }

    public func route(
        goal: String,
        localState: DeviceState,
        allStates: [DeviceState]
    ) async -> TaskRouteResult {
        let taskType = classifier.classify(goal: goal)

        guard let target = selector.selectDevice(
            for: taskType,
            from: allStates,
            local: localState
        ) else {
            return .noSuitableDevice
        }

        // Если выбрано локальное устройство — просто выполняем на нём.
        if target.device.id == localState.device.id {
            return .local
        }

        // Устройство удалённое — отправляем задачу через DeviceBridge.
        guard let bridge = bridge else {
            return .noSuitableDevice
        }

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
        case .uiAutomation:
            capability = .init(
                requiresHeavyLLM: false,
                requiresUIActions: true,
                requiresCoding: false
            )
        case .deviceControl:
            // Для простоты считаем, что deviceControl требует UI-доступа.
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
        return .remote(target)
    }
}


