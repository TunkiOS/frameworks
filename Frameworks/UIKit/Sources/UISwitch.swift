import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UISwitch {
    @nonobjc final let switchRecord = SwitchRecord()

    /// Reads the Switch's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeSwitch(from: coder)
    }

    /// Writes the Switch's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeSwitch(to: coder)
    }

    /// Makes an off switch at the frame's origin, at the size of its style.
    /// QUIRK: in the Mac idiom a new switch is a 16 point check box whatever frame it is given; observed on
    /// Mac Catalyst 27.0, pinned by runSwitchTitleTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: SwitchRecord.initialSize))
    }

    /// The frame; a sliding switch keeps its own size, a check box takes the frame given.
    /// QUIRK: a sliding switch keeps its 63 by 28 point size (68 by 30 in the Mac idiom) whatever frame it is
    /// given, though its bounds can change, and a check box keeps any frame; observed on Mac Catalyst 27.0,
    /// pinned by runValueControlTests and runSwitchTitleTests.
    @objc public override var frame: CGRect {
        get { super.frame }
        set { super.frame = style == .checkbox ? newValue : CGRect(origin: newValue.origin, size: SwitchRecord.slidingSize) }
    }

    /// The switch's own size: the sliding size, or a check box and its title.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        style == .checkbox ? switchRecord.checkboxSize : SwitchRecord.slidingSize
    }

    /// The size the switch wants.
    /// QUIRK: outside the Mac idiom the intrinsic size is two points narrower than the frame, 61 by 28; in it a
    /// sliding switch wants its 68 by 30 frame and a check box its box and title; observed on Mac Catalyst 27.0,
    /// pinned by runValueControlTests and runSwitchTitleTests.
    @objc public override var intrinsicContentSize: CGSize {
        if style == .checkbox { return switchRecord.checkboxSize }
        let size = SwitchRecord.slidingSize
        return SwitchRecord.isMacIdiom ? size : CGSize(width: size.width - 2, height: size.height)
    }

    /// Whether it is on.
    @objc(isOn) final func onGetter() -> Bool { switchRecord.on }
    @objc(on) var isOn: Bool {
        get { switchRecord.on }
        set { setOn(newValue, animated: false) }
    }

    /// Turns it on or off without an action.
    @objc(setOn:animated:) func setOn(_ on: Bool, animated: Bool) {
        guard on != switchRecord.on else { return }
        switchRecord.on = on
        setNeedsDisplay()
    }

    /// The color set for the switch, or nil: it takes none from the views around it, which its subviews still do.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
    @objc public override var tintColor: UIColor! {
        get { appearanceRecord.tint }
        set { super.tintColor = newValue }
    }

    /// QUIRK: the switch's alignment rectangle leaves out its last two points on the right; observed on Mac Catalyst
    /// 27.0, pinned by runControlDefaultTests. In the Mac idiom, where the intrinsic size is the frame's, it is the whole frame.
    @objc public override var alignmentRectInsets: UIEdgeInsets {
        SwitchRecord.isMacIdiom || style == .checkbox ? .zero : UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 2)
    }

    /// The track's color while on.
    @objc var onTintColor: UIColor? {
        get { switchRecord.onTint }
        set { switchRecord.onTint = newValue; setNeedsDisplay() }
    }

    /// The knob's color.
    @objc var thumbTintColor: UIColor? {
        get { switchRecord.thumbTint }
        set { switchRecord.thumbTint = newValue; setNeedsDisplay() }
    }

    /// An image for the on side; kept, and not drawn, as the documentation says of current systems.
    @objc var onImage: UIImage? {
        get { switchRecord.onImage }
        set { switchRecord.onImage = newValue }
    }

    /// An image for the off side; kept, and not drawn, as the documentation says of current systems.
    @objc var offImage: UIImage? {
        get { switchRecord.offImage }
        set { switchRecord.offImage = newValue }
    }

    /// The text beside a check box, in the Mac idiom only.
    /// QUIRK: outside the Mac idiom setting a title raises _UICatalystUnsupportedMacIdiomBehavior; observed on
    /// Mac Catalyst 27.0, pinned by runSwitchTitleTests.
    @objc var title: String? {
        get { switchRecord.title }
        set {
            guard SwitchRecord.isMacIdiom else {
                NSException(name: NSExceptionName("_UICatalystUnsupportedMacIdiomBehavior"),
                            reason: "setTitle: on UISwitch is only supported when running Catalyst apps in the Mac Idiom.",
                            userInfo: nil).raise()
                return
            }
            switchRecord.title = newValue
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The style drawn: a check box in the Mac idiom unless sliding was asked for, sliding elsewhere.
    /// QUIRK: outside the Mac idiom every switch slides (style 2), a check box asked for included; in it the
    /// automatic style is a check box; observed on Mac Catalyst 27.0 in both idioms, pinned by
    /// runValueControlTests and runSwitchTitleTests.
    @objc var style: UISwitch.Style {
        guard SwitchRecord.isMacIdiom else { return .sliding }
        return switchRecord.preferredStyle == .sliding ? .sliding : .checkbox
    }

    /// The style asked for; a switch that becomes sliding takes the sliding size.
    @objc var preferredStyle: UISwitch.Style {
        get { switchRecord.preferredStyle }
        set {
            switchRecord.preferredStyle = newValue
            if style == .sliding, frame.size != SwitchRecord.slidingSize { frame = frame }
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// A tap that lifts inside flips the switch and sends value changed, before the touch's own events.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        guard let touch, point(inside: touch.location(in: self), with: event) else { return }
        setOn(!isOn, animated: true)
        sendActions(for: .valueChanged)
    }

    /// A track with a round knob at the end the value is at, or a check box and its title.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        if style == .checkbox {
            drawCheckbox(in: ctx)
            return
        }
        let size = SwitchRecord.slidingSize
        let box = CGRect(x: bounds.minX, y: bounds.midY - size.height / 2, width: min(bounds.width, size.width), height: size.height)
        let trackColor = isOn ? (onTintColor ?? UIColor.systemGreen) : ControlDrawing.track
        ControlDrawing.fill(box, radius: box.height / 2, color: ControlDrawing.dimmed(trackColor, enabled: isEnabled), in: ctx)
        let knobSide = box.height - 4
        let knobX = isOn ? box.maxX - 2 - knobSide : box.minX + 2
        ControlDrawing.fillCircle(CGRect(x: knobX, y: box.minY + 2, width: knobSide, height: knobSide), color: thumbTintColor ?? ControlDrawing.knob, in: ctx)
    }
}

extension UISwitch {
    /// A rounded box at the left, filled with the tint and checked when on, and the title after it.
    @nonobjc func drawCheckbox(in ctx: CGContext) {
        let side = CGFloat(SwitchMetrics.checkboxSide)
        let box = CGRect(x: bounds.minX, y: bounds.midY - side / 2, width: side, height: side)
        if isOn {
            ControlDrawing.fill(box, radius: 3.5, color: ControlDrawing.dimmed(onTintColor ?? tintColor ?? .systemBlue, enabled: isEnabled), in: ctx)
            ctx.saveGState()
            ctx.setStrokeColor(UIColor.white.cgColor)
            ctx.setLineWidth(2)
            ctx.setLineCap(.round)
            ctx.setLineJoin(.round)
            ctx.move(to: CGPoint(x: box.minX + 4, y: box.midY))
            ctx.addLine(to: CGPoint(x: box.minX + 7, y: box.maxY - 4.5))
            ctx.addLine(to: CGPoint(x: box.maxX - 4, y: box.minY + 4.5))
            ctx.strokePath()
            ctx.restoreGState()
        } else {
            ControlDrawing.fill(box, radius: 3.5, color: ControlDrawing.track, in: ctx)
            ControlDrawing.fill(box.insetBy(dx: 1, dy: 1), radius: 2.5, color: ControlDrawing.knob, in: ctx)
        }
        guard let text = switchRecord.titleText(enabled: isEnabled) else { return }
        let size = text.size()
        text.draw(at: CGPoint(x: box.maxX + CGFloat(SwitchMetrics.titleGap), y: bounds.midY - size.height / 2))
    }
}

/// A switch's values, in an object of their own.
final class SwitchRecord {
    /// Whether switches follow the Mac idiom: check boxes with titles, and a larger sliding size.
    static var isMacIdiom: Bool { UIDevice.current.userInterfaceIdiom == .mac }

    /// The size of a sliding switch in the current idiom.
    static var slidingSize: CGSize {
        let size = SwitchMetrics.slidingSize(macIdiom: isMacIdiom)
        return CGSize(width: size.width, height: size.height)
    }

    /// The size a new switch has: a check box in the Mac idiom, sliding elsewhere.
    static var initialSize: CGSize {
        isMacIdiom ? CGSize(width: SwitchMetrics.checkboxSide, height: SwitchMetrics.checkboxSide) : slidingSize
    }

    var on = false
    var onTint: UIColor?
    var thumbTint: UIColor?
    var onImage: UIImage?
    var offImage: UIImage?
    var title: String?
    var preferredStyle: UISwitch.Style = .automatic

    /// The title in the check box's font, or nil when there is none.
    func titleText(enabled: Bool) -> NSAttributedString? {
        guard let title, !title.isEmpty else { return nil }
        return NSAttributedString(string: title, attributes: [
            .font: UIFont.systemFont(ofSize: CGFloat(SwitchMetrics.titleFontSize)),
            .foregroundColor: ControlDrawing.dimmed(UIColor.label, enabled: enabled)])
    }

    /// A check box's size with its title.
    var checkboxSize: CGSize {
        let width = titleText(enabled: true).map { Double($0.size().width) } ?? 0
        return CGSize(width: SwitchMetrics.checkboxWidth(titleWidth: width), height: SwitchMetrics.checkboxSide)
    }
}
