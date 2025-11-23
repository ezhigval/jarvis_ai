import Foundation

#if canImport(CloudKit)
import CloudKit

public actor DistributedTaskStore {
    private let database: CKDatabase
    private let logger: JarvisLogger

    public init(logger: JarvisLogger) {
        self.database = CKContainer.default().privateCloudDatabase
        self.logger = logger
    }

    public func saveSteps(taskId: UUID, steps: [DistributedAgentStep]) async {
        guard !steps.isEmpty else { return }

        var records: [CKRecord] = []
        for step in steps {
            let recordID = CKRecord.ID(recordName: "\(taskId.uuidString)-step-\(step.stepIndex)")
            let record = CKRecord(recordType: "DistributedTaskStep", recordID: recordID)
            record["taskId"] = taskId.uuidString as CKRecordValue
            record["stepIndex"] = step.stepIndex as CKRecordValue
            record["description"] = step.description as CKRecordValue
            record["assignedDeviceId"] = step.assignedDevice.device.id as CKRecordValue
            record["status"] = step.status.rawValue as CKRecordValue
            if let summary = step.resultSummary {
                record["resultSummary"] = summary as CKRecordValue
            }
            if let error = step.errorMessage {
                record["errorMessage"] = error as CKRecordValue
            }
            records.append(record)
        }

        do {
            _ = try await database.modifyRecords(saving: records, deleting: [])
        } catch {
            logger.error("DistributedTaskStore: saveSteps error \(error.localizedDescription)")
        }
    }

    public func loadSteps(taskId: UUID) async -> [DistributedAgentStep] {
        let predicate = NSPredicate(format: "taskId == %@", taskId.uuidString)
        let query = CKQuery(recordType: "DistributedTaskStep", predicate: predicate)

        do {
            let (matchResults, _) = try await database.records(matching: query)
            var result: [DistributedAgentStep] = []

            for (_, r) in matchResults {
                guard case .success(let record) = r else { continue }
                guard
                    let idx = record["stepIndex"] as? Int,
                    let desc = record["description"] as? String,
                    let deviceId = record["assignedDeviceId"] as? String,
                    let statusRaw = record["status"] as? String,
                    let status = DistributedStepStatus(rawValue: statusRaw)
                else { continue }

                let dummyDevice = DeviceState(
                    id: deviceId,
                    device: DeviceIdentifier(id: deviceId, name: deviceId, type: .mac),
                    capabilities: DeviceCapabilities(
                        heavyLLM: false,
                        uiActions: false,
                        voiceInput: false,
                        fileOperations: false,
                        codingTasks: false
                    ),
                    online: false,
                    lastSeen: Date()
                )

                let step = DistributedAgentStep(
                    stepIndex: idx,
                    description: desc,
                    assignedDevice: dummyDevice,
                    commands: [],
                    localExecution: false,
                    remoteExecution: false,
                    resultSummary: record["resultSummary"] as? String,
                    dependencies: [],
                    parallelizable: false,
                    status: status,
                    errorMessage: record["errorMessage"] as? String
                )
                result.append(step)
            }

            return result
        } catch {
            logger.error("DistributedTaskStore: loadSteps error \(error.localizedDescription)")
            return []
        }
    }
}

#else

public actor DistributedTaskStore {
    public init(logger: JarvisLogger) {}
    public func saveSteps(taskId: UUID, steps: [DistributedAgentStep]) async {}
    public func loadSteps(taskId: UUID) async -> [DistributedAgentStep] { [] }
}

#endif


