#if os(macOS)
import AppKitPrivate
import Foundation

// A table column's title cell: the header's background with a separator at
// its right, darker while pressed, the title in one line cut off at the end,
// and the sort indicator image at the right.

@objc @implementation
extension NSTableHeaderCell {
    private var headerIndicator: NSImage?

    /// Makes a header cell holding "Field".
    @objc override init() {
        super.init(textCell: "Field")
        font = NSFont.systemFont(ofSize: 11)
    }

    /// Makes a header cell holding the string.
    /// QUIRK: a header cell is made in the 11 point system font; observed on macOS 27.0.1 through NSTableHeaderCell(textCell:).font, pinned by TableTests.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        font = NSFont.systemFont(ofSize: 11)
    }

    /// Makes a header cell showing an image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        font = NSFont.systemFont(ofSize: 11)
    }

    /// Makes a header cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// The background, then the title and indicator.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        drawHeaderBackground(cellFrame, highlighted: isHighlighted)
        drawInterior(withFrame: cellFrame, in: controlView)
    }

    /// A header with an image and no title shows the image in the middle; otherwise the indicator image at the right and the title before it, centered up and down.
    @objc(drawInteriorWithFrame:inView:) public override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        if stringValue.isEmpty, let image {
            let size = image.size
            image.draw(in: NSRect(x: (cellFrame.midX - size.width / 2).rounded(), y: (cellFrame.midY - size.height / 2).rounded(), width: size.width, height: size.height),
                       from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            return
        }
        let indicator = headerIndicator == nil ? NSRect.zero : sortIndicatorRect(forBounds: cellFrame)
        if let headerIndicator, indicator.width > 0 {
            headerIndicator.draw(in: indicator, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        }
        let rect = TableHeaderLayout.titleRect(forBounds: LayoutRect(cellFrame), indicator: indicator.width > 0 ? LayoutRect(indicator) : nil).rect
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byTruncatingTail
        paragraph.alignment = alignment
        let title = NSAttributedString(string: stringValue, attributes: [
            .font: font ?? NSFont.systemFont(ofSize: 11),
            .foregroundColor: textColor ?? NSColor.headerTextColor,
            .paragraphStyle: paragraph,
        ])
        let lineHeight = ceil(title.size().height)
        let top = ((rect.height - lineHeight) / 2).rounded(.down)
        title.draw(in: NSRect(x: rect.minX, y: rect.minY + top, width: rect.width, height: lineHeight))
    }

    /// Draws nothing: the indicator image is drawn with the title.
    @objc(drawSortIndicatorWithFrame:inView:ascending:priority:) func drawSortIndicator(withFrame cellFrame: NSRect, in controlView: NSView, ascending: Bool, priority: Int) {}

    /// The indicator's rectangle: at the right, the indicator image's size or 9 by 9.
    @objc(sortIndicatorRectForBounds:) func sortIndicatorRect(forBounds rect: NSRect) -> NSRect {
        TableHeaderLayout.sortIndicatorRect(forBounds: LayoutRect(rect), imageSize: headerIndicator.map { LayoutSize($0.size) }).rect
    }
}

extension NSTableHeaderCell {
    /// The image a table sets to show its sort, or nil.
    @nonobjc var indicatorImage: NSImage? {
        get { headerIndicator }
        set { headerIndicator = newValue }
    }

    /// The header's background and its right edge, darker while pressed.
    @nonobjc func drawHeaderBackground(_ frame: NSRect, highlighted: Bool) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSColor.headerColor.setFill()
        frame.fill()
        if highlighted {
            NSColor(white: 0, alpha: 0.08).setFill()
            frame.fill()
        }
        NSColor.separatorColor.setFill()
        NSRect(x: frame.maxX - 1, y: frame.minY + 3, width: 1, height: max(0, frame.height - 6)).fill()
    }
}
#endif
