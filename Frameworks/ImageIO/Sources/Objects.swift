import CoreGraphics
import Foundation
import ImageIOPrivate

// The references that the C functions give out are Objective-C objects of classes here, which Core Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// Makes a Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

/// An object that the caller releases.
func owned(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passRetained) }

/// How objects here are shown: the name of their type and their address.
func describe(_ object: AnyObject, _ type: String, _ rest: String = "") -> String {
    "<\(type) 0x" + String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16) + ">" + rest
}

extension PropertyValue {
    /// A value of Foundation's; nil for objects that properties don't have.
    init?(_ object: Any) {
        switch object {
        case let text as NSString: self = .text(text as String)
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() { self = .flag(number.boolValue) }
            else if CFNumberIsFloatType(number) { self = .real(number.doubleValue) } else { self = .integer(number.intValue) }
        case let data as NSData: self = .bytes([UInt8](data as Data))
        case let list as NSArray: self = .list(list.compactMap { PropertyValue($0) })
        case let table as NSDictionary:
            var values: [String: PropertyValue] = [:]
            for (key, value) in table { if let key = key as? String { values[key] = PropertyValue(value) } }
            self = .table(values)
        default: return nil
        }
    }

    /// The value as one of Foundation's.
    var object: Any {
        switch self {
        case .integer(let value): return NSNumber(value: value)
        case .real(let value): return NSNumber(value: value)
        case .flag(let value): return NSNumber(value: value)
        case .text(let text): return text as NSString
        case .bytes(let bytes): return Data(bytes) as NSData
        case .list(let values): return values.map(\.object) as NSArray
        case .table(let values): return values.mapValues(\.object) as NSDictionary
        }
    }
}

/// Changes what is said of an image as a dictionary of a program's says; its nulls take away.
func change(_ output: inout ImageOutput, _ dictionary: NSDictionary?) {
    for (key, value) in dictionary ?? [:] {
        guard let key = key as? String else { continue }
        if value is NSNull {
            if key.hasPrefix("{") { output.remove(group: key) } else { output.set(nil, for: key) }
        } else if let inner = value as? NSDictionary, key.hasPrefix("{") {
            for (name, value) in inner { if let name = name as? String { output.set(PropertyValue(value), for: name, in: key) } }
        } else if let value = PropertyValue(value) { output.set(value, for: key) }
    }
}

/// The properties in a dictionary of a program's.
func groups(_ dictionary: NSDictionary?) -> PropertyGroups {
    var groups: PropertyGroups = [:]
    for (key, value) in dictionary ?? [:] {
        guard let key = key as? String, let value = PropertyValue(value) else { continue }
        if key.hasPrefix("{"), case .table(let values) = value { groups[key] = values } else { groups["", default: [:]][key] = value }
    }
    return groups
}

/// Properties as a dictionary.
func dictionary(_ groups: PropertyGroups) -> NSMutableDictionary {
    let result = NSMutableDictionary()
    for (name, values) in groups {
        if name.isEmpty { for (key, value) in values { result[key] = value.object } } else { result[name] = PropertyValue.table(values).object }
    }
    return result
}

extension NSDictionary {
    /// Whether an option is there and true.
    func isOn(_ key: String) -> Bool { (self[key] as? NSNumber)?.boolValue ?? false }
    func number(_ key: String) -> Double? { (self[key] as? NSNumber)?.doubleValue }
}
