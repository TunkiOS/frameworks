// The clocks of OSUtils.h and Timer.h in the 32-bit CarbonCore off Apple
// platforms, over Graphite's SystemClock, and the arithmetic of durations that
// Clocks.c calls.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation
import GraphiteCore

/// Nanoseconds as a duration, for Clocks.c.
@c(CarbonCoreDurationOfNanoseconds)
public func durationOfNanoseconds(_ nanoseconds: UInt64) -> Int32 { DurationMath.duration(nanoseconds: nanoseconds) }

/// A duration as nanoseconds, for Clocks.c.
@c(CarbonCoreNanosecondsOfDuration)
public func nanosecondsOfDuration(_ duration: Int32) -> UInt64 { DurationMath.nanoseconds(duration) }

/// Sixtieths of a second since the machine started.
@c(TickCount)
public func tickCount() -> UInt32 { SystemClock.ticks }

/// Microseconds since the machine started.
@c(Microseconds)
public func microseconds(_ count: UnsafeMutableRawPointer?) { count?.storeBytes(of: SystemClock.microseconds, as: UInt64.self) }

/// Waits for some sixtieths of a second, and tells the tick count after them.
@c(Delay)
public func delay(_ ticks: UInt, _ final: UnsafeMutablePointer<UInt>?) {
    let end = SystemClock.nanoseconds + UInt64(ticks) * 1_000_000_000 / 60
    while case let now = SystemClock.nanoseconds, now < end {
        Thread.sleep(forTimeInterval: Double(end - now) / 1_000_000_000)
    }
    final?.pointee = UInt(SystemClock.ticks)
}
#endif
