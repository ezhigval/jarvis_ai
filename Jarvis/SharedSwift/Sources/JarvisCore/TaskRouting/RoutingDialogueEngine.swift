import Foundation

public final class RoutingDialogueEngine {

    public init() {}

    public func userFacingMessage(
        task: String,
        decision: DeviceSelectorV2.Decision,
        local: DeviceState
    ) -> String {
        guard let target = decision.device else {
            return "Нет подходящих устройств для задачи: \(task)"
        }

        if target.id == local.id {
            switch decision.reason {
            case .perfectMatch:
                return "Эта задача хорошо подходит для выполнения на этом устройстве. Запускаю выполнение."
            case .deviceBatteryLow:
                return "Батарея этого устройства разряжена, но других подходящих устройств нет. Выполню задачу здесь с оговорками."
            case .networkPoor:
                return "Сеть на этом устройстве нестабильна, но других вариантов нет. Попытаюсь выполнить задачу здесь."
            case .userPreferenceApplied:
                return "Выполняю задачу на этом устройстве согласно вашим предпочтениям."
            default:
                return "Выполняю задачу на этом устройстве."
            }
        } else {
            let targetName = target.device.name
            switch decision.reason {
            case .deviceMorePowerful:
                return "Могу выполнить задачу здесь, но устройство \(targetName) справится лучше. Перекладываю задачу туда."
            case .betterUserExperience:
                return "Для удобства использования лучше выполнить задачу на \(targetName). Отправляю туда."
            case .userPreferenceApplied:
                return "Отправляю задачу на \(targetName) согласно вашим предпочтениям."
            case .deviceBatteryLow:
                return "Текущее устройство разряжено, поэтому отправляю задачу на \(targetName) с лучшим зарядом."
            case .networkPoor:
                return "Из-за слабой сети на этом устройстве задача будет выполнена на \(targetName)."
            case .fallbackUsed:
                return "Основное устройство недоступно, использую \(targetName) как запасной вариант."
            case .localDeviceBusy:
                return "Это устройство сейчас занято, поэтому передаю задачу на \(targetName)."
            case .targetDeviceOffline:
                return "Целевое устройство офлайн, не могу выполнить там. Попробую другой вариант."
            case .noSuitableDevices:
                return "Нет подходящих устройств для задачи: \(task)"
            case .perfectMatch:
                return "Устройство \(targetName) лучше всего подходит для этой задачи. Отправляю туда."
            }
        }
    }
}


