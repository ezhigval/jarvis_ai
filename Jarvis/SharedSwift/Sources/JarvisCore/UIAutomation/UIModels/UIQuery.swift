import Foundation

public struct UIQuery {
    public let text: String?
    public let role: String?

    public init(text: String? = nil, role: String? = nil) {
        self.text = text
        self.role = role
    }
}


