import Foundation
import CoreGraphics

#if os(macOS)
import Cocoa
import ApplicationServices

extension UIAutomationHelper {

    public func captureActiveWindowTree() -> UIElement? {
        guard let app = NSWorkspace.shared.frontmostApplication else {
            return nil
        }

        let pid = app.processIdentifier
        let appElem = AXUIElementCreateApplication(pid)

        var value: AnyObject?
        AXUIElementCopyAttributeValue(appElem, kAXFocusedWindowAttribute as CFString, &value)

        guard let unwrapped = value else { return nil }
        let window = unwrapped as! AXUIElement

        return buildTree(from: window)
    }

    public func findElements(matching query: UIQuery, in root: UIElement) -> [UIElement] {
        var result: [UIElement] = []

        if let text = query.text?.lowercased() {
            if root.title?.lowercased().contains(text) == true {
                result.append(root)
            }
        }

        if let role = query.role?.lowercased() {
            if root.role?.lowercased() == role {
                result.append(root)
            }
        }

        for child in root.children {
            result.append(contentsOf: findElements(matching: query, in: child))
        }

        // Удаляем дубликаты по id.
        var unique: [UUID: UIElement] = [:]
        for el in result {
            unique[el.id] = el
        }
        return Array(unique.values)
    }

    private func buildTree(from element: AXUIElement) -> UIElement {
        var roleValue: AnyObject?
        AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &roleValue)
        let role = roleValue as? String

        var titleValue: AnyObject?
        AXUIElementCopyAttributeValue(element, kAXTitleAttribute as CFString, &titleValue)
        let title = titleValue as? String

        var frameValue: AnyObject?
        AXUIElementCopyAttributeValue(element, "AXFrame" as CFString, &frameValue)
        var frame: CGRect?
        if let raw = frameValue {
            let axValue = raw as! AXValue
            frame = axValue.cgRectValue()
        }

        var childrenValue: AnyObject?
        AXUIElementCopyAttributeValue(element, kAXChildrenAttribute as CFString, &childrenValue)
        let rawChildren = childrenValue as? [AXUIElement] ?? []

        let children = rawChildren.map { buildTree(from: $0) }

        return UIElement(role: role, title: title, frame: frame, children: children)
    }
}

private extension AXValue {
    func cgRectValue() -> CGRect? {
        guard AXValueGetType(self) == .cgRect else { return nil }
        var rect = CGRect.zero
        let success = AXValueGetValue(self, .cgRect, &rect)
        return success ? rect : nil
    }
}

#else

extension UIAutomationHelper {
    public func captureActiveWindowTree() -> UIElement? { nil }

    public func findElements(matching query: UIQuery, in root: UIElement) -> [UIElement] {
        []
    }
}

#endif


