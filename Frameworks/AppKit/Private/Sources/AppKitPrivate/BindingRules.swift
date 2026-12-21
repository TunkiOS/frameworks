import Foundation

/// The rules bindings follow that need no objects: how a binding's name
/// reads, how several bindings of one kind combine, how a display pattern is
/// filled in, and the options a binding reports.
public enum BindingRules {
    /// The binding's name without the number that marks the second and later
    /// bindings of a kind: "enabled2" is another condition of "enabled".
    public static func kind(of name: String) -> String {
        var trimmed = Substring(name)
        while let last = trimmed.last, last.isNumber { trimmed.removeLast() }
        return String(trimmed)
    }

    /// The number after the kind in a binding's name, empty for the first.
    public static func number(of name: String) -> String {
        String(name.dropFirst(kind(of: name).count))
    }

    /// The selector name of the setter for a key: "enabled" is "setEnabled:".
    public static func setterName(for key: String) -> String {
        "set" + key.prefix(1).uppercased() + key.dropFirst() + ":"
    }

    /// The kinds whose bindings are joined into one condition.
    public static let conditionKinds: Set<String> = ["enabled", "hidden", "editable"]

    /// The kinds that fill a display pattern.
    public static let patternKinds: Set<String> = ["displayPatternValue", "displayPatternTitle"]

    /// The kinds that choose an item of a pop-up button, a matrix or a tab view.
    public static let choiceKinds: Set<String> = ["selectedIndex", "selectedTag", "selectedObject", "selectedValue",
                                                  "selectedIdentifier", "selectedLabel"]

    /// The condition several bindings of a kind make: enabled and editable
    /// hold when all their conditions hold, hidden when any does.
    public static func combine(_ conditions: [Bool], kind: String) -> Bool {
        kind == "hidden" ? conditions.contains(true) : !conditions.contains(false)
    }

    /// A display pattern such as "%{value1}@ of %{value2}@" with each bound
    /// value in its place. `values` maps a binding's number ("" for the first,
    /// "2" for the second) to its text; a placeholder no binding fills stays
    /// as it is written.
    public static func fill(pattern: String, key: String, values: [String: String]) -> String {
        var text = pattern
        // The longest numbers first, so that "value1" does not take part of "value10".
        for (number, shown) in values.sorted(by: { $0.key.count > $1.key.count }) {
            text = text.replacingOccurrences(of: "%{\(key)\(number)}@", with: shown)
        }
        return text
    }

    /// The key a display pattern's placeholders use for a kind.
    public static func patternKey(forKind kind: String) -> String {
        kind == "displayPatternTitle" ? "title" : "value"
    }

    /// The parts of a key path around its "arrangedObjects" key: the path to
    /// the controller and the key of each arranged object, or nil without one.
    public static func splitArranged(_ keyPath: String) -> (controller: String, row: String)? {
        let keys = keyPath.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        guard let position = keys.firstIndex(of: "arrangedObjects") else { return nil }
        return (keys[..<position].joined(separator: "."), keys[(position + 1)...].joined(separator: "."))
    }

    /// The key path after "selection.", when the path reads a controller's
    /// selection.
    public static func selectionKey(of keyPath: String) -> String? {
        keyPath.hasPrefix("selection.") ? String(keyPath.dropFirst("selection.".count)) : nil
    }

    /// The placeholders every binding reports in its information, before its
    /// own options: each one unset.
    ///
    /// QUIRK: -infoForBinding: on an object of a class without bindings of its
    /// own lists these seven options, each NSNull, with the options given;
    /// observed on macOS 27.0.1 with NSObject subclasses, pinned by BindingTests.
    public static let defaultOptionNames = [
        "NSMultipleValuesPlaceholder", "NSNoSelectionPlaceholder", "NSNotApplicablePlaceholder", "NSNullPlaceholder",
        "NSRaisesForNotApplicableKeys", "NSValueTransformer", "NSValueTransformerName",
    ]

    /// The options a text field's value binding reports beyond the common
    /// ones, with their values; nil stands for NSNull.
    ///
    /// QUIRK: a text field's value binding reports these, the placeholders
    /// with English text; observed on macOS 27.0.1 with -infoForBinding: on
    /// NSTextField, pinned by BindingTests.
    public static let textValueOptions: [(String, OptionValue)] = [
        ("NSAllowsEditingMultipleValuesSelection", .flag(true)),
        ("NSAlwaysPresentsApplicationModalAlerts", .flag(false)),
        ("NSConditionallySetsEditable", .flag(true)),
        ("NSConditionallySetsEnabled", .flag(false)),
        ("NSConditionallySetsHidden", .flag(false)),
        ("NSContinuouslyUpdatesValue", .flag(false)),
        ("NSMultipleValuesPlaceholder", .text("Multiple Values")),
        ("NSNoSelectionPlaceholder", .text("No Selection")),
        ("NSNotApplicablePlaceholder", .text("Not Applicable")),
        ("NSNullPlaceholder", .none),
        ("NSRaisesForNotApplicableKeys", .flag(true)),
        ("NSValidatesImmediately", .flag(false)),
        ("NSValueTransformer", .none),
        ("NSValueTransformerName", .none),
    ]

    /// The default value of a binding option.
    public enum OptionValue: Equatable {
        /// No value (NSNull).
        case none
        /// A Boolean.
        case flag(Bool)
        /// A string.
        case text(String)
    }

    /// The bindings an object of a class exposes, by the name of the class,
    /// before any the app exposes; a class has its superclasses' too.
    ///
    /// QUIRK: NSObject exposes none, a text field and a button the names
    /// listed for their classes and their superclasses'; observed on macOS
    /// 27.0.1 with -exposedBindings, pinned by BindingTests.
    public static let exposedByClass: [String: [String]] = [
        "NSView": ["hidden", "toolTip"],
        "NSControl": ["enabled", "font", "fontName", "fontSize", "fontBold", "fontItalic", "fontFamilyName"],
        "NSTextField": ["value", "editable", "textColor", "alignment", "displayPatternValue1"],
        "NSButton": ["title", "alternateTitle", "image", "alternateImage", "argument", "target"],
    ]

    /// The class name of the values a binding takes, for an exposed binding.
    public static func valueClassName(forBinding name: String, textual: Bool) -> String? {
        switch kind(of: name) {
        case "enabled", "hidden", "editable", "fontBold", "fontItalic", "fontSize", "alignment", "selectedIndex", "selectedTag":
            return "NSNumber"
        case "value":
            return textual ? "NSString" : "NSNumber"
        case "title", "alternateTitle", "toolTip", "fontName", "fontFamilyName", "displayPatternValue":
            return "NSString"
        case "font": return "NSFont"
        case "textColor": return "NSColor"
        case "image", "alternateImage": return "NSImage"
        default: return nil
        }
    }
}
