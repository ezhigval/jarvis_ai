import Foundation

public struct DeviceState: Codable, Identifiable {
    public var id: String
    public var device: DeviceIdentifier
    public var capabilities: DeviceCapabilities
    public var online: Bool
    public var lastSeen: Date

    // NEW
    public var batteryLevel: Double?      // 0.0–1.0 or nil if unknown
    public var networkQuality: Int?       // 0-100
    public var isActive: Bool?            // экран включён/пользователь активен

    public init(
        id: String,
        device: DeviceIdentifier,
        capabilities: DeviceCapabilities,
        online: Bool,
        lastSeen: Date,
        batteryLevel: Double? = nil,
        networkQuality: Int? = nil,
        isActive: Bool? = nil
    ) {
        self.id = id
        self.device = device
        self.capabilities = capabilities
        self.online = online
        self.lastSeen = lastSeen
        self.batteryLevel = batteryLevel
        self.networkQuality = networkQuality
        self.isActive = isActive
    }
}


