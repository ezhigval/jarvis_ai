#if os(macOS)
import AppKit
import SwiftUI

final class MacOverlayHostingController<Content: View>: NSHostingController<Content> {
    override init(rootView: Content) {
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init(rootView: Content, coder: NSCoder) {
        fatalError("init(rootView:coder:) has not been implemented")
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif

