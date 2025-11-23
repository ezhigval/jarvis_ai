import Foundation

public final class DeviceSelector {

    public init() {}

    public func selectDevice(
        for task: TaskType,
        from states: [DeviceState],
        local: DeviceState
    ) -> DeviceState? {
        let onlineLocal = local.online
        let remoteStates = states.filter { $0.online && $0.device.id != local.device.id }

        switch task {
        case .simpleText:
            return onlineLocal ? local : remoteStates.first

        case .heavyLLM:
            if onlineLocal && local.capabilities.heavyLLM {
                return local
            }
            return remoteStates.first(where: { $0.capabilities.heavyLLM })

        case .coding:
            if onlineLocal && local.capabilities.codingTasks {
                return local
            }
            return remoteStates.first(where: { $0.capabilities.codingTasks })

        case .uiAutomation:
            // Только устройства, поддерживающие UI-действия.
            if onlineLocal && local.capabilities.uiActions {
                return local
            }
            return remoteStates.first(where: { $0.capabilities.uiActions })

        case .deviceControl:
            // Для примера — фонарик/сенсорные функции: ищем iPhone.
            if onlineLocal && local.device.type == .iphone {
                return local
            }
            return remoteStates.first(where: { $0.device.type == .iphone })

        case .unknown:
            return onlineLocal ? local : remoteStates.first
        }
    }
}


