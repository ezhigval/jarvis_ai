import Foundation

public enum LLMBackendConfig: Codable {
    case stub
    case remote(url: URL, apiKey: String?)
    case localMLX(modelPath: String)
    case localLlamaCpp(modelPath: String)
}

public struct JarvisEnvironment {
    public let llmClient: LLMClientProtocol
    public let llmStreamingClient: LLMStreamingClientProtocol
    public let memoryStore: MemoryStoreProtocol
    public let historyStore: HistoryStoreProtocol
    public let syncManager: SyncManagerProtocol
    public let permissionManager: PermissionManager
    public let actionDispatcher: ActionDispatcher
    public let embeddings: EmbeddingsClientProtocol
    public let memoryExtractor: MemoryExtractorProtocol
    public let commandEngine: CommandEngineProtocol
    public let commandParser: CommandParser
    public let promptBuilder: PromptBuilder
    public let streamingPromptBuilder: StreamingPromptBuilder
    public let uiAutomation: UIAutomationHelper
    public let screenCapture: ScreenCaptureServiceProtocol
    public let logger: JarvisLogger
    public let metrics: JarvisMetrics
    public let config: JarvisConfig
    public let developerEvents: DeveloperEventStream?
    public let memoryManager: MemoryManager
    public let voice: VoiceEngine
    public let localLLM: LocalLLM?
    public let cloudSync: CloudSyncEngine?
    public let device: DeviceIdentifier
    public let capabilities: DeviceCapabilities
    public let deviceBridge: DeviceBridge?
    public let dynamicConfig: DynamicConfig?

    public init(
        memoryStore: MemoryStoreProtocol = InMemoryStore(),
        historyStore: HistoryStoreProtocol? = nil,
        syncManager: SyncManagerProtocol = NoOpSyncManager(),
        embeddings: EmbeddingsClientProtocol = StubEmbeddingsClient(),
        metrics: JarvisMetrics = .init(),
        config: JarvisConfig = .default
    ) {

        let devEvents = config.enableDeveloperMode ? DeveloperEventStream() : nil
        self.developerEvents = devEvents
        let logger = JarvisLogger(developerEvents: devEvents)
        self.logger = logger

        // Cloud sync
        if config.enableCloudSync {
            self.cloudSync = CloudSyncEngine(logger: logger)
        } else {
            self.cloudSync = nil
        }

        // Device & capabilities
        let device = DeviceIdentifier.current()
        let capabilities = DeviceCapabilities.default(for: device.type)
        self.device = device
        self.capabilities = capabilities

        // LLM backend selection
        switch config.llmBackend {
        case .stub:
            self.llmClient = StubLLMClient()
            self.llmStreamingClient = StubLLMStreamingClient()
            self.localLLM = nil

        case .remote(let url, _):
            let httpClient = HTTPLLMClient(
                baseURL: url,
                modelName: "jarvis-remote",
                timeout: 60,
                logger: logger
            )
            self.llmClient = httpClient
            self.llmStreamingClient = httpClient
            self.localLLM = nil

        case .localMLX(let path):
            #if canImport(MLX)
            let local = MLXLocalModel(modelPath: path)
            try? local.loadModel()
            let client = LocalLLMClient(local: local, logger: logger)
            self.llmClient = client
            self.llmStreamingClient = client
            self.localLLM = local
            #else
            logger.error("MLX backend not available, falling back to stub")
            self.llmClient = StubLLMClient()
            self.llmStreamingClient = StubLLMStreamingClient()
            self.localLLM = nil
            #endif

        case .localLlamaCpp(let path):
            #if canImport(LlamaSwift)
            let local = LlamaCppLocalModel(modelPath: path)
            try? local.loadModel()
            let client = LocalLLMClient(local: local, logger: logger)
            self.llmClient = client
            self.llmStreamingClient = client
            self.localLLM = local
            #else
            logger.error("LlamaCpp backend not available, falling back to stub")
            self.llmClient = StubLLMClient()
            self.llmStreamingClient = StubLLMStreamingClient()
            self.localLLM = nil
            #endif
        }
        // Memory store (prefer SQLite, fallback to in-memory)
        let memoryStoreInstance: MemoryStoreProtocol
        if let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let url = appSupport.appendingPathComponent("Jarvis/memory.sqlite")
            if let sqliteStore = try? SQLiteMemoryStore(dbURL: url) {
                memoryStoreInstance = sqliteStore
            } else {
                logger.error("Failed to init SQLiteMemoryStore, using in-memory store")
                memoryStoreInstance = InMemoryStore()
            }
        } else {
            memoryStoreInstance = InMemoryStore()
        }
        self.memoryStore = memoryStoreInstance
        if let historyStore {
            self.historyStore = historyStore
        } else {
            if let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                let url = appSupport.appendingPathComponent("Jarvis/history.sqlite")
                self.historyStore = (try? SQLiteHistoryStore(dbURL: url)) ?? InMemoryHistoryStore()
            } else {
                self.historyStore = InMemoryHistoryStore()
            }
        }
        self.syncManager = syncManager
        self.permissionManager = PermissionManager(mode: config.mode)
        self.embeddings = embeddings
        self.memoryExtractor = SimpleMemoryExtractor(embeddings: embeddings)
        self.metrics = metrics
        self.commandEngine = StubCommandEngine()
        self.commandParser = CommandParser()
        self.promptBuilder = PromptBuilder()
        self.streamingPromptBuilder = StreamingPromptBuilder()

        let filesRunner = FilesActionRunner(logger: logger, metrics: metrics)
        let systemRunner = SystemActionRunner(logger: logger, metrics: metrics)
        let uiRunner = UIActionRunner(ui: UIAutomationHelper(logger: logger), logger: logger)
        self.actionDispatcher = ActionDispatcher(
            runners: [filesRunner, systemRunner, uiRunner],
            logger: logger,
            permissionManager: self.permissionManager,
            mode: config.mode
        )
        self.uiAutomation = UIAutomationHelper(logger: logger)

        if config.enableScreenAnalysis {
            self.screenCapture = ScreenCaptureService(logger: logger)
        } else {
            self.screenCapture = NoOpScreenCaptureService()
        }

        self.memoryManager = MemoryManager(
            store: memoryStoreInstance,
            extractor: self.memoryExtractor,
            embeddings: self.embeddings,
            logger: logger,
            config: config,
            cloudSync: cloudSync
        )

        self.voice = VoiceEngine()

        // Bootstrap memory from cloud, if enabled
        if let cloudSync {
            Task {
                let cloudMemories: [MemoryItem] = await cloudSync.fetchAll()
                for m in cloudMemories {
                    try? await memoryStoreInstance.store(m)
                }
            }
        }

        // Dynamic config v2
        if config.enableDynamicConfig {
            let dyn = DynamicConfig(logger: logger)
            self.dynamicConfig = dyn
        } else {
            self.dynamicConfig = nil
        }

        self.config = config

        // Device bridge
        if config.enableDeviceBridge {
            let publisher = DeviceStatePublisher(
                device: device,
                capabilities: capabilities,
                logger: logger
            )
            let inbox = TaskInbox(
                device: device,
                capabilities: capabilities,
                logger: logger
            )
            self.deviceBridge = DeviceBridge(
                statePublisher: publisher,
                inbox: inbox,
                logger: logger
            )
        } else {
            self.deviceBridge = nil
        }

        // Подключаем динамическую конфигурацию к отдельным модулям (v2).
        dynamicConfig?.onUpdate = { [promptBuilder, streamingPromptBuilder, memoryExtractor, logger] newConfig in
            promptBuilder.applyConfigV2(newConfig)
            streamingPromptBuilder.applyConfigV2(newConfig)
            memoryExtractor.applyConfigV2(newConfig)
            logger.info("Dynamic config applied: version \(newConfig.version)")
        }
    }
}

public struct JarvisConfig {
    public let maxContextMessages: Int
    public let maxMemoryItems: Int
    public let enableDebugLogging: Bool
    public let mode: JarvisMode
    public let llmBackend: LLMBackendConfig
    public let enableScreenAnalysis: Bool
    public let enableDeveloperMode: Bool
    public let enableCloudSync: Bool
    public let enableDeviceBridge: Bool
    public let enableDynamicConfig: Bool

    public static let `default` = JarvisConfig(
        maxContextMessages: 20,
        maxMemoryItems: 10,
        enableDebugLogging: true,
        mode: .advisor,
        llmBackend: .stub,
        enableScreenAnalysis: false,
        enableDeveloperMode: false,
        enableCloudSync: false,
        enableDeviceBridge: false,
        enableDynamicConfig: false
    )

    /// Удобный helper для создания конфига с переопределёнными флагами.
    public static func defaultWithOverrides(
        enableScreenAnalysis: Bool,
        enableDeveloperMode: Bool,
        enableDeviceBridge: Bool,
        enableDynamicConfig: Bool
    ) -> JarvisConfig {
        let base = JarvisConfig.default
        return JarvisConfig(
            maxContextMessages: base.maxContextMessages,
            maxMemoryItems: base.maxMemoryItems,
            enableDebugLogging: base.enableDebugLogging,
            mode: base.mode,
            llmBackend: base.llmBackend,
            enableScreenAnalysis: enableScreenAnalysis,
            enableDeveloperMode: enableDeveloperMode,
            enableCloudSync: base.enableCloudSync,
            enableDeviceBridge: enableDeviceBridge,
            enableDynamicConfig: enableDynamicConfig
        )
    }
}


