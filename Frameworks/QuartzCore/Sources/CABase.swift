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
