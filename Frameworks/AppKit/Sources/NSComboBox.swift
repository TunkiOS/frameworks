#if os(macOS)
import Foundation

// A combo box is a text field over a combo box cell, which keeps its list
// and choice. A combo box that uses a data source asks its own, with the
// combo box's messages. With no list shown here, a click on the button
// chooses the next item.

@objc @implementation
extension NSComboBox {
    /// Makes an empty combo box.
    /// Makes a combo box from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUp()
    }

    /// Makes an empty combo box with an empty frame.
    @objc override init() {
        super.init()
        setUp()
    }

    /// A combo box is editable and bezeled.
    @nonobjc private final func setUp() {
        isEditable = true
        isBezeled = true
    }

    /// The cell, if it is a combo box cell.
    @nonobjc private final var comboCell: NSComboBoxCell? { cell as? NSComboBoxCell }

    /// The data source; not retained.
    @objc unowned(unsafe) var dataSource: (any NSComboBoxDataSource)?

    // MARK: The list

    /// The number of items, from the data source when the box uses one.
    @objc var numberOfItems: Int {
        if usesDataSource { return dataSource?.numberOfItems?(in: self) ?? 0 }
        return comboCell?.numberOfItems ?? 0
    }

    /// The item at the index, from the data source when the box uses one.
    @objc(itemObjectValueAtIndex:) func itemObjectValue(at index: Int) -> Any {
        if usesDataSource { return dataSource?.comboBox?(self, objectValueForItemAt: index) ?? NSNull() }
        return comboCell?.itemObjectValue(at: index) ?? NSNull()
    }

    /// The list's own items.
    @objc var objectValues: [Any] { comboCell?.objectValues ?? [] }
    /// Adds an item.
    @objc(addItemWithObjectValue:) func addItem(withObjectValue object: Any) { comboCell?.addItem(withObjectValue: object) }
    /// Adds items.
    @objc(addItemsWithObjectValues:) func addItems(withObjectValues objects: [Any]) { comboCell?.addItems(withObjectValues: objects) }
    /// Inserts an item.
    @objc(insertItemWithObjectValue:atIndex:) func insertItem(withObjectValue object: Any, at index: Int) {
        comboCell?.insertItem(withObjectValue: object, at: index)
    }
    /// Removes every item equal to the object.
    @objc(removeItemWithObjectValue:) func removeItem(withObjectValue object: Any) { comboCell?.removeItem(withObjectValue: object) }
    /// Removes the item at the index.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) { comboCell?.removeItem(at: index) }
    /// Removes every item.
    @objc func removeAllItems() { comboCell?.removeAllItems() }
    /// The index of the first item equal to the object, or NSNotFound.
    @objc(indexOfItemWithObjectValue:) func indexOfItem(withObjectValue object: Any) -> Int {
        comboCell?.indexOfItem(withObjectValue: object) ?? NSNotFound
    }

    // MARK: The choice

    /// The chosen index.
    @objc var indexOfSelectedItem: Int { comboCell?.indexOfSelectedItem ?? -1 }
    /// The chosen item.
    @objc var objectValueOfSelectedItem: Any? {
        let index = indexOfSelectedItem
        return index >= 0 ? itemObjectValue(at: index) : nil
    }
    /// Chooses the item at the index; it becomes the text.
    @objc(selectItemAtIndex:) func selectItem(at index: Int) {
        comboCell?.choose(index, count: numberOfItems, value: { self.itemObjectValue(at: $0) })
        needsDisplay = true
    }
    /// Chooses the first item equal to the object.
    @objc(selectItemWithObjectValue:) func selectItem(withObjectValue object: Any?) {
        comboCell?.selectItem(withObjectValue: object)
        needsDisplay = true
    }
    /// Unchooses the chosen item.
    @objc(deselectItemAtIndex:) func deselectItem(at index: Int) {
        comboCell?.deselectItem(at: index)
        needsDisplay = true
    }

    // MARK: Settings

    /// Whether the items come from the data source.
    @objc var usesDataSource: Bool {
        get { comboCell?.usesDataSource ?? false }
        set { comboCell?.usesDataSource = newValue }
    }
    /// Whether typing is completed.
    @objc var completes: Bool {
        get { comboCell?.completes ?? false }
        set { comboCell?.completes = newValue }
    }
    /// The rows shown at once.
    @objc var numberOfVisibleItems: Int {
        get { comboCell?.numberOfVisibleItems ?? 5 }
        set { comboCell?.numberOfVisibleItems = newValue }
    }
    /// Whether the list scrolls.
    @objc var hasVerticalScroller: Bool {
        get { comboCell?.hasVerticalScroller ?? true }
        set { comboCell?.hasVerticalScroller = newValue }
    }
    /// The height of a row.
    @objc var itemHeight: CGFloat {
        get { comboCell?.itemHeight ?? 18 }
        set { comboCell?.itemHeight = newValue }
    }
    /// The space around the rows.
    @objc var intercellSpacing: NSSize {
        get { comboCell?.intercellSpacing ?? .zero }
        set { comboCell?.intercellSpacing = newValue }
    }
    /// Whether the button has a border.
    @objc(buttonBordered) var isButtonBordered: Bool {
        @objc(isButtonBordered) get { comboCell?.isButtonBordered ?? true }
        set {
            comboCell?.isButtonBordered = newValue
            needsDisplay = true
        }
    }
    /// Nothing is cached, so nothing is reloaded.
    @objc func reloadData() { needsDisplay = true }
    /// Nothing is cached, so nothing is counted again.
    @objc func noteNumberOfItemsChanged() {}
    /// The list is not shown here.
    @objc(scrollItemAtIndexToTop:) func scrollItemAtIndexToTop(_ index: Int) {}
    /// The list is not shown here.
    @objc(scrollItemAtIndexToVisible:) func scrollItemAtIndexToVisible(_ index: Int) {}

    // MARK: Mouse

    /// The button at the end chooses the next item and sends the action; the rest edits as a text field does.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard isEnabled, point.x > bounds.width - 22 else { return super.mouseDown(with: event) }
        let count = numberOfItems
        guard count > 0 else { return }
        selectItem(at: (indexOfSelectedItem + 1) % count)
        _ = sendAction(action, to: target)
    }
}
#endif
