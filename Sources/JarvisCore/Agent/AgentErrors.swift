import Foundation

public enum AgentCommandError: Error {
    case noRunner(String)
    case executionFailed(String)
    case permissionDenied(String)
}


