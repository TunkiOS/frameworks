import Foundation
import UIKit

// Menus opened by touches on the bars, chosen from by keys, and offered the responder chain's elements. A program
// cannot make these events on the system, so what is checked follows Apple's documentation.

private var time: TimeInterval = 80_000

@MainActor func runMenuOpeningTests() {
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    runBarMenuTests()
    runMenuKeyTests()
    runSuggestedActionTests()
    runItemPreviewTests()
}

@MainActor private func press(_ usage: UIKeyboardHIDUsage, _ characters: String = "", _ modifiers: UIKeyModifierFlags = []) {
    time += 0.1
    Key(usage, characters, modifiers, at: time).up(at: time + 0.05)
}

@MainActor private func runBarMenuTests() {
    let stage = MenuStage()
    defer { stage.end() }
    var log: [String] = []
    func menu(_ title: String) -> UIMenu { UIMenu(children: [UIAction(title: title) { log.append("\(title) \(($0.sender as? UIBarButtonItem)?.title ?? "-")") }]) }
    let toolbar = UIToolbar(frame: CGRect(x: 0, y: 500, width: 320, height: 44))
    let plain = UIBarButtonItem(title: "Plain", menu: menu("From plain"))
    let both = UIBarButtonItem(title: "Both", primaryAction: UIAction(title: "Both") { _ in log.append("action") }, menu: menu("From both"))
    toolbar.items = [plain, UIBarButtonItem(systemItem: .flexibleSpace), both]
    stage.ground.addSubview(toolbar)
    stage.window.layoutIfNeeded()
    let left = CGPoint(x: 30, y: 522), right = CGPoint(x: 290, y: 522)

    time += 10
    let finger = Finger(stage.window, left.x, left.y, at: time)
    check(stage.shown == ["From plain"], "a touch on an item with only a menu opens it: \(stage.shown)")
    if let label = stage.label("From plain") {
        let point = stage.middle(label)
        check(point.y < 500, "over the bar")
        finger.move(point.x, point.y, at: time + 0.1)
    }
    finger.up(at: time + 0.2)
    check(stage.menu == nil && log == ["From plain Plain"], "and the finger goes on to an element: \(log)")

    log = []
    stage.tap(right)
    check(stage.menu == nil && log == ["action"], "a tap on an item with an action does it: \(log)")
    stage.hold(right)
    check(stage.shown == ["From both"] && log == ["action"], "holding it opens its menu: \(stage.shown) \(log)")
    if let card = stage.menu?.subviews.last { check(card.frame.maxX > 280, "beside the item: \(card.frame)") }
    stage.tap(CGPoint(x: 5, y: 5))
    plain.isEnabled = false
    stage.tap(left)
    check(stage.menu == nil, "a disabled item opens nothing")

    // A navigation bar does the same, and a menu can be given to an item that is in the bar already.
    let bar = UINavigationBar(frame: CGRect(x: 0, y: 40, width: 320, height: 44))
    let item = UINavigationItem(title: "Title"), late = UIBarButtonItem(title: "Late", style: .plain, target: nil, action: nil)
    item.rightBarButtonItem = late
    bar.items = [item]
    stage.ground.addSubview(bar)
    stage.window.layoutIfNeeded()
    late.menu = menu("From late")
    stage.tap(CGPoint(x: 290, y: 62))
    check(stage.shown == ["From late"], "a navigation bar opens its items' menus: \(stage.shown)")
    if let label = stage.label("From late") { check(stage.middle(label).y > 84, "under the bar") }
    stage.choose("From late")
    check(log.last == "From late Late" && stage.menu == nil, "an element is told of the item: \(log)")
}

/// What is highlighted in a menu: the titles of rows with a filled background.
@MainActor private func highlighted(_ view: UIView?) -> [String] {
    guard let view else { return [] }
    if view.backgroundColor == .systemFill { return view.subviews.compactMap { ($0 as? UILabel)?.text }.prefix(1).map { $0 } }
    return view.subviews.flatMap { highlighted($0) }
}


@MainActor private func runMenuKeyTests() {
    let stage = MenuStage()
    defer { stage.end() }
    var log: [String] = []
    func action(_ title: String, _ attributes: UIMenuElement.Attributes = []) -> UIAction {
        UIAction(title: title, attributes: attributes) { log.append($0.title) }
    }
    let field = UITextField(frame: CGRect(x: 20, y: 200, width: 100, height: 30))
    stage.ground.addSubview(field)
    _ = field.becomeFirstResponder()
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 20, y: 40, width: 100, height: 40)
    button.showsMenuAsPrimaryAction = true
    stage.ground.addSubview(button)
    let strip = UIMenu(options: .displayInline, preferredElementSize: .medium, children: [action("A"), action("B"), action("C")])
    button.menu = UIMenu(children: [action("Copy"), action("Off", .disabled), action("Close All"), strip, UIMenu(title: "More", children: [action("Deep"), action("Deeper")])])
    func open() { time += 10; button.performPrimaryAction() }
    let down = UIKeyboardHIDUsage.keyboardDownArrow, up = UIKeyboardHIDUsage.keyboardUpArrow
    let left = UIKeyboardHIDUsage.keyboardLeftArrow, right = UIKeyboardHIDUsage.keyboardRightArrow

    open()
    press(down)
    check(highlighted(stage.menu) == ["Copy"], "Down starts at the first element: \(highlighted(stage.menu))")
    press(down)
    check(highlighted(stage.menu) == ["Close All"], "and passes over a disabled one")
    press(down)
    check(highlighted(stage.menu) == ["B"], "to the closest of a strip")
    press(right)
    check(highlighted(stage.menu) == ["C"], "where Right goes to the one beside it")
    press(down)
    press(right)
    check(stage.shown.contains("Deep") && highlighted(stage.menu) == ["Deep"], "Right opens a menu at its first element: \(stage.shown)")
    press(left)
    check(stage.shown.contains("Copy") && highlighted(stage.menu) == ["More"], "Left goes back to where it is")
    press(up)
    press(.keyboardReturnOrEnter, "\n")
    check(stage.menu == nil && log.count == 1 && ["A", "B", "C"].contains(log[0]), "Return chooses: \(log)")

    log = []
    open()
    press(.keyboardC, "c")
    check(highlighted(stage.menu) == ["Copy"], "typing goes to a title that starts so")
    press(.keyboardL, "l")
    check(highlighted(stage.menu) == ["Close All"], "and follows the word")
    press(.keyboardSpacebar, " ")
    check(stage.menu != nil && log.isEmpty, "a space belongs to a word being typed")
    time += 5
    press(.keyboardSpacebar, " ")
    check(stage.menu == nil && log == ["Close All"], "and else chooses: \(log)")

    open()
    press(.keyboardA, "a")
    press(.keyboardEscape)
    check(stage.menu == nil && field.text == "" && field.isFirstResponder, "Escape puts the menu away, and nothing was typed behind it: \(field.text ?? "-")")
    press(.keyboardA, "a")
    check(field.text == "a", "where keys go again once it is gone")

    // A held arrow goes on.
    open()
    time += 1
    let key = Key(down, "", at: time)
    UIApplication.shared._compatAdvanceTime(to: time + 0.55)
    check(highlighted(stage.menu) == ["Close All"], "a held arrow goes on: \(highlighted(stage.menu))")
    key.up(at: time + 0.6)
    time += 1
    press(.keyboardEscape)

    // Of a key that closes the menu, what is behind it gets nothing, however long it is held.
    let text = UITextView(frame: CGRect(x: 20, y: 250, width: 200, height: 100))
    stage.ground.addSubview(text)
    _ = text.becomeFirstResponder()
    func hold(_ usage: UIKeyboardHIDUsage, _ characters: String = "", during: () -> Void = {}) {
        time += 1
        let key = Key(usage, characters, at: time)
        during()
        for _ in 0..<20 { time += 0.1; UIApplication.shared._compatAdvanceTime(to: time) }
        key.up(at: time)
    }
    log = []
    open()
    press(down)
    hold(.keyboardReturnOrEnter, "\n")
    check(stage.menu == nil && log == ["Copy"] && text.text == "", "a held Return chooses once and types nothing: \(log) \(text.text.debugDescription)")
    let behind = KeyView(frame: CGRect(x: 0, y: 400, width: 50, height: 50))
    behind.commands = [UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(KeyView.first(_:)))]
    stage.ground.addSubview(behind)
    _ = behind.becomeFirstResponder()
    open()
    hold(.keyboardEscape, UIKeyCommand.inputEscape)
    check(stage.menu == nil && behind.log.isEmpty, "a held Escape closes the menu and no more: \(behind.log)")
    press(.keyboardEscape, UIKeyCommand.inputEscape)
    check(behind.log.contains("first"), "where another press is the command behind it: \(behind.log)")

    // The same for an arrow held while the menu goes away, and for a key held as one opens.
    text.text = "one two"
    _ = text.becomeFirstResponder()
    text.selectedRange = NSRange(location: 0, length: 0)
    open()
    hold(right) { stage.tap(CGPoint(x: 315, y: 595)) }
    check(stage.menu == nil && text.selectedRange.location == 0, "an arrow stops with the menu it moved in: \(text.selectedRange)")
    hold(down) { open() }
    check(stage.menu != nil && highlighted(stage.menu).isEmpty, "and does not go on in a menu that opens: \(highlighted(stage.menu))")
    time += 1
    press(.keyboardEscape)
}

private final class SuggestingView: UIView, UIContextMenuInteractionDelegate {
    var log: [String] = []
    var suggested: [UIMenuElement] = []
    var allowsTypeSelect = true
    override func buildMenu(with builder: any UIMenuBuilder) {
        log.append("view \(builder.system === UIMenuSystem.context)")
        builder.insertChild(UIMenu(title: "Mine", children: [UIAction(title: "Own") { _ in }]), atEndOfMenu: .root)
    }
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        let made = UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] in
            self?.suggested = $0
            return UIMenu(children: $0 + [UIAction(title: "Last") { _ in }])
        }
        if #available(iOS 27.0, macCatalyst 27.0, *) { made.allowsTypeSelect = allowsTypeSelect }
        return made
    }
}

private final class SuggestingHolder: UIView {
    var log: [String] = []
    @objc override func copy(_ sender: Any?) {}
    override func buildMenu(with builder: any UIMenuBuilder) { log.append("holder"); builder.insertChild(UIMenu(title: "Outer", children: []), atEndOfMenu: .root) }
}

@MainActor private func runSuggestedActionTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let holder = SuggestingHolder(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), view = SuggestingView(frame: CGRect(x: 10, y: 10, width: 80, height: 60))
    stage.ground.addSubview(holder)
    holder.addSubview(view)
    let interaction = UIContextMenuInteraction(delegate: view)
    view.addInteraction(interaction)
    stage.hold(CGPoint(x: 40, y: 40))
    check(view.log == ["view true"] && holder.log == ["holder"], "each responder up the chain builds the context menus: \(view.log) \(holder.log)")
    let titles = view.suggested.map { $0.title }
    check(titles == ["", "Mine"] && (view.suggested.first as? UIMenu)?.children.map(\.title) == ["Copy"],
          "the provider is offered the editing commands something performs and what the responders added: \(titles)")
    check(stage.shown.contains("Copy") && stage.shown.contains("Mine") && stage.shown.contains("Last"), "and can show them: \(stage.shown)")
    time += 10
    press(.keyboardL, "l")
    check(highlighted(stage.menu) == ["Last"], "typing goes to an element of a context menu")
    interaction.dismissMenu()
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        view.allowsTypeSelect = false
        stage.hold(CGPoint(x: 40, y: 40))
        time += 10
        press(.keyboardL, "l")
        check(stage.menu != nil && highlighted(stage.menu).isEmpty, "unless its configuration does not allow it")
        interaction.dismissMenu()
    }
}

private final class ItemOwner: NSObject, UICollectionViewDataSource, UICollectionViewDelegate {
    var asked: [IndexPath] = [], dismissed: [IndexPath] = [], paths: [IndexPath] = []
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 6 }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        paths = indexPaths
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in UIMenu(children: [UIAction(title: "Items") { _ in }]) }
    }
    func collectionView(_ collectionView: UICollectionView, contextMenuConfiguration configuration: UIContextMenuConfiguration, highlightPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        asked.append(indexPath)
        return nil
    }
    func collectionView(_ collectionView: UICollectionView, contextMenuConfiguration configuration: UIContextMenuConfiguration, dismissalPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        dismissed.append(indexPath)
        return nil
    }
}

@MainActor private func runItemPreviewTests() {
    let stage = MenuStage()
    defer { stage.end() }
    let layout = UICollectionViewFlowLayout()
    layout.itemSize = CGSize(width: 60, height: 60)
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 320, height: 300), collectionViewLayout: layout), owner = ItemOwner()
    view.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
    view.dataSource = owner
    view.delegate = owner
    view.allowsMultipleSelection = true
    stage.ground.addSubview(view)
    stage.window.layoutIfNeeded()
    for item in [0, 1, 3] { view.selectItem(at: [0, item], animated: false, scrollPosition: []) }
    guard let cell = view.cellForItem(at: [0, 1]) else { return check(false, "a cell to hold") }
    stage.hold(stage.middle(cell))
    check(owner.paths == [[0, 0], [0, 1], [0, 3]], "the menu is for every selected item: \(owner.paths)")
    check(owner.asked == [[0, 1], [0, 0], [0, 3]], "each is asked for a preview, the one under the finger first: \(owner.asked)")
    let previews = (stage.menu?.subviews.dropFirst().dropLast() ?? []).filter { !($0 is UILabel) }
    check(previews.count == 3 && stage.shown.contains("3"), "and each is lifted, with their number: \(previews.count) \(stage.shown)")
    stage.tap(CGPoint(x: 310, y: 595))
    check(Set(owner.dismissed) == [[0, 0], [0, 1], [0, 3]] && stage.menu == nil, "each goes back: \(owner.dismissed)")
    owner.asked = []
    if let other = view.cellForItem(at: [0, 2]) { stage.hold(stage.middle(other)) }
    check(owner.paths == [[0, 2]] && owner.asked == [[0, 2]] && stage.shown == ["Items"], "an item that is not selected is alone: \(owner.paths) \(stage.shown)")
    stage.tap(CGPoint(x: 310, y: 595))
}
