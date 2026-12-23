// The panels drawn over a movie. No header declares them: their methods and what they do were
// observed in the system's framework, on macOS 27.0.1.
import AppKit
import QTKitPrivate

/// The bindings of a superclass with a class's own, each once.
func bindings(_ inherited: [NSBindingName], and names: [String]) -> [NSBindingName] {
    inherited + names.map { NSBindingName($0) }.filter { !inherited.contains($0) }
}

/// A dark panel behind controls, lighter above a line across it.
@objc(QTHUDBackgroundView)
public class QTHUDBackgroundView: NSView {
    public override init(frame: NSRect) { super.init(frame: frame) }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundStyle = UInt(bitPattern: coder.decodeInteger(forKey: "QTHUDBackgroundViewBackgroundStyleKey"))
        contentBorderPosition = coder.decodeDouble(forKey: "QTHUDBackgroundViewContentBorderPositionKey")
    }

    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(Int(bitPattern: backgroundStyle), forKey: "QTHUDBackgroundViewBackgroundStyleKey")
        coder.encode(contentBorderPosition, forKey: "QTHUDBackgroundViewContentBorderPositionKey")
    }

    /// 0 has small corners, and any other round ends.
    @objc public dynamic var backgroundStyle: UInt = 0 { didSet { needsDisplay = true } }
    /// Where the line is, as a fraction of the height from the bottom.
    @objc public dynamic var contentBorderPosition = 0.5 { didSet { needsDisplay = true } }
    /// Always regular. Setting it changes nothing.
    @objc public var controlSize: NSControl.ControlSize {
        get { .regular }
        set {}
    }

    public override var mouseDownCanMoveWindow: Bool { true }

    private var options: NSDictionary {
        var options: [String: Any] = ["QTUIIsFlippedKey": isFlipped, "QTUIWidgetKey": "QTUIWidgetBackground",
                                      "QTUIWidgetBackgroundHighlightedFractionKey": 1 - contentBorderPosition]
        if backgroundStyle != 0 { options["QTUIWidgetBackgroundCornerRadiusKey"] = bounds.height / 2 }
        return options as NSDictionary
    }

    /// Which part of the panel something in it is on: 1 for that above the line and 2 for
    /// that below it.
    @objc(QTHUD_backgroundTintForRect:)
    public func backgroundTint(for rect: NSRect) -> UInt { rect.midY >= contentBorderPosition * bounds.height ? 1 : 2 }

    public override func draw(_ dirty: NSRect) {
        if let context = NSGraphicsContext.current { drawHUD(bounds, context.cgContext, options) }
    }

    /// A click outside the round corners isn't in the panel.
    public override func hitTest(_ point: NSPoint) -> NSView? {
        let place = superview.map { convert(point, from: $0) } ?? point
        return hitTestHUD(bounds, place, options) == ControlWidget.Part.nothing.rawValue ? nil : super.hitTest(point)
    }
}

/// A view that is only kept for nib files that have it.
///
/// QUIRK: it keeps its settings and draws nothing, and of its style only the lowest bit.
/// Observed on macOS 27.0.1; pinned by `checkViews` in `Tests/Undeclared.m`.
@objc(QTHUDContainerView)
public class QTHUDContainerView: NSView {
    private var look: UInt = 0

    public override init(frame: NSRect) { super.init(frame: frame) }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        style = UInt(bitPattern: coder.decodeInteger(forKey: "QTHUDGroupViewItemStyleKey"))
        isLeftEdgeRounded = coder.decodeBool(forKey: "QTHUDGroupViewItemLeftEdgeRoundedKey")
        isRightEdgeRounded = coder.decodeBool(forKey: "QTHUDGroupViewItemRightEdgeRoundedKey")
    }

    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(Int(style), forKey: "QTHUDGroupViewItemStyleKey")
        coder.encode(isLeftEdgeRounded, forKey: "QTHUDGroupViewItemLeftEdgeRoundedKey")
        coder.encode(isRightEdgeRounded, forKey: "QTHUDGroupViewItemRightEdgeRoundedKey")
    }

    /// 0 or 1.
    @objc public var style: UInt {
        get { look }
        set { look = newValue & 1 }
    }
    /// Whether its left end is round.
    @objc(leftEdgeRounded) public var isLeftEdgeRounded: Bool {
        @objc(isLeftEdgeRounded) get { roundsLeft }
        @objc(setLeftEdgeRounded:) set { roundsLeft = newValue }
    }
    /// Whether its right end is round.
    @objc(rightEdgeRounded) public var isRightEdgeRounded: Bool {
        @objc(isRightEdgeRounded) get { roundsRight }
        @objc(setRightEdgeRounded:) set { roundsRight = newValue }
    }
    private var roundsLeft = true, roundsRight = true
}

/// Shows where a movie is and how fast it goes, when a remote control was used.
@objc(QTHUDRemoteIndicatorView)
public class QTHUDRemoteIndicatorView: NSView {
    public override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
    }

    /// The name of the chapter that plays, or nothing.
    @objc public dynamic var chapterName: String! = "" { didSet { needsDisplay = true } }
    /// Makes the text of the time.
    @objc public dynamic var timeFormatter: Formatter? { didSet { needsDisplay = true } }
    /// How long the movie is, in seconds.
    @objc public dynamic var duration = Double.nan { didSet { needsDisplay = true } }
    /// Where the movie is, in seconds.
    @objc public dynamic var time = Double.nan { didSet { needsDisplay = true } }
    /// How fast it goes.
    @objc public dynamic var rate = Double.nan { didSet { needsDisplay = true } }
    /// How large the track is shown.
    @objc(trackMagnitude) public dynamic var trackMagnitude: Double {
        @objc(_trackMagnitude) get { magnitude }
        @objc(_setTrackMagnitude:) set { magnitude = newValue }
    }
    private var magnitude = 0.0 { didSet { needsDisplay = true } }

    /// How often the time should be set, in seconds: as long as a second of the movie takes.
    @objc public dynamic var updateInterval: Double { 1 / rate }

    public override class func keyPathsForValuesAffectingValue(forKey key: String) -> Set<String> {
        key == "updateInterval" ? ["duration", "trackMagnitude", "rate"] : super.keyPathsForValuesAffectingValue(forKey: key)
    }

    /// Does nothing that can be observed.
    @objc(setRateThresholds:count:)
    public func setRateThresholds(_ thresholds: UnsafePointer<Double>?, count: UInt) {}

    public override var exposedBindings: [NSBindingName] {
        bindings(super.exposedBindings, and: ["chapterName", "duration", "rate", "time"])
    }

    public override func valueClassForBinding(_ binding: NSBindingName) -> AnyClass? {
        switch binding.rawValue {
        case "chapterName": NSString.self
        case "duration", "rate", "time": NSNumber.self
        default: super.valueClassForBinding(binding)
        }
    }

    public override func draw(_ dirty: NSRect) {
        guard let context = NSGraphicsContext.current else { return }
        let fraction = duration > 0 && time.isFinite ? time / duration : nil
        var options: [String: Any] = ["QTUIIsFlippedKey": isFlipped, "QTUIWidgetKey": "QTUIWidgetSlider"]
        if let fraction { options["QTUIValueKey"] = fraction }
        let line = NSRect(x: bounds.minX + 8, y: bounds.minY + 4, width: max(bounds.width - 16, 0), height: 10)
        drawHUD(line, context.cgContext, options as NSDictionary)
        let shown = time.isFinite ? timeFormatter?.string(for: time) ?? "" : ""
        let text = [chapterName ?? "", shown].filter { !$0.isEmpty }.joined(separator: "  ")
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        (text as NSString).draw(in: NSRect(x: line.minX, y: line.maxY + 4, width: line.width, height: 20),
                                withAttributes: [.foregroundColor: NSColor.white, .font: NSFont.systemFont(ofSize: 13), .paragraphStyle: style])
    }
}
