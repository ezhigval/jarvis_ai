import Foundation
import JarvisCore

@MainActor
final class ControlCenterContext: ObservableObject {
    let environment: JarvisEnvironment
    let core: CoreController
    let dynamicConfig: DynamicConfig?
    let developerStream: AsyncStream<DeveloperEvent>?

    init(
        environment: JarvisEnvironment,
        core: CoreController,
        developerStream: AsyncStream<DeveloperEvent>?
    ) {
        self.environment = environment
        self.core = core
        self.dynamicConfig = environment.dynamicConfig
        self.developerStream = developerStream
    }

    var deviceBridge: DeviceBridge? {
        environment.deviceBridge
    }

    var localDeviceState: DeviceState {
        DeviceState(
            id: environment.device.id,
            device: environment.device,
            capabilities: environment.capabilities,
            online: true,
            lastSeen: Date(),
            batteryLevel: nil,
            networkQuality: nil,
            isActive: nil
        )
    }
}


