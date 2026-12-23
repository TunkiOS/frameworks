import Foundation
import SystemConfigurationPrivate

extension StoreValue {
    init(_ object: AnyObject) {
        switch object {
        case let string as NSString: self = .string(string as String)
        case let number as NSNumber where CFGetTypeID(number) == CFNumberGetTypeID() && !CFNumberIsFloatType(number): self = .integer(number.int64Value)
        case let array as NSArray: self = .array(array.map { StoreValue($0 as AnyObject) })
        case let dictionary as NSDictionary: self = .dictionary(StoreDictionary(dictionary))
        default: self = .object(object)
        }
    }

    var object: AnyObject {
        switch self {
        case .string(let value): value as NSString
        case .integer(let value): value as NSNumber
        case .array(let value): value.map(\.object) as NSArray
        case .dictionary(let value): value.object
        case .object(let value): value
        }
    }
}

extension StoreDictionary {
    init(_ dictionary: NSDictionary) {
        self = [:]
        for (key, value) in dictionary { if let key = key as? String { self[key] = StoreValue(value as AnyObject) } }
    }
    var object: NSDictionary { mapValues(\.object) as NSDictionary }
}

/// Whether a property list could have the object.
func isPropertyList(_ object: AnyObject) -> Bool { CFPropertyListIsValid(object, .binaryFormat_v1_0) }
