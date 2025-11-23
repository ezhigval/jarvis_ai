import Foundation

public struct AgentContext: Sendable {
    public var system: SystemContext?
    public var screen: String?
    public var ui: UIElement?
    public var memories: [MemoryItem] = []
    public var lastStepResults: [String]?
    public var eligibleDevices: [DeviceState] = []
    public var stepAssignments: [Int: DeviceState] = [:]

    public init(
        system: SystemContext?,
        screen: String?,
        ui: UIElement?,
        memories: [MemoryItem],
        lastStepResults: [String]? = nil,
        eligibleDevices: [DeviceState] = [],
        stepAssignments: [Int: DeviceState] = [:]
    ) {
        self.system = system
        self.screen = screen
        self.ui = ui
        self.memories = memories
        self.lastStepResults = lastStepResults
        self.eligibleDevices = eligibleDevices
        self.stepAssignments = stepAssignments
    }
}


