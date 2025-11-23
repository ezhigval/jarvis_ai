import Foundation
import JarvisCore

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var mode: JarvisMode
    @Published var enableScreenAnalysis: Bool
    @Published var enableDeveloperMode: Bool
    @Published var enableCloudSync: Bool

    private let coreController: CoreController

    init(coreController: CoreController, config: JarvisConfig) {
        self.coreController = coreController
        self.mode = config.mode
        self.enableScreenAnalysis = config.enableScreenAnalysis
        self.enableDeveloperMode = config.enableDeveloperMode
        self.enableCloudSync = config.enableCloudSync
    }

    func apply() {
        // v1: настройки можно сохранить в UserDefaults и использовать при следующем запуске
        let defaults = UserDefaults.standard
        defaults.set(mode == .assistant ? "assistant" : mode == .fullAccess ? "full" : "advisor", forKey: "jarvis.mode")
        defaults.set(enableScreenAnalysis, forKey: "jarvis.enableScreenAnalysis")
        defaults.set(enableDeveloperMode, forKey: "jarvis.enableDeveloperMode")
        defaults.set(enableCloudSync, forKey: "jarvis.enableCloudSync")
    }
}


