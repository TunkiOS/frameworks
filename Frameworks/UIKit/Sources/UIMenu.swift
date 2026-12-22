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

    /// Reads a menu's values and children from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        let identifier = coder.decodeObject(of: NSString.self, forKey: "identifier") as String?
        menuRecord.identifier = identifier ?? MenuValues.generatedMenuIdentifier(uuid: UUID().uuidString)
        menuRecord.options = UIMenu.Options(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "options")))
        if coder.containsValue(forKey: "preferredElementSize") {
            menuRecord.elementSize = UIMenu.ElementSize(rawValue: coder.decodeInteger(forKey: "preferredElementSize")) ?? .automatic
        }
        let classes: [AnyClass] = [NSArray.self, UIMenuElement.self, UIMenu.self, UIAction.self, UICommand.self, UIKeyCommand.self]
        adopt(coder.decodeObject(of: classes, forKey: "children") as? [UIMenuElement] ?? [])
    }

    /// Read from secure archives as well.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Writes the menu's values and children.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(menuRecord.identifier, forKey: "identifier")
        coder.encode(Int(bitPattern: menuRecord.options.rawValue), forKey: "options")
        coder.encode(menuRecord.elementSize.rawValue, forKey: "preferredElementSize")
        coder.encode(menuRecord.children as NSArray, forKey: "children")
    }

    /// The menu's name.
    @objc var identifier: UIMenu.Identifier { UIMenu.Identifier(rawValue: menuRecord.identifier) }

    /// How the menu shows its children.
    @objc var options: UIMenu.Options { menuRecord.options }

    /// How large the children are drawn; automatic at first.
    @objc var preferredElementSize: UIMenu.ElementSize {
        get { menuRecord.elementSize }
        set { menuRecord.elementSize = newValue }
    }

    /// The children, in order.
    @objc var children: [UIMenuElement] { menuRecord.children }

    /// The actions and commands that are on, from the children in order and
    /// from their submenus where they stand.
    @objc var selectedElements: [UIMenuElement] {
        menuRecord.children.flatMap { child -> [UIMenuElement] in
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
        let children = menuRecord.children.map { $0.copy() as! UIMenuElement }
        let made = UIMenu(_compatTitle: title, image: image, identifier: identifier, options: options, children: children)
        made.takeValues(from: self)
        return made
    }

    /// Menus are equal when they are of the same class and have the same identifier.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIMenu, type(of: other) == type(of: self) else { return false }
        return other.menuRecord.identifier == menuRecord.identifier
    }

    /// The identifier's hash.
    @objc public override var hash: Int { (menuRecord.identifier as NSString).hash }

    /// QUIRK: the description names the title when there is one, the
    /// identifier, the options when there are any, and the children array;
    /// observed on Mac Catalyst 27.0 through -[UIMenu description], pinned
    /// by runMenuTests.
    @objc public override var description: String {
        var parts = ["<UIMenu: \(MenuLeaves.address(self))"]
        if !title.isEmpty { parts.append("title = \(title)") }
        parts.append("identifier = \(menuRecord.identifier)")
        if let options = MenuValues.optionDescription(menuRecord.options.rawValue) { parts.append("options = \(options)") }
        parts.append("children = <NSArray: \(MenuLeaves.address(menuRecord.children as NSArray))>")
        return parts.joined(separator: "; ") + ">"
    }

    /// Takes the children, and, for a single-selection menu, turns off all
    /// but the first that is on and watches them from then on.
    @nonobjc final func adopt(_ children: [UIMenuElement]) {
        menuRecord.children = children
        guard menuRecord.options.contains(.singleSelection) else { return }
        let states = children.map { MenuLeaves.state(of: $0)?.rawValue ?? 0 }
        for (child, state) in zip(children, MenuValues.singleSelectionStates(states)) where state != MenuLeaves.state(of: child)?.rawValue {
            MenuLeaves.setState(of: child, to: UIMenuElement.State(rawValue: state) ?? .off)
        }
        MenuSelectionGroups.watch(self)
    }

    @nonobjc final func takeValues(from other: UIMenu) {
        elementRecord.subtitle = other.elementRecord.subtitle
        elementRecord.imageVisibility = other.elementRecord.imageVisibility
        menuRecord.elementSize = other.menuRecord.elementSize
        menuRecord.displayPreferences = other.menuRecord.displayPreferences?.copy() as? UIMenuDisplayPreferences
    }
}

/// A menu's values, in an object of their own.
final class MenuRecord {
    var identifier = ""
    var options: UIMenu.Options = []
    var elementSize: UIMenu.ElementSize = .automatic
    var children: [UIMenuElement] = []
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

/// The single-selection menus each action or command is a child of, so
/// that turning one on turns its siblings off.
@MainActor
enum MenuSelectionGroups {
    private final class Weak {
        weak var menu: UIMenu?
        init(_ menu: UIMenu) { self.menu = menu }
    }

    private static var groups: [ObjectIdentifier: [Weak]] = [:]

    /// Starts watching the menu's children.
    static func watch(_ menu: UIMenu) {
        for child in menu.menuRecord.children where MenuLeaves.state(of: child) != nil {
            var list = groups[ObjectIdentifier(child), default: []].filter { $0.menu != nil }
            list.append(Weak(menu))
            groups[ObjectIdentifier(child)] = list
        }
    }

    /// Turns off the siblings, in every single-selection menu, of an
    /// element just turned on.
    static func turnedOn(_ element: UIMenuElement) {
        guard let list = groups[ObjectIdentifier(element)] else { return }
        for case let menu? in list.map(\.menu) where menu.menuRecord.children.contains(where: { $0 === element }) {
            for sibling in menu.menuRecord.children where sibling !== element && MenuLeaves.state(of: sibling) == .on {
                MenuLeaves.setState(of: sibling, to: .off)
            }
        }
    }
}
