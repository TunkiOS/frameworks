import Foundation

/// What the session says about the devices of the platform.
@objc(AVFXDevices) final class SessionDevices: NSObject {
    /// Zeros without a device.
    @objc static var outputRate: Double { AudioDevices.output?.rate ?? 0 }
    @objc static var outputChannels: Int { AudioDevices.output?.channels ?? 0 }
    @objc static var inputRate: Double { AudioDevices.input?.rate ?? 0 }
    @objc static var inputChannels: Int { AudioDevices.input?.channels ?? 0 }
}
