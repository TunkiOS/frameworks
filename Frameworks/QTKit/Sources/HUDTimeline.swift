// A movie's timeline, drawn over it. No header declares it: its methods and what they do were
// observed in the system's framework, on macOS 27.0.1.
import AppKit
import QTKitPrivate

/// The timeline's cell: a slider whose value is in seconds.
///
/// QUIRK: a time can be set and moves the knob, but every method that returns one returns a
/// time of zero in a scale of zero, `timeRange` too. The value in seconds is right. The
/// delegate is never asked. Observed on macOS 27.0.1; pinned by `checkTimeline` in
/// `Tests/Undeclared.m`.
@objc(QTHUDTimelineCell)
public class QTHUDTimelineCell: QTHUDSliderCell {
    // A copy of a cell has the same bits, so it needs retaining by hand.
    private final var ranges: Unmanaged<NSArray>?
    private final unowned(unsafe) var asked: AnyObject?

    private static let noTime = QTTime(timeValue: 0, timeScale: 0, flags: 0)

    override var track: ControlTrack { .timeline }
    override var height: Double { ControlTrack.timelineHeight }
    /// The arrow keys move by a second.
    override var keyStep: Double { 1 }

    deinit { ranges?.release() }

    public override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone)
        _ = (copy as? QTHUDTimelineCell)?.ranges?.retain()
        return copy
    }

    private static func seconds(_ time: QTTime) -> Double {
        time.timeScale == 0 || time.flags & 1 != 0 ? .nan : Double(time.timeValue) / Double(time.timeScale)
    }

    /// Where the timeline starts, and how long it is.
    @objc public dynamic var timeRange: QTTimeRange {
        get { QTTimeRange(time: Self.noTime, duration: Self.noTime) }
        set {
            let start = Self.seconds(newValue.time), length = Self.seconds(newValue.duration)
            guard start.isFinite, length.isFinite else { return }
            change {
                $0.setMinimum(start)
                $0.setMaximum(start + length)
            }
        }
    }

    /// The knob's time. An indefinite one is the end.
    @objc(QTTimeValue) public dynamic var timeValue: QTTime {
        get { Self.noTime }
        set { doubleValue = Self.seconds(newValue) }
    }

    public override var objectValue: Any? {
        get { super.objectValue }
        set {
            if let time = newValue as? NSValue, !(newValue is NSNumber) { timeValue = time.qtTime() } else { super.objectValue = newValue }
        }
    }

    /// Takes the time of another timeline, or the seconds of another control.
    @objc(takeQTTimeValueFrom:)
    public func takeTimeValue(from sender: Any?) { doubleValue = (sender as AnyObject).doubleValue ?? 0 }

    /// Values of time ranges that are shown lighter.
    @objc public dynamic var highlightedTimeRanges: NSArray? {
        get { ranges?.takeUnretainedValue() }
        set {
            let old = ranges
            ranges = (newValue?.copy() as? NSArray).map(Unmanaged.passRetained)
            old?.release()
            controlView?.needsDisplay = true
        }
    }

    override var highlights: [NSNumber] {
        (highlightedTimeRanges as? [NSValue] ?? []).flatMap { value -> [NSNumber] in
            let range = value.qtTimeRangeValue(), length = Self.seconds(range.duration)
            let start = scale.fraction(of: Self.seconds(range.time)), part = scale.fraction(of: scale.minimum + length)
            return start.isFinite && part.isFinite ? [NSNumber(value: start), NSNumber(value: part)] : []
        }
    }

    /// Kept, and never asked for anything.
    @objc public var delegate: AnyObject? {
        get { asked }
        set { asked = newValue }
    }

    /// The middle of the knob for a time.
    @objc(pointAtTime:withFrame:inView:)
    public func point(at time: QTTime, withFrame frame: NSRect, in view: NSView?) -> NSPoint {
        point(atValue: Self.seconds(time), withFrame: frame, in: view)
    }

    /// Always a time of zero. `value(at:withFrame:in:)` has the seconds.
    @objc(timeAtPoint:withFrame:inView:)
    public func time(at point: NSPoint, withFrame frame: NSRect, in view: NSView?) -> QTTime { Self.noTime }

    public override var exposedBindings: [NSBindingName] {
        bindings(super.exposedBindings, and: ["minValue", "maxValue", "timeRange", "highlightedTimeRanges"])
    }
}

/// The timeline of a movie, drawn over it.
@objc(QTHUDTimeline)
public class QTHUDTimeline: QTHUDSlider {
    public override class var cellClass: AnyClass? {
        get { QTHUDTimelineCell.self }
        set {}
    }

    private var timeline: QTHUDTimelineCell? { cell as? QTHUDTimelineCell }
    private weak var asked: AnyObject?

    /// Where the timeline starts, and how long it is.
    @objc public dynamic var timeRange: QTTimeRange {
        get { timeline?.timeRange ?? QTTimeRange() }
        set { timeline?.timeRange = newValue }
    }

    /// The knob's time.
    @objc(QTTimeValue) public dynamic var timeValue: QTTime {
        get { timeline?.timeValue ?? QTTime() }
        set { timeline?.timeValue = newValue }
    }

    /// Takes the time of another timeline, or the seconds of another control.
    @objc(takeQTTimeValueFrom:)
    public func takeTimeValue(from sender: Any?) { timeline?.takeTimeValue(from: sender) }

    /// Values of time ranges that are shown lighter.
    @objc public dynamic var highlightedTimeRanges: NSArray? {
        get { timeline?.highlightedTimeRanges }
        set { timeline?.highlightedTimeRanges = newValue }
    }

    /// Kept, and never asked for anything. The cell has a delegate of its own.
    @objc public var delegate: AnyObject? {
        get { asked }
        set { asked = newValue }
    }

    public override var exposedBindings: [NSBindingName] {
        bindings(super.exposedBindings, and: ["minValue", "maxValue", "timeRange", "highlightedTimeRanges"])
    }
}
