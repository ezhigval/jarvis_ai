import Foundation

/// Режимы Jarvis.
public enum JarvisMode {
    case advisor       // только советы, без действий
    case assistant     // действия с подтверждением
    case fullAccess    // автоматическое выполнение
}

public enum CommandExecutionPolicy {
    case ignore
    case requireConfirmation
    case autoExecute
}

public struct PermissionManager {
    private let mode: JarvisMode

    public init(mode: JarvisMode) {
        self.mode = mode
    }

    public func policy(for command: JarvisCommand) -> CommandExecutionPolicy {
        switch mode {
        case .advisor:
            return .ignore
        case .assistant:
            return .requireConfirmation
        case .fullAccess:
            return .autoExecute
        }
    }

    // MARK: - Centralized policy helpers (Agent Loop v2)

    /// Можно ли выполнять команду в данном режиме прямо сейчас.
    public func canExecute(command: JarvisCommand, mode: JarvisMode) -> Bool {
        switch mode {
        case .advisor:
            return false
        case .assistant:
            return false
        case .fullAccess:
            return true
        }
    }

    /// Должна ли команда быть поставлена в очередь pending (ожидать подтверждения).
    public func shouldQueueAsPending(command: JarvisCommand, mode: JarvisMode) -> Bool {
        switch mode {
        case .advisor:
            return false
        case .assistant:
            // В режиме ассистента любые системные / UI-команды считаем требующими подтверждения.
            switch command {
            case .openApp,
                 .clickUIElement,
                 .inputText,
                 .selectElement,
                 .pressShortcut,
                 .scroll,
                 .hoverElement:
                return true
            default:
                return true
            }
        case .fullAccess:
            return false
        }
    }
}

