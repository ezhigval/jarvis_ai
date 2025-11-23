import Foundation

#if canImport(CloudKit)
import CloudKit

public actor CloudSyncEngine {

    private let database: CKDatabase
    private let logger: JarvisLogger

    public init(containerIdentifier: String? = nil, logger: JarvisLogger) {
        if let id = containerIdentifier {
            self.database = CKContainer(identifier: id).privateCloudDatabase
        } else {
            self.database = CKContainer.default().privateCloudDatabase
        }
        self.logger = logger
    }

    // Загрузка всех записей определённого типа
    public func fetchAll<T: CloudRecordConvertible>() async -> [T] {
        let query = CKQuery(recordType: T.recordType, predicate: NSPredicate(value: true))

        do {
            var results: [T] = []
            let (matchResults, _) = try await database.records(matching: query)
            for (_, result) in matchResults {
                if let record = try? result.get(),
                   let item = T(from: record) {
                    results.append(item)
                }
            }
            return results
        } catch {
            logger.error("CloudSync fetch error: \(error)")
            return []
        }
    }

    // Сохранение/обновление
    public func save<T>(_ items: [T]) async where T: CloudRecordConvertible & Identifiable, T.ID == UUID {
        guard !items.isEmpty else { return }

        do {
            var records: [CKRecord] = []

            for item in items {
                let id = CKRecord.ID(recordName: item.id.uuidString)
                let record = CKRecord(recordType: T.recordType, recordID: id)
                item.toRecord(record)
                records.append(record)
            }

            _ = try await database.modifyRecords(saving: records, deleting: [])
        } catch {
            logger.error("CloudSync save error: \(error)")
        }
    }
}

#else

public actor CloudSyncEngine {
    public init(containerIdentifier: String? = nil, logger: JarvisLogger) {}

    public func fetchAll<T: CloudRecordConvertible>() async -> [T] { [] }

    public func save<T>(_ items: [T]) async where T: CloudRecordConvertible & Identifiable, T.ID == UUID {}
}

#endif


