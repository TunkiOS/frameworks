#if os(macOS)
import Foundation

// A button cell that stands for a menu item. It keeps the item and the
// marks that say its sizes or drawing are out of date, and lays out a row:
// the state column, the image, then the title, each centered top to bottom.
// The pop-up button's cell builds on it.

/// The margins of a menu item cell's row.
private enum MenuItemCellMetrics {
    /// From the left edge to the state column.
    static let leading: CGFloat = 4
    /// Between the state column, the image and the title.
    static let gap: CGFloat = 4
    /// Room after the title's text.
    static let titlePadding: CGFloat = 4
}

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

    // MARK: Layout

    /// The widest of the item's state images, or 0 with no item.
    /// QUIRK: the column keeps its width whatever the state, so an item that is off still has 18 points for the check mark; observed on macOS 27.0.1 through NSMenuItemCell.stateImageWidth, pinned by ListControlTests.
    @objc var stateImageWidth: CGFloat {
        guard let item = itemCellItem else { return 0 }
        return [item.onStateImage, item.offStateImage, item.mixedStateImage].compactMap { $0?.size.width }.max() ?? 0
    }
    /// The width of the item's image, or 0.
    @objc var imageWidth: CGFloat { itemCellItem?.image?.size.width ?? 0 }
    /// The title's width in the cell's font, with room after it, or 0 with no item.
    /// QUIRK: four points more than the text needs; observed on macOS 27.0.1 through NSMenuItemCell.titleWidth, pinned by ListControlTests.
    @objc var titleWidth: CGFloat {
        guard let item = itemCellItem else { return 0 }
        return (item.title as NSString).size(withAttributes: [.font: effectiveFont]).width + MenuItemCellMetrics.titlePadding
    }
    /// The menu draws key equivalents itself, so the cell gives them no width.
    /// QUIRK: 0 even for an item with a key equivalent; observed on macOS 27.0.1 through NSMenuItemCell.keyEquivalentWidth, pinned by ListControlTests.
    @objc var keyEquivalentWidth: CGFloat { 0 }

    /// The state image centered in the state column, or empty when the item's state has no image.
    @objc(stateImageRectForBounds:) func stateImageRect(forBounds cellFrame: NSRect) -> NSRect {
        guard let image = stateImage else { return .zero }
        return centered(image.size, x: cellFrame.minX + MenuItemCellMetrics.leading, in: cellFrame)
    }
    /// The item's image, after the state column, or empty with no image.
    @objc(imageRectForBounds:) public override func imageRect(forBounds cellFrame: NSRect) -> NSRect {
        guard let image = itemCellItem?.image else { return .zero }
        return centered(image.size, x: imageX(in: cellFrame), in: cellFrame)
    }
    /// The title, after the state column and the image, as wide as titleWidth and a line high, or empty with no item.
    @objc(titleRectForBounds:) public override func titleRect(forBounds cellFrame: NSRect) -> NSRect {
        guard let item = itemCellItem else { return .zero }
        var x = imageX(in: cellFrame)
        if item.image != nil { x += imageWidth + MenuItemCellMetrics.gap }
        return centered(NSSize(width: titleWidth, height: titleLineHeight), x: x, in: cellFrame)
    }
    /// Empty: the menu draws key equivalents.
    @objc(keyEquivalentRectForBounds:) func keyEquivalentRect(forBounds cellFrame: NSRect) -> NSRect { .zero }

    // MARK: Drawing

    /// A line across the middle of the frame, in the separator color.
    @objc(drawSeparatorItemWithFrame:inView:) func drawSeparatorItem(withFrame cellFrame: NSRect, in controlView: NSView) {
        NSColor.separatorColor.setFill()
        NSRect(x: cellFrame.minX + MenuItemCellMetrics.leading, y: cellFrame.midY.rounded(.down), width: max(0, cellFrame.width - 2 * MenuItemCellMetrics.leading), height: 1).fill()
    }
    /// The image for the item's state, in its rectangle.
    @objc(drawStateImageWithFrame:inView:) func drawStateImage(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard let image = stateImage else { return }
        image.draw(in: stateImageRect(forBounds: cellFrame), from: .zero, operation: .sourceOver, fraction: itemFraction, respectFlipped: true, hints: nil)
    }
    /// The item's image, in its rectangle.
    @objc(drawImageWithFrame:inView:) func drawImage(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard let image = itemCellItem?.image else { return }
        image.draw(in: imageRect(forBounds: cellFrame), from: .zero, operation: .sourceOver, fraction: itemFraction, respectFlipped: true, hints: nil)
    }
    /// The item's title in the cell's font: dimmed when disabled, in the selected text color while highlighted.
    @objc(drawTitleWithFrame:inView:) func drawTitle(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard let item = itemCellItem else { return }
        let color: NSColor = !item.isEnabled ? .disabledControlTextColor : isHighlighted ? .selectedMenuItemTextColor : .controlTextColor
        (item.title as NSString).draw(in: titleRect(forBounds: cellFrame), withAttributes: [.font: effectiveFont, .foregroundColor: color])
    }
    /// Nothing: the menu draws key equivalents.
    @objc(drawKeyEquivalentWithFrame:inView:) func drawKeyEquivalent(withFrame cellFrame: NSRect, in controlView: NSView) {}
    /// The selection color over the frame while the cell is highlighted.
    @objc(drawBorderAndBackgroundWithFrame:inView:) func drawBorderAndBackground(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard isHighlighted else { return }
        NSColor.selectedContentBackgroundColor.setFill()
        cellFrame.fill()
    }

    /// The item's tag; with no item it is 0 and setting it does nothing.
    @objc public override var tag: Int {
        get { itemCellItem?.tag ?? 0 }
        set { itemCellItem?.tag = newValue }
    }
}

extension NSMenuItemCell {
    /// The image the item's state shows, if any.
    @nonobjc var stateImage: NSImage? {
        guard let item = menuItem else { return nil }
        switch item.state {
        case .on: return item.onStateImage
        case .mixed: return item.mixedStateImage
        default: return item.offStateImage
        }
    }
    /// Where the image column starts: after the margin, the state column and a gap.
    @nonobjc func imageX(in cellFrame: NSRect) -> CGFloat {
        cellFrame.minX + MenuItemCellMetrics.leading + stateImageWidth + MenuItemCellMetrics.gap
    }
    /// The height of a line of the title: the font's ascent, descent and leading, rounded up.
    @nonobjc var titleLineHeight: CGFloat {
        let font = effectiveFont
        return (font.ascender - font.descender + font.leading).rounded(.up)
    }
    /// How opaque the item's images are drawn: dimmed when it is disabled.
    @nonobjc var itemFraction: CGFloat { menuItem?.isEnabled == false ? 0.5 : 1 }
    /// A rectangle of the size starting at x, centered top to bottom in the frame, with half points rounded up.
    @nonobjc func centered(_ size: NSSize, x: CGFloat, in cellFrame: NSRect) -> NSRect {
        NSRect(x: x, y: (cellFrame.minY + (cellFrame.height - size.height) / 2).rounded(.toNearestOrAwayFromZero), width: size.width, height: size.height)
    }
}
#endif
