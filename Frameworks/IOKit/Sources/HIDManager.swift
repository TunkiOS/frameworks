import Foundation
import IOKitPrivate

/// Finds input devices for a program and tells it what they do.
final class HIDManager: HIDObject, ServiceWatcher {
    override class var type: CFTypeID { HIDType.manager }
    let delivery = Delivery()
    fileprivate var properties: [String: AnyObject] = [:]
    fileprivate private(set) var isOpen = false
    /// The devices the program wants. Before it has said so there are none.
    private var queries: [[String: RegistryValue]] = []
    fileprivate private(set) var devices: [HIDDevice] = []
    private var announced: Set<ObjectIdentifier> = []
    /// The elements whose values the program wants, or nil for all.
    fileprivate var wanted: [[String: RegistryValue]]?
    fileprivate var arrived: ((HIDDevice) -> Void)?, gone: ((HIDDevice) -> Void)?, valueCallback: ((HIDValueObject) -> Void)?
    fileprivate var reportCallbacks: [Int: (HIDDevice, [UInt8], UInt64) -> Void] = [:]

    func setMatching(_ queries: [[String: RegistryValue]], in system: System) {
        self.queries = queries
        let old = devices
        let services = system.registry.services(matching: ["IOProviderClass": .string("IOHIDDevice")]).filter(isWanted)
        devices = services.compactMap { service in old.first { $0.entry === service } ?? makeDevice(service, in: system) }
        for device in old where !devices.contains(device) { forget(device) }
        announce()
    }

    private func isWanted(_ entry: RegistryEntry) -> Bool { queries.contains { HIDDeviceQuery.device(entry.properties, matches: $0) } }

    private func makeDevice(_ entry: RegistryEntry, in system: System) -> HIDDevice? {
        let name = system.name(entry)
        defer { _ = system.names.release(name) }
        guard let device = HIDDevice(service: name, in: system) else { return nil }
        device.manager = self
        if isOpen { device.open() }
        return device
    }

    private func forget(_ device: HIDDevice) {
        if isOpen { _ = device.close() }
        announced.remove(ObjectIdentifier(device))
        device.manager = nil
    }

    /// Tells the program of the devices it hasn't heard of, if it wants to and has said where.
    func announce() {
        guard let arrived, delivery.isReady else { return }
        for device in devices where announced.insert(ObjectIdentifier(device)).inserted { delivery.perform { arrived(device) } }
    }

    func setOpen(_ open: Bool) {
        guard open != isOpen else { return }
        isOpen = open
        for device in devices { if open { device.open() } else { _ = device.close() } }
    }

    func receive(_ value: HIDValueObject) {
        guard isOpen, let valueCallback, wanted?.contains(where: value.element.model.matches) ?? true else { return }
        delivery.perform { valueCallback(value) }
    }

    func receive(_ report: [UInt8], at time: UInt64, from device: HIDDevice) {
        guard isOpen else { return }
        for callback in reportCallbacks.values { delivery.perform { callback(device, report, time) } }
    }

    func serviceCame(_ entry: RegistryEntry, in system: System) {
        guard entry.conforms(to: "IOHIDDevice"), isWanted(entry), let device = makeDevice(entry, in: system) else { return }
        devices.append(device)
        announce()
    }

    func serviceGoes(_ entry: RegistryEntry, in system: System) {
        guard let index = devices.firstIndex(where: { $0.entry === entry }) else { return }
        let device = devices.remove(at: index), wasAnnounced = announced.contains(ObjectIdentifier(device))
        // The device's own callback comes from the device, which hasn't lost its manager yet.
        DispatchQueue.main.async { System.use { _ in self.forget(device) } }
        if let gone, wasAnnounced || arrived == nil { delivery.perform { gone(device) } }
    }
}

private func withManager<Result>(_ reference: IOHIDManager, _ body: (HIDManager) -> Result) -> Result { System.use { _ in body(object(reference)) } }
private func address(_ object: AnyObject) -> UnsafeMutableRawPointer { Unmanaged.passUnretained(object).toOpaque() }

@_cdecl("IOHIDManagerGetTypeID") @implementation
public func IOHIDManagerGetTypeID() -> CFTypeID { HIDType.manager }

@_cdecl("IOHIDManagerCreate") @implementation
public func IOHIDManagerCreate(_ allocator: CFAllocator?, _ options: IOOptionBits) -> Unmanaged<IOHIDManager> {
    Platform.start()
    let manager = HIDManager()
    System.use { $0.watch(manager) }
    return owned(manager)
}

@_cdecl("IOHIDManagerOpen") @implementation
public func IOHIDManagerOpen(_ manager: IOHIDManager, _ options: IOOptionBits) -> IOReturn {
    withManager(manager) { $0.setOpen(true) }
    return kernSuccess
}

@_cdecl("IOHIDManagerClose") @implementation
public func IOHIDManagerClose(_ manager: IOHIDManager, _ options: IOOptionBits) -> IOReturn {
    withManager(manager) { $0.setOpen(false) }
    return kernSuccess
}

@_cdecl("IOHIDManagerGetProperty") @implementation
public func IOHIDManagerGetProperty(_ manager: IOHIDManager, _ key: CFString) -> Unmanaged<CFTypeRef>? {
    withManager(manager) { $0.properties[key as String].map { borrowed($0) } }
}

@_cdecl("IOHIDManagerSetProperty") @implementation
public func IOHIDManagerSetProperty(_ manager: IOHIDManager, _ key: CFString, _ value: CFTypeRef) -> Bool {
    withManager(manager) { $0.properties[key as String] = value }
    return true
}

@_cdecl("IOHIDManagerScheduleWithRunLoop") @implementation
public func IOHIDManagerScheduleWithRunLoop(_ manager: IOHIDManager, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {
    withManager(manager) { manager in
        manager.delivery.schedule(runLoop, runLoopMode)
        manager.announce()
    }
}

@_cdecl("IOHIDManagerUnscheduleFromRunLoop") @implementation
public func IOHIDManagerUnscheduleFromRunLoop(_ manager: IOHIDManager, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {
    withManager(manager) { $0.delivery.unschedule(runLoop, runLoopMode) }
}

@_cdecl("IOHIDManagerSetDispatchQueue") @implementation
public func IOHIDManagerSetDispatchQueue(_ manager: IOHIDManager, _ queue: dispatch_queue_t) { withManager(manager) { $0.delivery.use(queue) } }
@_cdecl("IOHIDManagerSetCancelHandler") @implementation
public func IOHIDManagerSetCancelHandler(_ manager: IOHIDManager, _ handler: @escaping () -> Void) { withManager(manager) { $0.delivery.onCancel(handler) } }

@_cdecl("IOHIDManagerActivate") @implementation
public func IOHIDManagerActivate(_ manager: IOHIDManager) {
    withManager(manager) { manager in
        manager.delivery.activate()
        manager.announce()
    }
}

@_cdecl("IOHIDManagerCancel") @implementation
public func IOHIDManagerCancel(_ manager: IOHIDManager) { withManager(manager) { $0.delivery.cancel() } }

@_cdecl("IOHIDManagerSetDeviceMatching") @implementation
public func IOHIDManagerSetDeviceMatching(_ manager: IOHIDManager, _ matching: CFDictionary?) {
    System.use { system in object(manager, as: HIDManager.self).setMatching(queries([matching]), in: system) }
}

@_cdecl("IOHIDManagerSetDeviceMatchingMultiple") @implementation
public func IOHIDManagerSetDeviceMatchingMultiple(_ manager: IOHIDManager, _ multiple: CFArray?) {
    // Without an array every device is wanted, and with an empty one none.
    System.use { system in object(manager, as: HIDManager.self).setMatching(queries(multiple) ?? [[:]], in: system) }
}

@_cdecl("IOHIDManagerCopyDevices") @implementation
public func IOHIDManagerCopyDevices(_ manager: IOHIDManager) -> Unmanaged<CFSet>? {
    withManager(manager) { $0.devices.isEmpty ? nil : owned(NSSet(array: $0.devices)) }
}

@_cdecl("IOHIDManagerRegisterDeviceMatchingCallback") @implementation
public func IOHIDManagerRegisterDeviceMatchingCallback(_ manager: IOHIDManager, _ callback: IOHIDDeviceCallback?, _ context: UnsafeMutableRawPointer?) {
    withManager(manager) { manager in
        manager.arrived = callback.map { callback in { [unowned manager] in callback(context, kernSuccess, address(manager), unsafeBitCast($0, to: IOHIDDevice.self)) } }
        manager.announce()
    }
}

@_cdecl("IOHIDManagerRegisterDeviceRemovalCallback") @implementation
public func IOHIDManagerRegisterDeviceRemovalCallback(_ manager: IOHIDManager, _ callback: IOHIDDeviceCallback?, _ context: UnsafeMutableRawPointer?) {
    withManager(manager) { manager in
        manager.gone = callback.map { callback in { [unowned manager] in callback(context, kernSuccess, address(manager), unsafeBitCast($0, to: IOHIDDevice.self)) } }
    }
}

@_cdecl("IOHIDManagerRegisterInputValueCallback") @implementation
public func IOHIDManagerRegisterInputValueCallback(_ manager: IOHIDManager, _ callback: IOHIDValueCallback?, _ context: UnsafeMutableRawPointer?) {
    withManager(manager) { manager in
        manager.valueCallback = callback.map { callback in { [unowned manager] in callback(context, kernSuccess, address(manager), unsafeBitCast($0, to: IOHIDValue.self)) } }
    }
}

/// Calls a program with a report, which it can use until it returns.
private func give(_ report: [UInt8], _ body: (UnsafeMutablePointer<UInt8>, CFIndex) -> Void) {
    var report = report
    report.withUnsafeMutableBufferPointer { body($0.baseAddress!, $0.count) }
}

@_cdecl("IOHIDManagerRegisterInputReportCallback") @implementation
public func IOHIDManagerRegisterInputReportCallback(_ manager: IOHIDManager, _ callback: IOHIDReportCallback?, _ context: UnsafeMutableRawPointer?) {
    withManager(manager) { manager in
        manager.reportCallbacks[0] = callback.map { callback in
            { device, report, _ in give(report) { callback(context, kernSuccess, address(device), inputReport, 0, $0, $1) } }
        }
    }
}

@_cdecl("IOHIDManagerRegisterInputReportWithTimeStampCallback") @implementation
public func IOHIDManagerRegisterInputReportWithTimeStampCallback(_ manager: IOHIDManager, _ callback: IOHIDReportWithTimeStampCallback, _ context: UnsafeMutableRawPointer?) {
    withManager(manager) { manager in
        manager.reportCallbacks[1] = { device, report, time in give(report) { callback(context, kernSuccess, address(device), inputReport, 0, $0, $1, time) } }
    }
}

@_cdecl("IOHIDManagerSetInputValueMatching") @implementation
public func IOHIDManagerSetInputValueMatching(_ manager: IOHIDManager, _ matching: CFDictionary?) { withManager(manager) { $0.wanted = matching.map { queries([$0]) } } }
@_cdecl("IOHIDManagerSetInputValueMatchingMultiple") @implementation
public func IOHIDManagerSetInputValueMatchingMultiple(_ manager: IOHIDManager, _ multiple: CFArray?) { withManager(manager) { $0.wanted = queries(multiple) } }

@_cdecl("IOHIDManagerSaveToPropertyDomain") @implementation
public func IOHIDManagerSaveToPropertyDomain(_ manager: IOHIDManager, _ applicationID: CFString, _ userName: CFString, _ hostName: CFString, _ options: IOOptionBits) {
    // The calibration of elements is not kept for the next time.
}
