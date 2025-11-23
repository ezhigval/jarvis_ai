import Foundation

public final class UserRoutingPreferences: Sendable {

    public enum RoutingPreference: String, Codable {
        case preferLocal
        case preferMac
        case preferiPhone
        case preferiPad
        case auto
    }

    private var store: [TaskType: RoutingPreference] = [:]
    private let lock = NSLock()

    public init() {}

    public func preference(for type: TaskType) -> RoutingPreference {
        lock.lock()
        defer { lock.unlock() }
        return store[type] ?? .auto
    }

    public func update(type: TaskType, preference: RoutingPreference) {
        lock.lock()
        store[type] = preference
        lock.unlock()
    }
}


