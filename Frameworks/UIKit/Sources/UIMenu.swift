import Foundation
import UIKitPrivate

@objc @implementation
extension UIMenu {
    @nonobjc final let menuRecord = MenuRecord()

    /// Makes a menu from its values; a nil identifier is generated. A
    /// single-selection menu leaves on only the first of its children that
    /// is on.
    @objc(initWithCompatTitle:image:identifier:options:children:)
    init(_compatTitle title: String, image: UIImage?, identifier: UIMenu.Identifier?, options: UIMenu.Options, children: [UIMenuElement]) {
        super.init()
        elementRecord.title = title
        elementRecord.image = image
        menuRecord.identifier = identifier?.rawValue ?? MenuValues.generatedMenuIdentifier(uuid: UUID().uuidString)
        menuRecord.options = options
        adopt(children)
    }

    /// Makes a menu of nothing, with neither a title nor an identifier.
    ///
    /// QUIRK: its title, identifier, children and display preferences are nil, though the first three are not declared so,
    /// and its elements are small; its copies, the menus made by replacing its children and those read back from its archive
    /// have no identifier either. Observed on Mac Catalyst 27.0, pinned by runMadeMenuTests.
    @objc override init() {
        super.init()
        elementRecord.isUntitled = true
        menuRecord.elementSize = .small
        menuRecord.displayPreferences = nil
    }

    /// Reads a menu's values and children from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        menuRecord.identifier = coder.decodeObject(of: NSString.self, forKey: "identifier") as String?
        menuRecord.options = UIMenu.Options(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "options")))
        if coder.containsValue(forKey: "preferredElementSize") {
            menuRecord.elementSize = UIMenu.ElementSize(rawValue: coder.decodeInteger(forKey: "preferredElementSize")) ?? .automatic
        }
        if coder.containsValue(forKey: "displayPreferences") {
            menuRecord.displayPreferences = coder.decodeObject(of: UIMenuDisplayPreferences.self, forKey: "displayPreferences")
        }
        let classes: [AnyClass] = [NSArray.self, UIMenuElement.self, UIMenu.self, UIAction.self, UICommand.self, UIKeyCommand.self]
        if let children = coder.decodeObject(of: classes, forKey: "children") as? [UIMenuElement] { adopt(children) }
    }

    /// Read from secure archives as well.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Writes the menu's values and children.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(menuRecord.identifier, forKey: "identifier")
        coder.encode(Int(bitPattern: menuRecord.options.rawValue), forKey: "options")
        coder.encode(menuRecord.elementSize.rawValue, forKey: "preferredElementSize")
        coder.encode(menuRecord.displayPreferences, forKey: "displayPreferences")
        coder.encode(menuRecord.children as NSArray?, forKey: "children")
    }

    /// The menu's name.
    @objc var identifier: UIMenu.Identifier! { menuRecord.identifier.map(UIMenu.Identifier.init(rawValue:)) }

    /// How the menu shows its children.
    @objc var options: UIMenu.Options { menuRecord.options }

    /// How large the children are drawn; automatic at first.
    @objc var preferredElementSize: UIMenu.ElementSize {
        get { menuRecord.elementSize }
        set { menuRecord.elementSize = newValue }
    }

    /// The children, in order.
    @objc var children: [UIMenuElement]! { menuRecord.children }

    /// The actions and commands that are on, from the children in order and
    /// from their submenus where they stand.
    @objc var selectedElements: [UIMenuElement] {
        (menuRecord.children ?? []).flatMap { child -> [UIMenuElement] in
            if let menu = child as? UIMenu { return menu.selectedElements }
            return MenuLeaves.state(of: child) == .on ? [child] : []
        }
    }

    /// How the menu would like its elements laid out; a menu has preferences
    /// with no limits at first.
    @objc var displayPreferences: UIMenuDisplayPreferences? {
        get { menuRecord.displayPreferences }
        set { menuRecord.displayPreferences = newValue?.copy() as? UIMenuDisplayPreferences }
    }

    /// A menu like this one, with the same identifier, holding the children given.
    @objc(menuByReplacingChildren:) func replacingChildren(_ newChildren: [UIMenuElement]) -> UIMenu {
        let made = UIMenu(_compatTitle: title, image: image, identifier: identifier, options: options, children: newChildren)
        made.takeValues(from: self)
        return made
    }

    /// A menu with the same values and copies of the children.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let children = (menuRecord.children ?? []).map { $0.copy() as! UIMenuElement }
        let made = UIMenu(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
        made.takeValues(from: self)
        if menuRecord.children == nil { made.menuRecord.children = nil }
        return made
    }

    /// Menus are equal when they are of the same class and have the same identifier; one without an identifier is equal
    /// only to itself.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIMenu, type(of: other) == type(of: self) else { return false }
        return other === self || (menuRecord.identifier != nil && other.menuRecord.identifier == menuRecord.identifier)
    }

    /// The identifier's hash.
    @objc public override var hash: Int { ((menuRecord.identifier ?? "") as NSString).hash }

    /// QUIRK: the description names the title when there is one, the
    /// identifier, the image, the options when there are any, the array of its selected
    /// items when one is, the element size when it is not automatic, and the children array;
    /// observed on Mac Catalyst 27.0 through -[UIMenu description], pinned
    /// by runMenuTests, runMadeMenuTests and runMenuWordingTests.
    @objc public override var description: String {
        var parts = ["<UIMenu: \(MenuLeaves.address(self))"]
        if !title.isEmpty { parts.append("title = \(title)") }
        parts.append("identifier = \(menuRecord.identifier ?? "(null)")")
        if let image { parts.append("image = \(image.describedInMenu)") }
        if let options = MenuValues.optionDescription(menuRecord.options.rawValue) { parts.append("options = \(options)") }
        let selected = selectedElements
        if !selected.isEmpty { parts.append("currentSelection = <NSArray: \(MenuLeaves.address(selected as NSArray))>") }
        switch menuRecord.elementSize {
        case .small: parts.append("preferredElementSize = compact")
        case .medium: parts.append("preferredElementSize = medium")
        case .large: parts.append("preferredElementSize = large")
        default: break
        }
        parts.append("children = <NSArray: \(menuRecord.children.map { MenuLeaves.address($0 as NSArray) } ?? "0x0")>")
        return parts.joined(separator: "; ") + ">"
    }

    /// Takes the children, and, for a single-selection menu, turns off all
    /// but the first that is on and watches them from then on.
    ///
    /// QUIRK: the elements of the menus within count too, inline or not;
    /// observed on Mac Catalyst 27.0 by making and performing nested actions,
    /// pinned by runMenuPresentationTests.
    @nonobjc final func adopt(_ children: [UIMenuElement]) {
        menuRecord.children = children
        guard menuRecord.options.contains(.singleSelection) else { return }
        let leaves = MenuLeaves.all(in: self)
        let states = leaves.map { MenuLeaves.state(of: $0)?.rawValue ?? 0 }
        for (leaf, state) in zip(leaves, MenuValues.singleSelectionStates(states)) where state != MenuLeaves.state(of: leaf)?.rawValue {
            MenuLeaves.setState(of: leaf, to: UIMenuElement.State(rawValue: state) ?? .off)
        }
        MenuSelectionGroups.watch(self)
    }

    @nonobjc final func takeValues(from other: UIMenu) {
        if other.menuRecord.identifier == nil { menuRecord.identifier = nil }
        elementRecord.isUntitled = other.elementRecord.isUntitled
        elementRecord.subtitle = other.elementRecord.subtitle
        elementRecord.imageVisibility = other.elementRecord.imageVisibility
        elementRecord.accessibilityIdentifier = other.elementRecord.accessibilityIdentifier
        menuRecord.elementSize = other.menuRecord.elementSize
        menuRecord.displayPreferences = other.menuRecord.displayPreferences?.copy() as? UIMenuDisplayPreferences
    }
}

/// A menu's values, in an object of their own.
final class MenuRecord {
    var identifier: String?
    var options: UIMenu.Options = []
    var elementSize: UIMenu.ElementSize = .automatic
    var children: [UIMenuElement]?
    var displayPreferences: UIMenuDisplayPreferences? = UIMenuDisplayPreferences()
}

/// What actions and commands have in common, reached without knowing which
/// one an element is.
enum MenuLeaves {
    /// The element's state, if it has one.
    @MainActor static func state(of element: UIMenuElement) -> UIMenuElement.State? {
        if let action = element as? UIAction { return action.state }
        if let command = element as? UICommand { return command.state }
        return nil
    }

    /// The actions and commands of a menu and of the menus within it, in order.
    @MainActor static func all(in menu: UIMenu) -> [UIMenuElement] {
        (menu.menuRecord.children ?? []).flatMap { child -> [UIMenuElement] in
            if let inner = child as? UIMenu { return all(in: inner) }
            return state(of: child) == nil ? [] : [child]
        }
    }

    /// Sets the element's state, if it has one.
    @MainActor static func setState(of element: UIMenuElement, to state: UIMenuElement.State) {
        if let action = element as? UIAction { action.state = state }
        if let command = element as? UICommand { command.state = state }
    }

    /// The object's address as descriptions print it.
    static func address(_ object: AnyObject) -> String {
        String(format: "%p", unsafeBitCast(object, to: Int.self))
    }
}

/// The menus that keep one of their elements on, for each action or command
/// in them, so that turning one on turns the others off: single-selection
/// menus and the menus of pop-up buttons.
@MainActor
enum MenuSelectionGroups {
    private final class Group {
        weak var menu: UIMenu?
        /// Told of the element turned on.
        let selected: ((UIMenuElement) -> Void)?
        init(_ menu: UIMenu, _ selected: ((UIMenuElement) -> Void)?) {
            self.menu = menu
            self.selected = selected
        }
    }

    private static var groups: [ObjectIdentifier: [Group]] = [:]

    /// Starts watching the elements of the menu and of those within it.
    static func watch(_ menu: UIMenu, selected: ((UIMenuElement) -> Void)? = nil) {
        let group = Group(menu, selected)
        for leaf in MenuLeaves.all(in: menu) {
            var list = groups[ObjectIdentifier(leaf), default: []].filter { $0.menu != nil }
            list.append(group)
            groups[ObjectIdentifier(leaf)] = list
        }
    }

    /// Stops watching for what `watch` was given a function for.
    static func unwatch(_ menu: UIMenu) {
        for leaf in MenuLeaves.all(in: menu) {
            groups[ObjectIdentifier(leaf)]?.removeAll { $0.selected != nil && $0.menu === menu }
        }
    }

    /// The groups an element is in now.
    private static func groups(of element: UIMenuElement) -> [(menu: UIMenu, selected: ((UIMenuElement) -> Void)?)] {
        (groups[ObjectIdentifier(element)] ?? []).compactMap { group in
            guard let menu = group.menu, MenuLeaves.all(in: menu).contains(where: { $0 === element }) else { return nil }
            return (menu, group.selected)
        }
    }

    /// Turns off the other elements, in every group, of an element just
    /// turned on.
    static func turnedOn(_ element: UIMenuElement) {
        for group in groups(of: element) {
            for other in MenuLeaves.all(in: group.menu) where other !== element && MenuLeaves.state(of: other) == .on {
                MenuLeaves.setState(of: other, to: .off)
            }
            group.selected?(element)
        }
    }

    /// Turns on an element about to be performed when a menu it is in keeps
    /// one on.
    ///
    /// QUIRK: performing an action of a single-selection menu turns it on
    /// before its handler runs, and performing it again leaves it on;
    /// observed on Mac Catalyst 27.0 through
    /// -[UIMenuLeaf performWithSender:target:], pinned by
    /// runMenuPresentationTests.
    static func chosen(_ element: UIMenuElement) {
        guard MenuLeaves.state(of: element) != .on, !groups(of: element).isEmpty else { return }
        MenuLeaves.setState(of: element, to: .on)
    }
}
