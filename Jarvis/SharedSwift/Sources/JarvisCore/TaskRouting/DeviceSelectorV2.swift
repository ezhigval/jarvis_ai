import Foundation

public final class DeviceSelectorV2 {

    private let prefs: UserRoutingPreferences

    public init(prefs: UserRoutingPreferences) {
        self.prefs = prefs
    }

    public struct Decision {
        public let device: DeviceState?
        public let reason: RoutingReason

        public init(device: DeviceState?, reason: RoutingReason) {
            self.device = device
            self.reason = reason
        }
    }

    public func choose(
        task: TaskType,
        local: DeviceState,
        all: [DeviceState]
    ) -> Decision {
        var candidates: [DeviceState] = [local] + all

        // Фильтруем offline
        candidates = candidates.filter { $0.online }

        // Фильтр по возможностям
        candidates = candidates.filter { state in
            let caps = state.capabilities
            switch task {
            case .simpleText, .unknown:
                return true
            case .heavyLLM:
                return caps.heavyLLM
            case .coding:
                return caps.codingTasks
            case .uiAutomation:
                return caps.uiActions
            case .deviceControl:
                // Для deviceControl требуем, чтобы это был iPhone.
                return state.device.type == .iphone
            }
        }

        if candidates.isEmpty {
            return Decision(device: nil, reason: .noSuitableDevices)
        }

        // Применяем пользовательские предпочтения.
        let preference = prefs.preference(for: task)
        var preferenceApplied = false

        func applyPreference(_ states: [DeviceState]) -> [DeviceState] {
            switch preference {
            case .auto:
                return states
            case .preferLocal:
                if states.contains(where: { $0.id == local.id }) {
                    preferenceApplied = true
                    return [local]
                }
                return states
            case .preferMac:
                let filtered = states.filter { $0.device.type == .mac }
                if filtered.isEmpty { return states }
                preferenceApplied = true
                return filtered
            case .preferiPhone:
                let filtered = states.filter { $0.device.type == .iphone }
                if filtered.isEmpty { return states }
                preferenceApplied = true
                return filtered
            case .preferiPad:
                let filtered = states.filter { $0.device.type == .ipad }
                if filtered.isEmpty { return states }
                preferenceApplied = true
                return filtered
            }
        }

        candidates = applyPreference(candidates)

        // Считаем "удобство" устройства по батарее, сети и активности.
        func score(_ state: DeviceState) -> Int {
            var s = 0

            if let active = state.isActive, active {
                s += 30
            }

            if let battery = state.batteryLevel {
                if battery >= 0.7 {
                    s += 20
                } else if battery < 0.2 {
                    s -= 30
                }
            }

            if let net = state.networkQuality {
                s += net / 5
            }

            // Тип-ориентированные бонусы
            switch task {
            case .coding, .heavyLLM:
                if state.device.type == .mac {
                    s += 25
                }
            case .deviceControl:
                if state.device.type == .iphone {
                    s += 25
                }
            case .uiAutomation:
                if state.capabilities.uiActions {
                    s += 15
                }
            case .simpleText, .unknown:
                break
            }

            // Небольшой бонус локальному устройству для UX.
            if state.id == local.id {
                s += 5
            }

            return s
        }

        var best: DeviceState? = nil
        var bestScore = Int.min

        for state in candidates {
            let s = score(state)
            if s > bestScore {
                bestScore = s
                best = state
            }
        }

        guard let chosen = best else {
            return Decision(device: nil, reason: .noSuitableDevices)
        }

        // Определяем причину.
        let reason: RoutingReason
        if preferenceApplied {
            reason = .userPreferenceApplied
        } else if chosen.id == local.id {
            reason = .perfectMatch
        } else {
            reason = .deviceMorePowerful
        }

        return Decision(device: chosen, reason: reason)
    }

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: можно будет настраивать веса и предпочтения.
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }
}


