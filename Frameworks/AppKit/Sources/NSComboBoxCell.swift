#if os(macOS)
import AppKitPrivate
import Foundation

// A combo box's cell: an editable text cell with a list of items, its own or
// its data source's. The chosen index is kept apart from the text, as
// AppKitPrivate's ComboBoxList keeps it; a combo box asks its own data
// source and keeps its choice here.

/// The list of a combo box cell, kept in an object of its own.
final class ComboBoxListStore {
    var list = ComboBoxList<Any>()
}

/// Whether two item values are the same: the same object or equal ones.
func comboValuesMatch(_ one: Any, _ other: Any) -> Bool {
    (one as AnyObject) === (other as AnyObject) || (one as AnyObject).isEqual(other)
}

@objc @implementation
extension NSComboBoxCell {
    @nonobjc private let comboStore = ComboBoxListStore()
    private var comboUsesDataSource = false
    private var comboCompletes = false
    private var comboVisibleItems = 5
    private var comboButtonBordered = true
    private var comboHasScroller = true
    private var comboItemHeight: CGFloat = 18
    private var comboSpacing = NSSize(width: 17, height: 0)

    /// Makes a combo box cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
        applyArchivedComboState(coder)
    }

    /// Makes an empty combo box cell.
    @objc override init() {
        super.init(textCell: "")
        setUp()
    }

    /// Makes a combo box cell with the text.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUp()
    }

    /// Makes a combo box cell for the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUp()
    }

    /// A combo box cell is bezeled and editable.
    @nonobjc private final func setUp() {
        isBezeled = true
        isEditable = true
    }

    /// The data source; not retained.
    @objc unowned(unsafe) var dataSource: (any NSComboBoxCellDataSource)?

    // MARK: The list

    /// The number of items, from the data source when the cell uses one.
    @objc var numberOfItems: Int {
        if comboUsesDataSource {
            return dataSource?.numberOfItems?(in: self) ?? 0
        }
        return comboStore.list.items.count
    }

    /// The item at the index, from the data source when the cell uses one.
    @objc(itemObjectValueAtIndex:) func itemObjectValue(at index: Int) -> Any {
        if comboUsesDataSource {
            return dataSource?.comboBoxCell?(self, objectValueForItemAt: index) ?? NSNull()
        }
        let items = comboStore.list.items
        return items.indices.contains(index) ? items[index] : NSNull()
    }

    /// The list's own items.
    @objc var objectValues: [Any] { comboStore.list.items }
    /// Adds an item.
    @objc(addItemWithObjectValue:) func addItem(withObjectValue object: Any) { comboStore.list.append(object) }
    /// Adds items.
    @objc(addItemsWithObjectValues:) func addItems(withObjectValues objects: [Any]) { for object in objects { comboStore.list.append(object) } }
    /// Inserts an item.
    @objc(insertItemWithObjectValue:atIndex:) func insertItem(withObjectValue object: Any, at index: Int) { comboStore.list.insert(object, at: index) }
    /// Removes every item equal to the object.
    @objc(removeItemWithObjectValue:) func removeItem(withObjectValue object: Any) { comboStore.list.removeAll { comboValuesMatch($0, object) } }
    /// Removes the item at the index; a chosen index past the end is dropped.
    @objc(removeItemAtIndex:) func removeItem(at index: Int) { comboStore.list.remove(at: index) }
    /// Removes every item.
    @objc func removeAllItems() { comboStore.list.removeAll() }

    /// The index of the first item equal to the object.
    /// QUIRK: an object the list does not have answers NSNotFound, not -1, and items match by isEqual: only; observed on macOS 27.0.1 with NSComboBox, pinned by ChoiceTests.
    @objc(indexOfItemWithObjectValue:) func indexOfItem(withObjectValue object: Any) -> Int {
        comboStore.list.items.firstIndex { comboValuesMatch($0, object) } ?? NSNotFound
    }

    // MARK: The choice

    /// The chosen index.
    @objc var indexOfSelectedItem: Int { comboStore.list.selectedIndex }

    /// The chosen item.
    @objc var objectValueOfSelectedItem: Any? {
        let index = comboStore.list.selectedIndex
        return index >= 0 ? itemObjectValue(at: index) : nil
    }

    /// Chooses the item at the index; it becomes the text.
    @objc(selectItemAtIndex:) func selectItem(at index: Int) { choose(index, count: numberOfItems, value: { self.itemObjectValue(at: $0) }) }

    /// Chooses an index among `count` items, showing its value.
    @nonobjc final func choose(_ index: Int, count: Int, value: (Int) -> Any) {
        if comboStore.list.select(index, count: count) { objectValue = value(index) }
        controlView?.needsDisplay = true
    }

    /// Chooses the first item equal to the object.
    /// QUIRK: an object the list does not have leaves the choice and the text alone; observed on macOS 27.0.1 with selectItemWithObjectValue:, pinned by ChoiceTests.
    @objc(selectItemWithObjectValue:) func selectItem(withObjectValue object: Any?) {
        guard let object, let index = comboStore.list.items.firstIndex(where: { comboValuesMatch($0, object) }) else { return }
        selectItem(at: index)
    }

    /// Unchooses the chosen item.
    /// QUIRK: deselecting the chosen item also empties the text; observed on macOS 27.0.1 with deselectItemAtIndex:, pinned by ChoiceTests.
    @objc(deselectItemAtIndex:) func deselectItem(at index: Int) {
        guard comboStore.list.deselect(index) else { return }
        stringValue = ""
        controlView?.needsDisplay = true
    }

    /// The first item whose text starts with the typed text, from the data source when the cell uses one.
    @objc(completedString:) func completedString(_ string: String) -> String? {
        if comboUsesDataSource, let answer = dataSource?.comboBoxCell?(self, completedString: string) { return answer }
        let texts = (0..<numberOfItems).lazy.map { displayString(of: self.itemObjectValue(at: $0)) }
        return ComboBoxList<Any>.completion(of: string, among: texts)
    }

    // MARK: Settings

    /// Whether the items come from the data source.
    @objc var usesDataSource: Bool {
        get { comboUsesDataSource }
        set { comboUsesDataSource = newValue }
    }
    /// Whether typing is completed; no by default.
    @objc var completes: Bool {
        get { comboCompletes }
        set { comboCompletes = newValue }
    }
    /// The rows shown at once; 5 by default.
    @objc var numberOfVisibleItems: Int {
        get { comboVisibleItems }
        set { comboVisibleItems = newValue }
    }
    /// Whether the list scrolls; yes by default.
    @objc var hasVerticalScroller: Bool {
        get { comboHasScroller }
        set { comboHasScroller = newValue }
    }
    /// The height of a row.
    /// QUIRK: a combo box's rows are 18 high and its intercell spacing is 17 by 0; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc var itemHeight: CGFloat {
        get { comboItemHeight }
        set { comboItemHeight = newValue }
    }
    /// The space around the rows.
    @objc var intercellSpacing: NSSize {
        get { comboSpacing }
        set { comboSpacing = newValue }
    }
    /// Whether the button has a border; yes by default.
    @objc(buttonBordered) var isButtonBordered: Bool {
        @objc(isButtonBordered) get { comboButtonBordered }
        set {
            comboButtonBordered = newValue
            controlView?.needsDisplay = true
        }
    }
    /// Nothing is cached, so nothing is reloaded.
    @objc func reloadData() { controlView?.needsDisplay = true }
    /// Nothing is cached, so nothing is counted again.
    @objc func noteNumberOfItemsChanged() {}
    /// The list is not shown here.
    @objc(scrollItemAtIndexToTop:) func scrollItemAtIndexToTop(_ index: Int) {}
    /// The list is not shown here.
    @objc(scrollItemAtIndexToVisible:) func scrollItemAtIndexToVisible(_ index: Int) {}

    // MARK: Size and drawing

    /// The text, the bezel and the button.
    @objc public override var cellSize: NSSize {
        let width = (stringValue as NSString).size(withAttributes: [.font: effectiveFont]).width
        return ComboBoxList<Any>.cellSize(textWidth: Double(width)).size
    }

    /// The text sits inside the bezel, clear of the button.
    @objc(titleRectForBounds:) public override func titleRect(forBounds rect: NSRect) -> NSRect {
        NSRect(x: rect.minX + 3, y: rect.minY + 3, width: max(0, rect.width - 26), height: max(0, rect.height - 6))
    }

    /// The field, then the button with its arrow at the end.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        super.draw(withFrame: cellFrame, in: controlView)
        let button = NSRect(x: cellFrame.maxX - 20, y: cellFrame.minY + 2, width: 18, height: cellFrame.height - 4)
        NSGraphicsContext.saveGraphicsState()
        if comboButtonBordered {
            NSColor.controlAccentColor.setFill()
            NSBezierPath(roundedRect: button, xRadius: 4, yRadius: 4).fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        ChoiceArrows.draw(in: button, color: comboButtonBordered ? .white : .secondaryLabelColor, double: false)
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeComboBoxCellState(coder)
    }
}
#endif
