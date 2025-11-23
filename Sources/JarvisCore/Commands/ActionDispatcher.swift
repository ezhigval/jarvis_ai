import Foundation

public actor ActionDispatcher {
    private let runners: [ActionRunner]
    private let logger: JarvisLogger
    private let permissionManager: PermissionManager
    private let mode: JarvisMode

    public init(
        runners: [ActionRunner],
        logger: JarvisLogger,
        permissionManager: PermissionManager,
        mode: JarvisMode
    ) {
        self.runners = runners
        self.logger = logger
        self.permissionManager = permissionManager
        self.mode = mode
    }

    public func dispatch(_ command: JarvisCommand) async throws {
        // Проверка прав доступа для текущего режима.
        if permissionManager.canExecute(command: command, mode: mode) == false {
            let message = "Выполнение команды запрещено политикой режима \(mode) – \(command.description)"
            logger.error(message)
            throw AgentCommandError.permissionDenied(message)
        }

        guard let runner = runners.first(where: { $0.canHandle(command) }) else {
            let message = "Нет подходящего раннера для команды: \(command.description)"
            logger.error(message)
            throw AgentCommandError.noRunner(message)
        }

        do {
            try await runner.handle(command)
        } catch {
            let message = "Ошибка выполнения команды: \(command.description) – \(String(describing: error))"
            logger.error(message)
            throw AgentCommandError.executionFailed(message)
        }
    }
}


