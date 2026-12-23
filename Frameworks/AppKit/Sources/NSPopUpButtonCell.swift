#if os(macOS)
import AppKitPrivate
import Foundation

// A pop-up button's cell: a menu, the item chosen from it, and how the
// button shows it. Items with no action of their own are given the cell's
// item action, so choosing one from the menu makes it the choice and sends
// the button's action. Which index is chosen, and how it follows insertions
// and removals, is AppKitPrivate's PopUpChoice.

/// The choice of a pop-up cell, kept in an object of its own.
final class PopUpChoiceStore {
    var choice = PopUpChoice()
}

/// The selector of the item action.
private let popUpItemAction = #selector(NSPopUpButtonCell._popUpItemAction(_:))

@objc @implementation
extension NSPopUpButtonCell {
    @nonobjc private let popUpStore = PopUpChoiceStore()
    private var popUpMenu: NSMenu?
    private var popUpPullsDown = false
    private var popUpAutoenables = true
    private var popUpEdge = NSRectEdge.minY
    private var popUpUsesItemFromMenu = true
    private var popUpShownItem: NSMenuItem?
    private var popUpAltersState = true
    private var popUpArrow = NSPopUpButton.ArrowPosition.arrowAtBottom

    /// Makes a pop-up button cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUp(pullsDown: false)
        applyArchivedPopUpState(coder)
    }

    /// Makes a pop-up cell with an empty menu.
    @objc override init() {
        super.init(textCell: "")
        setUp(pullsDown: false)
    }

    /// Makes a pop-up cell with an empty menu.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUp(pullsDown: false)
    }

    /// Makes a pop-up or pull-down cell with an empty menu.
    @objc(initTextCell:pullsDown:) init(textCell stringValue: String, pullsDown pullDown: Bool) {
        super.init(textCell: stringValue)
        setUp(pullsDown: pullDown)
    }

    /// Every pop-up cell starts bordered, opening below, with arrows at the bottom.
    /// QUIRK: a new pop-up button is bordered, prefers the bottom edge (1), draws its arrows at the bottom (2), alters item state and enables its items itself; observed on macOS 27.0.1, pinned by ChoiceTests.
    @nonobjc private final func setUp(pullsDown pullDown: Bool) {
        popUpMenu = NSMenu(title: "")
        popUpPullsDown = pullDown
        isBordered = true
    }

    // MARK: Items

    /// The menu's items, each with no action of its own given the item action.
    @nonobjc final var items: [NSMenuItem] {
        let items = popUpMenu?.items ?? []
        for item in items { adopt(item) }
        return items
    }

    /// An item with no action chooses through the cell.
    @nonobjc private final func adopt(_ item: NSMenuItem) {
        guard item.action == nil || item.action == popUpItemAction else { return }
        item.action = popUpItemAction
        item.target = self
    }

    /// The menu, which is made when the cell needs one.
    @nonobjc private final var editableMenu: NSMenu {
        if let popUpMenu { return popUpMenu }
        let made = NSMenu(title: "")
        popUpMenu = made
        return made
    }

    /// The menu; its items take the item action and the choice starts again.
    @objc public override var menu: NSMenu? {
        get { popUpMenu }
        set {
            let before = selectedItem
            popUpMenu = newValue
            popUpStore.choice.removedAll()
            _ = items
            choiceChanged(from: before)
        }
    }

    /// The items.
    @objc var itemArray: [NSMenuItem] { items }
    /// The number of items.
    @objc var numberOfItems: Int { items.count }
    /// The item at the index.
    @objc(itemAtIndex:) func item(at index: Int) -> NSMenuItem? { items.indices.contains(index) ? items[index] : nil }
    /// The first item with the title.
    @objc(itemWithTitle:) func item(withTitle title: String) -> NSMenuItem? { items.first { $0.title == title } }
    /// The last item.
    @objc var lastItem: NSMenuItem? { items.last }
    /// The title of the item at the index.
    @objc(itemTitleAtIndex:) func itemTitle(at index: Int) -> String { item(at: index)?.title ?? "" }
    /// The titles.
    @objc var itemTitles: [String] { items.map(\.title) }
    /// The index of the item.
    @objc(indexOfItem:) func index(of item: NSMenuItem) -> Int { items.firstIndex { $0 === item } ?? -1 }
    /// The index of the first item with the title.
    @objc(indexOfItemWithTitle:) func indexOfItem(withTitle title: String) -> Int { items.firstIndex { $0.title == title } ?? -1 }
    /// The index of the first item with the tag.
    @objc(indexOfItemWithTag:) func indexOfItem(withTag tag: Int) -> Int { items.firstIndex { $0.tag == tag } ?? -1 }
    /// The index of the first item standing for the object.
    @objc(indexOfItemWithRepresentedObject:) func indexOfItem(withRepresentedObject obj: Any?) -> Int {
        items.firstIndex { item in
            guard let represented = item.representedObject else { return obj == nil }
            guard let obj else { return false }
            return (represented as AnyObject) === (obj as AnyObject) || (represented as AnyObject).isEqual(obj)
        } ?? -1
    }
    /// The index of the first item with the target and action.
    @objc(indexOfItemWithTarget:andAction:) func indexOfItem(withTarget target: Any?, andAction actionSelector: Selector?) -> Int {
        _ = items
        return popUpMenu?.indexOfItem(withTarget: target, andAction: actionSelector) ?? -1
    }

    /// Adds an item at the end.
    @objc(addItemWithTitle:) func addItem(withTitle title: String) { insertItem(withTitle: title, at: Int.max) }

    /// Adds items in order.
    @objc(addItemsWithTitles:) func addItems(withTitles itemTitles: [String]) { for title in itemTitles { addItem(withTitle: title) } }

    /// Inserts an item that chooses through the cell; an item with the same title goes first, as the documentation says.
    @objc(insertItemWithTitle:atIndex:) func insertItem(withTitle title: String, at index: Int) {
        var position = index
        let existing = indexOfItem(withTitle: title)
        if existing >= 0 {
            removeItem(at: existing)
            if existing < position { position -= 1 }
        }
        let before = selectedItem
        let menu = editableMenu
        position = min(max(position, 0), menu.numberOfItems)
        let item = NSMenuItem(title: title, action: popUpItemAction, keyEquivalent: "")
        item.target = self
        menu.insertItem(item, at: position)
        popUpStore.choice.inserted(at: position, pullsDown: popUpPullsDown)
        choiceChanged(from: before)
    }

    /// Removes the item with the title.
    @objc(removeItemWithTitle:) func removeItem(withTitle title: String) { removeItem(at: indexOfItem(withTitle: title)) }

    /// Removes the item at the index.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) {
        guard let menu = popUpMenu, menu.items.indices.contains(index) else { return }
        let before = selectedItem
        menu.removeItem(at: index)
        popUpStore.choice.removed(at: index, count: menu.numberOfItems)
        choiceChanged(from: before)
    }

    /// Removes every item.
    @objc func removeAllItems() {
        popUpMenu?.removeAllItems()
        popUpStore.choice.removedAll()
        shownItemChanged()
    }

    // MARK: Choice

    /// The chosen index: a pop-up with items and nothing chosen shows its first.
    @objc var indexOfSelectedItem: Int { popUpStore.choice.chosen(count: items.count, pullsDown: popUpPullsDown) }
    /// The chosen item.
    @objc var selectedItem: NSMenuItem? { item(at: indexOfSelectedItem) }
    /// The chosen item's title.
    @objc var titleOfSelectedItem: String? { selectedItem?.title }

    /// Chooses the item at the index.
    @objc(selectItemAtIndex:) func selectItem(at index: Int) {
        let before = selectedItem
        popUpStore.choice.choose(index, count: items.count)
        choiceChanged(from: before)
    }
    /// Chooses the item.
    @objc(selectItem:) func select(_ item: NSMenuItem?) { selectItem(at: item.map { index(of: $0) } ?? -1) }
    /// Chooses the item with the title.
    @objc(selectItemWithTitle:) func selectItem(withTitle title: String) { selectItem(at: indexOfItem(withTitle: title)) }

    /// Chooses the item with the tag.
    /// QUIRK: with no item of the tag the choice stays; observed on macOS 27.0.1 with selectItemWithTag:, pinned by ChoiceTests.
    @objc(selectItemWithTag:) func selectItem(withTag tag: Int) -> Bool {
        let index = indexOfItem(withTag: tag)
        guard index >= 0 else { return false }
        selectItem(at: index)
        return true
    }

    /// A pop-up turns its newly chosen item on and the previous one off, and the button shows it.
    /// QUIRK: a pull-down button leaves its items' state alone; observed on macOS 27.0.1, pinned by ChoiceTests.
    @nonobjc private final func choiceChanged(from before: NSMenuItem?) {
        let after = selectedItem
        if popUpAltersState, !popUpPullsDown, before !== after {
            before?.state = .off
            after?.state = .on
        }
        shownItemChanged()
    }

    /// Shows the chosen item again.
    @objc func synchronizeTitleAndSelectedItem() { shownItemChanged() }

    /// The button is drawn again, as its size may follow the item it shows.
    @nonobjc private final func shownItemChanged() {
        controlView?.needsDisplay = true
    }

    /// The chosen index as a number.
    @objc public override var objectValue: Any? {
        get { NSNumber(value: indexOfSelectedItem) }
        set { selectItem(at: (newValue as? NSNumber)?.intValue ?? (newValue as? String).flatMap { Int($0) } ?? -1) }
    }

    /// The title the button shows: the chosen item's, or a pull-down's first item's.
    @objc public override var title: String {
        get { displayedItem?.title ?? "" }
        set {
            if popUpPullsDown {
                if let first = items.first { first.title = newValue } else { addItem(withTitle: newValue) }
                shownItemChanged()
            } else if indexOfItem(withTitle: newValue) >= 0 {
                selectItem(withTitle: newValue)
            } else {
                addItem(withTitle: newValue)
                selectItem(at: items.count - 1)
            }
        }
    }

    // MARK: Settings

    /// Whether the button pulls down.
    @objc var pullsDown: Bool {
        get { popUpPullsDown }
        set {
            popUpPullsDown = newValue
            shownItemChanged()
        }
    }
    /// Whether the menu enables items itself.
    @objc var autoenablesItems: Bool {
        get { popUpAutoenables }
        set {
            popUpAutoenables = newValue
            popUpMenu?.autoenablesItems = newValue
        }
    }
    /// The edge the menu prefers.
    @objc var preferredEdge: NSRectEdge {
        get { popUpEdge }
        set { popUpEdge = newValue }
    }
    /// Whether the button shows the chosen item.
    @objc var usesItemFromMenu: Bool {
        get { popUpUsesItemFromMenu }
        set {
            popUpUsesItemFromMenu = newValue
            shownItemChanged()
        }
    }
    /// Whether choosing changes the items' state.
    @objc var altersStateOfSelectedItem: Bool {
        get { popUpAltersState }
        set { popUpAltersState = newValue }
    }
    /// Where the arrows are.
    @objc var arrowPosition: NSPopUpButton.ArrowPosition {
        get { popUpArrow }
        set {
            popUpArrow = newValue
            shownItemChanged()
        }
    }

    /// The item shown: the one set, or the one the menu gives.
    @objc public override var menuItem: NSMenuItem? {
        get { popUpShownItem ?? displayedItem }
        set {
            popUpShownItem = newValue
            shownItemChanged()
        }
    }

    /// The item the button shows: without the menu's, the one set; a pull-down's first; a pop-up's chosen one.
    @nonobjc final var displayedItem: NSMenuItem? {
        if !popUpUsesItemFromMenu { return popUpShownItem }
        return popUpPullsDown ? items.first : selectedItem
    }

    // MARK: Choosing from the menu

    /// The menu's items are enabled.
    @objc(validateMenuItem:) func validateMenuItem(_ menuItem: NSMenuItem) -> Bool { true }

    /// An item chosen from the menu: a pop-up's item becomes the choice, and the button sends its action.
    @objc(_popUpItemAction:) func _popUpItemAction(_ sender: Any?) {
        guard let item = sender as? NSMenuItem, let index = items.firstIndex(where: { $0 === item }) else { return }
        if !popUpPullsDown { selectItem(at: index) }
        guard let button = controlView as? NSControl else { return }
        _ = button.sendAction(button.action, to: button.target)
    }

    /// Chooses an item as the menu would: through the cell, or by sending the item's own action.
    @nonobjc final func choose(_ item: NSMenuItem) {
        if let action = item.action, action != popUpItemAction {
            if !popUpPullsDown, let index = items.firstIndex(where: { $0 === item }) { selectItem(at: index) }
            NSApplication.shared.sendAction(action, to: item.target, from: item)
        } else {
            _popUpItemAction(item)
        }
    }

    /// Tells observers the menu is about to show.
    @objc(attachPopUpWithFrame:inView:) func attachPopUp(withFrame cellFrame: NSRect, in controlView: NSView) {
        NotificationCenter.default.post(name: Notification.Name("NSPopUpButtonCellWillPopUpNotification"), object: self)
    }

    /// No menu is shown, so there is nothing to dismiss.
    @objc func dismissPopUp() {}

    /// Announces the menu, then chooses the chosen item again, as no menu is shown to choose another.
    @objc(performClickWithFrame:inView:) func performClick(withFrame frame: NSRect, in controlView: NSView) {
        attachPopUp(withFrame: frame, in: controlView)
        if let item = selectedItem { choose(item) }
    }

    // MARK: Size and drawing

    /// Wide enough for the widest title it may show and the arrows; an item shown as an image, the image and the arrows.
    /// QUIRK: a pull-down is measured by its first item alone; observed on macOS 27.0.1 with NSPopUpButtonCell.cellSize, pinned by ChoiceTests.
    @objc public override var cellSize: NSSize {
        let arrow = popUpArrow != .noArrow
        let shown = displayedItem
        if let shown, shown.title.isEmpty, let image = shown.image {
            let size = image.size == .zero ? NSSize(width: 16, height: 16) : image.size
            return PopUpLayout.size(image: LayoutSize(size), bordered: isBordered, arrow: arrow).size
        }
        let measured: [NSMenuItem]
        if popUpPullsDown {
            measured = [shown].compactMap { $0 }
        } else {
            measured = (popUpUsesItemFromMenu ? items : []) + [shown].compactMap { $0 }
        }
        let attributes: [NSAttributedString.Key: Any] = [.font: effectiveFont]
        let widest = measured.map { ($0.title as NSString).size(withAttributes: attributes).width }.max() ?? 0
        return PopUpLayout.size(widestTitle: Double(widest), bordered: isBordered, arrow: arrow).size
    }

    /// A bezel with the arrows in a button at its end, and the shown item's title or image.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        let height = min(cellFrame.height, 22)
        let bezel = NSRect(x: cellFrame.minX + 1, y: cellFrame.midY - height / 2 + 0.5, width: cellFrame.width - 2, height: height - 1)
        NSGraphicsContext.saveGraphicsState()
        if isBordered {
            let path = NSBezierPath(roundedRect: bezel, xRadius: 5, yRadius: 5)
            NSColor.controlBackgroundColor.setFill()
            path.fill()
            NSColor(white: 0, alpha: 0.2).setStroke()
            path.lineWidth = 0.5
            path.stroke()
            if popUpArrow != .noArrow {
                let button = NSRect(x: bezel.maxX - 17, y: bezel.minY + 2, width: 15, height: bezel.height - 4)
                NSColor.controlAccentColor.setFill()
                NSBezierPath(roundedRect: button, xRadius: 3.5, yRadius: 3.5).fill()
                ChoiceArrows.draw(in: button, color: .white, double: !popUpPullsDown)
            }
        } else if popUpArrow != .noArrow {
            ChoiceArrows.draw(in: NSRect(x: cellFrame.maxX - 14, y: cellFrame.minY, width: 12, height: cellFrame.height),
                              color: .secondaryLabelColor, double: !popUpPullsDown)
        }
        NSGraphicsContext.restoreGraphicsState()
        let shown = displayedItem
        let text = shown?.title ?? ""
        // An item with an image and no title shows the image.
        if text.isEmpty, let image = shown?.image {
            let size = image.size == .zero ? NSSize(width: 16, height: 16) : image.size
            image.draw(in: NSRect(x: cellFrame.minX + 4, y: cellFrame.midY - size.height / 2, width: size.width, height: size.height),
                       from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            return
        }
        let lineHeight = self.lineHeight
        let rect = NSRect(x: bezel.minX + 8, y: bezel.midY - lineHeight / 2, width: max(0, bezel.width - (popUpArrow == .noArrow ? 8 : 30)), height: lineHeight)
        NSAttributedString(string: text, attributes: textAttributes(color: nil)).draw(with: rect, options: [.truncatesLastVisibleLine])
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writePopUpButtonCellState(coder)
    }
}

/// The chevrons of pop-up buttons and combo boxes.
enum ChoiceArrows {
    /// One chevron pointing down, or a pair pointing apart.
    static func draw(in rect: NSRect, color: NSColor, double: Bool) {
        let flipped = NSGraphicsContext.current?.isFlipped ?? false
        let cx = rect.midX, cy = rect.midY
        func chevron(_ dy: CGFloat, up: Bool) {
            let tip = cy + (flipped ? -dy : dy)
            let sign: CGFloat = (up != flipped) ? -1 : 1
            let path = NSBezierPath()
            path.move(to: NSPoint(x: cx - 3, y: tip + sign * 2.5))
            path.line(to: NSPoint(x: cx, y: tip))
            path.line(to: NSPoint(x: cx + 3, y: tip + sign * 2.5))
            path.lineWidth = 1.4
            path.stroke()
        }
        NSGraphicsContext.saveGraphicsState()
        color.setStroke()
        if double {
            chevron(4, up: true)
            chevron(-4, up: false)
        } else {
            chevron(-1.5, up: false)
        }
        NSGraphicsContext.restoreGraphicsState()
    }
}
#endif
