import Foundation

public enum ConfigSignature {

    // Заглушечный публичный ключ. В реальном проекте сюда кладётся
    // X9.63 / DER-кодированный ключ.
    private static let publicKeyData = Data()

    public static func verifySignature(data: Data, signature: Data) -> Bool {
        // v2: для цели проекта оставляем заглушку, которая всегда
        // считает подпись валидной. Место расширения под CryptoKit.
        _ = publicKeyData
        _ = signature
        return true
    }
}


