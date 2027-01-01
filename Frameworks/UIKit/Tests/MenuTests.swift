import Foundation
import UIKit

// Menus, commands, key commands, the menu builder and context menus.
// Expectations marked "observed" were read from the system's UIKit on Mac
// Catalyst 27.0 through the same calls.

final class MenuTestTarget: UIResponder {
    var log: [String] = []
    @objc func doIt(_ sender: Any?) { log.append("doIt") }
    override func validate(_ command: UICommand) {
        log.append("validate \(NSStringFromSelector(command.action))")
        command.title = "Validated"
    }
}

/// An application delegate that edits the main menu.
final class MenuTestDelegate: UIResponder, UIApplicationDelegate {
    var builds = 0
    var sawMainSystem = false
    @objc func doIt(_ sender: Any?) {}
    override func validate(_ command: UICommand) { command.title = "Validated" }
    override func buildMenu(with builder: any UIMenuBuilder) {
        builds += 1
        sawMainSystem = builder.system === UIMenuSystem.main
        let tools = makeMenu("Tools", identifier: "tools", children: [
            makeAction("Hammer", image: nil, identifier: UIAction.Identifier("hammer")) { _ in },
            UICommand(_compatTitle: "Do", image: nil, action: #selector(doIt(_:)), propertyList: "p", alternates: []),
        ])
        builder.insertSibling(tools, afterMenu: .file)
        builder.insertSibling(makeMenu("Lost", identifier: "lost", children: []), afterMenu: UIMenu.Identifier("nope"))
        builder.remove(menu: .help)
        builder.insertChild(makeMenu("Last", identifier: "last", children: []), atEndOfMenu: .edit)
        if #available(iOS 26.0, macCatalyst 26.0, *) {
            builder.insertElements([makeAction("Saw", image: nil, identifier: UIAction.Identifier("saw")) { _ in }], afterAction: UIAction.Identifier("hammer"))
        }
        builder.replaceChildren(ofMenu: .view) { $0.reversed() }
    }
}

final class MenuTestInteractionDelegate: NSObject, UIContextMenuInteractionDelegate {
    var log: [String] = []
    var configuration: UIContextMenuConfiguration?
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        log.append("configuration \(location.x),\(location.y)")
        return configuration
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        log.append("display")
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        log.append("end")
    }
}

func makeMenu(_ title: String, identifier: String?, options: UIMenu.Options = [], children: [UIMenuElement]) -> UIMenu {
    UIMenu(_compatTitle: title, image: nil, identifier: identifier.map(UIMenu.Identifier.init(rawValue:)), options: options, children: children)
}

/// The description with its addresses taken out.
private func plain(_ text: String) -> String {
    text.replacingOccurrences(of: "0x[0-9a-f]+", with: "@", options: .regularExpression)
}

func runMenuTests() {
    runMenuValueTests()
    runCommandTests()
    runKeyCommandTests()
    runMenuBuilderTests()
    runContextMenuTests()
}

private func runMenuValueTests() {
    // Observed: the system's identifiers.
    check(UIMenu.Identifier.file.rawValue == "com.apple.menu.file" && UIMenu.Identifier.root.rawValue == "com.apple.menu.root", "menu identifiers")
    check(UIMenu.Identifier.speech.rawValue == "com.apple.command.speech", "the speech menu's identifier")
    check(UICommandTagShare == "com.apple.command-tag.share", "the share tag")

    let a = makeAction("a", image: nil, identifier: UIAction.Identifier("a")) { _ in }
    let b = makeAction("b", image: nil, identifier: UIAction.Identifier("b")) { _ in }
    let menu = makeMenu("", identifier: nil, children: [a, b])
    check(menu.identifier.rawValue.hasPrefix("com.apple.menu.dynamic.") && menu.identifier.rawValue.count == 23 + 36, "a generated identifier")
    check(menu.options == [] && menu.preferredElementSize == .automatic && menu.children.count == 2 && menu.children[0] === a, "a menu's values")
    check(menu.displayPreferences?.maximumNumberOfTitleLines == Int.max, "display preferences without limits")
    check(menu.selectedElements.isEmpty, "nothing selected")
    a.state = .on
    check(menu.selectedElements.map(\.title) == ["a"], "an action that is on is selected")
    let d = makeAction("d", image: nil, identifier: UIAction.Identifier("d")) { _ in }
    d.state = .on
    let nested = makeMenu("N", identifier: nil, children: [makeMenu("In", identifier: nil, children: [d]), b])
    check(nested.selectedElements.count == 1 && nested.selectedElements[0] === d, "submenus' elements are selected")

    // Observed: a single-selection menu keeps the first that is on, and
    // turning one on later turns the others off; mixed ones stay.
    let x = makeAction("x", image: nil, identifier: UIAction.Identifier("x")) { _ in }
    let y = makeAction("y", image: nil, identifier: UIAction.Identifier("y")) { _ in }
    let z = makeAction("z", image: nil, identifier: UIAction.Identifier("z")) { _ in }
    let w = makeAction("w", image: nil, identifier: UIAction.Identifier("w")) { _ in }
    x.state = .on; y.state = .on; w.state = .mixed
    let single = makeMenu("", identifier: nil, options: .singleSelection, children: [x, y, z, w])
    check(x.state == .on && y.state == .off && w.state == .mixed, "only the first stays on")
    z.state = .on
    check(x.state == .off && z.state == .on && w.state == .mixed && single.selectedElements == [z], "turning one on turns the others off")

    // Observed: replacing children keeps the values and identifier; a copy
    // copies the children.
    let valued = makeMenu("T", identifier: "i", options: [.displayInline, .destructive], children: [a])
    valued.preferredElementSize = .small
    valued.subtitle = "sub"
    let replaced = valued.replacingChildren([b])
    check(replaced !== valued && replaced.identifier.rawValue == "i" && replaced.options == [.displayInline, .destructive], "replacing keeps the identifier and options")
    check(replaced.title == "T" && replaced.preferredElementSize == .small && replaced.subtitle == "sub" && replaced.children[0] === b, "and the other values")
    let copied = valued.copy() as! UIMenu
    check(copied !== valued && copied == valued && copied.hash == valued.hash, "a copy is equal")
    check(copied.children[0] !== a && copied.children[0] == a && copied.subtitle == "sub", "with copies of the children")

    // Observed: menus are equal by class and identifier.
    check(makeMenu("x", identifier: "q", children: []) == makeMenu("y", identifier: "q", children: [a]), "menus with one identifier are equal")
    check(makeMenu("x", identifier: "q", children: []) != makeMenu("x", identifier: "r", children: []), "others differ")
    check(!makeMenu("x", identifier: "q", children: []).isEqual(makeAction("x", image: nil, identifier: UIAction.Identifier("q")) { _ in }), "a menu is not an action")

    // Observed descriptions.
    check(plain(makeMenu("x", identifier: "q", children: []).description) == "<UIMenu: @; title = x; identifier = q; children = <NSArray: @>>", "a menu's description")
    check(plain(valued.description) == "<UIMenu: @; title = T; identifier = i; options = (Inline|Destructive); currentSelection = <NSArray: @>; preferredElementSize = compact; children = <NSArray: @>>", "with options, an item that is on and an element size")

    let data = try? NSKeyedArchiver.archivedData(withRootObject: single, requiringSecureCoding: true)
    let back = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIMenu.self, from: $0) }
    check(back == single && back?.children.count == 4 && back?.options == .singleSelection, "a menu survives an archive")

    var seen: Any?
    let sending = makeAction("s", image: nil, identifier: nil) { seen = $0.sender }
    sending.performWithSender("snd", target: nil)
    check(seen as? String == "snd" && sending.sender == nil, "an action performs with its sender")
}

private func runCommandTests() {
    let command = UICommand.makeForTest("C", #selector(MenuTestTarget.doIt(_:)), "pl")
    check(command.title == "C" && command.action == #selector(MenuTestTarget.doIt(_:)) && command.propertyList as? String == "pl", "a command's values")
    check(command.alternates.isEmpty && command.attributes == [] && command.state == .off && command.discoverabilityTitle == nil, "and its defaults")

    // Observed: commands are equal by action and property list, not title.
    check(command == UICommand.makeForTest("D", #selector(MenuTestTarget.doIt(_:)), "pl"), "titles do not matter")
    check(command != UICommand.makeForTest("C", #selector(MenuTestTarget.doIt(_:)), "other"), "property lists do")
    check(command.hash == UICommand.makeForTest("D", #selector(MenuTestTarget.doIt(_:)), "pl").hash, "equal commands hash alike")
    let copied = command.copy() as! UICommand
    check(copied !== command && copied == command && copied.title == "C", "a copy is equal")
    check(plain(command.description) == "<UICommand: @; title = C; action: doIt:>", "a command's description")

    // Observed: alternates are equal by modifier keys alone.
    let one = UICommandAlternate(_compatTitle: "A", action: #selector(MenuTestTarget.doIt(_:)), modifierFlags: .alternate)
    check(one == UICommandAlternate(_compatTitle: "B", action: #selector(NSObject.copy), modifierFlags: .alternate), "alternates with one set of keys are equal")
    check(one != UICommandAlternate(_compatTitle: "A", action: #selector(MenuTestTarget.doIt(_:)), modifierFlags: .shift), "other keys differ")
    check((one.copy() as AnyObject) === one && one.title == "A" && one.modifierFlags == .alternate, "an alternate is its own copy")

    let target = MenuTestTarget()
    command.performWithSender("s", target: target)
    check(target.log == ["doIt"] && command.sender == nil, "a command sends its action to the target")

    let a = UICommand.makeForTest("a", #selector(MenuTestTarget.doIt(_:)), "a")
    let b = UICommand.makeForTest("b", #selector(MenuTestTarget.doIt(_:)), "b")
    a.state = .on
    let group = makeMenu("", identifier: nil, options: .singleSelection, children: [a, b])
    b.state = .on
    check(a.state == .off && group.selectedElements == [b], "commands take part in single selection")
}

private extension UICommand {
    static func makeForTest(_ title: String, _ action: Selector, _ propertyList: Any?) -> UICommand {
        UICommand(_compatTitle: title, image: nil, action: action, propertyList: propertyList, alternates: [])
    }
}

private func keyCommand(_ input: String, _ flags: UIKeyModifierFlags, _ action: Selector, title: String = "", propertyList: Any? = nil) -> UIKeyCommand {
    let command = UIKeyCommand()
    command._compatConfigure(title: title, image: nil, action: action, input: input, modifierFlags: flags, propertyList: propertyList, alternates: [])
    return command
}

private func runKeyCommandTests() {
    // Observed defaults.
    let key = keyCommand("k", .command, #selector(MenuTestTarget.doIt(_:)))
    check(key.title == "" && key.input == "k" && key.modifierFlags == .command && key.propertyList == nil, "a key command's values")
    check(!key.wantsPriorityOverSystemBehavior && key.allowsAutomaticLocalization && key.allowsAutomaticMirroring, "and its defaults")
    let empty = UIKeyCommand()
    check(empty.title == "" && empty.input == nil && empty.action.map(NSStringFromSelector) == "_nop", "a key command made with init")
    // Observed: a key command made by keyCommandWithInput:modifierFlags:action: with a NULL action has none.
    typealias KeyFactory = @convention(c) (AnyClass, Selector, NSString, Int, Selector?) -> UIKeyCommand
    let keySelector = NSSelectorFromString("keyCommandWithInput:modifierFlags:action:")
    let keyFactory = unsafeBitCast(method_getImplementation(class_getClassMethod(UIKeyCommand.self, keySelector)!), to: KeyFactory.self)
    check(keyFactory(UIKeyCommand.self, keySelector, "n", 0, nil).action == nil, "a key command made without an action has none")

    // Observed: key commands are equal by key and modifiers, case and all.
    check(key == keyCommand("k", .command, #selector(NSObject.copy)), "actions do not matter")
    check(key != keyCommand("k", .shift, #selector(MenuTestTarget.doIt(_:))), "modifiers do")
    check(keyCommand("k", .command, #selector(MenuTestTarget.doIt(_:)), propertyList: "x") == keyCommand("k", .command, #selector(MenuTestTarget.doIt(_:)), propertyList: "y"), "property lists do not")
    check(key != keyCommand("K", .command, #selector(MenuTestTarget.doIt(_:))), "case does")
    check(!key.isEqual(UICommand.makeForTest("", #selector(MenuTestTarget.doIt(_:)), nil)), "a key command is not a plain command")

    // Observed descriptions.
    check(plain(keyCommand("k", .command, #selector(MenuTestTarget.doIt(_:)), title: "a").description) == "<UIKeyCommand: @; title = a; action: doIt:; input: k; modifierFlags: Cmd>", "a key command's description")
    check(plain(keyCommand("k", [], #selector(NSObject.copy)).description) == "<UIKeyCommand: @; action: copy; input: k>", "without modifiers")
    check(plain(keyCommand("k", [.control, .alternate, .shift, .command], #selector(NSObject.copy)).description).hasSuffix("modifierFlags: Ctrl-Opt-Shift-Cmd>"), "in the system's order")

    let titled = keyCommand("k", .command, #selector(MenuTestTarget.doIt(_:)), title: "a", propertyList: "x")
    let data = try? NSKeyedArchiver.archivedData(withRootObject: titled, requiringSecureCoding: true)
    let back = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIKeyCommand.self, from: $0) }
    check(back == titled && back?.title == "a" && back?.input == "k" && back?.propertyList as? String == "x", "a key command survives an archive")
    let copied = titled.copy() as! UIKeyCommand
    check(copied !== titled && copied == titled && copied.title == "a" && copied.propertyList as? String == "x", "a copy keeps the values")
    check(UIResponder().keyCommands == nil, "a plain responder has no key commands")
}

private func runMenuBuilderTests() {
    check(UIMenuSystem.main === UIMenuSystem.main && UIMenuSystem.context !== UIMenuSystem.main, "one main system and one context system")
    check(UIMenuSystem.context._compatRootMenu == nil, "the context system has no menu bar")

    let application = UIApplication.shared
    let previous = application.delegate
    let delegate = MenuTestDelegate()
    application.delegate = delegate
    defer { application.delegate = previous }
    UIMenuSystem.main.setNeedsRebuild()
    guard let root = UIMenuSystem.main._compatRootMenu else { return check(false, "the main system builds a menu bar") }
    check(delegate.builds == 1 && delegate.sawMainSystem, "the delegate builds the menu")
    check(root.identifier == .root, "the root is the root menu")
    check(root.children.compactMap { ($0 as? UIMenu)?.identifier.rawValue } == [
        "com.apple.menu.application", "com.apple.menu.file", "tools", "com.apple.menu.edit",
        "com.apple.menu.format", "com.apple.menu.view", "com.apple.menu.window",
    ], "inserted after File, Help removed, nothing for a missing sibling")
    let tools = root.children[2] as! UIMenu
    check(tools.children.map(\.title) == ["Hammer", "Saw", "Validated"], "inserted after an action, and the command validated")
    let edit = root.children[3] as! UIMenu
    check((edit.children.last as? UIMenu)?.identifier.rawValue == "last", "a child at the end")
    let view = root.children[5] as! UIMenu
    check(view.children.compactMap { ($0 as? UIMenu)?.identifier } == [.fullscreen, .sidebar, .toolbar], "children replaced by a block")
    check(UIMenuSystem.main._compatRootMenu === root && delegate.builds == 1, "kept until a rebuild is asked for")
    UIMenuSystem.main.setNeedsRebuild()
    _ = UIMenuSystem.main._compatRootMenu
    check(delegate.builds == 2, "built again when asked")

    let builder = MenuTreeBuilderForTest.make()
    check(builder.menu(for: .file)?.title == "File" && builder.menu(for: UIMenu.Identifier("nope")) == nil, "a builder finds menus")
    builder.replace(menu: .file, with: makeMenu("F2", identifier: "f2", children: []))
    check(builder.menu(for: .file) == nil && builder.menu(for: UIMenu.Identifier("f2"))?.title == "F2", "and replaces them")
}

/// A builder for the main system, reached through the system's own builds.
private enum MenuTreeBuilderForTest {
    final class Capture: UIResponder, UIApplicationDelegate {
        var builder: (any UIMenuBuilder)?
        override func buildMenu(with builder: any UIMenuBuilder) { self.builder = builder }
    }

    static func make() -> any UIMenuBuilder {
        let application = UIApplication.shared
        let previous = application.delegate
        let capture = Capture()
        application.delegate = capture
        defer { application.delegate = previous }
        UIMenuSystem.main.setNeedsRebuild()
        _ = UIMenuSystem.main._compatRootMenu
        return capture.builder!
    }
}

private func runContextMenuTests() {
    // Observed: a configuration's defaults.
    let first = UIContextMenuConfiguration(_compatIdentifier: nil, previewProvider: nil, actionProvider: nil)
    let second = UIContextMenuConfiguration(_compatIdentifier: nil, previewProvider: nil, actionProvider: nil)
    check(first.identifier is NSUUID && !(first.identifier as AnyObject).isEqual(second.identifier), "a new UUID each")
    check(first.badgeCount == Int.max && first.preferredMenuElementOrder == .automatic && first.secondaryItemIdentifiers.isEmpty, "the defaults")
    if #available(iOS 27.0, macCatalyst 27.0, *) { check(first.allowsTypeSelect, "type select is on") }

    let delegate = MenuTestInteractionDelegate()
    let interaction = UIContextMenuInteraction(delegate: delegate)
    check(interaction.view == nil && interaction.menuAppearance == .rich && interaction.delegate === delegate, "an interaction's values")
    let away = interaction.location(in: nil)
    check(away.x == .greatestFiniteMagnitude && away.y == .greatestFiniteMagnitude, "no location without a menu")
    check(!interaction._compatPresentMenu(atLocation: CGPoint(x: 1, y: 2)) && delegate.log == ["configuration 1.0,2.0"], "no menu without a configuration")

    let view = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 100))
    view.addInteraction(interaction)
    check(interaction.view === view && view.interactions.count == 1, "added to a view")

    var suggested: [UIMenuElement]?
    let action = makeAction("Open", image: nil, identifier: nil) { _ in }
    delegate.configuration = UIContextMenuConfiguration(_compatIdentifier: "id" as NSString, previewProvider: nil) { given in
        suggested = given
        return makeMenu("", identifier: "context", children: [action])
    }
    delegate.log = []
    check(interaction._compatPresentMenu(atLocation: CGPoint(x: 5, y: 6)), "a menu from a configuration")
    check(delegate.log == ["configuration 5.0,6.0", "display"] && suggested?.isEmpty == true, "the delegate is asked and told")
    check(interaction._compatVisibleMenu?.identifier.rawValue == "context", "the provider's menu is shown")
    check(interaction.location(in: view) == CGPoint(x: 5, y: 6), "the location in the view")
    interaction.updateVisibleMenu { $0.replacingChildren([]) }
    check(interaction._compatVisibleMenu?.children.isEmpty == true, "the visible menu can be updated")
    view.removeInteraction(interaction)
    check(delegate.log.last == "end" && interaction._compatVisibleMenu == nil && interaction.view == nil, "taking the interaction off ends the menu")
    interaction.dismissMenu()
    check(delegate.log.filter { $0 == "end" }.count == 1, "dismissing again says nothing")
}
