import Foundation

public struct DeviceCapabilities: Codable {
    public let heavyLLM: Bool
    public let uiActions: Bool
    public let voiceInput: Bool
    public let fileOperations: Bool
    public let codingTasks: Bool

    public init(
        heavyLLM: Bool,
        uiActions: Bool,
        voiceInput: Bool,
        fileOperations: Bool,
        codingTasks: Bool
    ) {
        self.heavyLLM = heavyLLM
        self.uiActions = uiActions
        self.voiceInput = voiceInput
        self.fileOperations = fileOperations
        self.codingTasks = codingTasks
    }

    /// Способности по умолчанию для данного типа устройства.
    public static func `default`(for type: DeviceType) -> DeviceCapabilities {
        switch type {
        case .mac:
            return DeviceCapabilities(
                heavyLLM: true,
                uiActions: true,
                voiceInput: true,
                fileOperations: true,
                codingTasks: true
            )
        case .iphone:
            return DeviceCapabilities(
                heavyLLM: false,
                uiActions: false,
                voiceInput: true,
                fileOperations: false,
                codingTasks: false
            )
        case .ipad:
            return DeviceCapabilities(
                heavyLLM: false,
                uiActions: false,
                voiceInput: true,
                fileOperations: false,
                codingTasks: true
            )
        }
    }
}

public extension DeviceCapabilities {
    static func overridden(
        base: DeviceCapabilities,
        for type: DeviceType,
        using bundle: JarvisConfigBundle
    ) -> DeviceCapabilities {
        let overrides = bundle.capabilities
        switch type {
        case .mac:
            return overrides.mac ?? base
        case .iphone:
            return overrides.iphone ?? base
        case .ipad:
            return overrides.ipad ?? base
        }
    }

    static func overriddenV2(
        base: DeviceCapabilities,
        for type: DeviceType,
        using bundle: JarvisConfigBundleV2
    ) -> DeviceCapabilities {
        overridden(base: base, for: type, using: bundle)
    }
}



