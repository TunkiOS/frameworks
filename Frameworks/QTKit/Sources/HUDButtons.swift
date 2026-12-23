// The buttons drawn over a movie. No header declares them: their methods and what they do were
// observed in the system's framework, on macOS 27.0.1.
import AppKit
import QTKitPrivate

/// The cell of a dark button with a white title.
@objc(QTHUDButtonCell)
public class QTHUDButtonCell: NSButtonCell {
    /// The room between the button's edge and its title.
    private static let inset = 1 + 4 * (1 - 0.5.squareRoot())

    public override init(textCell string: String) {
        super.init(textCell: string)
        prepare()
    }

    public override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        prepare()
    }

    public required init(coder: NSCoder) { super.init(coder: coder) }

    private func prepare() { highlightsBy = .pushInCellMask }

    /// Whether the button shows its alternate title and picture.
    @objc public var prefersAlternate: Bool {
        state != .off && showsStateBy.contains(.contentsCellMask) || isHighlighted && highlightsBy.contains(.contentsCellMask)
    }

    private func dressed(_ title: NSAttributedString) -> NSAttributedString {
        guard title.length > 0 else { return title }
        let shadow = NSShadow()
        shadow.shadowOffset = NSSize(width: 0, height: 1)
        shadow.shadowColor = .black
        let result = NSMutableAttributedString(attributedString: title)
        result.addAttributes([.foregroundColor: NSColor.white, .shadow: shadow], range: NSRange(location: 0, length: title.length))
        return result
    }

    public override var attributedTitle: NSAttributedString {
        get { dressed(super.attributedTitle) }
        set { super.attributedTitle = newValue }
    }

    public override var attributedAlternateTitle: NSAttributedString {
        get { dressed(super.attributedAlternateTitle) }
        set { super.attributedAlternateTitle = newValue }
    }

    // MARK: Places

    public override func cellSize(forBounds rect: NSRect) -> NSSize {
        let title = super.attributedTitle.size(), picture = image?.size ?? .zero
        let hasTitle = imagePosition != .imageOnly, hasPicture = image != nil && imagePosition != .noImage
        // A title has 2 points on each side of it.
        var size = hasTitle && title.width > 0 ? NSSize(width: (title.width + 4).rounded(.up), height: title.height.rounded(.up)) : .zero
        if hasPicture {
            switch imagePosition {
            case .imageAbove, .imageBelow: size = NSSize(width: max(size.width, picture.width), height: size.height + picture.height)
            case .imageOverlaps, .imageOnly: size = NSSize(width: max(size.width, picture.width), height: max(size.height, picture.height))
            default: size = NSSize(width: size.width + picture.width, height: max(size.height, picture.height))
            }
        }
        return isBordered ? NSSize(width: size.width + 2 * Self.inset, height: size.height + 2 * Self.inset) : size
    }

    public override func drawingRect(forBounds rect: NSRect) -> NSRect { isBordered ? rect.insetBy(dx: Self.inset, dy: Self.inset) : rect }

    // MARK: Drawing

    public override func draw(withFrame frame: NSRect, in view: NSView) {
        if isBordered { drawBezel(withFrame: frame, in: view) }
        drawInterior(withFrame: frame, in: view)
    }

    public override func drawBezel(withFrame frame: NSRect, in view: NSView) {
        guard let context = NSGraphicsContext.current else { return }
        // On the lower part of a panel, which is darker, the button is too.
        var parent = view.superview
        while let view = parent, !(view is QTHUDBackgroundView) { parent = view.superview }
        let panel = parent as? QTHUDBackgroundView
        let isLow = panel.map { $0.backgroundTint(for: $0.convert(frame, from: view)) == 2 } ?? false
        drawHUD(frame, context.cgContext, [
            "QTUIIsFlippedKey": view.isFlipped, "QTUIWidgetKey": "QTUIWidgetButton", "QTUISizeKey": "QTUISizeRegular",
            "QTUIIsFocusedKey": showsFirstResponder,
            "QTUIStateKey": !isEnabled ? "QTUIStateDisabled" : isHighlighted ? "QTUIStatePressed" : "QTUIStateActive",
            "QTUIVariantKey": isLow ? "QTUIWidgetButtonVariantDarkerGray" : "QTUIWidgetButtonVariantDarkGray",
        ] as NSDictionary)
    }

    /// A template picture is white, as the title is.
    public override func drawImage(_ image: NSImage, withFrame frame: NSRect, in view: NSView) {
        guard image.isTemplate else { return super.drawImage(image, withFrame: frame, in: view) }
        let white = NSImage(size: image.size, flipped: false) { rect in
            image.draw(in: rect)
            NSColor.white.setFill()
            rect.fill(using: .sourceAtop)
            return true
        }
        super.drawImage(white, withFrame: frame, in: view)
    }
}

/// A dark button with a white title.
@objc(QTHUDButton)
public class QTHUDButton: NSButton {
    public override class var cellClass: AnyClass? {
        get { QTHUDButtonCell.self }
        set {}
    }
}

/// The cell of a dark pop-up button.
@objc(QTHUDPopUpButtonCell)
public class QTHUDPopUpButtonCell: NSPopUpButtonCell {
    public override var isOpaque: Bool { false }

    public override func draw(withFrame frame: NSRect, in view: NSView) {
        guard let context = NSGraphicsContext.current else { return }
        let options: NSMutableDictionary = [
            "QTUIIsFlippedKey": view.isFlipped, "QTUIWidgetKey": "QTUIWidgetButton",
            "QTUIStateKey": isEnabled ? isHighlighted ? "QTUIStatePressed" : "QTUIStateActive" : "QTUIStateDisabled",
        ]
        if isBordered { drawHUD(frame, context.cgContext, options) }
        let title = NSMutableAttributedString(string: titleOfSelectedItem ?? "", attributes: [
            .foregroundColor: NSColor(white: 1, alpha: isEnabled ? 1 : 0.5), .font: font ?? NSFont.systemFont(ofSize: NSFont.systemFontSize),
        ])
        let height = title.size().height
        title.draw(with: NSRect(x: frame.minX + 8, y: frame.midY - height / 2, width: max(frame.width - 26, 0), height: height),
                   options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine])
        guard arrowPosition != .noArrow else { return }
        let middle = NSPoint(x: frame.maxX - 10, y: frame.midY)
        NSColor(white: 1, alpha: isEnabled ? 0.9 : 0.5).setFill()
        for side in pullsDown ? [view.isFlipped ? 1.0 : -1] : [1.0, -1] {
            let arrow = NSBezierPath()
            arrow.move(to: NSPoint(x: middle.x - 3, y: middle.y + 1.5 * side))
            arrow.line(to: NSPoint(x: middle.x + 3, y: middle.y + 1.5 * side))
            arrow.line(to: NSPoint(x: middle.x, y: middle.y + 5.5 * side))
            arrow.fill()
        }
    }
}

/// A dark pop-up button.
@objc(QTHUDPopUpButton)
public class QTHUDPopUpButton: NSPopUpButton {
    public override class var cellClass: AnyClass? {
        get { QTHUDPopUpButtonCell.self }
        set {}
    }
}
