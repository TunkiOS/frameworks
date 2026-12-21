#if os(macOS)
import Foundation

// A stepper is a control over a stepper cell; a press steps the value and
// sends the action.

@objc @implementation
extension NSStepper {
    private var stepperCell: NSStepperCell? { cell as? NSStepperCell }

    /// The lowest value.
    @objc var minValue: Double {
        get { stepperCell?.minValue ?? 0 }
        set { stepperCell?.minValue = newValue }
    }
    /// The highest value.
    @objc var maxValue: Double {
        get { stepperCell?.maxValue ?? 59 }
        set { stepperCell?.maxValue = newValue }
    }
    /// The step.
    @objc var increment: Double {
        get { stepperCell?.increment ?? 1 }
        set { stepperCell?.increment = newValue }
    }
    /// Whether stepping past an end goes on from the other.
    @objc var valueWraps: Bool {
        get { stepperCell?.valueWraps ?? true }
        set { stepperCell?.valueWraps = newValue }
    }
    /// Whether a held button repeats.
    @objc var autorepeat: Bool {
        get { stepperCell?.autorepeat ?? true }
        set { stepperCell?.autorepeat = newValue }
    }

    /// Dragging does not step again.
    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {}
}
#endif
