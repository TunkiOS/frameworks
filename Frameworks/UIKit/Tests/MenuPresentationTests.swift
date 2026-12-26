import Foundation
import QuartzCore
import UIKit

// Menus on screen, by the touches that open them and choose from them. Expectations marked "observed" were read from
// the system's UIKit on Mac Catalyst 27.0; what a menu shows follows Apple's documentation.

private var time: TimeInterval = 50_000

@MainActor private func texts(_ view: UIView) -> [String] {
    if view.isHidden || view.alpha == 0 { return [] }
    let own = (view as? UILabel)?.text.map { $0.isEmpty ? [] : [$0] } ?? []
    return own + view.subviews.flatMap { texts($0) }
}

/// A window with a view of its own under whatever menu is over it.
@MainActor final class MenuStage {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 600))
    let ground = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 600))
    init() {
        window.windowLevel = .alert
        window.makeKeyAndVisible()
        window.addSubview(ground)
    }

    /// The view the menu is in.
    var menu: UIView? { window.subviews.last === ground ? nil : window.subviews.last }
    /// Everything written in the menu, in the order of its rows.
    var shown: [String] { menu.map { texts($0) } ?? [] }

    func label(_ title: String, in view: UIView? = nil) -> UILabel? {
        guard let view = view ?? menu else { return nil }
        for child in view.subviews {
            if let label = child as? UILabel, label.text == title { return label }
            if let found = label(title, in: child) { return found }
        }
        return nil
    }

    func middle(_ view: UIView) -> CGPoint { view.convert(CGPoint(x: view.bounds.midX, y: view.bounds.midY), to: nil) }

    func tap(_ point: CGPoint) {
        time += 10
        fingerTap(window, point, at: time)
    }

    @discardableResult func choose(_ title: String) -> Bool {
        guard let label = label(title) else { return false }
        tap(middle(label))
        return true
    }

    /// Holds a finger still until a menu would open, and lifts it.
    func hold(_ point: CGPoint) {
        time += 10
        let finger = Finger(window, point.x, point.y, at: time)
        UIApplication.shared._compatAdvanceTime(to: time + 0.6)
        finger.up(at: time + 0.7)
    }

    func end() { window.isHidden = true }
}

@MainActor private func runElementTests() {
    let stage = MenuStage()
    defer { stage.end() }
    var log: [String] = []
    func action(_ title: String, _ attributes: UIMenuElement.Attributes = [], _ state: UIMenuElement.State = .off) -> UIAction {
        UIAction(title: title, attributes: attributes, state: state) { log.append($0.title) }
    }
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 20, y: 40, width: 100, height: 40)
    button.setTitle("Button", for: .normal)
    stage.ground.addSubview(button)
    var taps = 0
    button.addAction(UIAction { _ in taps += 1 }, for: .touchUpInside)
    button.addAction(UIAction { _ in log.append("menu event") }, for: .menuActionTriggered)
    let inner = UIMenu(title: "Inner", children: [action("Deep")])
    let inline = UIMenu(title: "Inline", options: .displayInline, children: [action("Flat")])
    button.menu = UIMenu(title: "Menu", children: [action("One"), action("Off", .disabled), action("Gone", .hidden), inline, inner])
    let middle = stage.middle(button)

    stage.tap(middle)
    check(stage.menu == nil && taps == 1, "a tap on a button with a menu is a tap")
    stage.hold(middle)
    check(stage.shown == ["Menu", "One", "Off", "Inline", "Flat", "Inner", "\u{203A}"] && log == ["menu event"], "holding opens its menu: \(stage.shown) \(log)")
    check(taps == 1, "and is no tap")
    log = []
    stage.choose("Off")
    check(stage.menu != nil && log.isEmpty, "a disabled element cannot be chosen")
    stage.choose("Inner")
    check(stage.shown.contains("Deep") && !stage.shown.contains("One") && log.isEmpty, "a menu in the menu opens: \(stage.shown)")
    stage.choose("Inner")
    check(stage.shown.contains("One") && !stage.shown.contains("Deep"), "and closes by the row over it")
    stage.choose("Flat")
    check(stage.menu == nil && log == ["Flat"], "an element is performed and the menu goes")

    // The header: with showsMenuAsPrimaryAction the menu shows on touch down.
    button.showsMenuAsPrimaryAction = true
    log = []
    time += 10
    let finger = Finger(stage.window, middle.x, middle.y, at: time)
    check(stage.menu != nil && log == ["menu event"], "a touch down shows the menu of a button whose primary action it is")
    if let one = stage.label("One") {
        let point = stage.middle(one)
        finger.move(point.x, point.y, at: time + 0.1)
    }
    finger.up(at: time + 0.2)
    check(stage.menu == nil && log == ["menu event", "One"] && taps == 1, "the finger may go on to an element: \(log)")
    button.performPrimaryAction()
    check(stage.menu != nil, "performing the primary action shows the menu")
    let under = stage.label("One").map { stage.middle($0).y > 80 } ?? false
    check(under, "under the button")
    log = []
    stage.tap(CGPoint(x: 300, y: 590))
    check(stage.menu == nil && log.isEmpty, "a touch beside the menu puts it away")
    button.isEnabled = false
    stage.tap(middle)
    check(stage.menu == nil, "a disabled button shows none")
    button.isEnabled = true
    button.performPrimaryAction()
    button.removeFromSuperview()
    check(stage.menu == nil, "the menu goes with the button")

    // Low in the window the menu goes above, its first element nearest to the button.
    button.frame.origin.y = 540
    stage.ground.addSubview(button)
    button.performPrimaryAction()
    if let one = stage.label("One"), let off = stage.label("Off") {
        check(stage.middle(one).y < 540 && stage.middle(off).y < stage.middle(one).y, "a menu above its button starts at the button")
    } else { check(false, "a menu above its button") }
    stage.tap(CGPoint(x: 1, y: 1))
    button.preferredMenuElementOrder = .fixed
    button.performPrimaryAction()
    if let one = stage.label("One"), let off = stage.label("Off") {
        check(stage.middle(off).y < 540 && stage.middle(one).y < stage.middle(off).y, "unless its order is fixed")
    } else { check(false, "a menu in a fixed order") }
    stage.tap(CGPoint(x: 1, y: 1))
}

private final class CommandTaker: UIButton {
    var log: [String] = []
    @objc func takes(_ sender: Any?) { log.append("takes \((sender as? UICommand)?.propertyList ?? "-")") }
    /// Set to what tells whether the command being performed is on.
    var isOn: () -> Bool = { false }
    @objc func takesOne(_ sender: Any?) { log.append(isOn() ? "on" : "off") }
    override func validate(_ command: UICommand) { if command.title == "Command" { command.title = "Valid" } }
}

@MainActor private func runLiveElementTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 20, y: 40, width: 100, height: 40)
    button.showsMenuAsPrimaryAction = true
    stage.ground.addSubview(button)

    // Deferred elements show a place holder until their provider answers.
    var answer: (([UIMenuElement]) -> Void)?
    var asked = 0
    button.menu = UIMenu(children: [UIAction(title: "First") { _ in }, UIDeferredMenuElement { asked += 1; answer = $0 }])
    button.performPrimaryAction()
    let waiting = stage.shown
    check(waiting.count == 2 && waiting[0] == "First" && asked == 1, "a deferred element is waited for: \(waiting)")
    var late = false
    answer?([UIAction(title: "Late") { _ in late = true }])
    check(stage.shown == ["First", "Late"], "and shows what it was given: \(stage.shown)")
    stage.choose("Late")
    check(late && stage.menu == nil, "which can be chosen")

    // An element that keeps the menu shows its new state in it.
    button.menu = UIMenu(children: [UIAction(title: "Stay", attributes: .keepsMenuPresented) { $0.state = $0.state == .on ? .off : .on }])
    button.performPrimaryAction()
    check(stage.shown == ["Stay"], "an element that is off has no mark")
    stage.choose("Stay")
    check(stage.shown == ["Stay", "\u{2713}"] && stage.menu != nil, "an element that keeps the menu shows its state: \(stage.shown)")
    stage.tap(CGPoint(x: 300, y: 590))

    // Small and medium elements stand beside each other.
    let sized = UIMenu(options: .displayInline, preferredElementSize: .medium, children: ["A", "B", "C", "D"].map { UIAction(title: $0) { _ in } })
    button.menu = UIMenu(children: [sized])
    button.performPrimaryAction()
    let places = ["A", "B", "C", "D"].compactMap { stage.label($0).map(stage.middle) }
    check(places.count == 4 && places[0].y == places[2].y && places[0].x < places[1].x && places[3].y > places[0].y, "three medium elements to a row: \(places)")
    stage.tap(CGPoint(x: 300, y: 590))

    // Commands: the one that would perform it is asked to validate, and one nothing performs is disabled.
    let taker = CommandTaker(frame: button.frame)
    taker.showsMenuAsPrimaryAction = true
    stage.ground.addSubview(taker)
    taker.menu = UIMenu(children: [UICommand(title: "Command", action: #selector(CommandTaker.takes(_:)), propertyList: "p"), UICommand(title: "Nobody", action: Selector(("nobodyTakesThis:")))])
    taker.performPrimaryAction()
    check(stage.shown == ["Valid", "Nobody"], "commands are validated: \(stage.shown)")
    stage.choose("Nobody")
    check(stage.menu != nil, "a command nothing performs is disabled")
    stage.choose("Valid")
    check(taker.log == ["takes p"] && stage.menu == nil, "a command is sent: \(taker.log)")

    // A bar button item shows its menu beside where a bar draws it.
    var performed: Any?
    let item = UIBarButtonItem(title: "Item", menu: UIMenu(children: [UIAction(title: "Bar") { performed = $0.sender }]))
    check(!item._compatShowMenu(from: UIView(), rect: .zero), "no menu outside of a window")
    check(item._compatPerformFromSender(stage.ground) && stage.shown == ["Bar"], "an item with only a menu shows it")
    stage.choose("Bar")
    check(performed as AnyObject? === item && stage.menu == nil, "the item is the sender")
    item.isEnabled = false
    check(!item._compatShowMenu(from: stage.ground, rect: .zero), "a disabled item shows none")
}

@MainActor private func runSelectionTests() {
    func leaves(_ menu: UIMenu) -> [UIAction] { menu.children.flatMap { ($0 as? UIMenu).map(leaves) ?? [$0 as? UIAction].compactMap { $0 } } }
    func states(_ menu: UIMenu) -> [Int] { leaves(menu).map(\.state.rawValue) }
    var seen: [Int] = []
    func action(_ title: String, _ state: UIMenuElement.State = .off) -> UIAction { UIAction(title: title, state: state) { seen.append($0.state.rawValue) } }

    // Observed: single selection reaches into the menus within; the first that is on stays on, and performing an
    // element turns it on before its handler runs.
    let nested = UIMenu(options: .singleSelection, children: [action("a", .on), UIMenu(options: .displayInline, children: [action("b", .on), action("c")]), UIMenu(children: [action("d", .on)])])
    check(states(nested) == [1, 0, 0, 0], "one element of all menus within is on: \(states(nested))")
    leaves(nested)[2].performWithSender(nil, target: nil)
    check(states(nested) == [0, 0, 1, 0] && seen == [1], "performing one turns it on first: \(states(nested)) \(seen)")
    leaves(nested)[2].performWithSender(nil, target: nil)
    check(states(nested) == [0, 0, 1, 0], "and again leaves it on")
    let free = UIMenu(children: [action("a")])
    leaves(free)[0].performWithSender(nil, target: nil)
    check(states(free) == [0], "other menus keep their states")

    // Observed: a pop-up button keeps one element on and takes its title.
    let button = UIButton(type: .system)
    button.setTitle("Old", for: .normal)
    let original = action("x")
    button.menu = UIMenu(children: [original, action("y"), action("z")])
    check(button.menu?.children[0] !== original && button.menu === button.menu, "a button has a copy of its menu")
    button.changesSelectionAsPrimaryAction = true
    check(button.currentTitle == "Old" && states(button.menu!) == [0, 0, 0], "a button that is tapped keeps its title")
    button.showsMenuAsPrimaryAction = true
    check(button.currentTitle == "x" && states(button.menu!) == [1, 0, 0], "a pop-up button shows its first element")
    leaves(button.menu!)[1].performWithSender(button, target: nil)
    check(button.currentTitle == "y" && states(button.menu!) == [0, 1, 0], "then the one chosen")
    leaves(button.menu!)[2].state = .on
    check(button.currentTitle == "z" && states(button.menu!) == [0, 0, 1], "or turned on")
    button.sendActions(for: .touchUpInside)
    check(!button.isSelected, "a pop-up button is not selected by a tap")
    button.menu = UIMenu(children: [action("p"), action("q", .on)])
    check(button.currentTitle == "q", "a new menu gives a new title")
    let last = button.menu!
    button.changesSelectionAsPrimaryAction = false
    leaves(last)[0].state = .on
    check(button.currentTitle == "q" && states(last) == [1, 1], "a button that stopped keeps the title and the states")
    let item = UIBarButtonItem(title: "Item", menu: UIMenu(children: [action("A"), action("B", .on)]))
    item.changesSelectionAsPrimaryAction = true
    check(item.title == "B", "a bar button item takes the title too")

    // Observed: an item has a copy of its menu, and follows it only without a primary action.
    let own = action("M"), given = UIMenu(children: [own, action("N")])
    let copied = UIBarButtonItem(title: "Item", menu: given)
    check(copied.menu !== given && copied.menu === copied.menu && copied.menu?.children[0] !== own, "an item has a copy of its menu")
    copied.changesSelectionAsPrimaryAction = true
    check(copied.title == "M" && states(copied.menu!) == [1, 0] && own.state == .off, "the program's own element stays off")
    copied.primaryAction = action("Q")
    leaves(copied.menu!)[1].state = .on
    check(copied.title == "Q" && states(copied.menu!) == [1, 1], "an item given a primary action stops following its menu: \(copied.title ?? "-")")
    let acting = UIBarButtonItem(primaryAction: action("P"), menu: given)
    acting.changesSelectionAsPrimaryAction = true
    check(acting.title == "P" && states(acting.menu!) == [0, 0], "a primary action gives the title")
    acting.primaryAction = nil
    check(acting.title == "M" && states(acting.menu!) == [1, 0], "and without it the menu does: \(acting.title ?? "-")")

    // Observed: commands are turned on as actions are.
    let stage = MenuStage()
    defer { stage.end() }
    let taker = CommandTaker(frame: CGRect(x: 20, y: 40, width: 100, height: 40))
    stage.ground.addSubview(taker)
    func command(_ title: String, _ state: UIMenuElement.State = .off) -> UICommand {
        UICommand(title: title, action: #selector(CommandTaker.takesOne(_:)), propertyList: title, state: state)
    }
    let commands = [command("a", .on), command("b"), command("c")]
    let single = UIMenu(options: .singleSelection, children: commands)
    taker.isOn = { commands[1].state == .on }
    commands[1].performWithSender(nil, target: taker)
    check(commands.map(\.state.rawValue) == [0, 1, 0] && taker.log == ["on"], "performing a command turns it on first: \(taker.log)")
    commands[1].performWithSender(nil, target: taker)
    check(commands.map(\.state.rawValue) == [0, 1, 0], "and again leaves it on")
    taker.log = []
    taker.showsMenuAsPrimaryAction = true
    taker.menu = single
    taker.isOn = { [weak taker] in (taker?.menu?.children.last as? UICommand)?.state == .on }
    taker.performPrimaryAction()
    stage.choose("c")
    check((taker.menu?.children as? [UICommand])?.map(\.state.rawValue) == [0, 0, 1] && taker.log == ["on"], "choosing one does too: \(taker.log)")
}

/// The scroll view of a menu on screen, the outermost one.
@MainActor private func scroller(_ view: UIView?) -> UIScrollView? {
    guard let view else { return nil }
    return view as? UIScrollView ?? view.subviews.lazy.compactMap { scroller($0) }.first
}

@MainActor private func runScrolledMenuTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 20, y: 40, width: 100, height: 40)
    button.showsMenuAsPrimaryAction = true
    stage.ground.addSubview(button)
    func rows(_ count: Int) -> [UIMenuElement] {
        (0..<count).map { UIAction(title: "Row \($0)", attributes: .keepsMenuPresented) { $0.state = $0.state == .on ? .off : .on } }
    }
    var answer: (([UIMenuElement]) -> Void)?
    let palette = UIMenu(options: [.displayInline, .displayAsPalette], children: (0..<20).map { UIAction(title: "P\($0)") { _ in } })
    let inner = UIMenu(title: "Inner", children: rows(30))
    button.menu = UIMenu(children: [palette] + rows(40) + [inner, UIDeferredMenuElement.uncached { answer = $0 }])
    button.performPrimaryAction()
    guard let scroll = scroller(stage.menu), let strip = scroller(scroll.subviews.first { $0 is UIScrollView }) else { return check(false, "a menu that scrolls") }
    check(scroll.contentOffset == .zero && scroll.contentSize.height > 1_600, "a long menu starts at its first element")
    strip.contentOffset.x = 70
    scroll.contentOffset.y = 600
    stage.choose("Row 18")
    let marked = stage.shown.contains("\u{2713}")
    check(marked && scroll.contentOffset.y == 600, "a menu that is kept stays scrolled: \(scroll.contentOffset)")
    check(scroller(scroll.subviews.first { $0 is UIScrollView })?.contentOffset.x == 70, "and its palette")
    answer?([UIAction(title: "Late") { _ in }])
    check(stage.shown.contains("Late") && scroll.contentOffset.y == 600, "also when a deferred element answers")
    scroll.contentOffset.y = scroll.contentSize.height - scroll.bounds.height
    stage.choose("Inner")
    check(stage.shown.contains("Row 29") && scroll.contentOffset == .zero, "a menu in the menu starts at its first element")
    stage.choose("Inner")
    check(stage.shown.contains("Row 39") && scroll.contentOffset == .zero, "and so does the menu that is gone back to")
    stage.tap(CGPoint(x: 300, y: 5))

    // Above its button the menu starts at the bottom, and stays as far from there.
    button.frame.origin.y = 540
    button.menu = UIMenu(children: rows(40))
    button.performPrimaryAction()
    if let scroll = scroller(stage.menu), scroll.contentSize.height > scroll.bounds.height {
        let bottom = scroll.contentSize.height - scroll.bounds.height
        check(scroll.contentOffset.y == bottom, "a menu above its button starts at the bottom")
        scroll.contentOffset.y = bottom - 440
        let shown = stage.shown.count
        if let row = (0..<40).first(where: { stage.label("Row \($0)").map { stage.middle($0).y > 200 && stage.middle($0).y < 300 } ?? false }) { stage.choose("Row \(row)") }
        check(stage.shown.count == shown + 1 && scroll.contentOffset.y == bottom - 440, "and stays scrolled too: \(scroll.contentOffset)")
    } else { check(false, "a long menu above its button") }
    stage.tap(CGPoint(x: 300, y: 5))

    // An updated menu that is shorter is scrolled as far as it goes.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 60))
    stage.ground.addSubview(view)
    let owner = MenuOwner()
    let interaction = UIContextMenuInteraction(delegate: owner)
    view.addInteraction(interaction)
    stage.hold(CGPoint(x: 50, y: 30))
    interaction.updateVisibleMenu { $0.replacingChildren(rows(40)) }
    if let scroll = scroller(stage.menu) {
        scroll.contentOffset.y = 900
        interaction.updateVisibleMenu { $0.replacingChildren(rows(20)) }
        check(scroll.contentOffset.y == scroll.contentSize.height - scroll.bounds.height && scroll.contentOffset.y > 0, "a shorter menu shows its end: \(scroll.contentOffset)")
    } else { check(false, "an updated menu that scrolls") }
    interaction.dismissMenu()
}

@MainActor private func runPreviewTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let view = UIView(frame: CGRect(x: 40, y: 100, width: 80, height: 60))
    view.backgroundColor = .red
    stage.ground.addSubview(view)
    let owner = MenuOwner()
    let interaction = UIContextMenuInteraction(delegate: owner)
    view.addInteraction(interaction)
    let point = CGPoint(x: 60, y: 120)
    /// The previews over the window: what comes between the shade and the menu, without the badge.
    func previews() -> [UIView] { (stage.menu?.subviews.dropFirst().dropLast() ?? []).filter { !($0 is UILabel) } }
    func mask(_ preview: UIView?) -> CAShapeLayer? { preview?.subviews.first?.layer.mask as? CAShapeLayer }
    func isNear(_ a: CGRect?, _ b: CGRect) -> Bool {
        guard let a else { return false }
        return abs(a.minX - b.minX) < 0.01 && abs(a.minY - b.minY) < 0.01 && abs(a.width - b.width) < 0.01 && abs(a.height - b.height) < 0.01
    }
    func preview(at center: CGPoint, visible: CGRect? = nil) -> UITargetedPreview {
        let parameters = UIPreviewParameters()
        if let visible { parameters.visiblePath = UIBezierPath(rect: visible) }
        return UITargetedPreview(view: view, parameters: parameters, target: UIPreviewTarget(container: stage.ground, center: center))
    }

    // The delegate's previews go where their targets are, clipped to their paths.
    owner.highlight = preview(at: CGPoint(x: 150, y: 200), visible: CGRect(x: 10, y: 5, width: 50, height: 40))
    owner.dismissal = preview(at: CGPoint(x: 200, y: 300))
    stage.hold(point)
    let shown = previews().first
    check(previews().count == 1 && shown?.bounds.size == owner.highlight?.size, "the delegate's preview shows: \(String(describing: shown))")
    check(shown.map { CGPoint(x: $0.frame.midX, y: $0.frame.midY) } == CGPoint(x: 150, y: 200), "where its target is")
    check(isNear(mask(shown)?.path?.boundingBoxOfPath, CGRect(x: 10, y: 5, width: 50, height: 40)), "clipped to its visible path: \(String(describing: mask(shown)?.path?.boundingBoxOfPath))")
    check(isNear(shown?.layer.shadowPath?.boundingBoxOfPath, CGRect(x: 10, y: 5, width: 50, height: 40)), "which casts the shadow")
    if let open = stage.label("Open"), let shown { check(stage.middle(open).y > shown.frame.maxY, "the menu is under it") }
    interaction.dismissMenu()
    check(shown.map { CGPoint(x: $0.frame.midX, y: $0.frame.midY) } == CGPoint(x: 200, y: 300) && stage.menu == nil, "it goes to the dismissal preview's target")

    // More items than one have a preview each and a number.
    owner.others = ["second", "third"]
    owner.log = []
    stage.hold(point)
    check(Set(owner.log.dropFirst().prefix(3)) == ["highlight id", "highlight second", "highlight third"], "each item is asked for: \(owner.log)")
    check(previews().count == 3 && stage.shown.contains("3"), "and the number of them shows: \(stage.shown)")
    interaction.dismissMenu()
    owner.badge = 7
    stage.hold(point)
    check(stage.shown.contains("7"), "a configuration's own number is preferred: \(stage.shown)")
    interaction.dismissMenu()
    owner.others = []
    owner.badge = nil
    stage.hold(point)
    check(stage.shown == ["Open"], "one item has no number")
    interaction.dismissMenu()

    // A preview made smaller for the menu keeps its shape.
    view.frame = CGRect(x: 0, y: 0, width: 300, height: 900)
    owner.highlight = preview(at: CGPoint(x: 150, y: 450), visible: CGRect(x: 0, y: 0, width: 150, height: 450))
    stage.hold(point)
    if let small = previews().first {
        let size = small.bounds.size, half = CGRect(x: 0, y: 0, width: size.width / 2, height: size.height / 2)
        check(size.height < 600 && abs(size.width / size.height - 1.0 / 3) < 0.001, "a tall preview is made smaller: \(size)")
        check(isNear(mask(small)?.path?.boundingBoxOfPath, half) && mask(small)?.frame.size == size, "with its visible path: \(String(describing: mask(small)?.path?.boundingBoxOfPath))")
        check(isNear(small.layer.shadowPath?.boundingBoxOfPath, half), "and its shadow")
    } else { check(false, "a tall preview") }
    interaction.dismissMenu()

    // A view that stays too tall is covered by the menu.
    owner.highlight = nil
    view.frame = CGRect(x: 0, y: 0, width: 320, height: 2500)
    stage.hold(point)
    if let card = stage.menu?.subviews.last, let open = stage.label("Open") {
        check(card.frame.height >= 44 && stage.window.bounds.contains(card.frame) && stage.window.bounds.contains(stage.middle(open)), "a very tall view leaves its menu in sight: \(card.frame)")
    } else { check(false, "the menu of a very tall view") }
    interaction.dismissMenu()
}

@MainActor private func runNestedMenuTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let outer = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), inner = UIView(frame: CGRect(x: 20, y: 20, width: 80, height: 80))
    stage.ground.addSubview(outer)
    outer.addSubview(inner)
    let outerOwner = MenuOwner(), innerOwner = MenuOwner()
    let outerMenu = UIContextMenuInteraction(delegate: outerOwner), innerMenu = UIContextMenuInteraction(delegate: innerOwner)
    outer.addInteraction(outerMenu)
    inner.addInteraction(innerMenu)
    let mouse = Mouse(stage.window)
    func click(_ x: CGFloat, _ y: CGFloat) {
        time += 10
        mouse.time = time
        mouse.down(CGPoint(x: x, y: y), button: .secondary)
        mouse.up(CGPoint(x: x, y: y))
        time = mouse.time
    }
    click(50, 50)
    check(innerMenu._compatVisibleMenu != nil && outerMenu._compatVisibleMenu == nil && outerOwner.log.isEmpty && stage.window.subviews.count == 2,
          "the secondary button opens the innermost menu only: \(innerOwner.log) \(outerOwner.log) \(stage.window.subviews.count)")
    innerMenu.dismissMenu()
    click(150, 150)
    check(innerMenu._compatVisibleMenu == nil && outerMenu._compatVisibleMenu != nil, "and the outer one beside the inner view")
    outerMenu.dismissMenu()
    innerOwner.gives = false
    click(50, 50)
    check(innerMenu._compatVisibleMenu == nil && outerMenu._compatVisibleMenu != nil, "or when the inner view gives none")
    outerMenu.dismissMenu()

    // A button that opens its menu as a touch lands.
    let button = UIButton(frame: inner.frame)
    button.menu = UIMenu(children: [UIAction(title: "Button") { _ in }])
    button.showsMenuAsPrimaryAction = true
    inner.removeFromSuperview()
    outer.addSubview(button)
    outerOwner.log = []
    click(50, 50)
    check(stage.shown == ["Button"] && outerOwner.log.isEmpty, "a button's menu opens without the one around it: \(stage.shown)")
    stage.tap(CGPoint(x: 310, y: 590))
}

/// A delegate that records what it is asked and told.
private final class MenuOwner: NSObject, UIContextMenuInteractionDelegate {
    var log: [String] = []
    var controller: UIViewController?
    var commits = UIContextMenuInteractionCommitStyle.dismiss
    var gives = true
    var highlight: UITargetedPreview?, dismissal: UITargetedPreview?
    /// The other items the menu is for, and the number to show.
    var others: [String] = [], badge: Int?
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        log.append("asked \(Int(location.x)),\(Int(location.y))")
        guard gives else { return nil }
        let configuration = UIContextMenuConfiguration(identifier: "id" as NSString, previewProvider: controller.map { made in { made } }) { _ in
            UIMenu(children: [UIAction(title: "Open") { [weak self] _ in self?.log.append("open") }])
        }
        configuration.secondaryItemIdentifiers = Set(others.map { $0 as NSString })
        if let badge { configuration.badgeCount = badge }
        return configuration
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration, highlightPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        log.append("highlight \(identifier)")
        return highlight
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration, dismissalPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        log.append("dismissal \(identifier)")
        return dismissal
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        log.append("display")
        animator?.addAnimations { self.log.append("displaying") }
        animator?.addCompletion { self.log.append("displayed") }
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        log.append("end")
        animator?.addCompletion { self.log.append("ended") }
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willPerformPreviewActionForMenuWith configuration: UIContextMenuConfiguration, animator: any UIContextMenuInteractionCommitAnimating) {
        log.append("preview \(animator.previewViewController === controller)")
        animator.preferredCommitStyle = commits
        animator.addCompletion { self.log.append("committed \(self.controller?.view.superview == nil)") }
    }
}

@MainActor private func runContextMenuPresentationTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let view = UIView(frame: CGRect(x: 40, y: 100, width: 80, height: 60))
    view.backgroundColor = .red
    stage.ground.addSubview(view)
    let owner = MenuOwner()
    let interaction = UIContextMenuInteraction(delegate: owner)
    view.addInteraction(interaction)
    let point = CGPoint(x: 50, y: 120)

    stage.tap(point)
    check(owner.log.isEmpty, "a tap asks for no menu")
    stage.hold(point)
    check(owner.log == ["asked 10,20", "highlight id", "display", "displaying", "displayed"], "holding asks the delegate: \(owner.log)")
    check(stage.shown == ["Open"], "and shows the menu")
    if let open = stage.label("Open") { check(stage.middle(open).y > 160, "under what it is for") }
    owner.log = []
    stage.choose("Open")
    check(owner.log == ["dismissal id", "end", "ended", "open"] && stage.menu == nil, "choosing ends the menu, then performs: \(owner.log)")

    // The secondary button opens it at once.
    owner.log = []
    time += 10
    let mouse = Mouse(stage.window)
    mouse.time = time
    mouse.down(point, button: .secondary)
    mouse.up(point)
    time = mouse.time
    check(stage.shown == ["Open"], "the secondary button opens the menu")
    interaction.updateVisibleMenu { $0.replacingChildren($0.children + [UIAction(title: "More") { _ in }]) }
    check(stage.shown == ["Open", "More"], "an updated menu shows")
    interaction.dismissMenu()
    check(stage.menu == nil, "a program may put it away")

    // A controller's view as the preview.
    let controller = UIViewController()
    controller.preferredContentSize = CGSize(width: 200, height: 120)
    owner.controller = controller
    owner.log = []
    stage.hold(point)
    check(controller.view.window === stage.window && controller.view.bounds.size == CGSize(width: 200, height: 120), "the preview is the controller's view")
    owner.log = []
    owner.commits = .pop
    let middle = controller.view.window == nil ? .zero : stage.middle(controller.view)
    stage.tap(middle)
    check(owner.log == ["preview true", "end", "ended", "committed true"] && stage.menu == nil, "a tap on the preview: \(owner.log)")

    // The view leaves the window.
    owner.controller = nil
    stage.hold(point)
    check(stage.menu != nil, "shown again")
    view.removeFromSuperview()
    check(stage.menu == nil && interaction._compatVisibleMenu == nil, "the menu goes with its view")
}

@MainActor func runMenuPresentationTests() {
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    runElementTests()
    runLiveElementTests()
    runSelectionTests()
    runScrolledMenuTests()
    runContextMenuPresentationTests()
    runPreviewTests()
    runNestedMenuTests()
    runListContextMenuTests()
}

private final class MenuRows: NSObject, UITableViewDataSource, UITableViewDelegate, UICollectionViewDataSource, UICollectionViewDelegate {
    var log: [String] = []
    private func menu(_ title: String) -> UIContextMenuConfiguration {
        UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in UIMenu(children: [UIAction(title: title) { [weak self] _ in self?.log.append(title) }]) }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 3 }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell { UITableViewCell() }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) { log.append("select") }
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? { indexPath.row == 2 ? nil : menu("Row \(indexPath.row)") }
    func tableView(_ tableView: UITableView, willDisplayContextMenu configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) { log.append("display") }
    func tableView(_ tableView: UITableView, willEndContextMenuInteraction configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) { log.append("end") }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 4 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell { collectionView.dequeueReusableCell(withReuseIdentifier: "c", for: indexPath) }
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? { menu("Items \(indexPaths.map(\.item))") }
}

@MainActor private func runListContextMenuTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let rows = MenuRows()
    let table = UITableView(frame: CGRect(x: 0, y: 0, width: 320, height: 300), style: .plain)
    table.rowHeight = 50
    table.dataSource = rows
    check(table.contextMenuInteraction == nil, "a table has no interaction before its delegate gives menus")
    table.delegate = rows
    check(table.contextMenuInteraction != nil && table.interactions.contains { $0 === table.contextMenuInteraction }, "and one from then on")
    stage.ground.addSubview(table)
    table.layoutIfNeeded()
    stage.hold(CGPoint(x: 100, y: 75))
    check(stage.shown == ["Row 1"] && rows.log == ["display"], "holding a row shows its menu: \(stage.shown) \(rows.log)")
    stage.choose("Row 1")
    check(rows.log == ["display", "end", "Row 1"] && table.indexPathForSelectedRow == nil, "the row is not selected: \(rows.log)")
    stage.hold(CGPoint(x: 100, y: 125))
    check(stage.menu == nil, "a row without a configuration has no menu")
    rows.log = []
    stage.tap(CGPoint(x: 100, y: 25))
    check(rows.log == ["select"], "a tap still selects")

    let layout = UICollectionViewFlowLayout()
    layout.itemSize = CGSize(width: 60, height: 60)
    let grid = UICollectionView(frame: CGRect(x: 0, y: 300, width: 320, height: 200), collectionViewLayout: layout)
    grid.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "c")
    grid.dataSource = rows
    grid.delegate = rows
    grid.allowsMultipleSelection = true
    stage.ground.addSubview(grid)
    grid.layoutIfNeeded()
    check(grid.contextMenuInteraction != nil, "a collection view has one too")
    func center(_ item: Int) -> CGPoint { grid.cellForItem(at: IndexPath(item: item, section: 0)).map(stage.middle) ?? .zero }
    stage.hold(center(1))
    check(stage.shown == ["Items [1]"], "an item's menu: \(stage.shown)")
    stage.choose("Items [1]")
    grid.selectItem(at: IndexPath(item: 0, section: 0), animated: false, scrollPosition: [])
    grid.selectItem(at: IndexPath(item: 1, section: 0), animated: false, scrollPosition: [])
    stage.hold(center(1))
    check(stage.shown == ["2", "Items [0, 1]"], "a selected item's menu is for all of them, and says how many: \(stage.shown)")
    stage.tap(CGPoint(x: 1, y: 1))
    stage.hold(center(2))
    check(stage.shown == ["Items [2]"], "another's for itself")
    stage.tap(CGPoint(x: 1, y: 1))
    stage.hold(CGPoint(x: 160, y: 490))
    check(stage.shown == ["Items []"], "beside the items the menu is for none")
}
