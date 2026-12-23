import Foundation

/// A value of the dynamic store or of preferences.
@frozen public indirect enum StoreValue: Equatable {
    case string(String), integer(Int64), array([StoreValue]), dictionary([String: StoreValue])
    /// Anything else, such as a date or data, which is only passed on.
    case object(AnyObject)

    public static func == (one: StoreValue, other: StoreValue) -> Bool {
        switch (one, other) {
        case (.string(let one), .string(let other)): one == other
        case (.integer(let one), .integer(let other)): one == other
        case (.array(let one), .array(let other)): one == other
        case (.dictionary(let one), .dictionary(let other)): one == other
        case (.object(let one), .object(let other)): one === other || (one as? NSObject)?.isEqual(other) == true
        default: false
        }
    }

    public var string: String? { if case .string(let value) = self { value } else { nil } }
    public var integer: Int64? { if case .integer(let value) = self { value } else { nil } }
    public var array: [StoreValue]? { if case .array(let value) = self { value } else { nil } }
    public var dictionary: [String: StoreValue]? { if case .dictionary(let value) = self { value } else { nil } }

    public static func strings(_ values: [String]) -> StoreValue { .array(values.map(StoreValue.string)) }
    public static func integers(_ values: [Int]) -> StoreValue { .array(values.map { .integer(Int64($0)) }) }
}

public typealias StoreDictionary = [String: StoreValue]
