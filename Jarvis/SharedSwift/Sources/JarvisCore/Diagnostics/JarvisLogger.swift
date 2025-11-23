import os

public struct JarvisLogger {
    private let logger: Logger
    private let developerEvents: DeveloperEventStream?

    public init(developerEvents: DeveloperEventStream? = nil) {
        self.logger = Logger(subsystem: "com.jarvis.core", category: "core")
        self.developerEvents = developerEvents
    }

    public func info(_ message: String) {
        logger.info("\(message, privacy: .public)")
        developerEvents?.emit(.log(level: "INFO", message: message))
    }

    public func debug(_ message: String) {
        logger.debug("\(message, privacy: .public)")
        developerEvents?.emit(.log(level: "DEBUG", message: message))
    }

    public func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
        developerEvents?.emit(.log(level: "ERROR", message: message))
    }

    // MARK: - Agent-specific helpers

    public func agentThought(_ text: String) {
        developerEvents?.emit(.agentThought(text: text))
    }

    public func agentError(_ message: String) {
        developerEvents?.emit(.agentError(message: message))
    }

    public func agentStepStart(step: Int, description: String) {
        developerEvents?.emit(.agentStepStart(step: step, description: description))
    }

    public func agentStepFinish(step: Int, output: String) {
        developerEvents?.emit(.agentStepFinish(step: step, output: output))
    }

    // MARK: - Config helpers

    public func configLoaded(_ version: Int) {
        developerEvents?.emit(.configLoaded(version: version))
    }

    public func configApplied(_ version: Int) {
        developerEvents?.emit(.configApplied(version: version))
    }

    public func configRejected(_ reason: String) {
        developerEvents?.emit(.configRejected(reason: reason))
        error("Config rejected: \(reason)")
    }

    public func configRollback(_ version: Int) {
        developerEvents?.emit(.configRollback(version: version))
        info("Config rollback to version \(version)")
    }
}


