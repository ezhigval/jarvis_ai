#if os(macOS)
import AppKit
import SwiftUI
import JarvisCore
import JarvisMobile

final class MacOverlayBridge {
    private var window: MacOverlayWindow?
    private let controller: SystemOverlayControllerV3
    private let core: CoreController

    init(controller: SystemOverlayControllerV3, core: CoreController) {
        self.controller = controller
        self.core = core
    }

    func presentOverlay() {
        guard window == nil else {
            window?.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 800, height: 600)
        let size = NSSize(width: 700, height: 420)
        let origin = NSPoint(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.midY - size.height / 2
        )
        let rect = NSRect(origin: origin, size: size)

        let win = MacOverlayWindow(contentRect: rect)
        let hosting = MacOverlayHostingController(rootView: SystemOverlayViewV3(controller: controller, core: core))
        win.contentViewController = hosting
        self.window = win

        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func hideOverlay() {
        window?.orderOut(nil)
    }
}
#endif

