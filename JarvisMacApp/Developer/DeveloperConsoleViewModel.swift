import Foundation
import JarvisCore

@MainActor
final class DeveloperConsoleViewModel: ObservableObject {
    @Published var logs: [String] = []
    @Published var prompts: [String] = []
    @Published var llmResponses: [String] = []
    @Published var agentSteps: [String] = []
    @Published var errors: [String] = []

    func startListening(_ stream: AsyncStream<DeveloperEvent>) {
        Task {
            for await event in stream {
                switch event {
                case .log(_, let message):
                    logs.append(message)

                case .prompt(let text):
                    prompts.append(text)

                case .llmResponse(let chunk):
                    llmResponses.append(chunk)

                case .agentStepStart(let s, let d):
                    agentSteps.append("→ STEP \(s) START: \(d)")

                case .agentStepFinish(let s, let output):
                    agentSteps.append("✓ STEP \(s) FINISH: \(output)")

                case .agentThought(let text):
                    agentSteps.append("THOUGHT: \(text)")

                case .agentError(let message):
                    errors.append("Agent error: \(message)")

                case .distPlanGenerated(let text):
                    if let t = text {
                        prompts.append("DIST PLAN PROMPT:\n\(t)")
                    }

                case .distBatchStart(let idx, let steps):
                    agentSteps.append("DIST BATCH \(idx) START: steps=\(steps)")

                case .distBatchFinish(let idx, let steps):
                    agentSteps.append("DIST BATCH \(idx) FINISH: steps=\(steps)")

                case .distStepDeviceAssigned(let step, let device):
                    agentSteps.append("DIST STEP \(step) → \(device)")

                case .distStepReassigned(let step, let from, let to):
                    agentSteps.append("DIST STEP \(step) REASSIGNED: \(from) → \(to)")

                case .distFallback(let message):
                    errors.append("DIST FALLBACK: \(message)")

                case .distRecovered(let message):
                    logs.append("DIST RECOVERED: \(message)")

                case .distError(let message):
                    errors.append("DIST ERROR: \(message)")

                case .configLoaded(let version):
                    logs.append("CONFIG LOADED v\(version)")

                case .configApplied(let version):
                    logs.append("CONFIG APPLIED v\(version)")

                case .configRejected(let reason):
                    errors.append("CONFIG REJECTED: \(reason)")

                case .configRollback(let version):
                    errors.append("CONFIG ROLLBACK to v\(version)")

                case .error(let message):
                    errors.append(message)

                default:
                    break
                }
            }
        }
    }
}



