import Foundation

#if canImport(CloudKit)
import CloudKit

public actor ConfigSyncEngine {

    private let database: CKDatabase
    private let logger: JarvisLogger

    public init(logger: JarvisLogger) {
        self.database = CKContainer.default().privateCloudDatabase
        self.logger = logger
    }

    public func fetchLatest() async -> JarvisConfigBundle? {
        let query = CKQuery(
            recordType: JarvisConfigKeys.recordType,
            predicate: NSPredicate(value: true)
        )
        query.sortDescriptors = [
            NSSortDescriptor(key: JarvisConfigKeys.fieldUpdatedAt, ascending: false)
        ]

        do {
            let (result, _) = try await database.records(matching: query, resultsLimit: 1)
            guard let (_, match) = result.first, case .success(let record) = match else {
                return nil
            }
            guard let data = record[JarvisConfigKeys.fieldJSONData] as? Data else {
                return nil
            }
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(JarvisConfigBundle.self, from: data)
        } catch {
            logger.error("ConfigSyncEngine: fetchLatest error \(error.localizedDescription)")
            return nil
        }
    }

    public func push(bundle: JarvisConfigBundle) async {
        let recordID = CKRecord.ID(recordName: "jarvis-config-\(bundle.version)")
        let record = CKRecord(recordType: JarvisConfigKeys.recordType, recordID: recordID)
        record[JarvisConfigKeys.fieldVersion] = bundle.version as CKRecordValue

        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(bundle)
            record[JarvisConfigKeys.fieldJSONData] = data as CKRecordValue
            record[JarvisConfigKeys.fieldUpdatedAt] = bundle.updatedAt as CKRecordValue

            _ = try await database.modifyRecords(saving: [record], deleting: [])
        } catch {
            logger.error("ConfigSyncEngine: push error \(error.localizedDescription)")
        }
    }

    public func subscribeToUpdates() -> AsyncStream<JarvisConfigBundle> {
        // V1: простая заглушка без реальных push-subscriptions.
        return AsyncStream { continuation in
            continuation.finish()
        }
    }
}

#else

public actor ConfigSyncEngine {
    public init(logger: JarvisLogger) {}
    public func fetchLatest() async -> JarvisConfigBundle? { nil }
    public func push(bundle: JarvisConfigBundle) async {}
    public func subscribeToUpdates() -> AsyncStream<JarvisConfigBundle> {
        AsyncStream { continuation in
            continuation.finish()
        }
    }
}

#endif


