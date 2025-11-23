import Foundation

public protocol ActionRunner {
    /// Проверяет, может ли раннер обработать данную команду.
    func canHandle(_ command: JarvisCommand) -> Bool

    /// Выполняет команду. Должен быть устойчивым к ошибкам.
    func handle(_ command: JarvisCommand) async throws
}


