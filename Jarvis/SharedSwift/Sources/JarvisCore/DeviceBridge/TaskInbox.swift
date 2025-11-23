import Foundation

#if canImport(CloudKit)
import CloudKit

public final class TaskInbox {
    private let database: CKDatabase
    private let logger: JarvisLogger
    private let device: DeviceIdentifier
    private let capabilities: DeviceCapabilities

    public init(
        device: DeviceIdentifier,
        capabilities: DeviceCapabilities,
        logger: JarvisLogger
    ) {
        self.device = device
        self.capabilities = capabilities
        self.logger = logger
        self.database = CKContainer.default().privateCloudDatabase
    }

    public func send(_ task: TaskEnvelope) async {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(task) else { return }

        let recordID = CKRecord.ID(recordName: task.id.uuidString)
        let record = CKRecord(recordType: "DeviceTasks", recordID: recordID)
        record["payload"] = data as CKRecordValue
        record["createdAt"] = task.createdAt as CKRecordValue

        Task {
            do {
                _ = try await database.modifyRecords(saving: [record], deleting: [])
            } catch {
                logger.error("TaskInbox: failed to send task: \(error.localizedDescription)")
            }
        }
    }

    public func watch() -> AsyncStream<TaskEnvelope> {
        AsyncStream { continuation in
            Task {
                var known: Set<UUID> = []
                let decoder = JSONDecoder()

                while !Task.isCancelled {
                    let query = CKQuery(recordType: "DeviceTasks", predicate: NSPredicate(value: true))
                    do {
                        let (matchResults, _) = try await database.records(matching: query)
                        for (_, result) in matchResults {
                            guard case .success(let record) = result else { continue }
                            guard let data = record["payload"] as? Data else { continue }
                            guard let envelope = try? decoder.decode(TaskEnvelope.self, from: data) else { continue }
                            if known.contains(envelope.id) { continue }

                            if isSuitable(envelope) {
                                known.insert(envelope.id)
                                continuation.yield(envelope)
                            }
                        }
                    } catch {
                        self.logger.error("TaskInbox: watch error \(error.localizedDescription)")
                    }

                    try? await Task.sleep(nanoseconds: 10_000_000_000)
                }
            }
        }
    }

    private func isSuitable(_ task: TaskEnvelope) -> Bool {
        guard let req = task.targetCapability else {
            return true
        }

        if req.requiresHeavyLLM && capabilities.heavyLLM == false { return false }
        if req.requiresUIActions && capabilities.uiActions == false { return false }
        if req.requiresCoding && capabilities.codingTasks == false { return false }

        return true
    }
}

#else

public final class TaskInbox {
    public init(
        device: DeviceIdentifier,
        capabilities: DeviceCapabilities,
        logger: JarvisLogger
    ) {}

    public func send(_ task: TaskEnvelope) async {}

    public func watch() -> AsyncStream<TaskEnvelope> {
        AsyncStream { _ in }
    }
}

#endif


