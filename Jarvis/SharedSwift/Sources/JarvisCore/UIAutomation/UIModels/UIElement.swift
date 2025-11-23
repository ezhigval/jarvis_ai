import Foundation
import CoreGraphics

public struct UIElement: Identifiable {
    public let id: UUID
    public let role: String?
    public let title: String?
    public let frame: CGRect?
    public let children: [UIElement]

    public init(
        id: UUID = UUID(),
        role: String?,
        title: String?,
        frame: CGRect?,
        children: [UIElement]
    ) {
        self.id = id
        self.role = role
        self.title = title
        self.frame = frame
        self.children = children
    }
}


