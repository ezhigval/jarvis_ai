import Foundation

public final class DistributedAgentPromptBuilder {

    public init() {}

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        // v1: можно подставлять distributedPromptPrefix в build(..).
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }

    public func build(
        goal: String,
        previousSteps: [DistributedAgentStep],
        context: AgentContext
    ) -> String {
        var s = ""

        s += "<GOAL>\n"
        s += goal
        s += "\n</GOAL>\n\n"

        s += "<CONTEXT>\n"
        if let system = context.system {
            if let bundleId = system.activeAppBundleId {
                s += "- Active app bundle id: \(bundleId)\n"
            }
            if let title = system.activeWindowTitle {
                s += "- Active window title: \(title)\n"
            }
        }
        s += "</CONTEXT>\n\n"

        s += "<SCREEN>\n"
        if let screen = context.screen {
            s += screen
        }
        s += "\n</SCREEN>\n\n"

        s += "<UI>\n"
        if let ui = context.ui {
            s += "root: \(ui.role ?? "") – \(ui.title ?? "")\n"
        }
        s += "</UI>\n\n"

        s += "<MEMORIES>\n"
        if context.memories.isEmpty {
            s += "none\n"
        } else {
            for m in context.memories {
                s += "- \(m.content)\n"
            }
        }
        s += "</MEMORIES>\n\n"

        s += "<DEVICES>\n"
        for device in context.eligibleDevices {
            s += "- \(device.device.name) [\(device.device.type)] caps=\(device.capabilities)\n"
        }
        s += "</DEVICES>\n\n"

        s += "<PREV_STEPS>\n"
        if previousSteps.isEmpty {
            s += "none\n"
        } else {
            for step in previousSteps {
                s += "Step \(step.stepIndex) on \(step.assignedDevice.device.name): \(step.description) — status=\(step.status.rawValue), result=\(step.resultSummary ?? "none")\n"
            }
        }
        s += "</PREV_STEPS>\n\n"

        s += "<PREV_RESULTS>\n"
        if let results = context.lastStepResults, results.isEmpty == false {
            for r in results {
                s += "- \(r)\n"
            }
        } else {
            s += "none\n"
        }
        s += "</PREV_RESULTS>\n\n"

        s += """
        <INSTRUCTIONS>
        Ты — распределённый агент, работающий в кластере устройств.
        1) Сформируй план выполнения задачи в виде нескольких шагов.
        2) Для каждого шага задай описание, parallelizable (true/false), dependencies (массив индексов шагов).
        3) Для каждого шага укажи массив commands (JSON команд Jarvis).
        4) Оберни массив шагов в <PLAN>[ { ... }, ... ]</PLAN>.
        5) Либо, если задача полностью завершена, верни <DONE>Task Completed</DONE>.
        </INSTRUCTIONS>
        """

        return s
    }
}


