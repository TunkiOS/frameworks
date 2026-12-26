import CarbonCorePrivate
import Darwin

// The clocks of DriverServices.h, OSUtils.h and Timer.h. An AbsoluteTime, as the UnsignedWide it is, travels as one 64-bit
// number, and so do Nanoseconds.

let clockRate: ClockRate = {
    var info = mach_timebase_info_data_t()
    mach_timebase_info(&info)
    return ClockRate(numerator: UInt64(info.numer), denominator: UInt64(info.denom))
}()

/// Nanoseconds since the machine started, not counting sleep.
func uptimeNanoseconds() -> UInt64 { clockRate.nanoseconds(ticks: mach_absolute_time()) }

/// The time since the machine started.
@_cdecl("UpTime")
public func upTime() -> UInt64 { mach_absolute_time() }

/// A time as nanoseconds.
@_cdecl("AbsoluteToNanoseconds")
public func absoluteToNanoseconds(_ time: UInt64) -> UInt64 { clockRate.nanoseconds(ticks: time) }

/// A time as a duration.
@_cdecl("AbsoluteToDuration")
public func absoluteToDuration(_ time: UInt64) -> Int32 { DurationMath.duration(nanoseconds: clockRate.nanoseconds(ticks: time)) }

/// Nanoseconds as a time.
@_cdecl("NanosecondsToAbsolute")
public func nanosecondsToAbsolute(_ nanoseconds: UInt64) -> UInt64 { clockRate.ticks(nanoseconds: nanoseconds) }

/// A duration as a time.
@_cdecl("DurationToAbsolute")
public func durationToAbsolute(_ duration: Int32) -> UInt64 { clockRate.ticks(nanoseconds: DurationMath.nanoseconds(duration)) }

/// The sum of two times.
@_cdecl("AddAbsoluteToAbsolute")
public func addAbsoluteToAbsolute(_ a: UInt64, _ b: UInt64) -> UInt64 { a &+ b }

/// The difference of two times, or 0 where the second is the later one.
@_cdecl("SubAbsoluteFromAbsolute")
public func subAbsoluteFromAbsolute(_ a: UInt64, _ b: UInt64) -> UInt64 { DurationMath.subtract(a, b) }

/// A time some nanoseconds later.
@_cdecl("AddNanosecondsToAbsolute")
public func addNanosecondsToAbsolute(_ nanoseconds: UInt64, _ time: UInt64) -> UInt64 { time &+ clockRate.ticks(nanoseconds: nanoseconds) }

/// A time some nanoseconds earlier, or 0.
@_cdecl("SubNanosecondsFromAbsolute")
public func subNanosecondsFromAbsolute(_ nanoseconds: UInt64, _ time: UInt64) -> UInt64 {
    DurationMath.subtract(time, clockRate.ticks(nanoseconds: nanoseconds))
}

/// A time later by a duration.
@_cdecl("AddDurationToAbsolute")
public func addDurationToAbsolute(_ duration: Int32, _ time: UInt64) -> UInt64 { time &+ durationToAbsolute(duration) }

/// A time earlier by a duration, or 0.
@_cdecl("SubDurationFromAbsolute")
public func subDurationFromAbsolute(_ duration: Int32, _ time: UInt64) -> UInt64 { DurationMath.subtract(time, durationToAbsolute(duration)) }

/// The nanoseconds from the second time to the first, or 0.
@_cdecl("AbsoluteDeltaToNanoseconds")
public func absoluteDeltaToNanoseconds(_ a: UInt64, _ b: UInt64) -> UInt64 { clockRate.nanoseconds(ticks: DurationMath.subtract(a, b)) }

/// The duration from the second time to the first, or 0.
@_cdecl("AbsoluteDeltaToDuration")
public func absoluteDeltaToDuration(_ a: UInt64, _ b: UInt64) -> Int32 { absoluteToDuration(DurationMath.subtract(a, b)) }

/// A duration as nanoseconds.
@_cdecl("DurationToNanoseconds")
public func durationToNanoseconds(_ duration: Int32) -> UInt64 { DurationMath.nanoseconds(duration) }

/// Nanoseconds as a duration.
@_cdecl("NanosecondsToDuration")
public func nanosecondsToDuration(_ nanoseconds: UInt64) -> Int32 { DurationMath.duration(nanoseconds: nanoseconds) }

/// Sixtieths of a second since the machine started.
@_cdecl("TickCount")
public func tickCount() -> UInt32 { UInt32(truncatingIfNeeded: uptimeNanoseconds() / 1000 * 60 / 1_000_000) }

/// Microseconds since the machine started.
@_cdecl("Microseconds")
public func microseconds(_ count: UnsafeMutablePointer<UInt64>) { count.pointee = uptimeNanoseconds() / 1000 }

/// Waits for some sixtieths of a second, and tells the tick count after them.
@_cdecl("Delay")
public func delay(_ ticks: UInt, _ final: UnsafeMutablePointer<UInt>?) {
    let nanoseconds = UInt64(ticks).multipliedReportingOverflow(by: 1_000_000_000)
    waitUntil(mach_absolute_time() &+ clockRate.ticks(nanoseconds: nanoseconds.overflow ? .max / 2 : nanoseconds.partialValue / 60))
    final?.pointee = UInt(tickCount())
}

/// Waits for a time to come, however often something interrupts.
func waitUntil(_ time: UInt64) {
    while mach_absolute_time() < time, mach_wait_until(time) != KERN_SUCCESS {}
}
