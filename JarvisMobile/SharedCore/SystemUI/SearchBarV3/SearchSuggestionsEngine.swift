import Foundation
import JarvisCore

public enum SearchSuggestionKind {
    case command
    case recentQuery
    case file
}

public struct SearchSuggestion: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String?
    public let kind: SearchSuggestionKind
}

public final class SearchSuggestionsEngine {

    private let userDefaultsKey = "jarvis.search.recentQueries"
    private let maxHistory: Int
    private let enableHistory: Bool

    public init(config: JarvisConfigBundleV2? = nil) {
        if let cfg = config,
           let maxStr = cfg.prompts.skillSections["search.maxSuggestions"],
           let max = Int(maxStr.trimmingCharacters(in: .whitespacesAndNewlines)),
           max > 0 {
            self.maxHistory = max
        } else {
            self.maxHistory = 5
        }

        if let cfg = config,
           let flag = cfg.prompts.skillSections["search.enableHistory"]?.lowercased() {
            self.enableHistory = (flag == "true" || flag == "1" || flag == "yes")
        } else {
            self.enableHistory = true
        }
    }

    public func suggestions(for text: String) -> [SearchSuggestion] {
        var result: [SearchSuggestion] = []
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Командные подсказки.
        if trimmed.hasPrefix("/") || trimmed.isEmpty {
            let commands = [
                "/agent",
                "/smart",
                "/smart2",
                "/dist",
                "/dist4"
            ]
            for cmd in commands where trimmed.isEmpty || cmd.hasPrefix(trimmed) {
                result.append(SearchSuggestion(title: cmd, subtitle: "Команда Jarvis", kind: .command))
            }
        }

        // История запросов.
        if enableHistory {
            let history = loadHistory()
            for q in history where trimmed.isEmpty || q.lowercased().contains(trimmed.lowercased()) {
                result.append(SearchSuggestion(title: q, subtitle: "Недавний запрос", kind: .recentQuery))
            }
        }

        return Array(result.prefix(maxHistory))
    }

    public func recordQuery(_ text: String) {
        guard enableHistory else { return }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }

        var history = loadHistory().filter { $0.caseInsensitiveCompare(trimmed) != .orderedSame }
        history.insert(trimmed, at: 0)
        if history.count > maxHistory {
            history = Array(history.prefix(maxHistory))
        }
        UserDefaults.standard.set(history, forKey: userDefaultsKey)
    }

    private func loadHistory() -> [String] {
        (UserDefaults.standard.array(forKey: userDefaultsKey) as? [String]) ?? []
    }
}

