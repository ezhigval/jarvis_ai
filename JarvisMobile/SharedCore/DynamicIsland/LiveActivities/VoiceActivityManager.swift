import Foundation

#if canImport(ActivityKit) && os(iOS)
import ActivityKit

@available(iOS 16.1, *)
public struct JarvisVoiceActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public enum Phase: String, Codable, Hashable {
            case idle
            case listening
            case thinking
            case answering
        }

        public var phase: Phase
        public var lastUtterance: String
        public var agentStatus: String?
        public var progress: Double?

        public init(phase: Phase, lastUtterance: String = "", agentStatus: String? = nil, progress: Double? = nil) {
            self.phase = phase
            self.lastUtterance = lastUtterance
            self.agentStatus = agentStatus
            self.progress = progress
        }
    }

    public init() {}
}

@available(iOS 16.1, *)
public final class VoiceActivityManager {
    private var currentActivity: Activity<JarvisVoiceActivityAttributes>?

    public init() {}

    public func startVoiceActivity(initialText: String?) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = JarvisVoiceActivityAttributes()
        let state = JarvisVoiceActivityAttributes.ContentState(
            phase: .listening,
            lastUtterance: initialText ?? "",
            agentStatus: nil,
            progress: nil
        )

        do {
            currentActivity = try Activity.request(attributes: attributes, contentState: state, pushType: nil)
        } catch {
            // ignore errors in v1
        }
    }

    public func updatePhase(_ phase: JarvisVoiceActivityAttributes.ContentState.Phase,
                            lastUtterance: String? = nil,
                            agentStatus: String? = nil,
                            progress: Double? = nil) {
        guard let currentActivity else { return }
        let state = JarvisVoiceActivityAttributes.ContentState(
            phase: phase,
            lastUtterance: lastUtterance ?? "",
            agentStatus: agentStatus,
            progress: progress
        )
        Task { await currentActivity.update(using: state) }
    }

    public func endActivity(success: Bool) {
        guard let currentActivity else { return }
        let finalState = JarvisVoiceActivityAttributes.ContentState(
            phase: success ? .answering : .idle,
            lastUtterance: "",
            agentStatus: nil,
            progress: success ? 1.0 : nil
        )
        Task {
            await currentActivity.end(using: finalState, dismissalPolicy: .immediate)
        }
        self.currentActivity = nil
    }
}

#else

public final class VoiceActivityManager {
    public init() {}
    public func startVoiceActivity(initialText: String?) {}
    public func updatePhase(_ phase: Any, lastUtterance: String? = nil, agentStatus: String? = nil, progress: Double? = nil) {}
    public func endActivity(success: Bool) {}
}

#endif

