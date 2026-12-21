import Darwin
import Foundation
import QuartzCorePrivate

/// Seconds on the machine's uptime clock.
@c @implementation
public func CACurrentMediaTime() -> CFTimeInterval {
    var timebase = mach_timebase_info_data_t()
    mach_timebase_info(&timebase)
    return Double(mach_absolute_time()) * Double(timebase.numer) / Double(timebase.denom) / 1e9
}

/// Whether two ranges have the same three rates.
@c @implementation
public func CAFrameRateRangeIsEqualToRange(_ range: CAFrameRateRange, _ other: CAFrameRateRange) -> Bool {
    range.minimum == other.minimum && range.maximum == other.maximum && range.__preferred == other.__preferred
}

/// Makes a range with the three requested frame rates.
@c @implementation
public func CAFrameRateRangeMake(_ minimum: Float, _ maximum: Float, _ preferred: Float) -> CAFrameRateRange {
    CAFrameRateRange(minimum: minimum, maximum: maximum, __preferred: preferred)
}
