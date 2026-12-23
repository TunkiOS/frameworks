#if os(macOS)
import AppKitPrivate
import Foundation

// An image cell: its value is its picture, drawn scaled and aligned inside
// an optional frame.

@objc @implementation
extension NSImageCell {
    private var imageCellScaling = NSImageScaling.scaleProportionallyDown
    private var imageCellAlignment = NSImageAlignment.alignCenter
    private var imageCellFrameStyle = NSImageView.FrameStyle.none

    /// Makes an image cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedImageState(coder)
    }

    /// Makes an image cell with no image.
    @objc override init() { super.init(imageCell: nil) }

    /// Makes an image cell; the text is not kept.
    @objc(initTextCell:) override init(textCell string: String) { super.init(imageCell: nil) }

    /// Makes an image cell showing the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) { super.init(imageCell: image) }

    /// The scaling.
    @objc var imageScaling: NSImageScaling {
        get { imageCellScaling }
        set { imageCellScaling = newValue; controlView?.needsDisplay = true }
    }
    /// The alignment.
    @objc var imageAlignment: NSImageAlignment {
        get { imageCellAlignment }
        set { imageCellAlignment = newValue; controlView?.needsDisplay = true }
    }
    /// The frame style.
    @objc var imageFrameStyle: NSImageView.FrameStyle {
        get { imageCellFrameStyle }
        set { imageCellFrameStyle = newValue; controlView?.needsDisplay = true }
    }

    /// The value is the image.
    @objc public override var objectValue: Any? {
        get { image }
        set { image = newValue as? NSImage }
    }

    /// The image's description, as any other value's.
    @objc public override var stringValue: String {
        get { image.map { $0.description } ?? "" }
        set {}
    }

    /// QUIRK: an NSImageCell reports the null type whether or not it has an image; observed on macOS 27.0.1, pinned by ControlTests.
    @objc public override var type: NSCell.CellType {
        get { .nullCellType }
        set {}
    }

    /// The frame's size.
    @objc public override var cellSize: NSSize { ImageFrame.cellSize(style: imageCellFrameStyle.rawValue).size }

    /// QUIRK: NSImageCell.imageRect(forBounds:) is the bounds whatever the image, scaling and alignment; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(imageRectForBounds:) public override func imageRect(forBounds rect: NSRect) -> NSRect { rect }

    /// Inside the frame.
    @objc(drawingRectForBounds:) public override func drawingRect(forBounds rect: NSRect) -> NSRect {
        ImageFrame.drawingRect(forBounds: LayoutRect(rect), style: imageCellFrameStyle.rawValue, flipped: controlView?.isFlipped ?? false).rect
    }

    /// The frame, then the picture.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        if imageCellFrameStyle != .none {
            NSGraphicsContext.saveGraphicsState()
            let frame = NSBezierPath(rect: cellFrame.insetBy(dx: 0.5, dy: 0.5))
            frame.lineWidth = 1
            switch imageCellFrameStyle {
            case .grayBezel:
                NSColor(white: 0.95, alpha: 1).setFill()
                frame.fill()
                NSColor(white: 0.6, alpha: 1).setStroke()
            case .photo:
                NSColor(white: 0, alpha: 0.5).setStroke()
            default:
                NSColor(white: 0.7, alpha: 1).setStroke()
            }
            frame.stroke()
            NSGraphicsContext.restoreGraphicsState()
        }
        drawInterior(withFrame: cellFrame, in: controlView)
    }

    /// The picture scaled and aligned in the drawing rectangle.
    @objc(drawInteriorWithFrame:inView:) public override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard let image else { return }
        let area = drawingRect(forBounds: cellFrame)
        var rect = CellLayout.scaledRect(for: LayoutSize(image.size), in: LayoutRect(area), scaling: imageCellScaling.rawValue).rect
        if imageCellScaling != .scaleAxesIndependently {
            rect = ImageFrame.aligned(LayoutSize(rect.size), in: LayoutRect(area), alignment: imageCellAlignment.rawValue).rect
            if controlView.isFlipped { rect.origin.y = area.minY + area.maxY - rect.maxY }
        }
        guard rect.width > 0, rect.height > 0 else { return }
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(rect: area).addClip()
        image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: isEnabled ? 1 : 0.5, respectFlipped: true, hints: nil)
        NSGraphicsContext.restoreGraphicsState()
    }

    /// Another image cell with the same image, scaling, alignment and frame.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = super.copy(with: zone)
        if let cell = copy as? NSImageCell {
            cell.imageCellScaling = imageCellScaling
            cell.imageCellAlignment = imageCellAlignment
            cell.imageCellFrameStyle = imageCellFrameStyle
        }
        return copy
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeImageCellState(coder)
    }
}
#endif
