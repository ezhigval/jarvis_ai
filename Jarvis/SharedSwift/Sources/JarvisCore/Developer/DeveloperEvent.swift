import Foundation

public enum DeveloperEvent {
    case log(level: String, message: String)
    case prompt(text: String)
    case contextDump(system: SystemContext?, screen: ScreenContext?)
    case llmRequest(prompt: String)
    case llmResponse(chunk: String)
    case agentPlan(text: String)
    case agentStepStart(step: Int, description: String)
    case agentStepFinish(step: Int, output: String)
    case agentThought(text: String)
    case agentError(message: String)
    case distPlanGenerated(text: String?)
    case distBatchStart(batchIndex: Int, stepIndices: [Int])
    case distBatchFinish(batchIndex: Int, stepIndices: [Int])
    case distStepDeviceAssigned(step: Int, device: String)
    case distStepReassigned(step: Int, from: String, to: String)
    case distFallback(message: String)
    case distRecovered(message: String)
    case distError(message: String)
    case configLoaded(version: Int)
    case configApplied(version: Int)
    case configRejected(reason: String)
    case configRollback(version: Int)
    case error(message: String)
}



