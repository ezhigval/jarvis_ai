import Foundation

#if os(macOS)
import Cocoa
import ApplicationServices

public struct UIAutomationHelper {
    private let logger: JarvisLogger

    public init(logger: JarvisLogger) {
        self.logger = logger
    }

    public func checkAccessibilityPermissions() -> Bool {
        AXIsProcessTrusted()
    }

    public func simulateClick(at point: CGPoint) {
        guard checkAccessibilityPermissions() else {
            logger.error("Accessibility permissions are not granted. Cannot simulate click.")
            return
        }

        let source = CGEventSource(stateID: .hidSystemState)

        let mouseDown = CGEvent(
            mouseEventSource: source,
            mouseType: .leftMouseDown,
            mouseCursorPosition: point,
            mouseButton: .left
        )
        let mouseUp = CGEvent(
            mouseEventSource: source,
            mouseType: .leftMouseUp,
            mouseCursorPosition: point,
            mouseButton: .left
        )

        mouseDown?.post(tap: .cghidEventTap)
        mouseUp?.post(tap: .cghidEventTap)
    }

    public func simulateKeyPress(_ text: String) {
        guard checkAccessibilityPermissions() else {
            logger.error("Accessibility permissions are not granted. Cannot simulate key press.")
            return
        }

        let source = CGEventSource(stateID: .hidSystemState)

        for scalar in text.unicodeScalars {
            guard let eventDown = CGEvent(
                keyboardEventSource: source,
                virtualKey: 0,
                keyDown: true
            ) else { continue }
            let charsDown = [UniChar(scalar.value)]
            charsDown.withUnsafeBufferPointer { buffer in
                eventDown.keyboardSetUnicodeString(stringLength: 1, unicodeString: buffer.baseAddress)
            }

            guard let eventUp = CGEvent(
                keyboardEventSource: source,
                virtualKey: 0,
                keyDown: false
            ) else { continue }
            let charsUp = [UniChar(scalar.value)]
            charsUp.withUnsafeBufferPointer { buffer in
                eventUp.keyboardSetUnicodeString(stringLength: 1, unicodeString: buffer.baseAddress)
            }

            eventDown.post(tap: .cghidEventTap)
            eventUp.post(tap: .cghidEventTap)
        }
    }

    public func simulateShortcut(_ characters: String, flags: CGEventFlags) {
        guard checkAccessibilityPermissions() else {
            logger.error("Accessibility permissions are not granted. Cannot simulate shortcut.")
            return
        }

        let source = CGEventSource(stateID: .hidSystemState)

        for scalar in characters.unicodeScalars {
            guard let eventDown = CGEvent(
                keyboardEventSource: source,
                virtualKey: 0,
                keyDown: true
            ) else { continue }
            eventDown.flags = flags
            let charsDown = [UniChar(scalar.value)]
            charsDown.withUnsafeBufferPointer { buffer in
                eventDown.keyboardSetUnicodeString(stringLength: 1, unicodeString: buffer.baseAddress)
            }

            guard let eventUp = CGEvent(
                keyboardEventSource: source,
                virtualKey: 0,
                keyDown: false
            ) else { continue }
            eventUp.flags = flags
            let charsUp = [UniChar(scalar.value)]
            charsUp.withUnsafeBufferPointer { buffer in
                eventUp.keyboardSetUnicodeString(stringLength: 1, unicodeString: buffer.baseAddress)
            }

            eventDown.post(tap: .cghidEventTap)
            eventUp.post(tap: .cghidEventTap)
        }
    }

    public func simulateShortcut(_ key: String, flags: [String]) {
        var eventFlags: CGEventFlags = []
        for flag in flags {
            switch flag.lowercased() {
            case "command":
                eventFlags.insert(.maskCommand)
            case "shift":
                eventFlags.insert(.maskShift)
            case "option":
                eventFlags.insert(.maskAlternate)
            case "control":
                eventFlags.insert(.maskControl)
            default:
                break
            }
        }
        simulateShortcut(key, flags: eventFlags)
    }

    public func simulateMouseMove(to point: CGPoint) {
        guard checkAccessibilityPermissions() else {
            logger.error("Accessibility permissions are not granted. Cannot simulate mouse move.")
            return
        }
        let event = CGEvent(
            mouseEventSource: nil,
            mouseType: .mouseMoved,
            mouseCursorPosition: point,
            mouseButton: .left
        )
        event?.post(tap: .cghidEventTap)
    }

    public func simulateScroll(dy: Double) {
        guard checkAccessibilityPermissions() else {
            logger.error("Accessibility permissions are not granted. Cannot simulate scroll.")
            return
        }
        let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .pixel,
            wheelCount: 1,
            wheel1: Int32(dy),
            wheel2: 0,
            wheel3: 0
        )
        event?.post(tap: .cghidEventTap)
    }

    public func activeAppInfo() -> (bundleId: String?, windowTitle: String?) {
        guard let app = NSWorkspace.shared.frontmostApplication else {
            return (nil, nil)
        }

        let bundleId = app.bundleIdentifier
        var title: String?

        let pid = app.processIdentifier
        let appElement = AXUIElementCreateApplication(pid)

        var focusedWindow: AnyObject?
        let result = AXUIElementCopyAttributeValue(
            appElement,
            kAXFocusedWindowAttribute as CFString,
            &focusedWindow
        )

        if result == .success, let window = focusedWindow {
            var windowTitle: AnyObject?
            let titleResult = AXUIElementCopyAttributeValue(
                window as! AXUIElement,
                kAXTitleAttribute as CFString,
                &windowTitle
            )
            if titleResult == .success, let t = windowTitle as? String {
                title = t
            }
        }

        return (bundleId, title)
    }
}

#else

public struct UIAutomationHelper {
    public init(logger: JarvisLogger) {}

    public func checkAccessibilityPermissions() -> Bool { false }
    public func simulateClick(at point: CGPoint) {}
    public func simulateKeyPress(_ text: String) {}
    public func simulateShortcut(_ characters: String, flags: UInt32) {}
    public func simulateShortcut(_ key: String, flags: [String]) {}
    public func simulateMouseMove(to point: CGPoint) {}
    public func simulateScroll(dy: Double) {}
    public func activeAppInfo() -> (bundleId: String?, windowTitle: String?) { (nil, nil) }
}

#endif


