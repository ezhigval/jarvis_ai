import Foundation

public struct StepResult {
    public let success: Bool
    public let output: String
    public let commands: [JarvisCommand]

    public init(success: Bool, output: String, commands: [JarvisCommand]) {
        self.success = success
        self.output = output
        self.commands = commands
    }
}


