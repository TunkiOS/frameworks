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

    /// Makes an off switch at the origin.
    @objc override init() {
        super.init(frame: CGRect(origin: .zero, size: SwitchRecord.size))
    }

    /// Makes an off switch at the frame's origin, at the switch's own size.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: SwitchRecord.size))
    }

    /// The frame; its size is always the switch's own.
    /// QUIRK: a switch keeps its 63 by 28 point size whatever frame it is given, though its bounds can change; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc public override var frame: CGRect {
        get { super.frame }
        set { super.frame = CGRect(origin: newValue.origin, size: SwitchRecord.size) }
    }

    /// The switch's own size.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { SwitchRecord.size }

    /// QUIRK: the intrinsic size is two points narrower than the frame, 61 by 28; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc public override var intrinsicContentSize: CGSize { CGSize(width: SwitchRecord.size.width - 2, height: SwitchRecord.size.height) }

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

    /// Kept, not drawn.
    @objc var onImage: UIImage? {
        get { switchRecord.onImage }
        set { switchRecord.onImage = newValue }
    }

    /// Kept, not drawn.
    @objc var offImage: UIImage? {
        get { switchRecord.offImage }
        set { switchRecord.offImage = newValue }
    }

    /// The check box style's text.
    @objc var title: String? {
        get { switchRecord.title }
        set { switchRecord.title = newValue }
    }

    /// The style drawn: sliding, unless a check box was asked for.
    /// QUIRK: a switch whose preferred style is automatic is drawn sliding (style 2); observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc var style: UISwitch.Style { switchRecord.preferredStyle == .checkbox ? .checkbox : .sliding }

    /// The style asked for.
    @objc var preferredStyle: UISwitch.Style {
        get { switchRecord.preferredStyle }
        set { switchRecord.preferredStyle = newValue; setNeedsDisplay() }
    }

    /// A tap that lifts inside flips the switch and sends value changed, before the touch's own events.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        super.endTracking(touch, with: event)
        guard let touch, point(inside: touch.location(in: self), with: event) else { return }
        setOn(!isOn, animated: true)
        sendActions(for: .valueChanged)
    }

    /// A track with a round knob at the end the value is at.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let box = CGRect(x: bounds.minX, y: bounds.midY - 14, width: min(bounds.width, SwitchRecord.size.width), height: 28)
        let trackColor = isOn ? (onTintColor ?? UIColor.systemGreen) : ControlDrawing.track
        ControlDrawing.fill(box, radius: box.height / 2, color: ControlDrawing.dimmed(trackColor, enabled: isEnabled), in: ctx)
        let knobSide = box.height - 4
        let knobX = isOn ? box.maxX - 2 - knobSide : box.minX + 2
        ControlDrawing.fillCircle(CGRect(x: knobX, y: box.minY + 2, width: knobSide, height: knobSide), color: thumbTintColor ?? ControlDrawing.knob, in: ctx)
    }
}

/// A switch's values, in an object of their own.
final class SwitchRecord {
    /// QUIRK: a switch is 63 by 28 points; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    static let size = CGSize(width: 63, height: 28)

    var on = false
    var onTint: UIColor?
    var thumbTint: UIColor?
    var onImage: UIImage?
    var offImage: UIImage?
    var title: String?
    var preferredStyle: UISwitch.Style = .automatic
}
