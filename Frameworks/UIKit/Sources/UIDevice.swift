import Foundation
import UIKitPrivate

// UIDevice: what the app knows of the device. There is no battery or
// proximity sensor to read, so those report unknown and off.

/// The device's values, in an object of their own.
final class DeviceRecord {
    var model = "iPhone"
    var systemName = "iOS"
    var systemVersion: String = {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return version.patchVersion == 0 ? "\(version.majorVersion).\(version.minorVersion)"
            : "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }()
    var idiom = UIUserInterfaceIdiom.phone
    var orientation = UIDeviceOrientation.unknown
    var orientationNotificationDepth = 0
    var batteryMonitoring = false
    let vendorIdentifier = UUID()
}

@objc @implementation
extension UIDevice {
    @nonobjc private let record = DeviceRecord()

    @MainActor private static let shared = UIDevice()

    @objc(currentDevice) class var current: UIDevice { shared }

    @objc var name: String { record.model }
    @objc var model: String { record.model }
    @objc var localizedModel: String { record.model }
    @objc var systemName: String { record.systemName }
    @objc var systemVersion: String { record.systemVersion }
    @objc var orientation: UIDeviceOrientation { record.orientation }
    @objc var identifierForVendor: UUID? { record.vendorIdentifier }

    @objc(generatesDeviceOrientationNotifications) var isGeneratingDeviceOrientationNotifications: Bool {
        @objc(isGeneratingDeviceOrientationNotifications) get { record.orientationNotificationDepth > 0 }
    }

    @objc func beginGeneratingDeviceOrientationNotifications() { record.orientationNotificationDepth += 1 }

    @objc func endGeneratingDeviceOrientationNotifications() {
        record.orientationNotificationDepth = max(record.orientationNotificationDepth - 1, 0)
    }

    @objc(batteryMonitoringEnabled) var isBatteryMonitoringEnabled: Bool {
        @objc(isBatteryMonitoringEnabled) get { record.batteryMonitoring }
        set { record.batteryMonitoring = newValue }
    }

    @objc var batteryState: UIDevice.BatteryState { .unknown }
    @objc var batteryLevel: Float { -1 }

    /// QUIRK: turning proximity monitoring on where there is no sensor leaves
    /// it off; observed by setting it on Mac Catalyst 27.0, pinned by
    /// DeviceTests.
    @objc(proximityMonitoringEnabled) var isProximityMonitoringEnabled: Bool {
        @objc(isProximityMonitoringEnabled) get { false }
        set {}
    }

    @objc var proximityState: Bool { false }
    @objc(multitaskingSupported) var isMultitaskingSupported: Bool {
        @objc(isMultitaskingSupported) get { true }
    }
    @objc var userInterfaceIdiom: UIUserInterfaceIdiom { record.idiom }

    @objc func playInputClick() {}

    @objc(_compatConfigureWithModel:systemName:systemVersion:idiom:)
    func _compatConfigure(withModel model: String, systemName: String, systemVersion: String, idiom: UIUserInterfaceIdiom) {
        record.model = model
        record.systemName = systemName
        record.systemVersion = systemVersion
        record.idiom = idiom
    }

    @objc(_compatSetOrientation:) func _compatSetOrientation(_ orientation: UIDeviceOrientation) {
        guard orientation != record.orientation else { return }
        record.orientation = orientation
        if record.orientationNotificationDepth > 0 {
            NotificationCenter.default.post(name: UIDevice.orientationDidChangeNotification, object: self)
        }
    }
}
