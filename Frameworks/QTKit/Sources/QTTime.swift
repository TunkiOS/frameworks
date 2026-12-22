import CoreAudioTypes
import CoreMedia
import Foundation
import QTKitPrivate

// `@c` takes no Objective-C types, so the functions with strings are `@_cdecl`.

extension QTTime {
    init(_ time: MovieTime) {
        self.init(timeValue: time.value, timeScale: Int(time.scale), flags: time.isIndefinite ? Int(kQTTimeIsIndefinite) : 0)
    }

    init(_ time: CMTime) {
        self.init(time.isNumeric ? MovieTime(value: time.value, scale: Int64(time.timescale)) : .indefinite)
    }

    var movieTime: MovieTime {
        MovieTime(uncheckedValue: timeValue, scale: Int64(timeScale), isIndefinite: flags & Int(kQTTimeIsIndefinite) != 0)
    }
}

/// A time of `timeValue` units, `timeScale` of them to a second.
///
/// QUIRK: with a scale of zero, no units make the time zero, and any other count makes an
/// indefinite time. Observed by calling the function on macOS 27; pinned by
/// `checkObserved` in `Tests/Values.m`.
@c @implementation
public func QTMakeTime(_ timeValue: Int64, _ timeScale: Int) -> QTTime {
    QTTime(MovieTime(value: timeValue, scale: Int64(timeScale)))
}

/// A time of so many seconds, to the nearest microsecond.
@c @implementation
public func QTMakeTimeWithTimeInterval(_ timeInterval: TimeInterval) -> QTTime {
    QTTime(MovieTime(seconds: timeInterval))
}

/// The same time in units of another scale, to the nearest unit.
@c @implementation
public func QTMakeTimeScaled(_ time: QTTime, _ timeScale: Int) -> QTTime {
    QTTime(time.movieTime.scaled(to: Int64(timeScale)))
}

/// Stores a time in seconds. An indefinite time stores zero and returns false.
@c @implementation
public func QTGetTimeInterval(_ time: QTTime, _ timeInterval: UnsafeMutablePointer<TimeInterval>) -> Bool {
    let seconds = time.movieTime.seconds
    timeInterval.pointee = seconds ?? 0
    return seconds != nil
}

/// Orders two times by the moment they name. An indefinite time comes after every other.
@c @implementation
public func QTTimeCompare(_ time: QTTime, _ otherTime: QTTime) -> ComparisonResult {
    ComparisonResult(rawValue: time.movieTime.order(to: otherTime.movieTime))!
}

/// The sum of two times, in units of the first.
@c @implementation
public func QTTimeIncrement(_ time: QTTime, _ increment: QTTime) -> QTTime {
    QTTime(time.movieTime + increment.movieTime)
}

/// The first time less the second, in units of the first.
@c @implementation
public func QTTimeDecrement(_ time: QTTime, _ decrement: QTTime) -> QTTime {
    QTTime(time.movieTime - decrement.movieTime)
}

/// A time as text for archives and logs, or nil for an indefinite one.
///
/// QUIRK: the units are written after a point with at least two digits, as in
/// `0:00:00:02.05/600`, though the documentation separates every part with a colon.
/// Observed by calling the function on macOS 27; pinned by `MovieTimeTests.text`.
@_cdecl("QTStringFromTime")
public func stringFromTime(_ time: QTTime) -> String? {
    time.movieTime.text
}

/// The time a text from `QTStringFromTime` gives.
///
/// QUIRK: text of any other form gives zero, not an indefinite time. Observed by calling
/// the function on macOS 27; pinned by `checkObserved` in
/// `Tests/Values.m`.
@_cdecl("QTTimeFromString")
public func timeFromString(_ string: String) -> QTTime {
    QTTime(MovieTime(text: string) ?? .zero)
}

/// Whether a time has no value.
@c @implementation
public func QTTimeIsIndefinite(_ time: QTTime) -> Bool {
    time.movieTime.isIndefinite
}

/// An SMPTE time as text.
///
/// QUIRK: the frames follow a colon, or a semicolon when the count drops frames, though the
/// documentation shows a point. Observed by calling the function on macOS 27; pinned by
/// `MovieTimeTests.timecode`.
@_cdecl("QTStringFromSMPTETime")
public func stringFromSMPTETime(_ time: SMPTETime) -> String {
    let dropsFrames: Bool
    switch time.mType {
    case .type30Drop, .type2997Drop, .type60Drop, .type5994Drop: dropsFrames = true
    default: dropsFrames = false
    }
    return timecodeText(hours: Int(time.mHours), minutes: Int(time.mMinutes), seconds: Int(time.mSeconds),
                        frames: Int(time.mFrames), dropsFrames: dropsFrames)
}
