#if os(macOS)
import Foundation

// A level indicator is a control over a level indicator cell.

@objc @implementation
extension NSLevelIndicator {
    private var levelCell: NSLevelIndicatorCell? { cell as? NSLevelIndicatorCell }
    private var levelEditable = false

    /// The look.
    @objc var levelIndicatorStyle: NSLevelIndicator.Style {
        get { levelCell?.levelIndicatorStyle ?? .discreteCapacity }
        set { levelCell?.levelIndicatorStyle = newValue; needsDisplay = true }
    }
    /// Whether the user can set the level.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { levelEditable }
        set { levelEditable = newValue }
    }
    /// The empty end's value.
    @objc var minValue: Double {
        get { levelCell?.minValue ?? 0 }
        set { levelCell?.minValue = newValue; needsDisplay = true }
    }
    /// The full end's value.
    @objc var maxValue: Double {
        get { levelCell?.maxValue ?? 5 }
        set { levelCell?.maxValue = newValue; needsDisplay = true }
    }
    /// The value from which the level is a warning.
    @objc var warningValue: Double {
        get { levelCell?.warningValue ?? 0 }
        set { levelCell?.warningValue = newValue; needsDisplay = true }
    }
    /// The value from which the level is critical.
    @objc var criticalValue: Double {
        get { levelCell?.criticalValue ?? 0 }
        set { levelCell?.criticalValue = newValue; needsDisplay = true }
    }
    /// The side the tick marks are on.
    @objc var tickMarkPosition: NSSlider.TickMarkPosition {
        get { levelCell?.tickMarkPosition ?? .below }
        set { levelCell?.tickMarkPosition = newValue; needsDisplay = true }
    }
    /// The number of tick marks.
    @objc var numberOfTickMarks: Int {
        get { levelCell?.numberOfTickMarks ?? 0 }
        set { levelCell?.numberOfTickMarks = newValue; needsDisplay = true }
    }
    /// The number of major tick marks.
    @objc var numberOfMajorTickMarks: Int {
        get { levelCell?.numberOfMajorTickMarks ?? 0 }
        set { levelCell?.numberOfMajorTickMarks = newValue; needsDisplay = true }
    }
    /// The value of a tick mark.
    @objc(tickMarkValueAtIndex:) func tickMarkValue(at index: Int) -> Double { levelCell?.tickMarkValue(at: index) ?? 0 }
    /// The rectangle of a tick mark.
    @objc(rectOfTickMarkAtIndex:) func rectOfTickMark(at index: Int) -> NSRect { levelCell?.rectOfTickMark(at: index) ?? .zero }
}
#endif
