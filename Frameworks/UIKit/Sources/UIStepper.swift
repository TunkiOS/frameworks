import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIStepper {
    @nonobjc final let stepperRecord = StepperRecord()

    /// Reads the Stepper's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeStepper(from: coder)
    }

    /// Writes the Stepper's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeStepper(to: coder)
    }

    /// Makes a stepper at the frame's origin, at the stepper's own size.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: StepperRecord.size))
    }

    /// The frame; its size is always the stepper's own.
    /// QUIRK: a stepper keeps its 94 by 32 point size whatever frame it is given; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc public override var frame: CGRect {
        get { super.frame }
        set { super.frame = CGRect(origin: newValue.origin, size: StepperRecord.size) }
    }

    /// The stepper's own size.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { StepperRecord.size }
    /// The stepper's own size.
    @objc public override var intrinsicContentSize: CGSize { StepperRecord.size }

    // MARK: Values

    /// Whether value changed goes out at each step.
    @objc(continuous) var isContinuous: Bool {
        @objc(isContinuous) get { stepperRecord.continuous }
        set { stepperRecord.continuous = newValue }
    }

    /// Whether holding a button keeps stepping.
    @objc var autorepeat: Bool {
        get { stepperRecord.autorepeat }
        set { stepperRecord.autorepeat = newValue }
    }

    /// Whether stepping past one end goes to the other.
    @objc var wraps: Bool {
        get { stepperRecord.wraps }
        set { stepperRecord.wraps = newValue; setNeedsDisplay() }
    }

    /// The value.
    @objc var value: Double {
        get { stepperRecord.range.value }
        set { stepperRecord.range.setValue(newValue); setNeedsDisplay() }
    }

    /// The lowest value.
    @objc var minimumValue: Double {
        get { stepperRecord.range.minimum }
        set { stepperRecord.range.setMinimum(newValue); setNeedsDisplay() }
    }

    /// The highest value.
    @objc var maximumValue: Double {
        get { stepperRecord.range.maximum }
        set { stepperRecord.range.setMaximum(newValue); setNeedsDisplay() }
    }

    /// The step; one that is not above 0 raises an invalid argument exception.
    /// QUIRK: a step of 0 or less raises NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc var stepValue: Double {
        get { stepperRecord.step }
        set {
            guard newValue > 0 else {
                NSException(name: .invalidArgumentException, reason: "UIStepper: stepValue must be greater than 0", userInfo: nil).raise()
                return
            }
            stepperRecord.step = newValue
        }
    }

    // MARK: Images

    /// Sets the background image for a state.
    @objc(setBackgroundImage:forState:) func setBackgroundImage(_ image: UIImage?, for state: UIControl.State) {
        stepperRecord.backgrounds.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// The background image set for exactly a state.
    @objc(backgroundImageForState:) func backgroundImage(for state: UIControl.State) -> UIImage? { stepperRecord.backgrounds.value(for: state.rawValue) }

    /// Sets the divider image between the halves for their two states.
    @objc(setDividerImage:forLeftSegmentState:rightSegmentState:) func setDividerImage(_ image: UIImage?, forLeftSegmentState leftState: UIControl.State, rightSegmentState rightState: UIControl.State) {
        stepperRecord.dividers.set(image, for: StepperRecord.pairKey(leftState, rightState))
        setNeedsDisplay()
    }

    /// The divider image set for the halves' two states.
    @objc(dividerImageForLeftSegmentState:rightSegmentState:) func dividerImage(forLeftSegmentState state: UIControl.State, rightSegmentState state2: UIControl.State) -> UIImage? {
        stepperRecord.dividers.value(for: StepperRecord.pairKey(state, state2))
    }

    /// Sets the plus button's image for a state.
    @objc(setIncrementImage:forState:) func setIncrementImage(_ image: UIImage?, for state: UIControl.State) {
        stepperRecord.increments.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// The plus button's image set for exactly a state.
    /// QUIRK: a stepper's images are kept per state with no fallback to the normal state's; observed on Mac Catalyst 27.0 through incrementImageForState:, pinned by runValueControlTests.
    @objc(incrementImageForState:) func incrementImage(for state: UIControl.State) -> UIImage? { stepperRecord.increments.value(for: state.rawValue) }

    /// Sets the minus button's image for a state.
    @objc(setDecrementImage:forState:) func setDecrementImage(_ image: UIImage?, for state: UIControl.State) {
        stepperRecord.decrements.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// The minus button's image set for exactly a state.
    @objc(decrementImageForState:) func decrementImage(for state: UIControl.State) -> UIImage? { stepperRecord.decrements.value(for: state.rawValue) }

    // MARK: Tracking

    /// A touch on the minus (left) or plus (right) half steps once, if that way can step.
    @objc(beginTrackingWithTouch:withEvent:) public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        let direction = touch.location(in: self).x < bounds.midX ? -1 : 1
        guard stepperRecord.range.canStep(direction: direction, wraps: wraps) else { return false }
        stepperRecord.direction = direction
        stepperRecord.changed = false
        step()
        if autorepeat { stepperRecord.startRepeating(self) }
        return true
    }

    /// A touch that is taken away ends the steps too.
    @objc(cancelTrackingWithEvent:) public override func cancelTracking(with event: UIEvent?) {
        stepperRecord.stopRepeating()
        super.cancelTracking(with: event)
    }

    /// A stepper that is not continuous sends value changed once the touch lifts, if a step changed the value.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        stepperRecord.stopRepeating()
        if !isContinuous && stepperRecord.changed { sendActions(for: .valueChanged) }
        stepperRecord.changed = false
    }

    /// Steps again while the button is held, until there is nowhere to step to.
    @nonobjc final func stepAgain() {
        guard autorepeat, isEnabled, stepperRecord.range.canStep(direction: stepperRecord.direction, wraps: wraps) else {
            stepperRecord.stopRepeating()
            return
        }
        step()
    }

    /// Steps the value the way the touch began; a continuous stepper sends value changed for it.
    @nonobjc final func step() {
        let old = value
        stepperRecord.range.setValue(stepperRecord.range.stepped(by: stepValue, direction: stepperRecord.direction, wraps: wraps))
        guard value != old else { return }
        setNeedsDisplay()
        stepperRecord.changed = true
        if isContinuous { sendActions(for: .valueChanged) }
    }

    // MARK: Drawing

    /// Two rounded halves with a minus and a plus, each dimmed when it can't step.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let box = CGRect(origin: bounds.origin, size: StepperRecord.size)
        ControlDrawing.fill(box, radius: 8, color: ControlDrawing.track, in: ctx)
        ctx.setFillColor(ControlDrawing.secondary.cgColor)
        ctx.fill(CGRect(x: box.midX - 0.5, y: box.minY + 8, width: 1, height: box.height - 16))
        for direction in [-1, 1] {
            let center = CGPoint(x: direction < 0 ? box.minX + box.width / 4 : box.maxX - box.width / 4, y: box.midY)
            let active = isEnabled && stepperRecord.range.canStep(direction: direction, wraps: wraps)
            ControlDrawing.sign(plus: direction > 0, at: center, size: 12, color: ControlDrawing.dimmed(UIColor.black, enabled: active), in: ctx)
        }
    }
}

/// A stepper's values, in an object of their own.
final class StepperRecord {
    /// QUIRK: a stepper is 94 by 32 points; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    static let size = CGSize(width: 94, height: 32)

    /// One key for a pair of states.
    static func pairKey(_ left: UIControl.State, _ right: UIControl.State) -> UInt {
        (left.rawValue & 0xFFFF_FFFF) | ((right.rawValue & 0xFFFF_FFFF) << 32)
    }

    var range = ValueRange<Double>(minimum: 0, maximum: 100, value: 0)
    var step: Double = 1
    var continuous = true
    var autorepeat = true
    /// Steps a held button, which the documentation has go on without times for it; these are ours: half a second before the
    /// second step, and a tenth between the next ones.
    static let repeatDelay = 0.5, repeatInterval = 0.1
    private var timer: Timer?

    /// Steps the stepper again and again after the first delay.
    func startRepeating(_ stepper: UIStepper) {
        stopRepeating()
        let timer = Timer(fire: Date(timeIntervalSinceNow: Self.repeatDelay), interval: Self.repeatInterval, repeats: true) { [weak stepper] timer in
            guard let stepper else { return timer.invalidate() }
            MainActor.assumeIsolated { stepper.stepAgain() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stopRepeating() {
        timer?.invalidate()
        timer = nil
    }

    var wraps = false
    var direction = 1
    var changed = false
    var backgrounds = StateValueTable<UIImage>(fallback: .none)
    var dividers = StateValueTable<UIImage>(fallback: .none)
    var increments = StateValueTable<UIImage>(fallback: .none)
    var decrements = StateValueTable<UIImage>(fallback: .none)
}
