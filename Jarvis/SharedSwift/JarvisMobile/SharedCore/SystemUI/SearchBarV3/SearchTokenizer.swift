import Foundation

public enum SearchTokenKind {
    case command(String)
    case word(String)
}

public struct SearchToken: Identifiable {
    public let id = UUID()
    public let kind: SearchTokenKind
}

public final class SearchTokenizer {

    public init() {}

    public func tokenize(_ text: String) -> [SearchToken] {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return [] }

        let parts = trimmed.split(separator: " ")
        return parts.map { part in
            let s = String(part)
            if s.hasPrefix("/") {
                return SearchToken(kind: .command(s))
            } else {
                return SearchToken(kind: .word(s))
            }
        }
    }
}

