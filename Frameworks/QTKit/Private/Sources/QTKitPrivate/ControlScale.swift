/// The value of a slider or a timeline and the numbers it is between.
public struct ControlScale: Equatable, Sendable {
    public private(set) var minimum = 0.0, maximum = 0.0, value = 0.0

    public init() {}

    /// Sets everything at once.
    public init(value: Double, minimum: Double, maximum: Double) {
        (self.minimum, self.maximum) = (minimum, maximum)
        set(value)
    }

    /// Sets the value, or the end it is beyond. The lower end wins when the ends are the
    /// wrong way around, and what isn't a number is the upper end.
    public mutating func set(_ new: Double) { value = limited(new) }

    /// Moves the lower end. The value goes with it, and doesn't come back later.
    public mutating func setMinimum(_ new: Double) {
        minimum = new
        set(value)
    }

    /// Moves the upper end, in the same way.
    public mutating func setMaximum(_ new: Double) {
        maximum = new
        set(value)
    }

    public func limited(_ value: Double) -> Double {
        let below = value.isNaN || value > maximum ? maximum : value
        return below < minimum ? minimum : below
    }

    /// How far along the scale a value is, from 0 to 1.
    public func fraction(of value: Double) -> Double {
        maximum > minimum ? (value - minimum) / (maximum - minimum) : 0
    }

    /// How far an arrow key moves a slider: an eleventh of the scale.
    public var keyStep: Double { (maximum - minimum) / 11 }
}

/// Where the parts of a horizontal slider are in its frame.
public struct ControlTrack: Equatable, Sendable {
    /// The knob's width and height.
    public let knobSize: Double
    private let knobRise: Double, clickRise: Double, clickHeight: Double
    /// Whether the knob stays on the track when its value is beyond the ends.
    private let keepsKnobInside: Bool

    public static let slider = ControlTrack(knobSize: 10, knobRise: 2, clickRise: 4, clickHeight: 6, keepsKnobInside: false)
    public static let timeline = ControlTrack(knobSize: 8, knobRise: 3, clickRise: 2, clickHeight: 10, keepsKnobInside: true)

    /// The height of a control with this track.
    public static let sliderHeight = 10.0, timelineHeight = 13.0

    /// How far the middle of the knob can go.
    private func travel(in frame: MovieRect) -> Double { frame.width - knobSize }

    /// The middle of the knob for a value, which may be off the track.
    public func point(at value: Double, on scale: ControlScale, in frame: MovieRect) -> (x: Double, y: Double) {
        (frame.x + knobSize / 2 + scale.fraction(of: value) * travel(in: frame), frame.y + 7)
    }

    public func knob(at value: Double, on scale: ControlScale, in frame: MovieRect) -> MovieRect {
        var x = point(at: value, on: scale, in: frame).x - knobSize / 2
        if keepsKnobInside { x = max(min(x, frame.x + travel(in: frame)), frame.x) }
        return MovieRect(x: x, y: frame.y + knobRise, width: knobSize, height: knobSize)
    }

    /// The part of the frame that values are along.
    public func clickArea(in frame: MovieRect) -> MovieRect {
        MovieRect(x: frame.x + knobSize / 2, y: frame.y + clickRise, width: travel(in: frame), height: clickHeight)
    }

    /// The value at a place, not limited to the scale.
    public func value(atX x: Double, on scale: ControlScale, in frame: MovieRect) -> Double {
        scale.minimum + (x - frame.x - knobSize / 2) / travel(in: frame) * (scale.maximum - scale.minimum)
    }
}
