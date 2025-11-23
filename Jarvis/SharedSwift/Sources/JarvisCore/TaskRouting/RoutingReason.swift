import Foundation

public enum RoutingReason: Sendable {
    case perfectMatch
    case deviceMorePowerful
    case betterUserExperience
    case localDeviceBusy
    case targetDeviceOffline
    case deviceBatteryLow
    case networkPoor
    case userPreferenceApplied
    case fallbackUsed
    case noSuitableDevices
}


