import Foundation

#if canImport(CloudKit)
import CloudKit

extension MemoryItem: CloudRecordConvertible {
    public static var recordType: String { "MemoryItem" }

    public init?(from record: CKRecord) {
        guard
            let content = record["content"] as? String,
            let typeRaw = record["type"] as? String,
            let importance = record["importance"] as? Double,
            let lastUsed = record["lastUsed"] as? Date,
            let createdAt = record["createdAt"] as? Date
        else { return nil }

        self.init(
            id: UUID(uuidString: record.recordID.recordName) ?? UUID(),
            type: MemoryType(rawValue: typeRaw) ?? .other,
            content: content,
            embedding: record["embedding"] as? [Float] ?? [],
            importance: Float(importance),
            lastUsed: lastUsed,
            createdAt: createdAt,
            source: record["source"] as? String
        )
    }

    public func toRecord(_ r: CKRecord) {
        r["content"] = content as CKRecordValue
        r["type"] = type.rawValue as CKRecordValue
        r["importance"] = Double(importance) as CKRecordValue
        r["lastUsed"] = lastUsed as CKRecordValue
        r["createdAt"] = createdAt as CKRecordValue
        r["embedding"] = embedding as CKRecordValue
        if let source {
            r["source"] = source as CKRecordValue
        }
    }
}

#endif


