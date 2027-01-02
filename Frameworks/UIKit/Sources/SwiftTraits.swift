import Foundation
import ObjectiveC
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
    nonisolated(unsafe) private static var identifiers: [String: String] = [:]
    nonisolated(unsafe) private static var keysByIdentifier: [String: String] = [:]
    nonisolated(unsafe) private static var markers: [String: AnyClass] = [:]

    nonisolated(unsafe) private static var colorKeys: Set<String> = []

    /// The key of a trait type, remembering its name, type and identifier, and whether colors depend on it.
    static func key(for type: Any.Type, name: String, identifier: String? = nil, affectsColor: Bool = false) -> String {
        let key = prefix + String(reflecting: type)
        if affectsColor { colorKeys.insert(key) }
        if names[key] == nil {
            names[key] = name
            types[key] = type
        }
        if let identifier, identifiers[key] == nil {
            identifiers[key] = identifier
            keysByIdentifier[identifier] = key
        }
        return key
    }

    /// Whether the trait type of a key says that colors depend on it.
    static func affectsColor(_ key: String) -> Bool { colorKeys.contains(key) }

    /// The identifier a trait's key was given, which archives name the trait by.
    static func identifier(_ key: String) -> String? { identifiers[key] }

    /// An Objective-C class standing for a Swift trait where the Objective-C
    /// interface takes trait classes: it answers `+identifier` with the
    /// trait's key, so that registrations watch the key. One class is made for
    /// each key, and kept.
    static func marker(for key: String) -> AnyClass {
        if let made = markers[key] { return made }
        let name = "_UIKitSwiftTraitMarker\(markers.count)"
        let made: AnyClass = objc_allocateClassPair(NSObject.self, name, 0) ?? NSObject.self
        if made !== NSObject.self, let meta = object_getClass(made) {
            let answer: @convention(block) (AnyObject) -> NSString = { _ in key as NSString }
            class_addMethod(meta, NSSelectorFromString("identifier"), imp_implementationWithBlock(answer), "@@:")
            if let definition = objc_getProtocol("UITraitDefinition") { class_addProtocol(made, definition) }
            objc_registerClassPair(made)
        }
        markers[key] = made
        return made
    }

    /// The values as an archive keeps them: each Swift trait under its
    /// identifier, with a boxed value taken out of its box. A value an archive
    /// cannot hold is left for the archive to drop.
    static func archivable(_ traits: TraitValues) -> TraitValues {
        var result = TraitValues()
        for (key, value) in traits.values {
            guard key.hasPrefix(prefix) else { result[key] = value; continue }
            guard let identifier = identifiers[key] else { continue }
            if case .object(let object) = value, let box = object?.base as? SwiftTraitBox {
                guard let plain = box.value as? AnyHashable else { continue }
                result[identifier] = .object(plain)
            } else {
                result[identifier] = value
            }
        }
        return result
    }

    /// Values read from an archive with the Swift traits this process knows
    /// moved back under their keys, a value that is not a number boxed as
    /// Swift traits keep it.
    static func adopted(_ traits: TraitValues) -> TraitValues {
        var result = TraitValues()
        for (key, value) in traits.values {
            if let swiftKey = keysByIdentifier[key] { result[swiftKey] = swiftValue(value) } else { result[key] = value }
        }
        return result
    }

    /// The value of a Swift trait read from an archive before the trait was known, kept under its identifier.
    static func archived(_ key: String, in traits: TraitValues) -> TraitValue? {
        guard let identifier = identifiers[key], let value = traits[identifier] else { return nil }
        return swiftValue(value)
    }

    private static func swiftValue(_ value: TraitValue) -> TraitValue {
        if case .object(let object) = value, let base = object?.base, !(base is SwiftTraitBox) {
            return .object(SwiftTraitBox(value: base))
        }
        return value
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
    ///
    /// QUIRK: overrides keep a Swift trait set to its default: the environment then shows the default
    /// whatever its container gives, and its collection does not list the trait; observed by overriding a
    /// program's trait in a view and its subview on Mac Catalyst 27.0, pinned by runProgramTraitTests.
    func setSwiftTrait(_ value: TraitValue?, _ key: String) {
        values[key] = value
        if let overrides = self as? TraitOverrides {
            if value == nil { overrides.defaulted.insert(key) } else { overrides.defaulted.remove(key) }
        }
        changed?()
    }

    /// Ends the override of a Swift trait.
    func removeSwiftTrait(_ key: String) {
        values[key] = nil
        (self as? TraitOverrides)?.defaulted.remove(key)
        changed?()
    }
}
