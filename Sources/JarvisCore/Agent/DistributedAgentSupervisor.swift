import Foundation

public actor DistributedAgentSupervisor {

    private let promptBuilder: DistributedAgentPromptBuilder
    private let selector: DeviceSelectorV2
    private let distributor: AgentDistributor
    private weak var core: CoreController?

    public init(
        promptBuilder: DistributedAgentPromptBuilder,
        selector: DeviceSelectorV2,
        distributor: AgentDistributor,
        core: CoreController?
    ) {
        self.promptBuilder = promptBuilder
        self.selector = selector
        self.distributor = distributor
        self.core = core
    }

    /// Пока реализуем упрощённый одношаговый цикл: вся цель как один шаг.
    public func runDistributed(
        goal: String,
        context: AgentContext
    ) async -> [DistributedAgentStep] {
        var result: [DistributedAgentStep] = []
        guard let core = core else { return result }

        // Локальное состояние и список устройств.
        let localState = await core.currentDeviceStateForDistributed()
        var devices = context.eligibleDevices
        if devices.isEmpty {
            devices = [localState]
        }

        let assigned = distributor.assignStep(
            stepDescription: goal,
            context: context,
            local: localState,
            all: devices
        )

        let isLocal = assigned.id == localState.id
        var summary: String

        if isLocal {
            _ = await core.runAgent(goal: goal)
            summary = "Executed locally on \(assigned.device.name)"
        } else {
            await core.enqueueGoal(goal)
            summary = "Dispatched to remote device \(assigned.device.name)"
        }

        let step = DistributedAgentStep(
            stepIndex: 1,
            description: goal,
            assignedDevice: assigned,
            commands: [],
            localExecution: isLocal,
            remoteExecution: !isLocal,
            resultSummary: summary,
            status: .completed
        )
        result.append(step)

        return result
    }
}


