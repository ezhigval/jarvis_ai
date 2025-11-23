import Foundation

public struct TaskEnvelope: Codable, Identifiable {
    public let id: UUID
    public let goal: String
    public let createdAt: Date
    public let sourceDevice: DeviceIdentifier
    public let targetCapability: CapabilityRequest?

    public struct CapabilityRequest: Codable {
        public let requiresHeavyLLM: Bool
        public let requiresUIActions: Bool
        public let requiresCoding: Bool

        public init(
            requiresHeavyLLM: Bool,
            requiresUIActions: Bool,
            requiresCoding: Bool
        ) {
            self.requiresHeavyLLM = requiresHeavyLLM
            self.requiresUIActions = requiresUIActions
            self.requiresCoding = requiresCoding
        }
    }

    public init(
        id: UUID = UUID(),
        goal: String,
        createdAt: Date = Date(),
        sourceDevice: DeviceIdentifier,
        targetCapability: CapabilityRequest? = nil
    ) {
        self.id = id
        self.goal = goal
        self.createdAt = createdAt
        self.sourceDevice = sourceDevice
        self.targetCapability = targetCapability
    }
}


