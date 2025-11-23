import Foundation

public struct UIActionRunner: ActionRunner {
    private let ui: UIAutomationHelper
    private let logger: JarvisLogger

    public init(ui: UIAutomationHelper, logger: JarvisLogger) {
        self.ui = ui
        self.logger = logger
    }

    public func canHandle(_ command: JarvisCommand) -> Bool {
        switch command {
        case .clickUIElement,
             .inputText,
             .selectElement,
             .pressShortcut,
             .scroll,
             .hoverElement:
            return true
        default:
            return false
        }
    }

    public func handle(_ command: JarvisCommand) async throws {
        switch command {
        case .clickUIElement(let query):
            guard let tree = ui.captureActiveWindowTree() else {
                logger.error("UIActionRunner: UI tree unavailable")
                return
            }

            let matches = ui.findElements(matching: query, in: tree)
            guard let target = matches.first else {
                logger.error("UIActionRunner: no matching UI element found")
                return
            }

            if let frame = target.frame {
                let center = CGPoint(x: frame.midX, y: frame.midY)
                ui.simulateClick(at: center)
                logger.info("UIActionRunner: clicked element \(target.title ?? "")")
            } else {
                logger.error("UIActionRunner: target element has no frame")
            }

        case .inputText(let query, let value):
            guard let tree = ui.captureActiveWindowTree() else {
                logger.error("UIActionRunner: UI tree unavailable for inputText")
                return
            }
            let matches = ui.findElements(matching: query, in: tree)
            guard let target = matches.first, let frame = target.frame else {
                logger.error("UIActionRunner: inputText no target with frame")
                return
            }
            let center = CGPoint(x: frame.midX, y: frame.midY)
            ui.simulateClick(at: center)
            ui.simulateKeyPress(value)
            logger.info("UIActionRunner: inputText into \(target.title ?? "")")

        case .selectElement(let query):
            // Для простоты — кликаем по элементу; в будущем можно расширить через AXSelectedAttribute.
            guard let tree = ui.captureActiveWindowTree() else {
                logger.error("UIActionRunner: UI tree unavailable for selectElement")
                return
            }
            let matches = ui.findElements(matching: query, in: tree)
            guard let target = matches.first, let frame = target.frame else {
                logger.error("UIActionRunner: selectElement no target with frame")
                return
            }
            let center = CGPoint(x: frame.midX, y: frame.midY)
            ui.simulateClick(at: center)
            logger.info("UIActionRunner: selectElement \(target.title ?? "")")

        case .pressShortcut(let key, let flags):
            ui.simulateShortcut(key, flags: flags)
            logger.info("UIActionRunner: pressShortcut flags=\(flags.joined(separator: ",")), key=\(key)")

        case .scroll(let dy):
            ui.simulateScroll(dy: dy)
            logger.info("UIActionRunner: scroll dy=\(dy)")

        case .hoverElement(let query):
            guard let tree = ui.captureActiveWindowTree() else {
                logger.error("UIActionRunner: UI tree unavailable for hoverElement")
                return
            }

            let matches = ui.findElements(matching: query, in: tree)
            guard let target = matches.first, let frame = target.frame else {
                logger.error("UIActionRunner: hoverElement no target with frame")
                return
            }

            let center = CGPoint(x: frame.midX, y: frame.midY)
            ui.simulateMouseMove(to: center)
            logger.info("UIActionRunner: hoverElement \(target.title ?? "")")

        default:
            break
        }
    }
}


