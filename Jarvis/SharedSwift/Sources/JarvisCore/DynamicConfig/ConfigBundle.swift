import Foundation

public struct JarvisConfigBundle: Codable, Equatable {
    public var version: Int
    public var updatedAt: Date
    public var signature: Data

    public var skills: [SkillConfig]
    public var prompts: PromptConfig
    public var routing: RoutingConfig
    public var capabilities: CapabilityOverrides
    public var agent: AgentConfig
    public var screen: ScreenRulesConfig
    public var voice: VoiceConfig

    public init(
        version: Int = 1,
        updatedAt: Date = .now,
        signature: Data = Data(),
        skills: [SkillConfig] = [],
        prompts: PromptConfig = .default,
        routing: RoutingConfig = .default,
        capabilities: CapabilityOverrides = .default,
        agent: AgentConfig = .default,
        screen: ScreenRulesConfig = .default,
        voice: VoiceConfig = .default
    ) {
        self.version = version
        self.updatedAt = updatedAt
        self.signature = signature
        self.skills = skills
        self.prompts = prompts
        self.routing = routing
        self.capabilities = capabilities
        self.agent = agent
        self.screen = screen
        self.voice = voice
    }

    public static func == (lhs: JarvisConfigBundle, rhs: JarvisConfigBundle) -> Bool {
        lhs.version == rhs.version && lhs.updatedAt == rhs.updatedAt
    }
}

public typealias JarvisConfigBundleV2 = JarvisConfigBundle

// MARK: - V2 nested config groups

public struct SkillConfig: Codable, Equatable {
    public var id: String
    public var enabled: Bool
    public var description: String
    public var promptExtension: String?
    public var routingHints: [String]?
    public var capabilityHints: [String]?

    public init(
        id: String,
        enabled: Bool = true,
        description: String,
        promptExtension: String? = nil,
        routingHints: [String]? = nil,
        capabilityHints: [String]? = nil
    ) {
        self.id = id
        self.enabled = enabled
        self.description = description
        self.promptExtension = promptExtension
        self.routingHints = routingHints
        self.capabilityHints = capabilityHints
    }
}

public struct PromptConfig: Codable, Equatable {
    public var systemPrefix: String
    public var agentPrefix: String
    public var distributedPrefix: String
    public var skillSections: [String: String]

    public init(
        systemPrefix: String,
        agentPrefix: String,
        distributedPrefix: String,
        skillSections: [String: String] = [:]
    ) {
        self.systemPrefix = systemPrefix
        self.agentPrefix = agentPrefix
        self.distributedPrefix = distributedPrefix
        self.skillSections = skillSections
    }

    public static let `default` = PromptConfig(
        systemPrefix: "",
        agentPrefix: "",
        distributedPrefix: "",
        skillSections: [:]
    )
}

public struct RoutingConfig: Codable, Equatable {
    public var preferLocal: [String]
    public var preferMac: [String]
    public var preferiPhone: [String]
    public var preferiPad: [String]
    public var weights: [String: Double]?

    public init(
        preferLocal: [String] = [],
        preferMac: [String] = [],
        preferiPhone: [String] = [],
        preferiPad: [String] = [],
        weights: [String: Double]? = nil
    ) {
        self.preferLocal = preferLocal
        self.preferMac = preferMac
        self.preferiPhone = preferiPhone
        self.preferiPad = preferiPad
        self.weights = weights
    }

    public static let `default` = RoutingConfig(
        preferLocal: ["simpleText"],
        preferMac: ["coding", "heavyLLM"],
        preferiPhone: ["deviceControl"],
        preferiPad: [],
        weights: nil
    )
}

public struct CapabilityOverrides: Codable {
    public var mac: DeviceCapabilities?
    public var iphone: DeviceCapabilities?
    public var ipad: DeviceCapabilities?

    public init(
        mac: DeviceCapabilities?,
        iphone: DeviceCapabilities?,
        ipad: DeviceCapabilities?
    ) {
        self.mac = mac
        self.iphone = iphone
        self.ipad = ipad
    }

    public static let `default` = CapabilityOverrides(
        mac: nil,
        iphone: nil,
        ipad: nil
    )
}

public struct ScreenRulesConfig: Codable, Equatable {
    public var enableScreenAnalysis: Bool
    public var maxScreenChars: Int

    public init(
        enableScreenAnalysis: Bool,
        maxScreenChars: Int
    ) {
        self.enableScreenAnalysis = enableScreenAnalysis
        self.maxScreenChars = maxScreenChars
    }

    public static let `default` = ScreenRulesConfig(
        enableScreenAnalysis: true,
        maxScreenChars: 4_000
    )
}

public struct AgentConfig: Codable, Equatable {
    public var maxSteps: Int
    public var retryLimit: Int
    public var allowParallel: Bool
    public var skillInfluence: Bool
    public var overlayMode: String

    public init(
        maxSteps: Int,
        retryLimit: Int,
        allowParallel: Bool,
        skillInfluence: Bool,
        overlayMode: String = "v2"
    ) {
        self.maxSteps = maxSteps
        self.retryLimit = retryLimit
        self.allowParallel = allowParallel
        self.skillInfluence = skillInfluence
        self.overlayMode = overlayMode
    }

    public static let `default` = AgentConfig(
        maxSteps: 15,
        retryLimit: 2,
        allowParallel: true,
        skillInfluence: true,
        overlayMode: "v2"
    )
}

public struct VoiceConfig: Codable, Equatable {
    public var enableVoiceInput: Bool
    public var enableLiveActivities: Bool

    public init(
        enableVoiceInput: Bool,
        enableLiveActivities: Bool
    ) {
        self.enableVoiceInput = enableVoiceInput
        self.enableLiveActivities = enableLiveActivities
    }

    public static let `default` = VoiceConfig(
        enableVoiceInput: true,
        enableLiveActivities: true
    )
}

// Старые типы v1 оставляем для совместимости, но не используем в v2.
public struct PromptTemplates: Codable, Equatable {
    public var systemPromptPrefix: String
    public var streamingPromptPrefix: String
    public var agentPromptPrefix: String
    public var distributedPromptPrefix: String

    public static let `default` = PromptTemplates(
        systemPromptPrefix: "",
        streamingPromptPrefix: "",
        agentPromptPrefix: "",
        distributedPromptPrefix: ""
    )
}

public struct RoutingRules: Codable, Equatable {
    public var preferLocalForSimpleTasks: Bool
    public var allowRemoteForHeavy: Bool
    public var maxRemoteLatencyMs: Int

    public static let `default` = RoutingRules(
        preferLocalForSimpleTasks: true,
        allowRemoteForHeavy: true,
        maxRemoteLatencyMs: 5_000
    )
}

