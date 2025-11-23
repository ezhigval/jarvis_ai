import Foundation

public enum ContextPanelType {
    case memories
    case uiContext
    case deviceCapabilities
}

public struct ContextPanelItem: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String?
}

