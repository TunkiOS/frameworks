// The windows, controls and menus a Carbon nib describes, read from its
// elements into what the managers make them from.

import GraphiteCore
import GraphiteMenus

/// A menu of a nib, its items' submenus with it.
public struct NibMenu {
    public struct Item {
        public var title: String
        public var command: UInt32
        /// The keyboard equivalent's character, a capital for a letter; 0 for
        /// none.
        public var key: UInt16
        public var modifiers: MenuKeyModifiers
        public var isSeparator: Bool
        public var submenu: NibMenu?
    }

    public var id: Int16
    public var title: String
    /// The name the nib gives the menu itself, empty for none.
    public var name: String
    public var items: [Item]

    /// The name of the menu whose items go in the application menu.
    public static let applicationMenuName = "_NSAppleMenu"

    public init(_ element: NibElement, in document: NibDocument, depth: Int = 0) {
        id = Int16(truncatingIfNeeded: element.integer("menuID") ?? 0)
        name = element.string("name") ?? ""
        title = element.string("title") ?? ""
        items = (element["items"]?.children ?? []).compactMap(document.resolve).filter { $0.className == "IBCarbonMenuItem" }.map { item in
            // A menu that is its own submenu's submenu would never end.
            let submenu = depth < 32 ? item["submenu"].flatMap(document.resolve) : nil
            return Item(title: item.string("title") ?? "", command: item.code("command"),
                        key: item.string("keyEquivalent")?.uppercased().utf16.first ?? 0,
                        modifiers: MenuKeyModifiers(rawValue: UInt16((item.integer("keyEquivalentModifier") ?? 0) & 0xF)),
                        isSeparator: item.boolean("isSeparator") ?? false,
                        submenu: submenu?.className == "IBCarbonMenu" ? submenu.map { NibMenu($0, in: document, depth: depth + 1) } : nil)
        }
    }

    /// The menus of a menu bar, which a nib keeps as a menu of submenus.
    public var bar: [NibMenu] { items.compactMap(\.submenu) }

    /// The menu as it is made. The application menu ends with a separator
    /// and a Quit item: the Quit command (`kHICommandQuit`) with the
    /// application's name, if it has one, and Q for its key. Any other menu
    /// is as the nib has it.
    public func completed(forApplication application: String) -> NibMenu {
        guard name == Self.applicationMenuName else { return self }
        var menu = self
        menu.items.append(Item(title: "", command: 0, key: 0, modifiers: [], isSeparator: true, submenu: nil))
        menu.items.append(Item(title: application.isEmpty ? "Quit" : "Quit " + application, command: 0x7175_6974, key: 0x51, modifiers: [],
                               isSeparator: false, submenu: nil))
        return menu
    }
}

/// A control of a nib, the controls in it with it.
public struct NibControl {
    public enum Kind {
        case button(isDefault: Bool, isCancel: Bool)
        case bevelButton
        case roundButton
        case staticText
        case editText
        case popupButton(NibMenu?, selected: Int32)
        case checkBox(value: Int32)
        case radioGroup([(title: String, bounds: Rect)], selected: Int32)
        /// One of a radio group's buttons.
        case radioButton
        case groupBox
        /// Any other, by its class: a pane with nothing in it.
        case other(String)
    }

    public var kind: Kind
    public var bounds: Rect
    public var title: String
    public var command: UInt32
    public var signature: UInt32
    public var id: Int32
    public var isSmall: Bool
    public var children: [NibControl]

    /// A radio group's button.
    public init(radioButton title: String, bounds: Rect, isSmall: Bool) {
        kind = .radioButton
        self.bounds = bounds
        self.title = title
        (command, signature, id, children) = (0, 0, 0, [])
        self.isSmall = isSmall
    }

    /// nil for an object with no class or bounds.
    init?(_ element: NibElement, in document: NibDocument, depth: Int) {
        guard let className = element.className, let bounds = element.rectangle("bounds") else { return nil }
        self.bounds = bounds
        title = element.string("title") ?? ""
        command = element.code("command")
        signature = element.code("controlSignature")
        id = Int32(truncatingIfNeeded: element.integer("controlID") ?? 0)
        isSmall = element.boolean("small") ?? false
        let selected = Int32(truncatingIfNeeded: element.integer("selectedItem") ?? 1)
        switch className {
        case "IBCarbonButton":
            let type = element.integer("buttonType")
            kind = .button(isDefault: type == 1, isCancel: type == 2)
        case "IBCarbonBevelButton": kind = .bevelButton
        case "IBCarbonRoundButton": kind = .roundButton
        case "IBCarbonStaticText": kind = .staticText
        case "IBCarbonEditText": kind = .editText
        case "IBCarbonPopupButton":
            kind = .popupButton(element["menu"].flatMap(document.resolve).map { NibMenu($0, in: document) }, selected: selected)
        case "IBCarbonCheckBox": kind = .checkBox(value: Int32(truncatingIfNeeded: element.integer("initialValue") ?? 0))
        case "IBCarbonRadioGroup":
            let titles = (element["radioTitles"]?.children ?? []).map { $0.children.first?.text ?? "" }
            let places = Self.radioBounds(count: titles.count, rows: element.integer("numRows") ?? titles.count,
                                          spacing: element.integer("intercellHeight") ?? 0, in: bounds)
            kind = .radioGroup(zip(titles, places).map { ($0, $1) }, selected: selected)
        case "IBCarbonGroupBox": kind = .groupBox
        default: kind = .other(className)
        }
        children = Self.children(of: element, in: document, depth: depth)
    }

    static func children(of element: NibElement, in document: NibDocument, depth: Int = 0) -> [NibControl] {
        guard depth < 64 else { return [] }
        return (element["subviews"]?.children ?? []).compactMap(document.resolve).compactMap { NibControl($0, in: document, depth: depth + 1) }
    }

    /// Where a radio group's buttons are: down the columns, in rows of one
    /// height with a space between them.
    static func radioBounds(count: Int, rows: Int, spacing: Int, in bounds: Rect) -> [Rect] {
        guard count > 0 else { return [] }
        let rows = (1 ... count).contains(rows) ? rows : count
        let columns = (count + rows - 1) / rows
        let width = (Int(bounds.right) - Int(bounds.left)) / columns
        let height = max((Int(bounds.bottom) - Int(bounds.top) - spacing * (rows - 1)) / rows, 0)
        return (0 ..< count).map { index in
            let top = Int(bounds.top) + index % rows * (height + spacing), left = Int(bounds.left) + index / rows * width
            return Rect(top: Int16(clamping: top), left: Int16(clamping: left), bottom: Int16(clamping: top + height),
                        right: Int16(clamping: left + width))
        }
    }
}

/// A window of a nib.
public struct NibWindow {
    public var windowClass: UInt32
    /// CreateNewWindow's attributes, the standard handler among them.
    public var attributes: UInt32
    public var bounds: Rect
    public var title: String
    /// RepositionWindow's method; 0 to stay at the bounds.
    public var position: UInt32
    public var controls: [NibControl]

    /// A window that says nothing of itself is a document window with a close
    /// box.
    public init(_ element: NibElement, in document: NibDocument) {
        windowClass = UInt32(truncatingIfNeeded: element.integer("carbonWindowClass") ?? 6)
        bounds = element.rectangle("windowRect") ?? Rect(top: 100, left: 100, bottom: 400, right: 500)
        title = element.string("title") ?? ""
        position = UInt32(truncatingIfNeeded: element.integer("windowPosition") ?? 0)
        attributes = 1 << 25
        for (name, bit, byDefault) in [("hasCloseBox", 0, true), ("hasHorizontalZoom", 1, false), ("hasVerticalZoom", 2, false),
                                       ("hasCollapseBox", 3, false), ("isResizable", 4, false)] as [(String, Int, Bool)]
        where element.boolean(name) ?? byDefault { attributes |= 1 << bit }
        controls = element["rootControl"].flatMap(document.resolve).map { NibControl.children(of: $0, in: document) } ?? []
    }
}
