#if os(macOS)
import AppKitPrivate
import Foundation

/// What a box keeps.
final class BoxState {
    var boxType = NSBox.BoxType.primary
    // QUIRK: a new box has the groove border type, the title "Title" at the
    // top in the 11-point system font, a clear fill, a secondary label
    // colour border of width 1 and no corner radius. Observed by reading a
    // new box's properties on macOS 27.0.1; pinned by ContainerTests.
    var borderType = NSBorderType.grooveBorder
    var titlePosition = NSBox.TitlePosition.atTop
    var titleCell = NSTextFieldCell(textCell: "Title")
    var contentViewMargins = NSSize(width: 5, height: 5)
    var fillColor = NSColor.clear
    var borderColor = NSColor.secondaryLabelColor
    var borderWidth: CGFloat = 1
    var cornerRadius: CGFloat = 0
    var transparent = false
    var contentView: NSView?
    /// The content view's size before it was kept from going below zero.
    var unclampedContentSize: NSSize?

    init() { titleCell.font = NSFont.systemFont(ofSize: 11) }
}

@objc @implementation
extension NSBox {
    @nonobjc final let boxState = BoxState()

    /// Makes a box from an archive: its content view ("NSContentView"), or an
    /// empty one as a new box has.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        let content = coder.decodeObject(forKey: "NSContentView") as? NSView ?? NSView(frame: NSRect(origin: .zero, size: frame.size))
        if content.superview == nil { content.autoresizingMask = [.width, .height] }
        boxState.contentView = content
        if content.superview !== self { addSubview(content) }
        applyArchivedBoxState(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        let content = NSView(frame: NSRect(origin: .zero, size: frameRect.size))
        content.autoresizingMask = [.width, .height]
        boxState.contentView = content
        addSubview(content)
        layoutContentForDecoration()
    }

    @objc override init() {
        super.init()
        let content = NSView(frame: .zero)
        content.autoresizingMask = [.width, .height]
        boxState.contentView = content
        addSubview(content)
    }

    /// The layout of the title, border and content for the box's size now.
    @nonobjc final var boxLayout: BoxLayout {
        let shows = boxState.boxType != .custom && boxState.boxType != .separator
        let text = boxState.titleCell.stringValue as NSString
        let width = Double(text.size(withAttributes: [.font: titleFont]).width)
        return BoxLayout(size: bounds.size.viewSize, margins: boxState.contentViewMargins.viewSize,
                         placement: BoxTitlePlacement(rawValue: Int(boxState.titlePosition.rawValue)) ?? .none,
                         titleWidth: shows ? width : nil, borderInset: boxState.boxType == .custom ? Double(boxState.borderWidth) : 0)
    }

    @objc var title: String {
        get { boxState.titleCell.stringValue }
        set { boxState.titleCell.stringValue = newValue; needsDisplay = true }
    }

    @objc var titleFont: NSFont {
        get { boxState.titleCell.font ?? NSFont.systemFont(ofSize: 11) }
        set { boxState.titleCell.font = newValue; needsDisplay = true }
    }

    @objc var titleCell: Any { boxState.titleCell }

    @objc var titlePosition: NSBox.TitlePosition {
        get { boxState.titlePosition }
        set {
            guard boxState.titlePosition != newValue else { return }
            boxState.titlePosition = newValue
            layoutContentForDecoration()
        }
    }

    @objc var boxType: NSBox.BoxType {
        get { boxState.boxType }
        set { boxState.boxType = newValue; needsDisplay = true }
    }

    @objc var borderRect: NSRect { NSRect(boxLayout.border) }
    @objc var titleRect: NSRect { NSRect(boxLayout.title) }

    @objc var fillColor: NSColor {
        get { boxState.fillColor }
        set { boxState.fillColor = newValue; needsDisplay = true }
    }

    @objc var borderColor: NSColor {
        get { boxState.borderColor }
        set { boxState.borderColor = newValue; needsDisplay = true }
    }

    @objc var borderWidth: CGFloat {
        get { boxState.borderWidth }
        set { boxState.borderWidth = newValue; needsDisplay = true }
    }

    @objc var cornerRadius: CGFloat {
        get { boxState.cornerRadius }
        set { boxState.cornerRadius = newValue; needsDisplay = true }
    }

    @objc(transparent) var isTransparent: Bool {
        @objc(isTransparent) get { boxState.transparent }
        set { boxState.transparent = newValue; needsDisplay = true }
    }

    @objc var contentViewMargins: NSSize {
        get { boxState.contentViewMargins }
        set { boxState.contentViewMargins = newValue; layoutContentForDecoration() }
    }

    /// QUIRK: a separator box has no content view. Observed on a box made a
    /// separator on macOS 27.0.1; pinned by ContainerTests.
    @objc var contentView: NSView? {
        get { boxState.boxType == .separator ? nil : boxState.contentView }
        set {
            boxState.contentView?.removeFromSuperview()
            boxState.contentView = newValue
            boxState.unclampedContentSize = nil
            guard let newValue else { return }
            addSubview(newValue)
            // It fills the box's content area, as the one it replaces did.
            newValue.frame = NSRect(boxLayout.content)
        }
    }

    /// The content view fits around its subviews, the box around it and its title.
    @objc func sizeToFit() {
        guard let content = boxState.contentView else { return }
        let fitting = content.subviews.reduce(NSRect.zero) { $0.union($1.frame) }.size
        var layout = boxLayout
        var size = NSSize(layout.frameSize(content: fitting.viewSize))
        if let width = layout.titleWidth { size.width = max(size.width, CGFloat(width + BoxLayout.titlePadding) + 2 * 6) }
        setFrameSize(size)
        layout = boxLayout
        let area = layout.content
        content.frame = NSRect(x: area.minX, y: area.minY, width: ((area.width * 2).rounded(.down)) / 2, height: fitting.height)
    }

    @objc(setFrameFromContentFrame:) func setFrameFromContentFrame(_ contentFrame: NSRect) {
        let layout = boxLayout
        let offset = layout.contentOffset
        let size = NSSize(layout.frameSize(content: contentFrame.size.viewSize))
        frame = NSRect(x: contentFrame.minX - CGFloat(offset.x), y: contentFrame.minY - CGFloat(offset.y), width: size.width, height: size.height)
        boxState.contentView?.frame = NSRect(origin: NSPoint(x: offset.x, y: offset.y), size: contentFrame.size)
    }

    /// Changing the title's position or the margins lays the content view
    /// out again in the content area.
    @nonobjc private final func layoutContentForDecoration() {
        needsDisplay = true
        guard let content = boxState.contentView, content.superview === self else { return }
        let layout = boxLayout
        boxState.unclampedContentSize = NSSize(layout.unclampedContent.size)
        content.frame = NSRect(layout.content)
    }

    /// The content view keeps filling the box's content area, whatever its
    /// own autoresizing mask: it grows and shrinks by what the box does, in
    /// each direction its mask doesn't already have the box resize it in,
    /// and only by the change, so a size set again moves nothing.
    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        let old = frame.size
        let before = boxState.contentView.flatMap { $0.superview === self ? $0.frame : nil }
        super.setFrameSize(newSize)
        guard let content = boxState.contentView, let before else { return }
        let mask = autoresizesSubviews ? content.autoresizingMask : []
        let change = NSSize(width: mask.contains(.width) ? 0 : newSize.width - old.width,
                            height: mask.contains(.height) ? 0 : newSize.height - old.height)
        guard change.width != 0 || change.height != 0 else { return }
        // A box squeezed narrower than its margins and widened again has
        // its content fill it as before.
        var wanted = before.size
        if let unclamped = boxState.unclampedContentSize, max(0, unclamped.width) == before.width, max(0, unclamped.height) == before.height {
            wanted = unclamped
        }
        var rect = content.frame
        if change.width != 0 {
            rect.origin.x = before.origin.x
            wanted.width += change.width
            rect.size.width = max(0, wanted.width)
        }
        if change.height != 0 {
            rect.origin.y = before.origin.y
            wanted.height += change.height
            rect.size.height = max(0, wanted.height)
        }
        boxState.unclampedContentSize = wanted
        content.frame = rect
    }

    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard !boxState.transparent else { return }
        if boxState.boxType == .separator {
            // A line across the longer side.
            NSColor.separatorColor.setFill()
            if bounds.width >= bounds.height {
                NSRect(x: 0, y: (bounds.height / 2).rounded(.down), width: bounds.width, height: 1).fill()
            } else {
                NSRect(x: (bounds.width / 2).rounded(.down), y: 0, width: 1, height: bounds.height).fill()
            }
            return
        }
        let border = borderRect.insetBy(dx: 0.5, dy: 0.5)
        if boxState.boxType == .custom {
            let path = NSBezierPath(roundedRect: border, xRadius: boxState.cornerRadius, yRadius: boxState.cornerRadius)
            boxState.fillColor.setFill()
            path.fill()
            if boxState.borderWidth > 0 {
                boxState.borderColor.setStroke()
                path.lineWidth = boxState.borderWidth
                path.stroke()
            }
        } else {
            let path = NSBezierPath(roundedRect: border, xRadius: 5, yRadius: 5)
            NSColor(white: 0, alpha: 0.04).setFill()
            path.fill()
            NSColor(white: 0, alpha: 0.12).setStroke()
            path.stroke()
        }
        let title = titleRect
        if !title.isEmpty {
            (boxState.titleCell.stringValue as NSString).draw(in: title.insetBy(dx: BoxLayout.titlePadding / 2, dy: 0),
                                                              withAttributes: [.font: titleFont, .foregroundColor: NSColor.labelColor])
        }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeBoxState(coder)
    }
}

@objc(NSDeprecated) @implementation
extension NSBox {
    @objc var borderType: NSBorderType {
        get { boxState.borderType }
        set { boxState.borderType = newValue; needsDisplay = true }
    }
}
#endif
