import Foundation
import UIKitPrivate

@objc @implementation
extension UIMenuSystem {
    @nonobjc final let systemRecord = MenuSystemRecord()

    /// The main menu bar's system, made when first asked for.
    @objc(mainSystem) class var main: UIMenuSystem {
        if let made = MenuSystems.main { return made }
        let made: UIMenuSystem
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            made = UIMainMenuSystem(_compatMain: true)
        } else {
            made = UIMenuSystem(_compatMain: true)
        }
        MenuSystems.main = made
        return made
    }

    /// The context menus' system, made when first asked for.
    @objc(contextSystem) class var context: UIMenuSystem {
        if let made = MenuSystems.context { return made }
        let made: UIMenuSystem
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            made = UIContextMenuSystem(_compatMain: false)
        } else {
            made = UIMenuSystem(_compatMain: false)
        }
        MenuSystems.context = made
        return made
    }

    /// Makes the main system or the context system.
    @objc(initForCompatMainSystem:) init(_compatMain isMain: Bool) {
        super.init()
        systemRecord.isMain = isMain
    }

    /// Makes a system of its own, which is neither the main one nor the
    /// context menus' and builds no menu.
    @objc override init() {
        super.init()
    }

    /// Builds the menus again next time.
    @objc func setNeedsRebuild() {
        systemRecord.needsRebuild = true
    }

    /// Checks the commands again next time.
    @objc func setNeedsRevalidate() {
        systemRecord.needsRevalidate = true
    }

    /// The menu bar, built from the standard menus by the application's and
    /// its delegate's `buildMenuWithBuilder:`, or by the build handler set on
    /// the main menu system, then with every command
    /// handed to `validateCommand:` of the responder that would perform it.
    @objc var _compatRootMenu: UIMenu? {
        guard systemRecord.isMain else { return nil }
        if systemRecord.needsRebuild || systemRecord.root == nil {
            systemRecord.needsRebuild = false
            systemRecord.needsRevalidate = true
            let builder = MenuTreeBuilder(system: self, root: StandardMenus.root(standardChoices))
            if let handler = systemRecord.buildHandler {
                handler(builder)
            } else {
                let application = UIApplication.shared
                application.buildMenu(with: builder)
                if let delegate = application.delegate as? UIResponder, delegate !== application {
                    delegate.buildMenu(with: builder)
                }
            }
            systemRecord.root = builder.rootMenu
        }
        if systemRecord.needsRevalidate, let root = systemRecord.root {
            systemRecord.needsRevalidate = false
            StandardMenus.validateCommands(in: root)
        }
        return systemRecord.root
    }
}

extension UIMenuSystem {
    /// What the configuration set on the main system chooses.
    @nonobjc fileprivate var standardChoices: StandardMenuChoices {
        if #available(iOS 26.0, macCatalyst 26.0, *), let set = systemRecord.configuration as? UIMainMenuSystem.Configuration { return set.choices }
        return StandardMenuChoices()
    }
}

/// A menu system's state, in an object of its own.
final class MenuSystemRecord {
    var isMain = false
    var needsRebuild = true
    var needsRevalidate = true
    var root: UIMenu?
    var configuration: AnyObject?
    var buildHandler: ((any UIMenuBuilder) -> Void)?
}

@MainActor
enum MenuSystems {
    static var main: UIMenuSystem?
    static var context: UIMenuSystem?
}

@objc(UIMenuBuilding) @implementation
extension UIResponder {
    /// A plain responder adds nothing.
    @objc(buildMenuWithBuilder:) func buildMenu(with builder: any UIMenuBuilder) {}

    /// A plain responder changes nothing.
    @objc(validateCommand:) func validate(_ command: UICommand) {}
}

/// The menus a menu bar starts from, before any builder changes it: the
/// application, File, Edit, Format, View, Window and Help menus, holding
/// the groups the menu identifiers name. The groups a main menu configuration
/// chooses have their commands; the others are empty.
///
/// QUIRK: a group that a configuration removes stays, without its commands,
/// but for the Format menu, which goes, and the panel group of finding. The
/// titles, the commands and what each preference takes away were observed on
/// Mac Catalyst 27.0, pinned by `testStandardMenuChoices`.
@MainActor
enum StandardMenus {
    static func root(_ choices: StandardMenuChoices) -> UIMenu {
        func group(_ identifier: UIMenu.Identifier, _ children: [UIMenuElement] = []) -> UIMenu {
            UIMenu(_compatTitle: "", image: nil, identifier: identifier, options: .displayInline, children: children)
        }
        func menu(_ title: String, _ identifier: UIMenu.Identifier, _ children: [UIMenuElement]) -> UIMenu {
            UIMenu(_compatTitle: title, image: nil, identifier: identifier, options: [], children: children)
        }
        func commands(_ wanted: Bool, _ list: KeyValuePairs<String, String>) -> [UIMenuElement] {
            wanted ? list.map { UICommand(_compatTitle: $0.key, image: nil, action: Selector(($0.value)), propertyList: nil, alternates: []) } : []
        }
        func newItemGroup() -> UIMenu {
            let children = commands(choices.newScene, ["New Window": "requestNewScene:"])
            if #available(iOS 26.0, macCatalyst 26.0, *) { return group(.newItem, children) }
            return group(UIMenu.Identifier(rawValue: "com.apple.menu.new-item"), children)
        }
        func finding() -> [UIMenuElement] {
            guard choices.finding else { return [] }
            if choices.search { return commands(true, ["Search": "find:"]) }
            let panel = commands(true, ["Find…": "find:"]) + commands(choices.replacing, ["Find & Replace": "findAndReplace:"])
                + commands(true, ["Find Next": "findNext:", "Find Previous": "findPrevious:"])
            let selection = commands(true, ["Use Selection for Find": "useSelectionForFind:"])
            if #available(iOS 26.0, macCatalyst 26.0, *) { return [group(.findPanel, panel)] + selection }
            return panel + selection
        }
        let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? ProcessInfo.processInfo.processName
        let format = menu("Format", .format, [
            group(.font, [group(.textStyle), group(.textSize), group(.textColor), group(.textStylePasteboard)]),
            group(.text, [group(.alignment), group(.writingDirection)]),
        ])
        return menu("", .root, [
            menu(name, .application, [group(.about), group(.preferences), group(.services), group(.hide), group(.quit)]),
            menu("File", .file, [
                newItemGroup(), group(.open, [group(.openRecent)]), group(.close),
                group(.document, commands(choices.document, ["Duplicate": "duplicate:", "Move": "move:", "Rename…": "rename:", "Export As…": "export:"])),
                group(.print, commands(choices.printing, ["Print…": "printContent:"])),
            ]),
            menu("Edit", .edit, [
                group(.undoRedo), group(.standardEdit), group(.find, finding()), group(.replace),
                group(.share), group(.spelling, [group(.spellingPanel), group(.spellingOptions)]),
                group(.substitutions, [group(.substitutionsPanel), group(.substitutionOptions)]),
                group(.transformations), group(.speech), group(.autoFill),
            ])] + (choices.format ? [format] : []) + [
            menu("View", .view, [
                group(.toolbar, commands(choices.toolbar, ["Show Toolbar": "toggleToolbarShown:", "Customize Toolbar…": "runToolbarCustomizationPalette:"])),
                group(.sidebar, commands(choices.sidebar, ["Show Sidebar": "toggleSidebar:"]) + commands(choices.inspector, ["Show Inspector": "toggleInspector:"])),
                group(.fullscreen),
            ]),
            menu("Window", .window, [group(.minimizeAndZoom), group(.bringAllToFront)]),
            menu("Help", .help, []),
        ])
    }

    /// Hands every command in the menu to the responder that would perform it.
    static func validateCommands(in menu: UIMenu) {
        for child in menu.children {
            if let submenu = child as? UIMenu {
                validateCommands(in: submenu)
            } else if let command = child as? UICommand,
                      let target = UIApplication.shared.target(forAction: command.action, withSender: command) as? UIResponder {
                target.validate(command)
            }
        }
    }
}

/// The builder a menu system hands the responders: a menu tree of the
/// system's menus that they edit, and the menus it makes again from it.
@MainActor
final class MenuTreeBuilder: NSObject, UIMenuBuilder {
    let menuSystem: UIMenuSystem
    var tree: MenuTree<UIMenuElement>

    init(system: UIMenuSystem, root: UIMenu) {
        menuSystem = system
        tree = MenuTree(root: Self.node(root))
    }

    /// The root menu, made again from the tree.
    var rootMenu: UIMenu { Self.element(tree.root) as! UIMenu }

    static func key(_ element: UIMenuElement) -> MenuKey {
        if let menu = element as? UIMenu { return .menu(menu.identifier.rawValue) }
        if let action = element as? UIAction { return .action(action.identifier.rawValue) }
        if let command = element as? UICommand { return commandKey(command.action, command.propertyList) }
        return .other
    }

    static func commandKey(_ action: Selector, _ propertyList: Any?) -> MenuKey {
        .command(NSStringFromSelector(action), (propertyList as? NSObject).map(AnyHashable.init))
    }

    static func node(_ element: UIMenuElement) -> MenuNode<UIMenuElement> {
        MenuNode(element: element, key: key(element), children: (element as? UIMenu)?.children.map(node))
    }

    static func element(_ node: MenuNode<UIMenuElement>) -> UIMenuElement {
        guard let children = node.children, let menu = node.element as? UIMenu else { return node.element }
        return menu.replacingChildren(children.map(element))
    }

    var system: UIMenuSystem { menuSystem }

    func menu(for identifier: UIMenu.Identifier) -> UIMenu? {
        tree.node(for: .menu(identifier.rawValue)).map(Self.element) as? UIMenu
    }

    func action(for identifier: UIAction.Identifier) -> UIAction? {
        tree.node(for: .action(identifier.rawValue))?.element as? UIAction
    }

    @objc(commandForAction:propertyList:)
    func __command(forAction action: Selector, propertyList: Any?) -> UICommand? {
        tree.node(for: Self.commandKey(action, propertyList))?.element as? UICommand
    }

    func replace(menu identifier: UIMenu.Identifier, with replacement: UIMenu) {
        tree.replace(.menu(identifier.rawValue), with: [Self.node(replacement)])
    }

    func replaceChildren(ofMenu identifier: UIMenu.Identifier, from block: ([UIMenuElement]) -> [UIMenuElement]) {
        tree.replaceChildren(ofMenu: identifier.rawValue) { children in
            block(children.map(Self.element)).map(Self.node)
        }
    }

    func replace(menu identifier: UIMenu.Identifier, with elements: [UIMenuElement]) {
        tree.replace(.menu(identifier.rawValue), with: elements.map(Self.node))
    }

    func replace(action identifier: UIAction.Identifier, with elements: [UIMenuElement]) {
        tree.replace(.action(identifier.rawValue), with: elements.map(Self.node))
    }

    @objc(replaceCommandForAction:propertyList:withElements:)
    func __replaceCommand(forAction action: Selector, propertyList: Any?, with elements: [UIMenuElement]) {
        tree.replace(Self.commandKey(action, propertyList), with: elements.map(Self.node))
    }

    func insertSibling(_ menu: UIMenu, beforeMenu identifier: UIMenu.Identifier) {
        tree.insert([Self.node(menu)], before: .menu(identifier.rawValue))
    }

    func insertElements(_ elements: [UIMenuElement], beforeMenu identifier: UIMenu.Identifier) {
        tree.insert(elements.map(Self.node), before: .menu(identifier.rawValue))
    }

    func insertElements(_ elements: [UIMenuElement], afterMenu identifier: UIMenu.Identifier) {
        tree.insert(elements.map(Self.node), after: .menu(identifier.rawValue))
    }

    func insertSibling(_ menu: UIMenu, afterMenu identifier: UIMenu.Identifier) {
        tree.insert([Self.node(menu)], after: .menu(identifier.rawValue))
    }

    func insertChild(_ menu: UIMenu, atStartOfMenu identifier: UIMenu.Identifier) {
        tree.insert([Self.node(menu)], atStartOfMenu: identifier.rawValue)
    }

    func insertElements(_ elements: [UIMenuElement], beforeAction identifier: UIAction.Identifier) {
        tree.insert(elements.map(Self.node), before: .action(identifier.rawValue))
    }

    func insertElements(_ elements: [UIMenuElement], afterAction identifier: UIAction.Identifier) {
        tree.insert(elements.map(Self.node), after: .action(identifier.rawValue))
    }

    @objc(insertElements:beforeCommandForAction:propertyList:)
    func __insert(_ elements: [UIMenuElement], beforeCommandForAction action: Selector, propertyList: Any?) {
        tree.insert(elements.map(Self.node), before: Self.commandKey(action, propertyList))
    }

    @objc(insertElements:afterCommandForAction:propertyList:)
    func __insert(_ elements: [UIMenuElement], afterCommandForAction action: Selector, propertyList: Any?) {
        tree.insert(elements.map(Self.node), after: Self.commandKey(action, propertyList))
    }

    func insertElements(_ elements: [UIMenuElement], atStartOfMenu identifier: UIMenu.Identifier) {
        tree.insert(elements.map(Self.node), atStartOfMenu: identifier.rawValue)
    }

    func insertChild(_ menu: UIMenu, atEndOfMenu identifier: UIMenu.Identifier) {
        tree.insert([Self.node(menu)], atEndOfMenu: identifier.rawValue)
    }

    func insertElements(_ elements: [UIMenuElement], atEndOfMenu identifier: UIMenu.Identifier) {
        tree.insert(elements.map(Self.node), atEndOfMenu: identifier.rawValue)
    }

    func remove(menu identifier: UIMenu.Identifier) {
        tree.remove(.menu(identifier.rawValue))
    }

    func remove(action identifier: UIAction.Identifier) {
        tree.remove(.action(identifier.rawValue))
    }

    @objc(removeCommandForAction:propertyList:)
    func __removeCommand(forAction action: Selector, propertyList: Any?) {
        tree.remove(Self.commandKey(action, propertyList))
    }
}
