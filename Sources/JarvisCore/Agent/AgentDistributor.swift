import Foundation

public final class AgentDistributor: Sendable {

    private let selector: DeviceSelectorV2

    public init(selector: DeviceSelectorV2) {
        self.selector = selector
    }

    public func assignStep(
        stepDescription: String,
        context: AgentContext,
        local: DeviceState,
        all: [DeviceState]
    ) -> DeviceState {
        let lower = stepDescription.lowercased()

        // Грубая эвристика типа шага.
        let taskType: TaskType
        if lower.contains("клик") || lower.contains("ui") || lower.contains("экран") {
            taskType = .uiAutomation
        } else if lower.contains("включи") || lower.contains("фонарик") || lower.contains("камера") {
            taskType = .deviceControl
        } else if lower.contains("сгенерируй код")
                    || lower.contains("сгенерировать код")
                    || lower.contains("анализ")
                    || lower.contains("llm") {
            taskType = .heavyLLM
        } else {
            taskType = .simpleText
        }

        let decision = selector.choose(task: taskType, local: local, all: all)
        return decision.device ?? local
    }

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: делегируем часть настроек селектору.
        selector.applyConfig(bundle)
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        selector.applyConfigV2(bundle)
    }
}


