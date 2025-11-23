import Foundation

@MainActor
public final class ContextPanelManager: ObservableObject {
    @Published public var activePanel: ContextPanelType? = nil
    @Published public var items: [ContextPanelItem] = []

    public init() {}

    public func showPanel(type: ContextPanelType, items: [ContextPanelItem] = []) {
        self.activePanel = type
        self.items = items
    }

    public func hidePanel() {
        self.activePanel = nil
        self.items = []
    }
}

