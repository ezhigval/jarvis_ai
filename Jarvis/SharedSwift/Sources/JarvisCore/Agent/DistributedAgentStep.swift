import Foundation

public enum DistributedStepStatus: String, Codable, Sendable {
    case pending
    case running
    case completed
    case failed
}

public struct DistributedAgentStep: Sendable {
    public let stepIndex: Int
    public let description: String
    public let assignedDevice: DeviceState
    public let commands: [JarvisCommand]
    public let localExecution: Bool
    public let remoteExecution: Bool
    public var resultSummary: String?

    // v4 fields
    public var dependencies: [Int]
    public var parallelizable: Bool
    public var status: DistributedStepStatus
    public var errorMessage: String?

    public init(
        stepIndex: Int,
        description: String,
        assignedDevice: DeviceState,
        commands: [JarvisCommand],
        localExecution: Bool,
        remoteExecution: Bool,
        resultSummary: String? = nil,
        dependencies: [Int] = [],
        parallelizable: Bool = false,
        status: DistributedStepStatus = .pending,
        errorMessage: String? = nil
    ) {
        self.stepIndex = stepIndex
        self.description = description
        self.assignedDevice = assignedDevice
        self.commands = commands
        self.localExecution = localExecution
        self.remoteExecution = remoteExecution
        self.resultSummary = resultSummary
        self.dependencies = dependencies
        self.parallelizable = parallelizable
        self.status = status
        self.errorMessage = errorMessage
    }
}


