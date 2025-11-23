import Foundation
import JarvisCore

public struct QuickAction: Identifiable {
    public let id = UUID()
    public let title: String
    public let systemImage: String
    public let key: String
}

@MainActor
public final class QuickActionsEngine: ObservableObject {
    @Published public private(set) var actions: [QuickAction] = []

    public init(config: JarvisConfigBundleV2? = nil) {
        if let cfg = config,
           let raw = cfg.prompts.skillSections["quickActions.list"] {
            let parts = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            self.actions = QuickActionsEngine.defaultActions().filter { parts.contains($0.key) }
        } else {
            self.actions = QuickActionsEngine.defaultActions()
        }
    }

    private static func defaultActions() -> [QuickAction] {
        [
            QuickAction(title: "Запусти агент", systemImage: "bolt.fill", key: "agent"),
            QuickAction(title: "Скриншот", systemImage: "camera", key: "screenshot"),
            QuickAction(title: "Создать заметку", systemImage: "square.and.pencil", key: "note"),
            QuickAction(title: "Сводка экрана", systemImage: "doc.text.magnifyingglass", key: "summary"),
            QuickAction(title: "Память", systemImage: "brain.head.profile", key: "memory")
        ]
    }
}

