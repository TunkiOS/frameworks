import Foundation

/// The numbers behind a slider: a range of values, evenly spaced tick marks,
/// and where the knob and the tick marks sit along a track.
public struct SliderScale: Equatable {
    /// The lowest value, at the track's start.
    public var minValue: Double
    /// The highest value, at the track's end.
    public var maxValue: Double
    /// How many tick marks are spread over the range; zero for none.
    public var tickCount: Int
    /// Whether values snap to the nearest tick mark.
    public var snapsToTicks: Bool

    /// Makes a scale over the range with no tick marks.
    public init(minValue: Double = 0, maxValue: Double = 1, tickCount: Int = 0, snapsToTicks: Bool = false) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.tickCount = tickCount
        self.snapsToTicks = snapsToTicks
    }

    /// The value brought into the range: the maximum caps it after the minimum lifts it, so a reversed range answers its maximum.
    /// QUIRK: with a minimum above the maximum a slider's value is the maximum; observed on macOS 27.0.1 through NSSlider.doubleValue, pinned by ValueControlTests.
    public func clamped(_ value: Double) -> Double {
        min(max(value.isNaN ? minValue : value, minValue), maxValue)
    }

    /// The value a control keeps for a number: in the range and, when the scale snaps, on a tick mark.
    public func stored(_ value: Double) -> Double {
        let inRange = clamped(value)
        return snapsToTicks && tickCount > 0 ? closestTickValue(to: inRange) : inRange
    }

    /// The value of a tick mark; the ticks run from the minimum to the maximum.
    public func tickValue(at index: Int) -> Double {
        guard tickCount > 1 else { return minValue }
        return minValue + (maxValue - minValue) * Double(index) / Double(tickCount - 1)
    }

    /// The tick mark value nearest a value, or the value when there are no tick marks.
    public func closestTickValue(to value: Double) -> Double {
        guard tickCount > 0 else { return value }
        var best = tickValue(at: 0)
        for index in 1..<max(tickCount, 1) {
            let candidate = tickValue(at: index)
            if abs(candidate - value) < abs(best - value) { best = candidate }
        }
        return best
    }

    /// How far along the range a value is, from 0 to 1.
    public func fraction(of value: Double) -> Double {
        let span = maxValue - minValue
        return span == 0 ? 0 : min(max((value - minValue) / span, 0), 1)
    }

    /// The value at a fraction of the range, snapped to a tick mark if the scale does.
    public func value(atFraction fraction: Double) -> Double {
        stored(minValue + (maxValue - minValue) * min(max(fraction, 0), 1))
    }

    /// The value one key step up (direction 1) or down (-1) from a value: by the alternate increment when there is one, else a twentieth of the range; on a scale that snaps, to the next tick mark that way; a circular slider wraps around its range, a linear one stops at the ends.
    /// QUIRK: moveRight: on a 0 to 50 slider at 10 gives 12.5, with an alternate increment of 7 gives 17, with six tick marks and tick values only gives 20; a circular 0 to 100 slider at 99 gives 4; observed on macOS 27.0.1 through NSSlider, pinned by ValueControlTests.
    public func keyStep(from value: Double, direction: Int, altIncrement: Double, circular: Bool) -> Double {
        if snapsToTicks && tickCount > 1 {
            let ticks = (0..<tickCount).map { tickValue(at: $0) }
            let next = direction > 0 ? ticks.first { $0 > value + 1e-9 } : ticks.last { $0 < value - 1e-9 }
            return next ?? (direction > 0 ? maxValue : minValue)
        }
        let step = altIncrement > 0 ? altIncrement : (maxValue - minValue) / 20
        let moved = value + step * Double(direction)
        guard circular, maxValue > minValue else { return clamped(moved) }
        let span = maxValue - minValue
        var wrapped = (moved - minValue).truncatingRemainder(dividingBy: span)
        if wrapped < 0 { wrapped += span }
        return minValue + wrapped
    }
}

/// A rectangle in the slider's area, in plain numbers.
public struct SliderRect: Equatable {
    /// The left edge.
    public var x: Double
    /// The top edge in a flipped area, the bottom otherwise.
    public var y: Double
    /// The width.
    public var width: Double
    /// The height.
    public var height: Double

    /// Makes a rectangle.
    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// Whether a point is inside, edges at the low sides included.
    public func contains(x px: Double, y py: Double) -> Bool {
        px >= x && px < x + width && py >= y && py < y + height
    }
}

/// Where the parts of a slider lie in a rectangle the size of its track area.
public struct SliderLayout: Equatable {
    /// The area the slider is drawn in.
    public var bounds: SliderRect
    /// Whether the slider runs up and down.
    public var isVertical: Bool
    /// The knob's length along the track.
    public var knobThickness: Double
    /// Whether y grows downward in the area.
    public var isFlipped: Bool

    /// Makes a layout.
    public init(bounds: SliderRect, isVertical: Bool, knobThickness: Double = 20, isFlipped: Bool = true) {
        self.bounds = bounds
        self.isVertical = isVertical
        self.knobThickness = knobThickness
        self.isFlipped = isFlipped
    }

    /// The knob's breadth across the track.
    public static let knobBreadth: Double = 16
    /// The track's breadth.
    public static let barBreadth: Double = 6
    /// The side of a tick mark's square.
    public static let tickSide: Double = 2

    private var length: Double { isVertical ? bounds.height : bounds.width }
    private var breadth: Double { isVertical ? bounds.width : bounds.height }

    /// Builds a rectangle from a position along the track and one across it.
    private func rect(along: Double, alongSize: Double, across: Double, acrossSize: Double) -> SliderRect {
        isVertical
            ? SliderRect(x: bounds.x + across, y: bounds.y + along, width: acrossSize, height: alongSize)
            : SliderRect(x: bounds.x + along, y: bounds.y + across, width: alongSize, height: acrossSize)
    }

    /// The position along the track measured from the minimum's end: a vertical track has its minimum at the bottom.
    private func along(_ distance: Double, size: Double) -> Double {
        isVertical && isFlipped ? length - size - distance : distance
    }

    /// The knob's rectangle for a fraction of the range.
    /// QUIRK: the knob is 20 long and 16 across, centered across a 21 point track area, and moves over the length less its own; observed on macOS 27.0.1 through NSSliderCell.knobRect(flipped:), pinned by ValueControlTests.
    public func knobRect(atFraction fraction: Double) -> SliderRect {
        let distance = max(length - knobThickness, 0) * fraction
        return rect(along: along(distance, size: knobThickness), alongSize: knobThickness,
                    across: (breadth - Self.knobBreadth) / 2, acrossSize: Self.knobBreadth)
    }

    /// The rectangle of the track bar, the full length and centered across.
    public var barRect: SliderRect {
        rect(along: 0, alongSize: length, across: (breadth - Self.barBreadth) / 2, acrossSize: Self.barBreadth)
    }

    /// The rectangle of the tick mark at a fraction of the range: a square centered on the fraction of the full length and on the track.
    public func tickRect(atFraction fraction: Double) -> SliderRect {
        let center = length * fraction
        return rect(along: along(center - Self.tickSide / 2, size: Self.tickSide), alongSize: Self.tickSide,
                    across: (breadth - Self.tickSide) / 2, acrossSize: Self.tickSide)
    }

    /// The fraction of the range of the knob that is dragged to a point.
    public func fraction(at x: Double, y: Double) -> Double {
        let travel = max(length - knobThickness, 0)
        guard travel > 0 else { return 0 }
        var distance = (isVertical ? y - bounds.y : x - bounds.x) - knobThickness / 2
        if isVertical && isFlipped { distance = travel - distance }
        return min(max(distance / travel, 0), 1)
    }
}
