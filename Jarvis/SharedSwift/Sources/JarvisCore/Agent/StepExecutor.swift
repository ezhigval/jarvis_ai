import Foundation

public actor StepExecutor {
    private let environment: JarvisEnvironment

    public init(environment: JarvisEnvironment) {
        self.environment = environment
    }

    public func execute(command: JarvisCommand) async -> StepResult {
        let policy = environment.permissionManager.policy(for: command)

        switch policy {
        case .ignore:
            environment.logger.info("StepExecutor: команда проигнорирована — режим Advisor.")
            return StepResult(
                success: false,
                output: "Action ignored in Advisor mode",
                commands: []
            )

        case .requireConfirmation:
            // В будущем UI будет подтверждать. Пока просто не выполняем.
            return StepResult(
                success: false,
                output: "Confirmation required",
                commands: [command]
            )

        case .autoExecute:
            do {
                try await environment.actionDispatcher.dispatch(command)
                return StepResult(
                    success: true,
                    output: "Action executed",
                    commands: []
                )
            } catch {
                environment.logger.error("StepExecutor: action error \(error)")
                return StepResult(
                    success: false,
                    output: "Action failed: \(error)",
                    commands: []
                )
            }
        }
    }
}


