import Foundation
import UIKitPrivate

// Traits a program defines in Swift. They have no Objective-C class, so a
// collection keeps their values under a key made from the type's name, with
// numbers as numbers and anything else in a box.

/// A Swift trait value that is not a number, kept in a collection's values.
struct SwiftTraitBox: Hashable {
    let value: Any

    /// Equal when the values are of one Equatable type and equal; a value of
    /// a type that is not Equatable equals nothing.
    static func == (lhs: SwiftTraitBox, rhs: SwiftTraitBox) -> Bool { equal(lhs.value, rhs.value) ?? false }

    func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(type(of: value))) }

    /// Whether two values are equal, or nil when the first is not Equatable.
    static func equal(_ lhs: Any, _ rhs: Any) -> Bool? {
        guard let lhs = lhs as? any Equatable else { return nil }
        return same(lhs, rhs)
    }

    private static func same<E: Equatable>(_ lhs: E, _ rhs: Any) -> Bool { (rhs as? E) == lhs }

    /// How a collection's description shows the value.
    ///
    /// QUIRK: the system shows a boxed value wrapped in `Optional(…)`, a string
    /// bare and anything else with its module (`Optional(x)`,
    /// `Optional(App.Point(x: 5))`); observed by printing collections on Mac
    /// Catalyst 27.0, pinned by runTraitCollectionOverlayTests.
    var spelled: String {
        guard let unwrapped = Self.unwrapped(value) else { return "nil" }
        let inner = unwrapped is String || unwrapped is NSObject ? String(describing: unwrapped) : String(reflecting: unwrapped)
        return "Optional(\(inner))"
    }

    /// The value inside however many optionals hold it; nil when one of them is empty.
    private static func unwrapped(_ value: Any) -> Any? {
        let mirror = Mirror(reflecting: value)
        guard mirror.displayStyle == .optional else { return value }
        guard let inner = mirror.children.first?.value else { return nil }
        return unwrapped(inner)
    }
}

/// The traits programs define in Swift, by the key their values are kept under.
enum SwiftTraits {
    static let prefix = "_UIKitSwiftTrait."

    nonisolated(unsafe) private static var names: [String: String] = [:]
    nonisolated(unsafe) private static var types: [String: Any.Type] = [:]

    /// The key of a trait type, remembering its name and type.
    static func key(for type: Any.Type, name: String) -> String {
        let key = prefix + String(reflecting: type)
        if names[key] == nil {
            names[key] = name
            types[key] = type
        }
        return key
    }

    /// The trait type of a key, if it is one of these.
    static func type(_ key: String) -> Any.Type? { types[key] }

    /// The `Name = value` pairs of the Swift traits among the values, sorted by name.
    static func describe(_ traits: TraitValues) -> String {
        traits.values.compactMap { key, value -> String? in
            guard let name = names[key] else { return nil }
            return "\(name) = \(spell(value))"
        }.sorted().joined(separator: ", ")
    }

    private static func spell(_ value: TraitValue) -> String {
        switch value {
        case .integer(let number): return String(number)
        case .float(let number): return number == number.rounded() && abs(number) < 1e15 ? String(Int(number)) : String(number)
        case .object(let object): return (object?.base as? SwiftTraitBox)?.spelled ?? "nil"
        }
    }
}

extension TraitEditor {
    /// Sets or, with nil, takes out the value of a Swift trait.
    func setSwiftTrait(_ value: TraitValue?, _ key: String) {
        values[key] = value
        changed?()
    }
}
