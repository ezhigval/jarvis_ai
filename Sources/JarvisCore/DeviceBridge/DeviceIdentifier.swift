import Foundation

#if os(iOS)
import UIKit
#endif

public enum DeviceType: String, Codable {
    case mac
    case iphone
    case ipad
}

public struct DeviceIdentifier: Codable, Hashable {
    public let id: String
    public let name: String
    public let type: DeviceType

    public init(id: String, name: String, type: DeviceType) {
        self.id = id
        self.name = name
        self.type = type
    }

    /// Текущий девайс.
    public static func current() -> DeviceIdentifier {
        #if os(macOS)
        let name = Host.current().localizedName ?? "Mac"
        let id = UUID().uuidString
        return DeviceIdentifier(id: id, name: name, type: .mac)
        #elseif os(iOS)
        let device = UIDevice.current
        let name = device.name
        let id = device.identifierForVendor?.uuidString ?? UUID().uuidString
        let type: DeviceType = (device.userInterfaceIdiom == .pad) ? .ipad : .iphone
        return DeviceIdentifier(id: id, name: name, type: type)
        #else
        return DeviceIdentifier(id: UUID().uuidString, name: "Unknown", type: .mac)
        #endif
    }
}


