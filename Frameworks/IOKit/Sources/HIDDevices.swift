import Foundation
import IOKitPrivate

/// An input device as a program has it. A program can have several for one service, each open or closed for itself.
final class HIDDevice: HIDObject, ServiceWatcher {
    override class var type: CFTypeID { HIDType.device }
    let entry: RegistryEntry, service: io_service_t
    private(set) var elements: [HIDElementObject] = []
    let delivery = Delivery()
    /// The manager that found the device, which calls the program for it where the device doesn't say.
    weak var manager: HIDManager?

    private(set) var openings = 0
    private(set) var values: [HIDValueObject] = []
    private var report: [UInt8] = []
    fileprivate var overrides: [String: AnyObject] = [:]
    /// The elements whose values the program wants, or nil for all.
    fileprivate var wanted: [[String: RegistryValue]]?
    var removed: (() -> Void)?
    fileprivate var valueCallback: ((HIDValueObject) -> Void)?
    var reportCallbacks: [Int: ([UInt8], UInt64) -> Void] = [:]
    private struct Weak { weak var queue: HIDQueue? }
    private var queues: [Weak] = []

    /// Nil if the service is no input device.
    init?(service: io_service_t, in system: System) {
        guard let entry = system.entry(service), entry.conforms(to: "IOHIDDevice"), entry.isRegistered else { return nil }
        self.entry = entry
        self.service = service
        super.init()
        _ = system.names.retain(service)
        elements = HIDElementObject.family(of: GamepadLayout.makeElements(), device: self)
        system.watch(self)
        Gamepads.connect(self)
    }
    deinit { IOObjectRelease(service) }

    func open() { openings += 1 }
    /// False if it wasn't open.
    func close() -> Bool {
        guard openings > 0 else { return false }
        openings -= 1
        return true
    }

    func add(_ queue: HIDQueue) { queues.append(Weak(queue: queue)) }
    func setQueues(started: Bool) { for queue in queues { queue.queue?.values.isStarted = started } }
    /// Calls the program for this device.
    func perform(_ body: @escaping () -> Void) { (delivery.isReady ? delivery : manager?.delivery)?.perform(body) }

    func property(_ key: String) -> AnyObject? { overrides[key] ?? entry.properties[key]?.object }

    func elements(matching query: [String: RegistryValue]) -> [HIDElementObject] { elements.filter { $0.model.matches(query) } }

    /// Takes in what the controls are now, and tells whoever listens of those that have changed.
    func read(from state: GamepadState, at time: UInt64) {
        let numbers = GamepadLayout.values(of: state), old = values
        report = GamepadLayout.report(of: numbers)
        // The first element is the collection.
        let controls = elements.dropFirst()
        values = zip(controls, numbers).enumerated().map { index, pair in
            if old.indices.contains(index), old[index].reading.integer == pair.1 { return old[index] }
            return HIDValueObject(HIDReading(pair.1, of: pair.0.model, at: time), of: pair.0)
        }
        guard !old.isEmpty, openings > 0 else { return }
        for (new, old) in zip(values, old) where new !== old {
            if let valueCallback, wanted?.contains(where: new.element.model.matches) ?? true { perform { valueCallback(new) } }
            manager?.receive(new)
            for queue in queues { queue.queue?.receive(new) }
        }
        let report = report
        for callback in reportCallbacks.values { perform { callback(report, time) } }
        manager?.receive(report, at: time, from: self)
    }

    func value(of element: HIDElementObject) -> HIDValueObject? { values.first { $0.element === element } }
    var currentReport: [UInt8] { report }

    func serviceCame(_ entry: RegistryEntry, in system: System) {}
    func serviceGoes(_ entry: RegistryEntry, in system: System) { if entry === self.entry, let removed { perform(removed) } }
}

private func device(_ reference: IOHIDDevice) -> HIDDevice { object(reference) }
private func address(_ object: AnyObject) -> UnsafeMutableRawPointer { Unmanaged.passUnretained(object).toOpaque() }

/// The matching dictionaries of an array, or of a single dictionary.
func queries(_ list: [CFDictionary?]) -> [[String: RegistryValue]] { list.map { $0.map { [String: RegistryValue]($0 as NSDictionary) } ?? [:] } }
func queries(_ list: CFArray?) -> [[String: RegistryValue]]? { (list as NSArray?).map { $0.compactMap { $0 as? NSDictionary }.map { [String: RegistryValue]($0) } } }

/// Copies a report into the program's buffer and says how much of it fits.
func fill(_ buffer: UnsafeMutablePointer<UInt8>, _ length: CFIndex, with report: [UInt8]) -> CFIndex {
    let count = min(max(0, length), report.count)
    buffer.update(from: report, count: count)
    return count
}
let inputReport = IOHIDReportType(rawValue: 0)

@_cdecl("IOHIDDeviceGetTypeID") @implementation
public func IOHIDDeviceGetTypeID() -> CFTypeID { HIDType.device }

@_cdecl("IOHIDDeviceCreate") @implementation
public func IOHIDDeviceCreate(_ allocator: CFAllocator?, _ service: io_service_t) -> Unmanaged<IOHIDDevice>? {
    System.use { system in HIDDevice(service: service, in: system).map { owned($0) } }
}

@_cdecl("IOHIDDeviceGetService") @implementation
public func IOHIDDeviceGetService(_ device: IOHIDDevice) -> io_service_t { IOKit.device(device).service }

@_cdecl("IOHIDDeviceOpen") @implementation
public func IOHIDDeviceOpen(_ device: IOHIDDevice, _ options: IOOptionBits) -> IOReturn {
    System.use { _ in
        guard IOKit.device(device).entry.isRegistered else { return noDevice }
        IOKit.device(device).open()
        return kernSuccess
    }
}

@_cdecl("IOHIDDeviceClose") @implementation
public func IOHIDDeviceClose(_ device: IOHIDDevice, _ options: IOOptionBits) -> IOReturn { System.use { _ in IOKit.device(device).close() ? kernSuccess : notOpen } }

@_cdecl("IOHIDDeviceConformsTo") @implementation
public func IOHIDDeviceConformsTo(_ device: IOHIDDevice, _ usagePage: UInt32, _ usage: UInt32) -> Bool {
    System.use { _ in HIDDeviceQuery.device(IOKit.device(device).entry.properties, hasUsage: usage, page: usagePage) }
}

@_cdecl("IOHIDDeviceGetProperty") @implementation
public func IOHIDDeviceGetProperty(_ device: IOHIDDevice, _ key: CFString) -> Unmanaged<CFTypeRef>? {
    System.use { _ in
        let device = IOKit.device(device)
        guard let value = device.property(key as String) else { return nil }
        // The caller doesn't release it, so the device keeps it.
        device.overrides[key as String] = value
        return borrowed(value)
    }
}

@_cdecl("IOHIDDeviceSetProperty") @implementation
public func IOHIDDeviceSetProperty(_ device: IOHIDDevice, _ key: CFString, _ property: CFTypeRef) -> Bool {
    System.use { _ in IOKit.device(device).overrides[key as String] = property }
    return true
}

@_cdecl("IOHIDDeviceCopyMatchingElements") @implementation
public func IOHIDDeviceCopyMatchingElements(_ device: IOHIDDevice, _ matching: CFDictionary?, _ options: IOOptionBits) -> Unmanaged<CFArray>? {
    let found = IOKit.device(device).elements(matching: queries([matching])[0])
    return found.isEmpty ? nil : owned(found as NSArray)
}

// MARK: Where the program is called

@_cdecl("IOHIDDeviceScheduleWithRunLoop") @implementation
public func IOHIDDeviceScheduleWithRunLoop(_ device: IOHIDDevice, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {
    System.use { _ in IOKit.device(device).delivery.schedule(runLoop, runLoopMode) }
}
@_cdecl("IOHIDDeviceUnscheduleFromRunLoop") @implementation
public func IOHIDDeviceUnscheduleFromRunLoop(_ device: IOHIDDevice, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {
    System.use { _ in IOKit.device(device).delivery.unschedule(runLoop, runLoopMode) }
}
@_cdecl("IOHIDDeviceSetDispatchQueue") @implementation
public func IOHIDDeviceSetDispatchQueue(_ device: IOHIDDevice, _ queue: dispatch_queue_t) { System.use { _ in IOKit.device(device).delivery.use(queue) } }
@_cdecl("IOHIDDeviceSetCancelHandler") @implementation
public func IOHIDDeviceSetCancelHandler(_ device: IOHIDDevice, _ handler: @escaping () -> Void) { System.use { _ in IOKit.device(device).delivery.onCancel(handler) } }
@_cdecl("IOHIDDeviceActivate") @implementation
public func IOHIDDeviceActivate(_ device: IOHIDDevice) { System.use { _ in IOKit.device(device).delivery.activate() } }
@_cdecl("IOHIDDeviceCancel") @implementation
public func IOHIDDeviceCancel(_ device: IOHIDDevice) { System.use { _ in IOKit.device(device).delivery.cancel() } }

// MARK: What the program is called for

@_cdecl("IOHIDDeviceRegisterRemovalCallback") @implementation
public func IOHIDDeviceRegisterRemovalCallback(_ device: IOHIDDevice, _ callback: IOHIDCallback?, _ context: UnsafeMutableRawPointer?) {
    System.use { _ in
        let device = IOKit.device(device)
        device.removed = callback.map { callback in { [unowned device] in callback(context, kernSuccess, address(device)) } }
    }
}

@_cdecl("IOHIDDeviceRegisterInputValueCallback") @implementation
public func IOHIDDeviceRegisterInputValueCallback(_ device: IOHIDDevice, _ callback: IOHIDValueCallback?, _ context: UnsafeMutableRawPointer?) {
    System.use { _ in
        let device = IOKit.device(device)
        device.valueCallback = callback.map { callback in { [unowned device] in callback(context, kernSuccess, address(device), unsafeBitCast($0, to: IOHIDValue.self)) } }
    }
}

@_cdecl("IOHIDDeviceRegisterInputReportCallback") @implementation
public func IOHIDDeviceRegisterInputReportCallback(_ device: IOHIDDevice, _ report: UnsafeMutablePointer<UInt8>, _ reportLength: CFIndex,
                                                   _ callback: IOHIDReportCallback?, _ context: UnsafeMutableRawPointer?) {
    System.use { _ in
        let device = IOKit.device(device)
        device.reportCallbacks[0] = callback.map { callback in
            { [unowned device] bytes, _ in callback(context, kernSuccess, address(device), inputReport, 0, report, fill(report, reportLength, with: bytes)) }
        }
    }
}

@_cdecl("IOHIDDeviceRegisterInputReportWithTimeStampCallback") @implementation
public func IOHIDDeviceRegisterInputReportWithTimeStampCallback(_ device: IOHIDDevice, _ report: UnsafeMutablePointer<UInt8>, _ reportLength: CFIndex,
                                                                _ callback: IOHIDReportWithTimeStampCallback?, _ context: UnsafeMutableRawPointer?) {
    System.use { _ in
        let device = IOKit.device(device)
        device.reportCallbacks[1] = callback.map { callback in
            { [unowned device] bytes, time in callback(context, kernSuccess, address(device), inputReport, 0, report, fill(report, reportLength, with: bytes), time) }
        }
    }
}

@_cdecl("IOHIDDeviceSetInputValueMatching") @implementation
public func IOHIDDeviceSetInputValueMatching(_ device: IOHIDDevice, _ matching: CFDictionary?) {
    System.use { _ in IOKit.device(device).wanted = matching.map { queries([$0]) } }
}
@_cdecl("IOHIDDeviceSetInputValueMatchingMultiple") @implementation
public func IOHIDDeviceSetInputValueMatchingMultiple(_ device: IOHIDDevice, _ multiple: CFArray?) { System.use { _ in IOKit.device(device).wanted = queries(multiple) } }

// MARK: Values and reports

/// Does something with a device that has to be open for it.
private func withOpen(_ reference: IOHIDDevice, _ body: (HIDDevice) -> IOReturn) -> IOReturn {
    System.use { _ in device(reference).openings > 0 ? body(device(reference)) : notOpen }
}

@_cdecl("IOHIDDeviceGetValue") @implementation
public func IOHIDDeviceGetValue(_ device: IOHIDDevice, _ element: IOHIDElement, _ pValue: UnsafeMutablePointer<Unmanaged<IOHIDValue>>) -> IOReturn {
    withOpen(device) { device in
        guard let value = device.value(of: object(element)) else { return badArgument }
        pValue.initialize(to: borrowed(value))
        return kernSuccess
    }
}

@_cdecl("IOHIDDeviceGetValueWithOptions") @implementation
public func IOHIDDeviceGetValueWithOptions(_ device: IOHIDDevice, _ element: IOHIDElement, _ pValue: UnsafeMutablePointer<Unmanaged<IOHIDValue>>, _ options: UInt32) -> IOReturn {
    // The options are about asking the device, whose values are always the latest here.
    IOHIDDeviceGetValue(device, element, pValue)
}

@_cdecl("IOHIDDeviceGetValueWithCallback") @implementation
public func IOHIDDeviceGetValueWithCallback(_ device: IOHIDDevice, _ element: IOHIDElement, _ pValue: UnsafeMutablePointer<Unmanaged<IOHIDValue>>, _ timeout: CFTimeInterval,
                                            _ callback: IOHIDValueCallback?, _ context: UnsafeMutableRawPointer?) -> IOReturn {
    let result = IOHIDDeviceGetValue(device, element, pValue)
    guard result == kernSuccess, let callback else { return result }
    let (device, value) = (IOKit.device(device), pValue.pointee.takeUnretainedValue())
    System.use { _ in device.perform { callback(context, kernSuccess, address(device), value) } }
    return result
}

/// The values of several elements, by the elements.
private func values(_ device: IOHIDDevice, _ elements: CFArray, _ result: inout NSDictionary) -> IOReturn {
    withOpen(device) { device in
        // An ordinary dictionary would copy the elements, which are the keys.
        var keys = kCFTypeDictionaryKeyCallBacks, values = kCFTypeDictionaryValueCallBacks
        let dictionary = CFDictionaryCreateMutable(nil, 0, &keys, &values)!
        for element in elements as [AnyObject] {
            if let value = device.value(of: object(element)) { CFDictionarySetValue(dictionary, address(element), address(value)) }
        }
        result = dictionary
        return kernSuccess
    }
}

@_cdecl("IOHIDDeviceCopyValueMultiple") @implementation
public func IOHIDDeviceCopyValueMultiple(_ device: IOHIDDevice, _ elements: CFArray, _ pMultiple: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?) -> IOReturn {
    var found = NSDictionary()
    let result = values(device, elements, &found)
    if result == kernSuccess { pMultiple?.initialize(to: owned(found)) }
    return result
}

@_cdecl("IOHIDDeviceCopyValueMultipleWithCallback") @implementation
public func IOHIDDeviceCopyValueMultipleWithCallback(_ device: IOHIDDevice, _ elements: CFArray, _ pMultiple: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?,
                                                     _ timeout: CFTimeInterval, _ callback: IOHIDValueMultipleCallback?, _ context: UnsafeMutableRawPointer?) -> IOReturn {
    var found = NSDictionary()
    let result = values(device, elements, &found)
    guard result == kernSuccess else { return result }
    pMultiple?.initialize(to: owned(found))
    let (device, dictionary) = (IOKit.device(device), found as CFDictionary)
    if let callback { System.use { _ in device.perform { callback(context, kernSuccess, address(device), dictionary) } } }
    return result
}

// No device here takes values or reports.
@_cdecl("IOHIDDeviceSetValue") @implementation
public func IOHIDDeviceSetValue(_ device: IOHIDDevice, _ element: IOHIDElement, _ value: IOHIDValue) -> IOReturn { withOpen(device) { _ in unsupported } }
@_cdecl("IOHIDDeviceSetValueMultiple") @implementation
public func IOHIDDeviceSetValueMultiple(_ device: IOHIDDevice, _ multiple: CFDictionary) -> IOReturn { withOpen(device) { _ in unsupported } }
@_cdecl("IOHIDDeviceSetValueWithCallback") @implementation
public func IOHIDDeviceSetValueWithCallback(_ device: IOHIDDevice, _ element: IOHIDElement, _ value: IOHIDValue, _ timeout: CFTimeInterval, _ callback: IOHIDValueCallback?,
                                            _ context: UnsafeMutableRawPointer?) -> IOReturn { withOpen(device) { _ in unsupported } }
@_cdecl("IOHIDDeviceSetValueMultipleWithCallback") @implementation
public func IOHIDDeviceSetValueMultipleWithCallback(_ device: IOHIDDevice, _ multiple: CFDictionary, _ timeout: CFTimeInterval, _ callback: IOHIDValueMultipleCallback?,
                                                    _ context: UnsafeMutableRawPointer?) -> IOReturn { withOpen(device) { _ in unsupported } }
@_cdecl("IOHIDDeviceSetReport") @implementation
public func IOHIDDeviceSetReport(_ device: IOHIDDevice, _ reportType: IOHIDReportType, _ reportID: CFIndex, _ report: UnsafePointer<UInt8>, _ reportLength: CFIndex) -> IOReturn {
    withOpen(device) { _ in unsupported }
}
@_cdecl("IOHIDDeviceSetReportWithCallback") @implementation
public func IOHIDDeviceSetReportWithCallback(_ device: IOHIDDevice, _ reportType: IOHIDReportType, _ reportID: CFIndex, _ report: UnsafePointer<UInt8>, _ reportLength: CFIndex,
                                             _ timeout: CFTimeInterval, _ callback: IOHIDReportCallback?, _ context: UnsafeMutableRawPointer?) -> IOReturn {
    withOpen(device) { _ in unsupported }
}

@_cdecl("IOHIDDeviceGetReport") @implementation
public func IOHIDDeviceGetReport(_ device: IOHIDDevice, _ reportType: IOHIDReportType, _ reportID: CFIndex, _ report: UnsafeMutablePointer<UInt8>,
                                 _ pReportLength: UnsafeMutablePointer<CFIndex>) -> IOReturn {
    withOpen(device) { device in
        // There is one report, with what the controls are.
        guard reportType == inputReport, reportID == 0 else { return unsupported }
        pReportLength.pointee = fill(report, pReportLength.pointee, with: device.currentReport)
        return kernSuccess
    }
}

@_cdecl("IOHIDDeviceGetReportWithCallback") @implementation
public func IOHIDDeviceGetReportWithCallback(_ device: IOHIDDevice, _ reportType: IOHIDReportType, _ reportID: CFIndex, _ report: UnsafeMutablePointer<UInt8>,
                                             _ pReportLength: UnsafeMutablePointer<CFIndex>, _ timeout: CFTimeInterval, _ callback: IOHIDReportCallback,
                                             _ context: UnsafeMutableRawPointer) -> IOReturn {
    let result = IOHIDDeviceGetReport(device, reportType, reportID, report, pReportLength)
    let (device, length) = (IOKit.device(device), pReportLength.pointee)
    if result == kernSuccess { System.use { _ in device.perform { callback(context, kernSuccess, address(device), reportType, UInt32(reportID), report, length) } } }
    return result
}
