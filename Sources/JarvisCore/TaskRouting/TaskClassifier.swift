import Foundation

public enum TaskType: Hashable, Sendable {
    case simpleText      // можно выполнить где угодно
    case heavyLLM        // требует heavy LLM
    case coding          // требует codingTasks
    case uiAutomation    // требует uiActions
    case deviceControl   // управление устройством (фонарик, звук и т.п.)
    case unknown
}

public final class TaskClassifier {

    public init() {}

    public func classify(goal: String) -> TaskType {
        let lower = goal.lowercased()

        // Coding
        if lower.contains("написать код")
            || lower.contains("исправь код")
            || lower.contains("исправить код")
            || lower.contains("сгенерируй проект")
            || lower.contains("сгенерировать проект") {
            return .coding
        }

        // UI automation
        if lower.contains("кликни")
            || lower.contains("нажми")
            || lower.contains("открой окно")
            || lower.contains("в ui")
            || lower.contains("в интерфейсе") {
            return .uiAutomation
        }

        // Device control
        if lower.contains("включи фонарик")
            || lower.contains("фонарик")
            || lower.contains("яркость")
            || lower.contains("звук")
            || lower.contains("bluetooth")
            || lower.contains("камера") {
            return .deviceControl
        }

        // Heavy LLM
        if lower.contains("большой текст")
            || lower.contains("реферат")
            || lower.contains("анализ")
            || lower.contains("summary")
            || lower.contains("summarize") {
            return .heavyLLM
        }

        // По умолчанию — простая текстовая задача.
        return .simpleText
    }
}


