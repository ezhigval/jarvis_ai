import Foundation

#if canImport(CloudKit)
import CloudKit

public final class DeviceStatePublisher {
    private let database: CKDatabase
    private let logger: JarvisLogger
    private let device: DeviceIdentifier
    private let capabilities: DeviceCapabilities

    private var timer: DispatchSourceTimer?
    private let queue = DispatchQueue(label: "jarvis.deviceState.publisher")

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

    public func start() {
        let state = DeviceState(
            id: device.id,
            device: device,
            capabilities: capabilities,
            online: true,
            lastSeen: Date()
        )
        publishState(state)

        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + 10, repeating: 10)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            let state = DeviceState(
                id: self.device.id,
                device: self.device,
                capabilities: self.capabilities,
                online: true,
                lastSeen: Date()
            )
            self.publishState(state)
        }
        self.timer = timer
        timer.resume()
    }

    public func stop() {
        timer?.cancel()
        timer = nil
    }

    public func publishState(_ state: DeviceState) {
        let recordID = CKRecord.ID(recordName: state.device.id)
        let record = CKRecord(recordType: "DeviceState", recordID: recordID)
        record["deviceId"] = state.device.id as CKRecordValue
        record["deviceName"] = state.device.name as CKRecordValue
        record["deviceType"] = state.device.type.rawValue as CKRecordValue
        record["online"] = state.online as CKRecordValue
        record["lastSeen"] = state.lastSeen as CKRecordValue
        record["heavyLLM"] = state.capabilities.heavyLLM as CKRecordValue
        record["uiActions"] = state.capabilities.uiActions as CKRecordValue
        record["voiceInput"] = state.capabilities.voiceInput as CKRecordValue
        record["fileOperations"] = state.capabilities.fileOperations as CKRecordValue
        record["codingTasks"] = state.capabilities.codingTasks as CKRecordValue
        if let battery = state.batteryLevel {
            record["batteryLevel"] = battery as CKRecordValue
        }
        if let network = state.networkQuality {
            record["networkQuality"] = network as CKRecordValue
        }
        if let active = state.isActive {
            record["isActive"] = active as CKRecordValue
        }

        Task {
            do {
                _ = try await database.modifyRecords(saving: [record], deleting: [])
            } catch {
                logger.error("DeviceStatePublisher: failed to publish state: \(error.localizedDescription)")
            }
        }
    }

    public func subscribeToStates() async -> AsyncStream<DeviceState> {
        AsyncStream { continuation in
            Task {
                var known: Set<String> = []

                while !Task.isCancelled {
                    let query = CKQuery(recordType: "DeviceState", predicate: NSPredicate(value: true))
                    do {
                        let (matchResults, _) = try await database.records(matching: query)
                        for (recordID, result) in matchResults {
                            guard case .success(let record) = result else { continue }
                            let recordName = recordID.recordName
                            if known.contains(recordName) { continue }

                            guard
                                let id = record["deviceId"] as? String,
                                let name = record["deviceName"] as? String,
                                let typeRaw = record["deviceType"] as? String,
                                let type = DeviceType(rawValue: typeRaw),
                                let online = record["online"] as? Bool,
                                let lastSeen = record["lastSeen"] as? Date
                            else { continue }

                            let caps = DeviceCapabilities(
                                heavyLLM: record["heavyLLM"] as? Bool ?? false,
                                uiActions: record["uiActions"] as? Bool ?? false,
                                voiceInput: record["voiceInput"] as? Bool ?? false,
                                fileOperations: record["fileOperations"] as? Bool ?? false,
                                codingTasks: record["codingTasks"] as? Bool ?? false
                            )

                            let device = DeviceIdentifier(id: id, name: name, type: type)
                            let state = DeviceState(
                                id: id,
                                device: device,
                                capabilities: caps,
                                online: online,
                                lastSeen: lastSeen,
                                batteryLevel: record["batteryLevel"] as? Double,
                                networkQuality: record["networkQuality"] as? Int,
                                isActive: record["isActive"] as? Bool
                            )

                            // не эмитим своё собственное состояние
                            if device.id != self.device.id {
                                known.insert(recordName)
                                continuation.yield(state)
                            }
                        }
                    } catch {
                        self.logger.error("DeviceStatePublisher: subscribe error \(error.localizedDescription)")
                    }

                    try? await Task.sleep(nanoseconds: 10_000_000_000)
                }
            }
        }
    }
}

#else

public final class DeviceStatePublisher {
    public init(
        device: DeviceIdentifier,
        capabilities: DeviceCapabilities,
        logger: JarvisLogger
    ) {}

    public func start() {}
    public func stop() {}
    public func publishState(_ state: DeviceState) {}
    public func subscribeToStates() async -> AsyncStream<DeviceState> {
        AsyncStream { _ in }
    }
}

#endif


