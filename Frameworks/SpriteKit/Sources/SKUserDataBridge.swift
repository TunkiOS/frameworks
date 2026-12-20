import Foundation
import CoreFoundation
import SpriteCore
import SpriteGraph

/// Converts between `SKNode.userData` dictionaries and the engine's value tree.
enum SKUserDataBridge {
    /// The engine values for the entries of a dictionary. Entries of other classes than strings,
    /// numbers, data, colors, arrays and dictionaries, and entries with keys that are not strings, are left out.
    static func engine(from dictionary: NSDictionary) -> [String: UserDataValue] {
        var result: [String: UserDataValue] = [:]
        for (key, value) in dictionary {
            if let key = key as? String, let converted = engine(from: value, depth: 0) { result[key] = converted }
        }
        return result
    }

    private static func engine(from value: Any, depth: Int) -> UserDataValue? {
        guard depth < 32 else { return nil }
        switch value {
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return .bool(number.boolValue) }
            return .number(number.doubleValue)
        case let string as String: return .string(string)
        case let data as Data: return .data([UInt8](data))
        case let array as [Any]: return .array(array.compactMap { engine(from: $0, depth: depth + 1) })
        case let dictionary as NSDictionary:
            var result: [String: UserDataValue] = [:]
            for (key, item) in dictionary {
                if let key = key as? String, let converted = engine(from: item, depth: depth + 1) { result[key] = converted }
            }
            return .dictionary(result)
        default: return nil
        }
    }

    /// A mutable dictionary holding the engine values.
    static func dictionary(from values: [String: UserDataValue]) -> NSMutableDictionary {
        let result = NSMutableDictionary()
        for (key, value) in values { result[key] = object(from: value) }
        return result
    }

    private static func object(from value: UserDataValue) -> Any {
        switch value {
        case let .bool(flag): return NSNumber(value: flag)
        case let .number(number):
            if let whole = value.intValue { return NSNumber(value: whole) }
            return NSNumber(value: number)
        case let .string(string): return string
        case let .data(bytes): return Data(bytes)
        case let .color(color): return SKColor(engine: color)
        case let .array(items): return NSMutableArray(array: items.map { object(from: $0) })
        case let .dictionary(items): return dictionary(from: items)
        }
    }
}
