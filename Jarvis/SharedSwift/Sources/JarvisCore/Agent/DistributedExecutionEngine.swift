import Foundation

public actor DistributedExecutionEngine {

    private let planner: DistributedPlanner
    private let distributor: AgentDistributor
    private weak var core: CoreController?
    private let bridge: DeviceBridge?
    private let logger: JarvisLogger
    private let dev: DeveloperEventStream?
    private let store: DistributedTaskStore?
    private let taskId: UUID

    public init(
        planner: DistributedPlanner,
        distributor: AgentDistributor,
        core: CoreController?,
        bridge: DeviceBridge?,
        logger: JarvisLogger,
        developerEvents: DeveloperEventStream?,
        store: DistributedTaskStore?,
        taskId: UUID
    ) {
        self.planner = planner
        self.distributor = distributor
        self.core = core
        self.bridge = bridge
        self.logger = logger
        self.dev = developerEvents
        self.store = store
        self.taskId = taskId
    }

    public func applyConfig(_ bundle: JarvisConfigBundle) {
        _ = bundle
    }

    public func applyConfigV2(_ bundle: JarvisConfigBundleV2) {
        _ = bundle
    }

    public func run(
        goal: String,
        initialContext: AgentContext
    ) async -> [DistributedAgentStep] {
        guard let core = core else { return [] }

        // Планируем шаги.
        let plan = await planner.buildInitialPlan(
            goal: goal,
            context: initialContext,
            previousSteps: []
        )
        var steps = plan.steps
        if plan.done || steps.isEmpty {
            return []
        }

        // Подготовим карту шагов по индексу.
        var byIndex: [Int: DistributedAgentStep] = [:]
        for step in steps {
            byIndex[step.stepIndex] = step
        }

        var completedResults: [String] = []
        var batchIndex = 0

        while true {
            // Определяем, какие шаги готовы к выполнению.
            let ready = byIndex.values.filter { step in
                step.status == .pending && step.dependencies.allSatisfy {
                    byIndex[$0]?.status == .completed
                }
            }

            if ready.isEmpty {
                // Нет готовых шагов: либо все завершены, либо тупик.
                break
            }

            batchIndex += 1
            let readyIndices = ready.map { $0.stepIndex }.sorted()
            dev?.emit(.distBatchStart(batchIndex: batchIndex, stepIndices: readyIndices))

            // Обновляем eligibleDevices и контекст на каждый шаг.
            let localState = await core.currentDeviceStateForDistributed()
            let remoteStates = bridge?.getCachedStates() ?? []
            let devices = [localState] + remoteStates

            await withTaskGroup(of: (Int, DistributedAgentStep).self) { group in
                for var step in ready {
                    group.addTask {
                        var mutableStep = step

                        // Назначаем устройство для шага.
                        let ctx = AgentContext(
                            system: initialContext.system,
                            screen: initialContext.screen,
                            ui: initialContext.ui,
                            memories: initialContext.memories,
                            lastStepResults: completedResults,
                            eligibleDevices: devices,
                            stepAssignments: [:]
                        )

                        let assignedDevice = self.distributor.assignStep(
                            stepDescription: mutableStep.description,
                            context: ctx,
                            local: localState,
                            all: devices
                        )

                        mutableStep = DistributedAgentStep(
                            stepIndex: mutableStep.stepIndex,
                            description: mutableStep.description,
                            assignedDevice: assignedDevice,
                            commands: mutableStep.commands,
                            localExecution: assignedDevice.id == localState.id,
                            remoteExecution: assignedDevice.id != localState.id,
                            resultSummary: mutableStep.resultSummary,
                            dependencies: mutableStep.dependencies,
                            parallelizable: mutableStep.parallelizable,
                            status: .running,
                            errorMessage: nil
                        )

                        self.dev?.emit(.distStepDeviceAssigned(step: mutableStep.stepIndex, device: assignedDevice.device.name))

                        // Выполнение шага.
                        do {
                            if assignedDevice.id == localState.id {
                                _ = await core.runAgent(goal: mutableStep.description)
                                mutableStep.status = .completed
                                mutableStep.resultSummary = "Executed locally on \(assignedDevice.device.name)"
                            } else if let bridge = self.bridge {
                                let envelope = TaskEnvelope(
                                    goal: mutableStep.description,
                                    sourceDevice: localState.device,
                                    targetCapability: nil
                                )
                                await bridge.sendTask(envelope)
                                mutableStep.status = .completed
                                mutableStep.resultSummary = "Dispatched to remote device \(assignedDevice.device.name)"
                            } else {
                                // Нет bridge — выполняем локально как fallback.
                                self.dev?.emit(.distFallback(message: "No DeviceBridge, running step \(mutableStep.stepIndex) locally"))
                                _ = await core.runAgent(goal: mutableStep.description)
                                mutableStep.status = .completed
                                mutableStep.resultSummary = "Executed locally (fallback) on \(assignedDevice.device.name)"
                            }
                        } catch {
                            mutableStep.status = .failed
                            let msg = "Step \(mutableStep.stepIndex) failed: \(error.localizedDescription)"
                            mutableStep.errorMessage = msg
                            self.logger.error(msg)
                            self.dev?.emit(.distError(message: msg))
                        }

                        return (mutableStep.stepIndex, mutableStep)
                    }
                }

                for await (idx, step) in group {
                    byIndex[idx] = step
                    if let summary = step.resultSummary {
                        completedResults.append("Step \(idx): \(summary)")
                    }
                }
            }

            // Сохраняем прогресс в CloudKit, если доступен store.
            if let store = store {
                await store.saveSteps(taskId: taskId, steps: Array(byIndex.values))
            }

            dev?.emit(.distBatchFinish(batchIndex: batchIndex, stepIndices: readyIndices))
        }

        return byIndex.values.sorted { $0.stepIndex < $1.stepIndex }
    }
}


