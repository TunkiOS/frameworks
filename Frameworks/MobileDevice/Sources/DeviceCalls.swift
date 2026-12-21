import Foundation
import MobileDevicePrivate

/// The calls on a device reference.

@c(AMDeviceConnect)
public func connectDevice(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.connect() ?? AMDError.invalidArgument }

@c(AMDeviceDisconnect)
public func disconnectDevice(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.disconnect() ?? AMDError.invalidArgument }

@c(AMDeviceIsValid)
public func deviceIsValid(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.isAttached == true ? 1 : 0 }

@c(AMDeviceValidatePairing)
public func validateDevicePairing(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.validatePairing() ?? AMDError.invalidArgument }

@c(AMDevicePairWithOptions)
public func pairDevice(_ device: UnsafeRawPointer?, _ options: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.pair() ?? AMDError.invalidArgument }

@c(AMDeviceUnpair)
public func unpairDevice(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.unpair() ?? AMDError.invalidArgument }

@c(AMDeviceStartSession)
public func startDeviceSession(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.startSession() ?? AMDError.invalidArgument }

@c(AMDeviceStopSession)
public func stopDeviceSession(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.stopSession() ?? AMDError.invalidArgument }

@c(AMDeviceCopyDeviceIdentifier)
public func copyDeviceIdentifier(_ device: UnsafeRawPointer?) -> UnsafeRawPointer? {
    Devices.device(device).map { retainedReference(toValue: $0.udid) }
}

@c(AMDeviceGetConnectionID)
public func deviceConnectionID(_ device: UnsafeRawPointer?) -> UInt32 { Devices.device(device)?.connectionID ?? 0 }

@c(AMDeviceGetInterfaceType)
public func deviceInterfaceType(_ device: UnsafeRawPointer?) -> Int32 { Devices.device(device)?.interface ?? 0 }

@c(AMDeviceUSBLocationID)
public func deviceUSBLocation(_ device: UnsafeRawPointer?) -> UInt32 { 0 }

@c(AMDeviceCopyValue)
public func copyDeviceValue(_ device: UnsafeRawPointer?, _ domain: UnsafeRawPointer?, _ key: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let device = Devices.device(device), let value = device.copyValue(domain: text(domain), key: text(key)).value else { return nil }
    return retainedReference(toValue: value)
}

@c(AMDeviceCopyValueWithError)
public func copyDeviceValueWithError(_ device: UnsafeRawPointer?, _ domain: UnsafeRawPointer?, _ key: UnsafeRawPointer?,
                                     _ error: UnsafeMutablePointer<UnsafeRawPointer?>?) -> UnsafeRawPointer? {
    error?.pointee = nil
    return copyDeviceValue(device, domain, key)
}

@c(AMDeviceSetValue)
public func setDeviceValue(_ device: UnsafeRawPointer?, _ domain: UnsafeRawPointer?, _ key: UnsafeRawPointer?, _ value: UnsafeRawPointer?) -> Int32 {
    guard let device = Devices.device(device), let value = foundationObject(value) else { return AMDError.invalidArgument }
    return device.setValue(domain: text(domain), key: text(key), value: value)
}

@c(AMDeviceRemoveValue)
public func removeDeviceValue(_ device: UnsafeRawPointer?, _ domain: UnsafeRawPointer?, _ key: UnsafeRawPointer?) -> Int32 {
    Devices.device(device)?.removeValue(domain: text(domain), key: text(key)) ?? AMDError.invalidArgument
}

@c(AMDCopyErrorText)
public func copyErrorText(_ code: Int32) -> UnsafeRawPointer? { retainedReference(toValue: AMDError.text(for: code)) }

@c(AMDeviceLookupApplications)
public func lookupApplications(_ device: UnsafeRawPointer?, _ options: UnsafeRawPointer?, _ result: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let device = Devices.device(device), let result else { return AMDError.invalidArgument }
    let found = device.lookupApplications(options: foundationObject(options))
    result.pointee = found.result.map { retainedReference(toValue: $0) }
    return found.error
}

/// A power assertion is only an object the program releases; the device is not told.
@c(AMDevicePowerAssertionCreate)
public func createPowerAssertion(_ device: UnsafeRawPointer?, _ type: UnsafeRawPointer?, _ name: UnsafeRawPointer?, _ timeout: Double,
                                 _ details: UnsafeRawPointer?, _ assertion: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard Devices.device(device) != nil, text(type) != nil, text(name) != nil, let assertion else { return AMDError.invalidArgument }
    assertion.pointee = retainedReference(toValue: NSObject())
    return AMDError.success
}

@c(AMDeviceGetWirelessBuddyFlags)
public func wirelessBuddyFlags(_ device: UnsafeRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard Devices.device(device) != nil, let flags else { return AMDError.invalidArgument }
    flags.pointee = 0
    return AMDError.success
}

@c(AMDeviceCreateWakeupToken)
public func createWakeupToken(_ device: UnsafeRawPointer?, _ options: UnsafeRawPointer?, _ token: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    token?.pointee = nil
    return AMDError.undefined
}
