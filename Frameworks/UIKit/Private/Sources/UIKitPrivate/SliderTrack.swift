import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The rules of a slider's track configuration, in fractions of the track from 0 (the minimum value)
/// to 1 (the maximum value): where evenly spread ticks go, the nearest tick a value moves to, and the
/// enabled part of the track.
///
/// Observed on Mac Catalyst 27.0: one tick sits in the middle, two or more run from end to end, and
/// only the top of the enabled part holds the value back.
public struct SliderTrack: Equatable, Sendable {
    /// Whether the value moves to the nearest tick.
    public var allowsTickValuesOnly: Bool
    /// The fraction the filled part of the track starts from.
    public var neutralValue: Float
    /// The lowest fraction the value is meant to reach.
    public var minimumEnabledValue: Float
    /// The highest fraction the value may reach.
    public var maximumEnabledValue: Float
    /// The ticks' positions, in order.
    public private(set) var tickPositions: [Float]

    /// Makes a track; the positions are put in order.
    public init(allowsTickValuesOnly: Bool = true, neutralValue: Float = 0,
                minimumEnabledValue: Float = 0, maximumEnabledValue: Float = 1, tickPositions: [Float]) {
        self.allowsTickValuesOnly = allowsTickValuesOnly
        self.neutralValue = neutralValue
        self.minimumEnabledValue = minimumEnabledValue
        self.maximumEnabledValue = maximumEnabledValue
        self.tickPositions = tickPositions.sorted()
    }

    /// The positions of `count` ticks spread evenly: none for no ticks, the middle for one, and both
    /// ends and the steps between for more.
    public static func evenPositions(count: Int) -> [Float] {
        guard count > 0 else { return [] }
        guard count > 1 else { return [0.5] }
        return (0..<count).map { Float($0) / Float(count - 1) }
    }

    /// The order ticks are kept in: by position, ties in the order given.
    public static func sortedIndices(of positions: [Float]) -> [Int] {
        positions.indices.sorted { positions[$0] < positions[$1] || (positions[$0] == positions[$1] && $0 < $1) }
    }

    /// Whether a range of enabled fractions can be set: its bottom is not above its top.
    public static func isValidRange(minimum: Float, maximum: Float) -> Bool { minimum <= maximum }

    /// The position of the tick nearest to a fraction, the lower one on a tie; nil with no ticks.
    public func nearestTick(to fraction: Float) -> Float? {
        tickPositions.min { abs($0 - fraction) < abs($1 - fraction) }
    }

    /// Where a fraction of the track ends up: at the nearest tick when only ticks are allowed, and no
    /// higher than the top of the enabled part.
    /// QUIRK: the bottom of the enabled part does not hold the value back; observed on Mac Catalyst
    /// 27.0, pinned by SliderTrackTests.fitting.
    public func fitted(_ fraction: Float) -> Float {
        var result = fraction
        if allowsTickValuesOnly, let tick = nearestTick(to: fraction) { result = tick }
        return min(result, maximumEnabledValue)
    }
}
