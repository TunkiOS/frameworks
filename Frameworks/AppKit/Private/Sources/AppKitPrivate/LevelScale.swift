import Foundation

/// What a level reading calls for, by its warning and critical thresholds.
public enum LevelState: Equatable {
    /// Below both thresholds.
    case normal
    /// Past the warning threshold.
    case warning
    /// Past the critical threshold.
    case critical
}

/// The numbers behind a level indicator: its range, its thresholds and its tick marks.
public struct LevelScale: Equatable {
    /// The value at the empty end.
    public var minValue: Double
    /// The value at the full end.
    public var maxValue: Double
    /// The value from which the level is a warning.
    public var warningValue: Double
    /// The value from which the level is critical.
    public var criticalValue: Double
    /// How many tick marks there are.
    public var tickCount: Int

    /// Makes a scale; the system's indicator runs from 0 to 5 with no thresholds.
    public init(minValue: Double = 0, maxValue: Double = 5, warningValue: Double = 0, criticalValue: Double = 0, tickCount: Int = 0) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.warningValue = warningValue
        self.criticalValue = criticalValue
        self.tickCount = tickCount
    }

    /// The state of a value. Thresholds that rise (critical above warning) are reached from below; thresholds that fall are reached from above, as for a battery. Equal thresholds mean none.
    public func state(of value: Double) -> LevelState {
        if criticalValue > warningValue {
            return value >= criticalValue ? .critical : value >= warningValue ? .warning : .normal
        }
        if criticalValue < warningValue {
            return value <= criticalValue ? .critical : value <= warningValue ? .warning : .normal
        }
        return .normal
    }

    /// The value of a tick mark; they run evenly from the minimum to the maximum.
    public func tickValue(at index: Int) -> Double {
        guard tickCount > 1 else { return minValue }
        return minValue + (maxValue - minValue) * Double(index) / Double(tickCount - 1)
    }

    /// The number of cells a discrete indicator lights for a value, one per unit of its range.
    public func litCells(for value: Double) -> Int {
        let span = maxValue - minValue
        guard span > 0 else { return 0 }
        return Int(max(0, min(value - minValue, span)).rounded(.down))
    }
}
