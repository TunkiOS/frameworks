import CoreAudioPrivate
import Darwin

/// The host's clock: what mach_absolute_time counts.
enum HostClock {
    static let ratio: ClockRatio = {
        var base = mach_timebase_info_data_t()
        mach_timebase_info(&base)
        return ClockRatio(numerator: base.numer, denominator: base.denom)
    }()
    static var now: UInt64 { mach_absolute_time() }
}

@_cdecl("AudioGetCurrentHostTime") public func currentHostTime() -> UInt64 { HostClock.now }
@_cdecl("AudioGetHostClockFrequency") public func hostClockFrequency() -> Double { HostClock.ratio.frequency }
@_cdecl("AudioGetHostClockMinimumTimeDelta") public func hostClockMinimumTimeDelta() -> UInt32 { 1 }
@_cdecl("AudioConvertHostTimeToNanos") public func nanoseconds(hostTime: UInt64) -> UInt64 { HostClock.ratio.nanoseconds(ticks: hostTime) }
@_cdecl("AudioConvertNanosToHostTime") public func hostTime(nanoseconds: UInt64) -> UInt64 { HostClock.ratio.ticks(nanoseconds: nanoseconds) }
