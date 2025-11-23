import Foundation

public final class DynamicIslandManager {
    public init() {}

    public func showStatus(text: String) {
        print("[DynamicIsland] status: \(text)")
    }

    public func showProgress(step: Int, total: Int) {
        print("[DynamicIsland] progress: \(step)/\(total)")
    }

    public func showAgentRunning(taskId: UUID? = nil) {
        let idText = taskId?.uuidString ?? "-"
        print("[DynamicIsland] agent running, taskId=\(idText)")
    }

    public func showAgentCompleted(summary: String? = nil) {
        let text = summary ?? ""
        print("[DynamicIsland] completed, summary=\(text)")
    }
}

