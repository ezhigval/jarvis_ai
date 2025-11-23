import Foundation

/// Протокол криптографического менеджера (шифрование, master key и т.п.).
public protocol CryptoManagerProtocol {
    // Методы будут добавлены позднее.
}

/// Заглушка криптографического менеджера.
public final class CryptoManager: CryptoManagerProtocol {
    public init() {}
}


