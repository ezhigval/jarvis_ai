import Foundation
import JarvisCore

@MainActor
public final class SearchBarViewModelV3: ObservableObject {
    @Published public var text: String = "" {
        didSet { updateSuggestions() }
    }
    @Published public var suggestions: [SearchSuggestion] = []

    private let tokenizer: SearchTokenizer
    private let suggestionsEngine: SearchSuggestionsEngine

    public var onSubmit: ((String) -> Void)?

    public init(config: JarvisConfigBundleV2? = nil) {
        self.tokenizer = SearchTokenizer()
        self.suggestionsEngine = SearchSuggestionsEngine(config: config)
    }

    public func commit() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        suggestionsEngine.recordQuery(trimmed)
        onSubmit?(trimmed)
    }

    public func applySuggestion(_ suggestion: SearchSuggestion) {
        text = suggestion.title
        updateSuggestions()
    }

    private func updateSuggestions() {
        suggestions = suggestionsEngine.suggestions(for: text)
    }

    public func tokens() -> [SearchToken] {
        tokenizer.tokenize(text)
    }
}

