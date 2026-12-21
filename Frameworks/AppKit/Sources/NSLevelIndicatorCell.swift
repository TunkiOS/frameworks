#if os(macOS)
import AppKitPrivate
import Foundation

// A level indicator's cell: a value and the range, thresholds and tick marks
// that give it meaning.

@objc @implementation
extension NSLevelIndicatorCell {
    private var levelLow = 0.0
    private var levelHigh = 5.0
    private var levelWarning = 0.0
    private var levelCritical = 0.0
    private var levelTicks = 0
    /// The numbers behind the cell, gathered.
    @nonobjc private final var levelScale: LevelScale {
        get { LevelScale(minValue: levelLow, maxValue: levelHigh, warningValue: levelWarning, criticalValue: levelCritical, tickCount: levelTicks) }
        set { levelLow = newValue.minValue; levelHigh = newValue.maxValue; levelWarning = newValue.warningValue; levelCritical = newValue.criticalValue; levelTicks = newValue.tickCount }
    }
    private var levelStyle = NSLevelIndicator.Style.discreteCapacity
    private var levelTickPosition = NSSlider.TickMarkPosition.below
    private var levelMajorTicks = 0

    /// Makes a level indicator cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUpLevel(.discreteCapacity)
    }

    /// Makes a cell of the style.
    @objc(initWithLevelIndicatorStyle:) init(levelIndicatorStyle style: NSLevelIndicator.Style) {
        super.init()
        setUpLevel(style)
    }

    /// Makes a cell of the default style.
    @objc override init() {
        super.init()
        setUpLevel(.discreteCapacity)
    }

    /// Makes a cell; the text is not shown.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUpLevel(.discreteCapacity)
    }

    /// Makes a cell; the image is not shown.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUpLevel(.discreteCapacity)
    }

    /// QUIRK: a new level indicator cell is discrete capacity, holds the number 0, ranges from 0 to 5, and is not continuous; observed on macOS 27.0.1, pinned by ValueControlTests.
    private func setUpLevel(_ style: NSLevelIndicator.Style) {
        levelStyle = style
        objectValue = NSNumber(value: 0.0)
        type = .nullCellType
    }

    /// The look.
    @objc var levelIndicatorStyle: NSLevelIndicator.Style {
        get { levelStyle }
        set { levelStyle = newValue }
    }
    /// The empty end's value.
    @objc var minValue: Double {
        get { levelScale.minValue }
        set { levelScale.minValue = newValue }
    }
    /// The full end's value.
    @objc var maxValue: Double {
        get { levelScale.maxValue }
        set { levelScale.maxValue = newValue }
    }
    /// The value from which the level is a warning.
    @objc var warningValue: Double {
        get { levelScale.warningValue }
        set { levelScale.warningValue = newValue }
    }
    /// The value from which the level is critical.
    @objc var criticalValue: Double {
        get { levelScale.criticalValue }
        set { levelScale.criticalValue = newValue }
    }
    /// The side the tick marks are on.
    @objc var tickMarkPosition: NSSlider.TickMarkPosition {
        get { levelTickPosition }
        set { levelTickPosition = newValue }
    }
    /// The number of tick marks.
    @objc var numberOfTickMarks: Int {
        get { levelScale.tickCount }
        set { levelScale.tickCount = max(newValue, 0) }
    }
    /// The number of major tick marks.
    @objc var numberOfMajorTickMarks: Int {
        get { levelMajorTicks }
        set { levelMajorTicks = max(newValue, 0) }
    }
    /// The value of a tick mark.
    @objc(tickMarkValueAtIndex:) func tickMarkValue(at index: Int) -> Double { levelScale.tickValue(at: index) }
    /// Nothing is laid out here, so a tick mark has no rectangle.
    @objc(rectOfTickMarkAtIndex:) func rectOfTickMark(at index: Int) -> NSRect { .zero }
}
#endif
