import Foundation
import UIKitPrivate

/// The definition of one of the later system traits by its class name.
private func laterTrait(_ name: String) -> TraitDefinition { BuiltInTraits.definition("UITrait" + name)! }

private func integerDefault(_ name: String) -> Int {
    if case .integer(let value) = laterTrait(name).defaultValue { return value }
    return 0
}

@objc @implementation
extension __UITraitListEnvironment {
    @objc class var identifier: String { laterTrait("ListEnvironment").identifier }
    @objc class var name: String { laterTrait("ListEnvironment").name }
    @objc class var affectsColorAppearance: Bool { laterTrait("ListEnvironment").affectsColorAppearance }
    @objc class var defaultValue: Int { integerDefault("ListEnvironment") }
}

@available(iOS 26.0, macCatalyst 26.0, *)
@objc @implementation
extension __UITraitTabAccessoryEnvironment {
    @objc class var identifier: String { laterTrait("TabAccessoryEnvironment").identifier }
    @objc class var name: String { laterTrait("TabAccessoryEnvironment").name }
    @objc class var affectsColorAppearance: Bool { laterTrait("TabAccessoryEnvironment").affectsColorAppearance }
    @objc class var defaultValue: Int { integerDefault("TabAccessoryEnvironment") }
}

@available(iOS 27.2, macCatalyst 27.2, *)
@objc @implementation
extension __UITraitNavigationTitleAlignment {
    @objc class var identifier: String { laterTrait("NavigationTitleAlignment").identifier }
    @objc class var name: String { laterTrait("NavigationTitleAlignment").name }
    @objc class var affectsColorAppearance: Bool { laterTrait("NavigationTitleAlignment").affectsColorAppearance }
    @objc class var defaultValue: Int { integerDefault("NavigationTitleAlignment") }
}

enum BarTraitID {
    static let tabAccessory = "UITraitTabAccessoryEnvironment"
    static let splitLayout = "UITraitSplitViewControllerLayoutEnvironment"
    static let titleAlignment = "UITraitNavigationTitleAlignment"
}

@objc(UIBarTraits) @implementation
extension UITraitCollection {
    @available(iOS 26.0, macCatalyst 26.0, *)
    /// Where a tab accessory around the content is shown.
    @objc var tabAccessoryEnvironment: UITabAccessory.Environment {
        UITabAccessory.Environment(rawValue: record.values.integer(BarTraitID.tabAccessory)) ?? .unspecified
    }

    @available(iOS 26.0, macCatalyst 26.0, *)
    /// The split view controller layout around the content.
    @objc var splitViewControllerLayoutEnvironment: UISplitViewController.LayoutEnvironment {
        UISplitViewController.LayoutEnvironment(rawValue: record.values.integer(BarTraitID.splitLayout)) ?? .none
    }

    @available(iOS 27.2, macCatalyst 27.2, *)
    /// The alignment a navigation bar gave its title.
    @objc var navigationTitleAlignment: UINavigationItem.TitleAlignment {
        UINavigationItem.TitleAlignment(rawValue: record.values.integer(BarTraitID.titleAlignment)) ?? .automatic
    }

    @available(iOS 27.1, macCatalyst 27.1, *)
    /// No vertical bar is shown here, so the edge is unspecified.
    @objc var verticalBarEdge: UIVerticalBarEdge { .unspecified }

    @available(iOS 27.1, macCatalyst 27.1, *)
    /// The layout direction, which decides which edge is leading.
    @objc(systemTraitsAffectingVerticalBarEdge) class var __systemTraitsAffectingVerticalBarEdge: [any __UITraitDefinition.Type] {
        [__UITraitLayoutDirection.self]
    }

    /// Collections can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes each trait given a value, in the system's keys: the built-in
    /// ones as plain numbers, the others as objects.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let entries = TraitArchive.entries(of: SwiftTraits.archivable(record.values))
        for (key, value) in entries {
            let custom = !TraitArchive.builtInKeys.contains(key)
            switch value {
            case .integer(let number): custom ? coder.encode(NSNumber(value: number), forKey: key) : coder.encode(number, forKey: key)
            case .real(let number): custom ? coder.encode(NSNumber(value: number), forKey: key) : coder.encode(number, forKey: key)
            case .string(let string): coder.encode(string as NSString, forKey: key)
            }
        }
        coder.encode(TraitArchive.encodedKeys(of: entries) as NSArray, forKey: TraitArchive.encodedKeysKey)
    }

    /// Reads the traits an archive gives.
    @objc(_compatReadFromCoder:) func _compatRead(from coder: NSCoder) {
        var entries: [String: TraitArchive.Value] = [:]
        for key in TraitArchive.builtInKeys where coder.containsValue(forKey: key) {
            entries[key] = key.hasSuffix("DisplayScale") ? .real(coder.decodeDouble(forKey: key)) : .integer(coder.decodeInteger(forKey: key))
        }
        let listed = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: TraitArchive.encodedKeysKey) as? [String] ?? []
        for key in listed {
            let object = coder.decodeObject(of: [NSNumber.self, NSString.self], forKey: key)
            if let string = object as? String {
                entries[key] = .string(string)
            } else if let number = object as? NSNumber {
                entries[key] = CFNumberIsFloatType(number) ? .real(number.doubleValue) : .integer(number.intValue)
            }
        }
        record.values = SwiftTraits.adopted(TraitArchive.traits(from: entries))
    }
}
