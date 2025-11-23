import Foundation
import JarvisCore

@MainActor
public final class CommandModeController: ObservableObject {
    @Published public var isActive: Bool = false
    @Published public var statusText: String = ""

    private let core: CoreController
    private let parser = CommandModeParser()

    public init(core: CoreController) {
        self.core = core
    }

    public func toggle() {
        isActive.toggle()
    }

    public func execute(text: String) {
        let intent = parser.parse(text)
        Task {
            switch intent {
            case .openApp(let name):
                statusText = "Открываю приложение: \(name) (stub)"
            case .summarizeScreen:
                _ = await core.runAgent(goal: "Сделай сводку текущего экрана")
                statusText = "Запущен агент для сводки экрана"
            case .agentGoal(let goal):
                _ = await core.runAgent(goal: goal)
                statusText = "Агент запущен: \(goal)"
            case .systemStub(let cmd):
                statusText = "Системная команда (stub): \(cmd)"
            case .raw(let text):
                let response = await core.handle(userInput: text)
                statusText = response.assistantMessage
            }
        }
    }
}

