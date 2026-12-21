#if os(macOS)
import AppKitPrivate
import Foundation

// A stepper's cell: a number in a range that moves by a step.

@objc @implementation
extension NSStepperCell {
    private var stepperLow = 0.0
    private var stepperHigh = 59.0
    private var stepperStep = 1.0
    private var stepperWraps = true
    /// The numbers behind the cell, gathered.
    @nonobjc private final var stepperScale: StepperScale {
        get { StepperScale(minValue: stepperLow, maxValue: stepperHigh, increment: stepperStep, wraps: stepperWraps) }
        set { stepperLow = newValue.minValue; stepperHigh = newValue.maxValue; stepperStep = newValue.increment; stepperWraps = newValue.wraps }
    }
    private var stepperAutorepeat = true

    /// Makes a stepper cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUpStepper()
    }

    /// Makes a stepper cell.
    @objc override init() {
        super.init()
        setUpStepper()
    }

    /// Makes a stepper cell; the text is not shown.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUpStepper()
    }

    /// Makes a stepper cell; the image is not shown.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUpStepper()
    }

    /// QUIRK: a new stepper cell holds the number 0, is continuous, and sends its action on a press (and on the periodic events of a held button); observed on macOS 27.0.1, pinned by ValueControlTests.
    private func setUpStepper() {
        objectValue = NSNumber(value: 0.0)
        isContinuous = true
        _ = sendAction(on: [.leftMouseDown, .periodic])
    }

    /// The value is a number inside the range.
    @objc public override var objectValue: Any? {
        get { super.objectValue }
        set {
            let number: Double
            switch newValue {
            case let value as NSNumber: number = value.doubleValue
            case let text as String: number = (text as NSString).doubleValue
            default: number = 0
            }
            super.objectValue = NSNumber(value: stepperScale.clamped(number))
        }
    }

    /// Text is read as a number.
    @objc public override var stringValue: String {
        get { super.stringValue }
        set { objectValue = newValue }
    }

    /// The lowest value.
    @objc var minValue: Double {
        get { stepperScale.minValue }
        set { stepperScale.minValue = newValue }
    }
    /// The highest value.
    @objc var maxValue: Double {
        get { stepperScale.maxValue }
        set { stepperScale.maxValue = newValue }
    }
    /// The step.
    @objc var increment: Double {
        get { stepperScale.increment }
        set { stepperScale.increment = newValue }
    }
    /// Whether stepping past an end goes on from the other.
    @objc var valueWraps: Bool {
        get { stepperScale.wraps }
        set { stepperScale.wraps = newValue }
    }
    /// Whether a held button repeats.
    @objc var autorepeat: Bool {
        get { stepperAutorepeat }
        set { stepperAutorepeat = newValue }
    }

    /// A stepper is followed with the mouse.
    @objc public override var _compatTracksMouse: Bool { true }

    /// Steps the value up when the press is in the upper half of the control view, down in the lower half.
    @objc public override func startTracking(at startPoint: NSPoint, in controlView: NSView) -> Bool {
        let height = controlView.bounds.height
        let inUpperHalf = controlView.isFlipped ? startPoint.y < height / 2 : startPoint.y >= height / 2
        objectValue = NSNumber(value: stepperScale.stepped(doubleValue, direction: inUpperHalf ? 1 : -1))
        return true
    }
}
#endif
