import Foundation
import UIKitPrivate

private typealias Keys = ItemAppearanceArchive
private typealias Attributes = [NSAttributedString.Key: Any]

/// Writes text attributes as the system does: on an attributed string of one space.
private func encodeAttributes(_ attributes: Attributes, _ coder: NSCoder, _ key: String) {
    coder.encode(NSAttributedString(string: Keys.attributeCarrier, attributes: attributes), forKey: key)
}

/// Reads text attributes laid over the style's.
///
/// QUIRK: attributes read back keep the style's own (its font) under the
/// archived ones; observed by archiving and reading on Mac Catalyst 27.0,
/// pinned by `testItemAppearanceArchiving`.
private func decodeAttributes(_ coder: NSCoder, _ key: String, over base: Attributes) -> Attributes? {
    guard let string = coder.decodeObject(of: NSAttributedString.self, forKey: key), string.length > 0 else { return nil }
    return base.merging(string.attributes(at: 0, effectiveRange: nil)) { $1 }
}

private func same(_ first: Attributes, _ second: Attributes) -> Bool {
    NSDictionary(dictionary: first).isEqual(to: second)
}

private func differs(_ first: UIOffset, _ second: UIOffset) -> Bool {
    first.horizontal != second.horizontal || first.vertical != second.vertical
}

private func decodeStyle(_ coder: NSCoder) -> Int {
    for key in Keys.styleKeys where coder.containsValue(forKey: key) { return coder.decodeInteger(forKey: key) }
    return 0
}


@objc(UIBarItemAppearanceCoding) @implementation
extension UIBarButtonItemAppearance {
    /// Appearances can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the style, then each value that differs from the style's.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let base = UIBarButtonItemAppearance(style: UIBarButtonItem.Style(rawValue: itemStyle) ?? .plain)
        var changed = false
        for (state, mine, theirs) in states(of: self, base) {
            if !same(mine.titleTextAttributes, theirs.titleTextAttributes) {
                encodeAttributes(mine.titleTextAttributes, coder, Keys.key(state: state, field: .titleTextAttributes)); changed = true
            }
            if differs(mine.titlePositionAdjustment, theirs.titlePositionAdjustment) {
                coder.encode(mine.titlePositionAdjustment, forKey: Keys.key(state: state, field: .titlePosition)); changed = true
            }
            if let image = mine.backgroundImage {
                coder.encode(image, forKey: Keys.key(state: state, field: .backgroundImage)); changed = true
            }
            if differs(mine.backgroundImagePositionAdjustment, theirs.backgroundImagePositionAdjustment) {
                coder.encode(mine.backgroundImagePositionAdjustment, forKey: Keys.key(state: state, field: .backgroundImagePosition)); changed = true
            }
        }
        coder.encode(itemStyle, forKey: Keys.styleKey(customized: changed))
    }
}

@objc(UIBarItemAppearanceCoding) @implementation
extension UITabBarItemAppearance {
    /// Appearances can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the style, then each value that differs from the style's.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let base = UITabBarItemAppearance(style: UITabBarItemAppearance.Style(rawValue: itemStyle) ?? .stacked)
        var changed = false
        for (state, mine, theirs) in states(of: self, base) {
            if !same(mine.titleTextAttributes, theirs.titleTextAttributes) {
                encodeAttributes(mine.titleTextAttributes, coder, Keys.key(state: state, field: .titleTextAttributes)); changed = true
            }
            if differs(mine.titlePositionAdjustment, theirs.titlePositionAdjustment) {
                coder.encode(mine.titlePositionAdjustment, forKey: Keys.key(state: state, field: .titlePosition)); changed = true
            }
            if let color = mine.iconColor {
                coder.encode(color, forKey: Keys.key(state: state, field: .iconColor)); changed = true
            }
            if differs(mine.badgePositionAdjustment, theirs.badgePositionAdjustment) {
                coder.encode(mine.badgePositionAdjustment, forKey: Keys.key(state: state, field: .badgePosition)); changed = true
            }
            if let color = mine.badgeBackgroundColor, !color.isEqual(theirs.badgeBackgroundColor) {
                coder.encode(color, forKey: Keys.key(state: state, field: .badgeBackgroundColor)); changed = true
            }
            if !same(mine.badgeTextAttributes, theirs.badgeTextAttributes) {
                encodeAttributes(mine.badgeTextAttributes, coder, Keys.key(state: state, field: .badgeTextAttributes)); changed = true
            }
            if differs(mine.badgeTitlePositionAdjustment, theirs.badgeTitlePositionAdjustment) {
                coder.encode(mine.badgeTitlePositionAdjustment, forKey: Keys.key(state: state, field: .badgeTitlePosition)); changed = true
            }
        }
        coder.encode(itemStyle, forKey: Keys.styleKey(customized: changed))
    }
}

private func states(of appearance: UIBarButtonItemAppearance, _ base: UIBarButtonItemAppearance)
    -> [(ItemAppearanceArchive.State, UIBarButtonItemStateAppearance, UIBarButtonItemStateAppearance)] {
    [(.normal, appearance.normal, base.normal), (.highlighted, appearance.highlighted, base.highlighted),
     (.disabled, appearance.disabled, base.disabled), (.focused, appearance.focused, base.focused)]
}

private func states(of appearance: UITabBarItemAppearance, _ base: UITabBarItemAppearance)
    -> [(ItemAppearanceArchive.State, UITabBarItemStateAppearance, UITabBarItemStateAppearance)] {
    [(.normal, appearance.normal, base.normal), (.selected, appearance.selected, base.selected),
     (.disabled, appearance.disabled, base.disabled), (.focused, appearance.focused, base.focused)]
}

extension UIBarButtonItemAppearance {
    /// Configures the archived style, then lays the archived values over it.
    @nonobjc final func readArchive(_ coder: NSCoder) {
        configureWithDefault(for: UIBarButtonItem.Style(rawValue: decodeStyle(coder)) ?? .plain)
        for (state, mine, _) in states(of: self, self) {
            let key = { (field: ItemAppearanceArchive.Field) in Keys.key(state: state, field: field) }
            if let attributes = decodeAttributes(coder, key(.titleTextAttributes), over: mine.titleTextAttributes) { mine.titleTextAttributes = attributes }
            if coder.containsValue(forKey: key(.titlePosition)) { mine.titlePositionAdjustment = coder.decodeUIOffset(forKey: key(.titlePosition)) }
            if let image = coder.decodeObject(of: UIImage.self, forKey: key(.backgroundImage)) { mine.backgroundImage = image }
            if coder.containsValue(forKey: key(.backgroundImagePosition)) {
                mine.backgroundImagePositionAdjustment = coder.decodeUIOffset(forKey: key(.backgroundImagePosition))
            }
        }
    }
}

extension UITabBarItemAppearance {
    /// Configures the archived style, then lays the archived values over it.
    @nonobjc final func readArchive(_ coder: NSCoder) {
        configureWithDefault(for: UITabBarItemAppearance.Style(rawValue: decodeStyle(coder)) ?? .stacked)
        for (state, mine, _) in states(of: self, self) {
            let key = { (field: ItemAppearanceArchive.Field) in Keys.key(state: state, field: field) }
            if let attributes = decodeAttributes(coder, key(.titleTextAttributes), over: mine.titleTextAttributes) { mine.titleTextAttributes = attributes }
            if coder.containsValue(forKey: key(.titlePosition)) { mine.titlePositionAdjustment = coder.decodeUIOffset(forKey: key(.titlePosition)) }
            if let color = coder.decodeObject(of: UIColor.self, forKey: key(.iconColor)) { mine.iconColor = color }
            if coder.containsValue(forKey: key(.badgePosition)) { mine.badgePositionAdjustment = coder.decodeUIOffset(forKey: key(.badgePosition)) }
            if let color = coder.decodeObject(of: UIColor.self, forKey: key(.badgeBackgroundColor)) { mine.badgeBackgroundColor = color }
            if let attributes = decodeAttributes(coder, key(.badgeTextAttributes), over: mine.badgeTextAttributes) { mine.badgeTextAttributes = attributes }
            if coder.containsValue(forKey: key(.badgeTitlePosition)) {
                mine.badgeTitlePositionAdjustment = coder.decodeUIOffset(forKey: key(.badgeTitlePosition))
            }
        }
    }
}
