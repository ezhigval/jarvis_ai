import Foundation

public struct SystemContext {
    public let activeAppBundleId: String?
    public let activeWindowTitle: String?

    public init(
        activeAppBundleId: String?,
        activeWindowTitle: String?
    ) {
        self.activeAppBundleId = activeAppBundleId
        self.activeWindowTitle = activeWindowTitle
    }

    public var isEmpty: Bool {
        return activeAppBundleId == nil && activeWindowTitle == nil
    }
}


