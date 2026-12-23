import Foundation
import IOKitPrivate

/// A control, or a collection of them, as a program has it.
final class HIDElementObject: HIDObject {
    override class var type: CFTypeID { HIDType.element }
    let model: HIDElement
    fileprivate(set) weak var device: HIDDevice?
    fileprivate(set) weak var parent: HIDElementObject?
    fileprivate(set) var children: NSArray?
    fileprivate var properties: [String: AnyObject] = [:]
    fileprivate let attached = NSMutableArray()

    init(_ model: HIDElement) { self.model = model }

    /// The objects for an element and all below it, by their cookies.
    static func family(of model: HIDElement, device: HIDDevice) -> [HIDElementObject] {
        let element = HIDElementObject(model)
        element.device = device
        let branches = model.children.map { family(of: $0, device: device) }
        for branch in branches { branch[0].parent = element }
        if !branches.isEmpty { element.children = branches.map { $0[0] } as NSArray }
        return [element] + branches.flatMap { $0 }
    }

    fileprivate func set(_ key: String, _ value: AnyObject) {
        properties[key] = value
        guard let number = (value as? NSNumber)?.intValue else { return }
        switch key {
        case "CalibrationMin": model.calibration.minimum = number
        case "CalibrationMax": model.calibration.maximum = number
        case "CalibrationSaturationMin": model.calibration.saturationMinimum = number
        case "CalibrationSaturationMax": model.calibration.saturationMaximum = number
        case "CalibrationDeadZoneMin": model.calibration.deadZoneMinimum = number
        case "CalibrationDeadZoneMax": model.calibration.deadZoneMaximum = number
        case "CalibrationGranularity": model.calibration.granularity = (value as! NSNumber).doubleValue
        default: break
        }
    }
}

private func element(_ reference: IOHIDElement) -> HIDElementObject { object(reference) }
private func model(_ reference: IOHIDElement) -> HIDElement { element(reference).model }

@_cdecl("IOHIDElementGetTypeID") @implementation
public func IOHIDElementGetTypeID() -> CFTypeID { HIDType.element }

// QUIRK: the dictionary has no effect, even with the keys that the elements of a device are described with. Observed on macOS 27.0;
// Tests/main.m pins it.
@_cdecl("IOHIDElementCreateWithDictionary") @implementation
public func IOHIDElementCreateWithDictionary(_ allocator: CFAllocator?, _ dictionary: CFDictionary) -> Unmanaged<IOHIDElement> { owned(HIDElementObject(.empty)) }

// An element that a program has made has no device, though the header doesn't say so.
@_cdecl("IOHIDElementGetDevice")
public func elementDevice(_ element: IOHIDElement) -> Unmanaged<IOHIDDevice>? { IOKit.element(element).device.map { borrowed($0) } }

@_cdecl("IOHIDElementGetParent") @implementation
public func IOHIDElementGetParent(_ element: IOHIDElement) -> Unmanaged<IOHIDElement>? { IOKit.element(element).parent.map { borrowed($0) } }

@_cdecl("IOHIDElementGetChildren") @implementation
public func IOHIDElementGetChildren(_ element: IOHIDElement) -> Unmanaged<CFArray>? { IOKit.element(element).children.map { borrowed($0) } }

@_cdecl("IOHIDElementAttach") @implementation
public func IOHIDElementAttach(_ element: IOHIDElement, _ toAttach: IOHIDElement) {
    // Either is attached to the other.
    System.use { _ in
        for (one, other) in [(element, toAttach), (toAttach, element)] where !IOKit.element(one).attached.contains(other) { IOKit.element(one).attached.add(other) }
    }
}

@_cdecl("IOHIDElementDetach") @implementation
public func IOHIDElementDetach(_ element: IOHIDElement, _ toDetach: IOHIDElement) {
    System.use { _ in
        IOKit.element(element).attached.remove(toDetach)
        IOKit.element(toDetach).attached.remove(element)
    }
}

// QUIRK: an element that has others attached is among them itself. Observed on macOS 27.0; Tests/main.m pins it.
@_cdecl("IOHIDElementCopyAttached") @implementation
public func IOHIDElementCopyAttached(_ element: IOHIDElement) -> Unmanaged<CFArray>? {
    System.use { _ in
        let attached = IOKit.element(element).attached
        return attached.count == 0 ? nil : owned(([element] + (attached as [AnyObject])) as NSArray)
    }
}

@_cdecl("IOHIDElementGetCookie") @implementation
public func IOHIDElementGetCookie(_ element: IOHIDElement) -> IOHIDElementCookie { model(element).cookie }

@_cdecl("IOHIDElementGetType") @implementation
public func IOHIDElementGetType(_ element: IOHIDElement) -> IOHIDElementType { IOHIDElementType(rawValue: model(element).kind?.rawValue ?? 0) }

@_cdecl("IOHIDElementGetCollectionType") @implementation
public func IOHIDElementGetCollectionType(_ element: IOHIDElement) -> IOHIDElementCollectionType {
    // The only collections are applications.
    IOHIDElementCollectionType(rawValue: model(element).kind == .collection ? 1 : 0)
}

@_cdecl("IOHIDElementGetUsagePage") @implementation
public func IOHIDElementGetUsagePage(_ element: IOHIDElement) -> UInt32 { model(element).usagePage }
@_cdecl("IOHIDElementGetUsage") @implementation
public func IOHIDElementGetUsage(_ element: IOHIDElement) -> UInt32 { model(element).usage }

// Every control here is a variable of its own, with an absolute value, that goes back to where it was.
@_cdecl("IOHIDElementIsVirtual") @implementation
public func IOHIDElementIsVirtual(_ element: IOHIDElement) -> Bool { false }
@_cdecl("IOHIDElementIsRelative") @implementation
public func IOHIDElementIsRelative(_ element: IOHIDElement) -> Bool { false }
@_cdecl("IOHIDElementIsWrapping") @implementation
public func IOHIDElementIsWrapping(_ element: IOHIDElement) -> Bool { false }
// QUIRK: a collection counts as an array. Observed on macOS 27.0; Tests/main.m pins it with an element that no device has.
@_cdecl("IOHIDElementIsArray") @implementation
public func IOHIDElementIsArray(_ element: IOHIDElement) -> Bool { [nil, .collection].contains(model(element).kind) }
@_cdecl("IOHIDElementIsNonLinear") @implementation
public func IOHIDElementIsNonLinear(_ element: IOHIDElement) -> Bool { false }
@_cdecl("IOHIDElementHasPreferredState") @implementation
public func IOHIDElementHasPreferredState(_ element: IOHIDElement) -> Bool { true }
@_cdecl("IOHIDElementHasNullState") @implementation
public func IOHIDElementHasNullState(_ element: IOHIDElement) -> Bool { false }

// No element has a name, though the header doesn't say that there may be none.
@_cdecl("IOHIDElementGetName")
public func elementName(_ element: IOHIDElement) -> Unmanaged<CFString>? { nil }

@_cdecl("IOHIDElementGetReportID") @implementation
public func IOHIDElementGetReportID(_ element: IOHIDElement) -> UInt32 { 0 }
@_cdecl("IOHIDElementGetReportSize") @implementation
public func IOHIDElementGetReportSize(_ element: IOHIDElement) -> UInt32 { model(element).size }
@_cdecl("IOHIDElementGetReportCount") @implementation
public func IOHIDElementGetReportCount(_ element: IOHIDElement) -> UInt32 { model(element).kind == nil ? 0 : 1 }
@_cdecl("IOHIDElementGetUnit") @implementation
public func IOHIDElementGetUnit(_ element: IOHIDElement) -> UInt32 { 0 }
@_cdecl("IOHIDElementGetUnitExponent") @implementation
public func IOHIDElementGetUnitExponent(_ element: IOHIDElement) -> UInt32 { 0 }
@_cdecl("IOHIDElementGetLogicalMin") @implementation
public func IOHIDElementGetLogicalMin(_ element: IOHIDElement) -> CFIndex { model(element).minimum }
@_cdecl("IOHIDElementGetLogicalMax") @implementation
public func IOHIDElementGetLogicalMax(_ element: IOHIDElement) -> CFIndex { model(element).maximum }
@_cdecl("IOHIDElementGetPhysicalMin") @implementation
public func IOHIDElementGetPhysicalMin(_ element: IOHIDElement) -> CFIndex { model(element).minimum }
@_cdecl("IOHIDElementGetPhysicalMax") @implementation
public func IOHIDElementGetPhysicalMax(_ element: IOHIDElement) -> CFIndex { model(element).maximum }

@_cdecl("IOHIDElementGetProperty") @implementation
public func IOHIDElementGetProperty(_ element: IOHIDElement, _ key: CFString) -> Unmanaged<CFTypeRef>? {
    System.use { _ in IOKit.element(element).properties[key as String].map { borrowed($0) } }
}

@_cdecl("IOHIDElementSetProperty") @implementation
public func IOHIDElementSetProperty(_ element: IOHIDElement, _ key: CFString, _ property: CFTypeRef) -> Bool {
    System.use { _ in IOKit.element(element).set(key as String, property) }
    return true
}

// MARK: Values

/// What an element was at some moment.
final class HIDValueObject: HIDObject {
    override class var type: CFTypeID { HIDType.value }
    let element: HIDElementObject, reading: HIDReading
    /// The bytes, where a program can have a pointer to them.
    let bytes: UnsafeMutablePointer<UInt8>

    init(_ reading: HIDReading, of element: HIDElementObject) {
        (self.element, self.reading) = (element, reading)
        bytes = .allocate(capacity: max(1, reading.bytes.count))
        bytes.initialize(from: reading.bytes, count: reading.bytes.count)
    }
    deinit { bytes.deallocate() }
}

private func value(_ reference: IOHIDValue) -> HIDValueObject { object(reference) }

@_cdecl("IOHIDValueGetTypeID") @implementation
public func IOHIDValueGetTypeID() -> CFTypeID { HIDType.value }

@_cdecl("IOHIDValueCreateWithIntegerValue") @implementation
public func IOHIDValueCreateWithIntegerValue(_ allocator: CFAllocator?, _ element: IOHIDElement, _ timeStamp: UInt64, _ value: CFIndex) -> Unmanaged<IOHIDValue> {
    owned(HIDValueObject(HIDReading(value, of: model(element), at: timeStamp), of: IOKit.element(element)))
}

@_cdecl("IOHIDValueCreateWithBytes") @implementation
public func IOHIDValueCreateWithBytes(_ allocator: CFAllocator?, _ element: IOHIDElement, _ timeStamp: UInt64, _ bytes: UnsafePointer<UInt8>, _ length: CFIndex) -> Unmanaged<IOHIDValue>? {
    guard length > 0, let reading = HIDReading(Array(UnsafeBufferPointer(start: bytes, count: length)), of: model(element), at: timeStamp) else { return nil }
    return owned(HIDValueObject(reading, of: IOKit.element(element)))
}

@_cdecl("IOHIDValueCreateWithBytesNoCopy") @implementation
public func IOHIDValueCreateWithBytesNoCopy(_ allocator: CFAllocator?, _ element: IOHIDElement, _ timeStamp: UInt64, _ bytes: UnsafePointer<UInt8>, _ length: CFIndex) -> Unmanaged<IOHIDValue>? {
    // A copy does no harm, as a value doesn't change.
    IOHIDValueCreateWithBytes(allocator, element, timeStamp, bytes, length)
}

@_cdecl("IOHIDValueGetElement") @implementation
public func IOHIDValueGetElement(_ value: IOHIDValue) -> Unmanaged<IOHIDElement> { borrowed(IOKit.value(value).element) }
@_cdecl("IOHIDValueGetTimeStamp") @implementation
public func IOHIDValueGetTimeStamp(_ value: IOHIDValue) -> UInt64 { IOKit.value(value).reading.timeStamp }
@_cdecl("IOHIDValueGetLength") @implementation
public func IOHIDValueGetLength(_ value: IOHIDValue) -> CFIndex { IOKit.value(value).reading.bytes.count }
@_cdecl("IOHIDValueGetBytePtr") @implementation
public func IOHIDValueGetBytePtr(_ value: IOHIDValue) -> UnsafePointer<UInt8> { UnsafePointer(IOKit.value(value).bytes) }
@_cdecl("IOHIDValueGetIntegerValue") @implementation
public func IOHIDValueGetIntegerValue(_ value: IOHIDValue) -> CFIndex { IOKit.value(value).reading.integer }

@_cdecl("IOHIDValueGetScaledValue") @implementation
public func IOHIDValueGetScaledValue(_ value: IOHIDValue, _ type: IOHIDValueScaleType) -> double_t {
    let (reading, element) = (IOKit.value(value).reading, IOKit.value(value).element.model)
    switch type {
    case 0: return reading.calibrated(of: element)
    // No element has an exponent for its unit.
    case 1, 2: return reading.physical(of: element)
    default: return Double(reading.integer)
    }
}
