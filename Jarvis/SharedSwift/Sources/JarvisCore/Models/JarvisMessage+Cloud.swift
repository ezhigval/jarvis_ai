import Foundation

#if canImport(CloudKit)
import CloudKit

extension JarvisMessage: CloudRecordConvertible {
    public static var recordType: String { "JarvisMessage" }

    public init?(from record: CKRecord) {
        guard
            let roleRaw = record["role"] as? String,
            let text = record["text"] as? String,
            let date = record["date"] as? Date
        else { return nil }

        self.init(
            id: UUID(uuidString: record.recordID.recordName) ?? UUID(),
            role: JarvisMessage.Role(rawValue: roleRaw) ?? .assistant,
            text: text,
            timestamp: date
        )
    }

    public func toRecord(_ r: CKRecord) {
        r["role"] = role.rawValue as CKRecordValue
        r["text"] = text as CKRecordValue
        r["date"] = timestamp as CKRecordValue
    }
}

#endif


