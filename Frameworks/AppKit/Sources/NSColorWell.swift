#if os(macOS)
import Foundation

// A color well shows a color; its value is the color. An active well is
// the one the color panel's picks go to; an exclusive activation leaves it
// the only active one. It has no cell.

/// The wells that are active, not retained.
private enum ActiveWells {
    nonisolated(unsafe) static var wells = NSHashTable<NSColorWell>.weakObjects()
}

@objc @implementation
extension NSColorWell {
    private var wellColor = NSColor.white
    private var wellBordered = true
    private var wellActive = false
    private var wellStyle = NSColorWell.Style.default
    private var wellImage: NSImage?
    private var wellPulldownAction: Selector?
    private var wellSupportsAlpha = true
    private var wellExposure: CGFloat = 0

    /// Makes a color well from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedWellState(coder)
    }

    /// Makes a white, bordered well.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    /// Makes a white, bordered well with an empty frame.
    @objc override init() { super.init() }

    /// A well of the style, sized to it.
    /// QUIRK: colorWellWithStyle: gives a 48 by 24 frame for the default and minimal styles and 72 by 24 for the expanded one; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc(colorWellWithStyle:) class func colorWell(style: NSColorWell.Style) -> Self {
        let well = (self as NSObject.Type).init() as! Self
        well.colorWellStyle = style
        well.setFrameSize(well.intrinsicContentSize)
        return well
    }

    /// The color.
    /// QUIRK: a new well is white, bordered, inactive, supports transparency and has the default style; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc var color: NSColor {
        get { wellColor }
        set {
            wellColor = newValue.copy() as? NSColor ?? newValue
            needsDisplay = true
        }
    }
    /// The value is the color; setting a color sets it.
    @objc public override var objectValue: Any? {
        get { wellColor }
        set { if let color = newValue as? NSColor { self.color = color } }
    }
    /// Whether the well has a border.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { wellBordered }
        set {
            wellBordered = newValue
            needsDisplay = true
        }
    }
    /// Whether the well is active.
    @objc(active) var isActive: Bool {
        @objc(isActive) get { wellActive }
    }

    /// Makes the well active, and with exclusive the only active one.
    /// QUIRK: a disabled well becomes active too; observed on macOS 27.0.1 with activate:, pinned by ChoiceTests.
    @objc(activate:) func activate(_ exclusive: Bool) {
        if exclusive {
            for other in ActiveWells.wells.allObjects where other !== self { other.deactivate() }
        }
        wellActive = true
        ActiveWells.wells.add(self)
        needsDisplay = true
    }

    /// Makes the well inactive.
    @objc func deactivate() {
        wellActive = false
        ActiveWells.wells.remove(self)
        needsDisplay = true
    }

    /// Takes the sender's color, when the well is enabled.
    /// QUIRK: a disabled well ignores takeColorFrom:, though setting its color works; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc(takeColorFrom:) func takeColorFrom(_ sender: Any?) {
        guard isEnabled, let object = sender as? NSObject, object.responds(to: #selector(getter: NSColorWell.color)),
              let color = object.value(forKey: "color") as? NSColor else { return }
        self.color = color
    }

    /// The style.
    @objc var colorWellStyle: NSColorWell.Style {
        get { wellStyle }
        set {
            wellStyle = newValue
            needsDisplay = true
        }
    }
    /// The image.
    @objc var image: NSImage? {
        get { wellImage }
        set { wellImage = newValue }
    }
    /// The pull-down part's target; not retained.
    @objc weak var pulldownTarget: AnyObject?
    /// The pull-down part's action.
    @objc var pulldownAction: Selector? {
        get { wellPulldownAction }
        set { wellPulldownAction = newValue }
    }
    /// Whether transparency may be picked.
    @objc var supportsAlpha: Bool {
        get { wellSupportsAlpha }
        set { wellSupportsAlpha = newValue }
    }
    /// The extended range; 0 by default.
    @objc var maximumLinearExposure: CGFloat {
        get { wellExposure }
        set { wellExposure = newValue }
    }

    /// The size of the style: wider for the expanded well.
    @objc public override var intrinsicContentSize: NSSize {
        NSSize(width: wellStyle == .expanded ? 72 : 48, height: 24)
    }

    // MARK: Drawing

    /// Fills the rectangle with the color.
    @objc(drawWellInside:) func drawWell(inside insideRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        wellColor.setFill()
        NSBezierPath(roundedRect: insideRect, xRadius: 2, yRadius: 2).fill()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// A white rounded frame when bordered, the color inside it.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        let inset: CGFloat = wellBordered ? 4 : 0
        if wellBordered {
            let frame = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: 4, yRadius: 4)
            NSGraphicsContext.saveGraphicsState()
            NSColor.white.setFill()
            frame.fill()
            (wellActive ? NSColor.controlAccentColor : NSColor(white: 0, alpha: 0.2)).setStroke()
            frame.lineWidth = wellActive ? 2 : 1
            frame.stroke()
            NSGraphicsContext.restoreGraphicsState()
        }
        drawWell(inside: bounds.insetBy(dx: inset, dy: inset))
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeColorWellState(coder)
    }
}
#endif
