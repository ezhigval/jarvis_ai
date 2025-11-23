import Foundation

public struct JarvisResponse {
    public let userMessage: String
    public let assistantMessage: String
    public let timestamp: Date
    public let pendingCommands: [PendingCommand]

    public init(
        userMessage: String,
        assistantMessage: String,
        timestamp: Date = Date(),
        pendingCommands: [PendingCommand] = []
    ) {
        self.userMessage = userMessage
        self.assistantMessage = assistantMessage
        self.timestamp = timestamp
        self.pendingCommands = pendingCommands
    }
}

/// Центральный контроллер JarvisCore.
/// В дальнейшем будет координировать LLM, Memory, Commands и Action Runners.
public actor CoreController {

    private let environment: JarvisEnvironment
    private let taskAgent: TaskAgent
    private let agentSupervisor: AgentSupervisor
    private let taskRouter: TaskRouter
    private let taskRouterV2: TaskRouterV2
    private lazy var distributedSupervisor: DistributedAgentSupervisor = {
        let prefs = UserRoutingPreferences()
        let selectorV2 = DeviceSelectorV2(prefs: prefs)
        let distributor = AgentDistributor(selector: selectorV2)
        return DistributedAgentSupervisor(
            promptBuilder: DistributedAgentPromptBuilder(),
            selector: selectorV2,
            distributor: distributor,
            core: self
        )
    }()
    private var pendingCommandsStore: [UUID: PendingCommand] = [:]

    public init(environment: JarvisEnvironment) {
        self.environment = environment
        self.taskAgent = TaskAgent(environment: environment)
        self.agentSupervisor = AgentSupervisor(
            llm: environment.llmStreamingClient,
            parser: environment.commandParser,
            promptBuilder: environment.promptBuilder,
            dispatcher: environment.actionDispatcher,
            logger: environment.logger,
            mode: environment.config.mode
        )
        self.taskRouter = TaskRouter(
            classifier: TaskClassifier(),
            selector: DeviceSelector(),
            bridge: environment.deviceBridge
        )
        let prefs = UserRoutingPreferences()
        let selectorV2 = DeviceSelectorV2(prefs: prefs)
        let dialogue = RoutingDialogueEngine()
        self.taskRouterV2 = TaskRouterV2(
            classifier: TaskClassifier(),
            selector: selectorV2,
            dialogue: dialogue,
            bridge: environment.deviceBridge
        )
    }

    public nonisolated var historyStore: HistoryStoreProtocol {
        environment.historyStore
    }

    public nonisolated var streamingAvailable: Bool {
        environment.llmStreamingClient is StubLLMStreamingClient == false
    }

    public nonisolated var config: JarvisConfig {
        environment.config
    }

    public nonisolated var developerEvents: DeveloperEventStream? {
        environment.developerEvents
    }

    // MARK: - Pending commands control

    public func approveCommand(id: UUID) async {
        guard let pending = pendingCommandsStore[id] else { return }
        pendingCommandsStore[id] = nil

        do {
            try await environment.actionDispatcher.dispatch(pending.command)
            environment.logger.info("Pending command approved: \(pending.description)")
        } catch {
            environment.logger.error("Pending command failed: \(error)")
        }
    }

    public func rejectCommand(id: UUID) async {
        guard let pending = pendingCommandsStore[id] else { return }
        pendingCommandsStore[id] = nil

        environment.logger.info("Pending command rejected: \(pending.description)")
    }

    /// Обработка пользовательского ввода.
    /// Пока использует stub-LLM и in-memory стора, но уже с логированием, метриками и защитой от ошибок.
    public func handle(userInput: String) async -> JarvisResponse {
        await environment.metrics.measure("core.handle") {
            await self.handleInternal(userInput: userInput)
        }
    }

    /// Стриминговая обработка пользовательского ввода.
    public func stream(userInput: String) -> AsyncStream<JarvisEvent> {
        AsyncStream { continuation in
            Task {
                do {
                    // Подготовка контекста (RAG + system).
                    let queryEmbedding = try await environment.embeddings.embedding(for: userInput)
                    let memories = try await environment.memoryStore.fetchRelevantMemories(
                        for: queryEmbedding,
                        limit: environment.config.maxMemoryItems
                    )
                    let history = try await environment.historyStore.recentMessages(
                        limit: environment.config.maxContextMessages
                    )

                    let appInfo = environment.uiAutomation.activeAppInfo()
                    let systemContext = SystemContext(
                        activeAppBundleId: appInfo.bundleId,
                        activeWindowTitle: appInfo.windowTitle
                    )
                    if systemContext.isEmpty, environment.config.enableDebugLogging {
                        environment.logger.debug("System context unavailable for streaming, continuing without it")
                    }

                    let screenContext: ScreenContext?
                    if environment.config.enableScreenAnalysis {
                        screenContext = await environment.screenCapture.captureActiveWindowText()
                        if screenContext == nil {
                            environment.logger.debug("Screen analysis enabled but no screen context available (streaming)")
                        }
                    } else {
                        screenContext = nil
                    }

                    let prompt = environment.streamingPromptBuilder.buildStreamingPrompt(
                        userInput: userInput,
                        memories: memories,
                        history: history,
                        systemContext: systemContext.isEmpty ? nil : systemContext,
                        screenContext: screenContext
                    )

                    let tokenStream = try await environment.llmStreamingClient.stream(prompt: prompt)

                    var collected = ""
                    for await chunk in tokenStream {
                        collected += chunk
                        continuation.yield(.modelThinking(chunk))
                    }

                    continuation.yield(.finalAnswer(collected))
                    continuation.finish()
                } catch {
                    environment.logger.error("Streaming failed: \(error.localizedDescription)")
                    continuation.yield(.error(error.localizedDescription))
                    continuation.finish()
                }
            }
        }
    }

    // MARK: - Agent loop API

    public func runAgent(goal: String) async -> AgentTask {
        let memories = await environment.memoryManager.relevantMemories(for: goal)
        let uiTree = environment.uiAutomation.captureActiveWindowTree()
        let screenContext = await environment.screenCapture.captureActiveWindowText()
        let screenText = screenContext?.rawText

        let appInfo = environment.uiAutomation.activeAppInfo()
        let systemContext = SystemContext(
            activeAppBundleId: appInfo.bundleId,
            activeWindowTitle: appInfo.windowTitle
        )

        let context = AgentContext(
            system: systemContext.isEmpty ? nil : systemContext,
            screen: screenText,
            ui: uiTree,
            memories: memories
        )

        var task = AgentTask(goal: goal)
        task = await agentSupervisor.run(task: task, context: context)
        return task
    }

    // MARK: - Remote goals (Device Bridge)

    public func enqueueGoal(_ goal: String) async {
        guard let bridge = environment.deviceBridge else {
            environment.logger.error("DeviceBridge is disabled; cannot enqueue goal '\(goal)'")
            return
        }

        let envelope = TaskEnvelope(
            goal: goal,
            sourceDevice: environment.device,
            targetCapability: nil
        )

        await bridge.sendTask(envelope)
    }

    // MARK: - Task routing (local vs remote)

    public func routeAndExecute(goal: String) async -> TaskRouteResult {
        let localState = DeviceState(
            id: environment.device.id,
            device: environment.device,
            capabilities: environment.capabilities,
            online: true,
            lastSeen: Date()
        )

        let remoteStates: [DeviceState]
        if let bridge = environment.deviceBridge {
            remoteStates = bridge.getCachedStates()
        } else {
            remoteStates = []
        }

        let result = await taskRouter.route(
            goal: goal,
            localState: localState,
            allStates: remoteStates
        )

        switch result {
        case .local:
            _ = await runAgent(goal: goal)
        case .remote, .noSuitableDevice:
            break
        }

        return result
    }

    public func routeAndExecuteV2(goal: String) async -> TaskRouterV2.RouteResult {
        let localState = DeviceState(
            id: environment.device.id,
            device: environment.device,
            capabilities: environment.capabilities,
            online: true,
            lastSeen: Date()
        )

        let remoteStates: [DeviceState]
        if let bridge = environment.deviceBridge {
            remoteStates = bridge.getCachedStates()
        } else {
            remoteStates = []
        }

        let result = await taskRouterV2.route(
            goal: goal,
            localState: localState,
            allStates: remoteStates
        )

        if let device = result.decision.device, device.id == localState.id {
            _ = await runAgent(goal: goal)
        }

        return result
    }

    // MARK: - Helpers for distributed supervisor

    func currentDeviceStateForDistributed() -> DeviceState {
        DeviceState(
            id: environment.device.id,
            device: environment.device,
            capabilities: environment.capabilities,
            online: true,
            lastSeen: Date()
        )
    }

    // MARK: - Distributed Agent v3

    public func runDistributedAgent(goal: String) async -> [DistributedAgentStep] {
        // Собираем базовый контекст, похожий на обычный AgentContext.
        let memories = await environment.memoryManager.relevantMemories(for: goal)

        let appInfo = environment.uiAutomation.activeAppInfo()
        let systemContext = SystemContext(
            activeAppBundleId: appInfo.bundleId,
            activeWindowTitle: appInfo.windowTitle
        )

        let screenContext: ScreenContext?
        if environment.config.enableScreenAnalysis {
            screenContext = await environment.screenCapture.captureActiveWindowText()
        } else {
            screenContext = nil
        }

        let screenText = screenContext?.rawText

        let localState = currentDeviceStateForDistributed()
        let remoteStates = environment.deviceBridge?.getCachedStates() ?? []

        var ctx = AgentContext(
            system: systemContext.isEmpty ? nil : systemContext,
            screen: screenText,
            ui: environment.uiAutomation.captureActiveWindowTree(),
            memories: memories,
            lastStepResults: nil,
            eligibleDevices: [localState] + remoteStates,
            stepAssignments: [:]
        )

        let steps = await distributedSupervisor.runDistributed(
            goal: goal,
            context: ctx
        )

        // Фиксируем назначения устройств в контексте (пока только локально, без сохранения).
        for step in steps {
            ctx.stepAssignments[step.stepIndex] = step.assignedDevice
        }

        return steps
    }

    // MARK: - Distributed Agent v4

    public func runDistributedAgentV4(goal: String) async -> [DistributedAgentStep] {
        let memories = await environment.memoryManager.relevantMemories(for: goal)

        let appInfo = environment.uiAutomation.activeAppInfo()
        let systemContext = SystemContext(
            activeAppBundleId: appInfo.bundleId,
            activeWindowTitle: appInfo.windowTitle
        )

        let screenContext: ScreenContext?
        if environment.config.enableScreenAnalysis {
            screenContext = await environment.screenCapture.captureActiveWindowText()
        } else {
            screenContext = nil
        }

        let screenText = screenContext?.rawText

        let localState = currentDeviceStateForDistributed()
        let remoteStates = environment.deviceBridge?.getCachedStates() ?? []

        let ctx = AgentContext(
            system: systemContext.isEmpty ? nil : systemContext,
            screen: screenText,
            ui: environment.uiAutomation.captureActiveWindowTree(),
            memories: memories,
            lastStepResults: nil,
            eligibleDevices: [localState] + remoteStates,
            stepAssignments: [:]
        )

        let planner = DistributedPlanner(
            llm: environment.llmClient,
            promptBuilder: DistributedAgentPromptBuilder(),
            commandParser: environment.commandParser,
            logger: environment.logger,
            developerEvents: environment.developerEvents
        )

        let prefs = UserRoutingPreferences()
        let selectorV2 = DeviceSelectorV2(prefs: prefs)
        let distributor = AgentDistributor(selector: selectorV2)

        let taskId = UUID()
        let store: DistributedTaskStore?
        if environment.config.enableCloudSync {
            store = DistributedTaskStore(logger: environment.logger)
        } else {
            store = nil
        }

        let engine = DistributedExecutionEngine(
            planner: planner,
            distributor: distributor,
            core: self,
            bridge: environment.deviceBridge,
            logger: environment.logger,
            developerEvents: environment.developerEvents,
            store: store,
            taskId: taskId
        )

        let steps = await engine.run(
            goal: goal,
            initialContext: ctx
        )

        return steps
    }

    private func handleInternal(userInput: String) async -> JarvisResponse {
        let start = Date()
        environment.logger.info("Handling user input: \(userInput)")

        do {
            // Память (RAG): находим релевантные элементы через MemoryManager.
            let memories = await environment.memoryManager.relevantMemories(for: userInput)
            let history = try await environment.historyStore.recentMessages(
                limit: environment.config.maxContextMessages
            )

            // Системный контекст (active app + window).
            let appInfo = environment.uiAutomation.activeAppInfo()
            let systemContext = SystemContext(
                activeAppBundleId: appInfo.bundleId,
                activeWindowTitle: appInfo.windowTitle
            )
            if systemContext.isEmpty, environment.config.enableDebugLogging {
                environment.logger.debug("System context unavailable, continuing without it")
            }

            // Контекст экрана (OCR активного окна / экрана).
            let screenContext: ScreenContext?
            if environment.config.enableScreenAnalysis {
                screenContext = await environment.screenCapture.captureActiveWindowText()
                if screenContext == nil, environment.config.enableDebugLogging {
                    environment.logger.debug("Screen analysis enabled but no screen context available")
                }
            } else {
                screenContext = nil
            }

            environment.developerEvents?.emit(.contextDump(system: systemContext.isEmpty ? nil : systemContext,
                                                           screen: screenContext))

            // UI дерево активного окна.
            let uiTree = environment.uiAutomation.captureActiveWindowTree()

            // Агентное планирование и выполнение задачи.
            let agentResult = await environment.metrics.measure("agent.runTask") {
                await self.taskAgent.runTask(
                    userInput: userInput,
                    memories: memories,
                    history: history,
                    systemContext: systemContext.isEmpty ? nil : systemContext,
                    screenContext: screenContext,
                    uiTree: uiTree
                )
            }
            let assistant = agentResult.text

            // Команды, требующие подтверждения.
            var responsePending: [PendingCommand] = []
            for cmd in agentResult.commandsNeedingConfirmation {
                let pending = PendingCommand(
                    description: cmd.description,
                    command: cmd
                )
                pendingCommandsStore[pending.id] = pending
                responsePending.append(pending)
            }

            let timestamp = Date()

            // Пишем взаимодействие в историю/память.
            let userMessage = JarvisMessage(role: .user, text: userInput, timestamp: timestamp)
            let assistantMessage = JarvisMessage(role: .assistant, text: assistant, timestamp: timestamp)

            try await environment.historyStore.append(message: userMessage)
            try await environment.historyStore.append(message: assistantMessage)

            // Обновляем использование памяти и извлекаем новые воспоминания.
            await environment.memoryManager.touch(memories: memories)
            await environment.memoryManager.processInteraction(
                userInput: userInput,
                assistantOutput: assistant
            )

            await environment.syncManager.scheduleSync()

            let duration = Date().timeIntervalSince(start)
            if environment.config.enableDebugLogging {
                environment.logger.debug("Handled input in \(duration) seconds")
            }

            return JarvisResponse(
                userMessage: userInput,
                assistantMessage: assistant,
                timestamp: timestamp,
                pendingCommands: responsePending
            )
        } catch {
            environment.logger.error("Failed to handle input: \(error.localizedDescription)")

            let fallback = "Сейчас я временно не могу подумать как следует, но твой запрос сохранён. Попробуй ещё раз чуть позже."
            let timestamp = Date()

            // Постараемся хотя бы сохранить пользовательский запрос в историю.
            let userMessage = JarvisMessage(role: .user, text: userInput, timestamp: timestamp)
            try? await environment.historyStore.append(message: userMessage)

            return JarvisResponse(userMessage: userInput, assistantMessage: fallback, timestamp: timestamp)
        }
    }
}

