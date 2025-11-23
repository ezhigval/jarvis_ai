import Foundation

public struct ScreenContext {
    public let rawText: String
    public let source: String   // e.g. "activeWindow" / "fullScreen"

    public init(rawText: String, source: String) {
        self.rawText = rawText
        self.source = source
    }

    public var isEmpty: Bool {
        rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}


