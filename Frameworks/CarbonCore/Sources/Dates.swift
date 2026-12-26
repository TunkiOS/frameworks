import CoreFoundation
import CarbonCorePrivate

// DateTimeUtils.h: seconds since the start of 1904, in the local time zone or in UTC, and Core Foundation's seconds since
// the start of 2001 in UTC.

private let parameterError: Int32 = -50

/// How far the local time zone is ahead of UTC at a time.
private func offset(at time: CFAbsoluteTime) -> Double {
    let zone = CFTimeZoneCopyDefault()
    return CFTimeZoneGetSecondsFromGMT(zone, time)
}

private func local(_ time: CFAbsoluteTime) -> Int64 { DateSeconds.whole(time + offset(at: time)) }

private func absolute(_ seconds: Int64) -> CFAbsoluteTime {
    let time = DateSeconds.time(seconds)
    // The offset is the one that holds at the time itself, which is known only once the offset is.
    let first = time - offset(at: time)
    return time - offset(at: first)
}

/// A UTC date, with a fraction of a second, as Core Foundation's time.
@_cdecl("UCConvertUTCDateTimeToCFAbsoluteTime")
public func convertUTCDateTime(_ date: UnsafeRawPointer?, _ time: UnsafeMutablePointer<CFAbsoluteTime>?) -> Int32 {
    guard let date, let time else { return parameterError }
    time.pointee = DateSeconds.time(UTCSeconds(high: date.loadUnaligned(as: UInt16.self), low: date.loadUnaligned(fromByteOffset: 2, as: UInt32.self),
                                               fraction: date.loadUnaligned(fromByteOffset: 6, as: UInt16.self)))
    return 0
}

/// Local seconds since 1904 as Core Foundation's time.
@_cdecl("UCConvertSecondsToCFAbsoluteTime")
public func convertSeconds(_ seconds: UInt32, _ time: UnsafeMutablePointer<CFAbsoluteTime>?) -> Int32 { convertLongDateTime(Int64(seconds), time) }

/// Local seconds since 1904, or before, as Core Foundation's time.
@_cdecl("UCConvertLongDateTimeToCFAbsoluteTime")
public func convertLongDateTime(_ seconds: Int64, _ time: UnsafeMutablePointer<CFAbsoluteTime>?) -> Int32 {
    guard let time else { return parameterError }
    time.pointee = absolute(seconds)
    return 0
}

/// Core Foundation's time as a UTC date.
@_cdecl("UCConvertCFAbsoluteTimeToUTCDateTime")
public func convertToUTCDateTime(_ time: CFAbsoluteTime, _ date: UnsafeMutableRawPointer?) -> Int32 {
    guard let date else { return parameterError }
    let utc = UTCSeconds(time)
    date.storeBytes(of: utc.high, as: UInt16.self)
    date.storeBytes(of: utc.low, toByteOffset: 2, as: UInt32.self)
    date.storeBytes(of: utc.fraction, toByteOffset: 6, as: UInt16.self)
    return 0
}

/// Core Foundation's time as local seconds since 1904, the closest there are.
@_cdecl("UCConvertCFAbsoluteTimeToSeconds")
public func convertToSeconds(_ time: CFAbsoluteTime, _ seconds: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let seconds else { return parameterError }
    seconds.pointee = UInt32(clamping: local(time))
    return 0
}

/// Core Foundation's time as local seconds since 1904, or before.
@_cdecl("UCConvertCFAbsoluteTimeToLongDateTime")
public func convertToLongDateTime(_ time: CFAbsoluteTime, _ seconds: UnsafeMutablePointer<Int64>?) -> Int32 {
    guard let seconds else { return parameterError }
    seconds.pointee = local(time)
    return 0
}
