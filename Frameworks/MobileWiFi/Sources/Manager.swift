import Foundation
internal import CTKP

/// The behavior behind a manager reference: the devices, and the run loops callbacks are delivered on.
final class WiFiManagerObject: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var devices: [WiFiDeviceObject]?
    private var schedules: [(loop: CFRunLoop, mode: CFString)] = []

    /// The manager's devices, made on first use and kept so that each lives as long as the manager.
    func allDevices() -> [WiFiDeviceObject] {
        lock.lock()
        defer { lock.unlock() }
        if let devices { return devices }
        let made = WiFiPlatform.shared.interfaceNames().map { WiFiDeviceObject(interface: $0, manager: self) }
        devices = made
        return made
    }

    func schedule(_ loop: CFRunLoop, mode: CFString) {
        lock.lock()
        if !schedules.contains(where: { $0.loop === loop && CFEqual($0.mode, mode) }) { schedules.append((loop, mode)) }
        lock.unlock()
    }

    func unschedule(_ loop: CFRunLoop, mode: CFString) {
        lock.lock()
        schedules.removeAll { $0.loop === loop && CFEqual($0.mode, mode) }
        lock.unlock()
    }

    var hasSchedule: Bool {
        lock.lock()
        defer { lock.unlock() }
        return !schedules.isEmpty
    }

    /// Runs `body` on the first run loop the manager was scheduled on.
    func perform(_ body: @escaping () -> Void) {
        lock.lock()
        let first = schedules.first
        lock.unlock()
        guard let first else { return }
        CFRunLoopPerformBlock(first.loop, first.mode, body)
        CFRunLoopWakeUp(first.loop)
    }

    func setPower(_ on: Bool) -> Bool {
        let all = allDevices()
        guard !all.isEmpty else { return false }
        var done = true
        for device in all where !device.setPower(on) { done = false }
        return done
    }
}

/// Makes a manager, or returns null when the platform has no Wi-Fi.
@c(WiFiManagerClientCreate)
public func createManager(_ allocator: UnsafeRawPointer?, _ flags: Int32) -> UnsafeRawPointer? {
    guard WiFiPlatform.shared.table != nil else { return nil }
    return retainedReference(WiFiManagerObject())
}

/// Delivers callbacks on a run loop in a mode.
@c(WiFiManagerClientScheduleWithRunLoop)
public func scheduleManager(_ manager: UnsafeRawPointer, _ runLoop: UnsafeRawPointer, _ mode: UnsafeRawPointer) {
    object(manager, as: WiFiManagerObject.self).schedule(Unmanaged<CFRunLoop>.fromOpaque(runLoop).takeUnretainedValue(),
                                                          mode: Unmanaged<CFString>.fromOpaque(mode).takeUnretainedValue())
}

/// Stops delivering callbacks on a run loop and mode.
@c(WiFiManagerClientUnscheduleFromRunLoop)
public func unscheduleManager(_ manager: UnsafeRawPointer, _ runLoop: UnsafeRawPointer, _ mode: UnsafeRawPointer) {
    object(manager, as: WiFiManagerObject.self).unschedule(Unmanaged<CFRunLoop>.fromOpaque(runLoop).takeUnretainedValue(),
                                                            mode: Unmanaged<CFString>.fromOpaque(mode).takeUnretainedValue())
}

/// Returns the manager's devices as an array.
@c(WiFiManagerClientCopyDevices)
public func copyManagerDevices(_ manager: UnsafeRawPointer) -> UnsafeRawPointer? {
    retainedReference(NSArray(array: object(manager, as: WiFiManagerObject.self).allDevices()))
}

/// Returns the saved networks, which the platform layer does not keep, as an empty array.
@c(WiFiManagerClientCopyNetworks)
public func copyManagerNetworks(_ manager: UnsafeRawPointer) -> UnsafeRawPointer? {
    retainedReference(NSArray())
}

/// Switches the radio of every device.
@c(WiFiManagerClientSetPower)
public func setManagerPower(_ manager: UnsafeRawPointer, _ on: UInt8) -> UInt8 {
    object(manager, as: WiFiManagerObject.self).setPower(on != 0) ? 1 : 0
}
