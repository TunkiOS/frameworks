#if os(macOS)
import Foundation

// A button cell that stands for a menu item. Here it keeps the item and the
// marks that say its sizes or drawing are out of date; the pop-up button's
// cell builds on it.

@objc @implementation
extension NSMenuItemCell {
    private var itemCellItem: NSMenuItem?
    private var itemCellNeedsSizing = true
    private var itemCellNeedsDisplay = false

    /// Makes a cell with no item.
    @objc override init() { super.init(textCell: "") }

    /// Makes a cell with no item, titled with the text.
    @objc(initTextCell:) override init(textCell string: String) { super.init(textCell: string) }

    /// Makes a menu item cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// The item; setting one marks the sizes out of date.
    @objc var menuItem: NSMenuItem? {
        get { itemCellItem }
        set {
            itemCellItem = newValue
            itemCellNeedsSizing = true
            itemCellNeedsDisplay = true
        }
    }
    /// Whether the sizes are out of date.
    @objc var needsSizing: Bool {
        get { itemCellNeedsSizing }
        set { itemCellNeedsSizing = newValue }
    }
    /// The sizes are measured when asked for, so this only clears the mark.
    @objc func calcSize() { itemCellNeedsSizing = false }
    /// Whether the cell is to be drawn again.
    @objc var needsDisplay: Bool {
        get { itemCellNeedsDisplay }
        set { itemCellNeedsDisplay = newValue }
    }
}
#endif
