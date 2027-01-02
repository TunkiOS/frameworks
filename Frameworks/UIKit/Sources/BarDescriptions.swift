import Foundation
import CoreGraphics
import UIKitPrivate

// What bars, their items and their appearances print for themselves.
//
// QUIRK: none of this is documented. The words, their order and which of them are left out were observed on Mac Catalyst 27.0 by
// reading `description` of bars, items and appearances with one value changed at a time, and are pinned by
// runBarDescriptionTests.

/// An object's address as the system writes it.
private func address(_ object: AnyObject) -> String { "0x\(String(addressNumber(object), radix: 16))" }

/// An object's class and address before its values.
private func heading(_ object: AnyObject) -> String { briefly(object) }

/// A name and the address of an object, for one that is there.
private func named(_ name: String, _ object: AnyObject?) -> String? { object.map { "\(name)=\(address($0))" } }

/// Whether an offset moves anything. Offsets cannot be compared themselves where this is built without the Swift overlay.
private func isMoved(_ offset: UIOffset) -> Bool { offset.horizontal != 0 || offset.vertical != 0 }

/// A distance in braces.
private func braced(_ offset: UIOffset) -> String {
    "{\(String(format: "%.17g", Double(offset.horizontal))), \(String(format: "%.17g", Double(offset.vertical)))}"
}

// MARK: Bars

extension UIView {
    /// What a bar adds after its brackets: its appearances, by address.
    ///
    /// A toolbar always lists its standard appearance. The other bars do once the appearance was asked for or any was set.
    @nonobjc var barValues: String? {
        let parts: [String?]
        switch self {
        case let bar as UINavigationBar:
            let isSet = bar.standardSet || bar.standardAsked || bar.compact != nil || bar.scrollEdge != nil || bar.compactScrollEdge != nil
            // A bar of a program's own has no content scrolling under it to follow.
            let isOwned = bar.delegate is UINavigationController
            parts = [named("delegate", bar.delegate), isSet ? named("standardAppearance", bar.standard) : nil, named("scrollEdgeAppearance", bar.scrollEdge),
                     named("compactAppearance", bar.compact), named("compactScrollEdgeAppearance", bar.compactScrollEdge), isOwned ? nil : "no-scroll-edge-support"]
        case let bar as UIToolbar:
            parts = [named("standardAppearance", bar.standard), named("compactAppearance", bar.compact), named("scrollEdgeAppearance", bar.scrollEdge),
                     named("compactScrollEdgeAppearance", bar.compactScrollEdge)]
        case let bar as UITabBar:
            parts = [bar.standardSet || bar.standardAsked || bar.scrollEdge != nil ? named("standardAppearance", bar.standard) : nil, named("scrollEdgeAppearance", bar.scrollEdge)]
        default: return nil
        }
        let words = parts.compactMap { $0 }
        return words.isEmpty ? "" : " " + words.joined(separator: " ")
    }
}

// MARK: Items

extension UIBarItem {
    /// The item's line: a system item by its name, a view by its address, and any other by its title or else its image.
    @objc(_compatDescription) private func compatDescription() -> String {
        var parts: [String?] = [heading(self)]
        switch self {
        case let item as UIBarButtonItem:
            if let action = item.primaryAction {
                parts.append("primaryAction=\(action.description)")
            } else if let action = item.action {
                parts.append("target=\(item.target.map(address) ?? "0x0") action=\(NSStringFromSelector(action))")
            }
            // A menu beside an action waits for a long press.
            if let menu = item.menu { parts.append("\(item.primaryAction == nil && item.action == nil ? "menuOnTouchDown" : "menuOnLongPress") menu=\(address(menu))") }
            if let view = item.customView {
                parts.append(named("view", view))
            } else if let system = item.systemItem {
                parts.append("systemItem=\(Self.name(ofSystemItem: system))")
                if system == UIBarButtonItem.SystemItem.fixedSpace.rawValue { parts.append(String(format: "width=%f", Double(item.width))) }
            } else {
                if let image = item.image { parts.append("image=\(image.description)") } else { parts.append(item.title.map { "title='\($0)'" }) }
                if item.width != 0 { parts.append(String(format: "width=%f", Double(item.width))) }
            }
        case let item as UITabBarItem:
            // A system item has its name alone, also once it was given another title.
            if let number = item.systemNumber {
                let names = ["More", "Favorites", "Featured", "TopRated", "Recents", "Contacts", "History", "Bookmarks", "Search", "Downloads", "MostRecent", "MostViewed"]
                parts.append("systemItem=\(names.indices.contains(number) ? names[number] : "\(number)")")
            } else {
                parts.append(item.title.map { "title='\($0)'" })
                parts.append(item.image.map { "image=\($0.description)" })
            }
            parts += [named("standardAppearance", item.standard), named("scrollEdgeAppearance", item.scrollEdge), item.isEnabled ? nil : "disabled"]
        default: break
        }
        return parts.compactMap { $0 }.joined(separator: " ")
    }

    /// The names of the system's bar button items, by number; the number itself for one without a name.
    @nonobjc private static func name(ofSystemItem number: Int) -> String {
        let names = ["Done", "Cancel", "Edit", "Save", "Add", "FlexibleSpace", "FixedSpace", "Compose", "Reply", "Action", "Organize", "Bookmarks", "Search",
                     "Refresh", "Stop", "Camera", "Trash", "Play", "Pause", "Rewind", "Forward", "Undo", "Redo", "23", "Close", "WritingTools"]
        return names.indices.contains(number) ? names[number] : "\(number)"
    }
}

extension UINavigationItem {
    /// The item's line: its texts in quotes, its style, then whatever it has or was told, other objects by address.
    @objc(_compatDescription) private func compatDescription() -> String {
        func quoted(_ name: String, _ text: String?) -> String? { text.map { "\(name)='\($0)'" } }
        func list(_ name: String, _ items: [AnyObject]?) -> String? { items.flatMap { $0.isEmpty ? nil : named(name, $0 as NSArray) } }
        var under: String?
        if #available(iOS 26.0, macCatalyst 26.0, *) { under = subtitle }
        var parts: [String?] = [heading(self), quoted("title", title), quoted("subtitle", under), named("titleView", titleView), quoted("prompt", prompt)]
        parts.append("style=\(style == .editor ? "editor" : style == .browser ? "browser" : "navigator")")
        parts += [named("backBarButtonItem", backBarButtonItem), backBarButtonItem == nil ? quoted("backButtonTitle", backButtonTitle) : nil, named("backAction", backAction), hidesBackButton ? "hidesBackButton" : nil]
        // An item of its own says more than a title or a mode.
        switch backBarButtonItem == nil ? backButtonDisplayMode : .default {
        case .generic: parts.append("backButtonDisplayMode=generic")
        case .minimal: parts.append("backButtonDisplayMode=minimal")
        default: break
        }
        parts += [titleMenuProvider.map { "titleMenuProvider=\(address($0 as AnyObject))" }, named("documentProperties", documentProperties),
                  quoted("customizationIdentifier", customizationIdentifier), list("leftBarButtonItems", leftBarButtonItems), list("leadingItemGroups", leadingItemGroups),
                  leftItemsSupplementBackButton ? "leftItemsSupplementBackButton" : nil, list("centerItemGroups", centerItemGroups),
                  list("rightBarButtonItems", rightBarButtonItems), list("trailingItemGroups", trailingItemGroups), named("additionalOverflowItems", additionalOverflowItems)]
        switch largeTitleDisplayMode {
        case .always: parts.append("largeTitleDisplayMode=always")
        case .never: parts.append("largeTitleDisplayMode=never")
        case .automatic: break
        default: parts.append("largeTitleDisplayMode=inline")
        }
        if let searchController {
            parts += [named("searchController", searchController), hidesSearchBarWhenScrolling ? "SearchBarHidesWhenScrolling-default" : "SearchBarPinnedWhenScrolling-explicit"]
            switch preferredSearchBarPlacement {
            case .stacked: parts.append("preferredSearchBarPlacement=stacked")
            case .inline: parts.append("preferredSearchBarPlacement=integrated")
            default: break
            }
        }
        parts += [named("standardAppearance", appearances.standard), named("scrollEdgeAppearance", appearances.scrollEdge),
                  named("compactAppearance", appearances.compact), named("compactScrollEdgeAppearance", appearances.compactScrollEdge)]
        return parts.compactMap { $0 }.joined(separator: " ")
    }
}

extension UIBarButtonItemGroup {
    /// The group's line, its items under it in braces.
    @objc(_compatDescription) private func compatDescription() -> String {
        let place: String?
        switch customization {
        case .fixed: place = nil
        case .movable: place = "movable"
        case .optional: place = "optional default"
        case .leftOut: place = "optional"
        }
        var parts: [String?] = [heading(self), hiddenValue ? "hidden" : nil, customizationIdentifier.map { "customizationIdentifier='\($0)'" }, place, alwaysAvailable ? "alwaysAvailable" : nil,
                                representativeItem.map { "representativeItem=\($0.description)" }]
        if !items.isEmpty { parts.append("barButtonItems={\n" + items.map { "\t\($0.description)\n" }.joined() + "}") }
        parts.append(menuRepresentation.map { "menuRepresentation=\($0.description)" })
        return parts.compactMap { $0 }.joined(separator: " ")
    }
}

// MARK: Appearances

/// The words an appearance has for the attributes of a text.
private enum AttributesText {
    /// The attributes by name in the order of their names, or a word for the ones there were at first.
    static func line(_ attributes: [NSAttributedString.Key: Any], default standard: [NSAttributedString.Key: Any], adding added: [NSAttributedString.Key: Any] = [:]) -> String {
        if NSDictionary(dictionary: attributes).isEqual(to: standard) { return "default" }
        let shown = added.merging(attributes) { $1 }
        return "{" + shown.sorted { $0.key.rawValue < $1.key.rawValue }.map { key, value in
            let text = (value as AnyObject).description ?? ""
            return "(\(key.rawValue)=\(value is UIFont ? "\"\(text)\"" : text))"
        }.joined(separator: ", ") + "}"
    }
}

extension UIBarButtonItemAppearance {
    /// The look of each state after the style, with what differs from the one it began with.
    @nonobjc final func stateLook(named style: String, details: String = "") -> String {
        let fresh = UIBarButtonItemAppearance(style: UIBarButtonItem.Style(rawValue: itemStyle) ?? .plain)
        let all = [("normal", normal, fresh.normal), ("highlighted", highlighted, fresh.highlighted), ("disabled", disabled, fresh.disabled), ("focused", focused, fresh.focused)]
        return "baseStyle=\(style)\(details) " + all.map { name, state, first in
            var parts = ["titleTextAttributes=\(AttributesText.line(state.titleTextAttributes, default: first.titleTextAttributes))"]
            if isMoved(state.titlePositionAdjustment) { parts.append("titlePositionAdjustment=\(braced(state.titlePositionAdjustment))") }
            if let image = state.backgroundImage { parts.append("backgroundImage=\(image.description)") }
            if state.backgroundImage != nil, isMoved(state.backgroundImagePositionAdjustment) { parts.append("backgroundImagePositionAdjustment=\(braced(state.backgroundImagePositionAdjustment))") }
            return "\(name)=(\(parts.joined(separator: ", ")))"
        }.joined(separator: " ")
    }

    @nonobjc final var styleName: String { itemStyle > 1 ? "prominent" : "plain" }

    /// The look's line.
    @objc(_compatDescription) private func compatDescription() -> String { "\(heading(self)) \(stateLook(named: styleName))" }
}

extension UITabBarItemAppearance {
    /// The look of each state after the style.
    @nonobjc final var stateLook: String {
        let style = UITabBarItemAppearance.Style(rawValue: itemStyle) ?? .stacked, fresh = UITabBarItemAppearance(style: style)
        let all = [("normal", normal, fresh.normal), ("selected", selected, fresh.selected), ("disabled", disabled, fresh.disabled), ("focused", focused, fresh.focused)]
        return "baseStyle=\(style == .inline ? "inline" : style == .compactInline ? "compactInline" : "stacked") " + all.map { name, state, first in
            var parts = ["titleTextAttributes=\(AttributesText.line(state.titleTextAttributes, default: first.titleTextAttributes))"]
            if isMoved(state.titlePositionAdjustment) { parts.append("titlePositionAdjustment=\(braced(state.titlePositionAdjustment))") }
            parts.append("iconColor=\(state.iconColor?.description ?? "(null)")")
            if isMoved(state.badgePositionAdjustment) { parts.append("badgePositionAdjustment=\(braced(state.badgePositionAdjustment))") }
            // The red every badge begins with goes unsaid.
            parts.append("badgeBackgroundColor=\(state.badgeBackgroundColor.flatMap { $0 == first.badgeBackgroundColor ? nil : $0.description } ?? "(null)")")
            parts.append("badgeTextAttributes=\(AttributesText.line(state.badgeTextAttributes, default: first.badgeTextAttributes))")
            if isMoved(state.badgeTitlePositionAdjustment) { parts.append("badgeTitlePositionAdjustment=\(braced(state.badgeTitlePositionAdjustment))") }
            return "\(name)=(\(parts.joined(separator: ", ")))"
        }.joined(separator: " ")
    }

    /// The look's line.
    @objc(_compatDescription) private func compatDescription() -> String { "\(heading(self)) \(stateLook)" }
}

extension UIBarAppearance {
    /// A line for each part of the look: the background, then what the kind of bar has.
    @objc(_compatDescription) private func compatDescription() -> String {
        var lines = [heading(self)]
        if #available(iOS 27.0, macCatalyst 27.0, *), overrideUserInterfaceStyle != .unspecified { lines.append("Override User Interface Style: \(overrideUserInterfaceStyle == .dark ? "Dark" : "Light")") }
        func image(_ name: String, _ image: UIImage?) -> String? { image.flatMap { $0.size == .zero ? nil : "\(name)=\($0.description)" } }
        let picture = image("image", backgroundImage)
        let background = [backgroundEffect.map { "effect=(\($0.description))" }, backgroundColor.map { "color=\($0.description)" }, picture,
                          picture != nil && backgroundImageContentMode != .scaleToFill ? "contentMode=\(backgroundImageContentMode.rawValue)" : nil,
                          backgroundVisibility == BarItemArchive.visibility(of: .transparent) ? "visibility=hidden" : backgroundVisibility == BarItemArchive.visibility(of: .opaque) ? "visibility=visible" : nil,
                          shadowColor.map { "shadowColor=\($0.description)" }, image("shadowImage", shadowImage)]
        lines.append("Background(\(address(extras))): " + background.compactMap { $0 }.joined(separator: " "))
        func buttons(_ title: String, _ look: UIBarButtonItemAppearance) -> String { "\(title) BarButtonItems(\(address(look))): \(look.stateLook(named: look.styleName))" }
        let fresh = BarAppearanceExtras()
        switch self {
        case is UINavigationBarAppearance:
            func words(_ attributes: [NSAttributedString.Key: Any], _ standard: [NSAttributedString.Key: Any]) -> String {
                AttributesText.line(attributes, default: standard, adding: standard.merging([.foregroundColor: UIColor.label]) { $1 })
            }
            let moved = !isMoved(extras.titleOffset) ? "" : " titlePositionAdjustment=\(braced(extras.titleOffset))"
            lines.append("Title(\(address(extras))): titleTextAttributes=\(words(extras.titleAttributes, fresh.titleAttributes))\(moved) "
                + "largeTitleTextAttributes=\(words(extras.largeTitleAttributes, fresh.largeTitleAttributes))")
            lines += [buttons("Plain", extras.button), buttons("Prominent", extras.prominent)]
            let chevron = " backIndicator=\(image("", extras.backIndicator)?.dropFirst() ?? "default") mask=\(image("", extras.backIndicatorMask)?.dropFirst() ?? "default")"
            lines.append("Back Buttons(\(address(extras.back))): \(extras.back.stateLook(named: "backButton", details: chevron)) basedOn=\(address(extras.button))")
        case is UIToolbarAppearance:
            lines += [buttons("Plain", extras.button), buttons("Prominent", extras.prominent)]
        case is UITabBarAppearance:
            for (name, look) in [("Stacked", extras.stacked), ("Inline", extras.inline), ("CompactInline", extras.compactInline)] { lines.append("\(name)ItemAppearance(\(address(look))): \(look.stateLook)") }
            let positioning = extras.positioning == .fill ? "fill" : extras.positioning == .centered ? "centered" : "automatic"
            lines.append("ItemLayout(\(address(extras))): " + ["positioning=\(positioning)", extras.selectionTint.map { "selectionIndicatorTintColor=\($0.description)" },
                                                               image("selectionIndicatorImage", extras.selectionImage),
                                                               extras.itemWidth != 0 ? String(format: "itemWidth=%f", Double(extras.itemWidth)) : nil,
                                                               extras.itemSpacing != 0 ? String(format: "itemSpacing=%f", Double(extras.itemSpacing)) : nil].compactMap { $0 }.joined(separator: " "))
        default: break
        }
        return lines.joined(separator: "\n\t")
    }
}
