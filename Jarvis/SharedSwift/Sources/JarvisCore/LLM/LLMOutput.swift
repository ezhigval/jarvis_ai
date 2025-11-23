import Foundation

public struct LLMOutput {
    public let text: String
    public let commands: [JarvisCommand]

    public init(text: String, commands: [JarvisCommand]) {
        self.text = text
        self.commands = commands
    }
}


