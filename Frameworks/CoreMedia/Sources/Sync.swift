import CoreMedia
import CoreMediaPrivate
import Dispatch
import Foundation

/// The object behind CMClockRef. The clock of the host is the only one there is.
final class ClockObject: MediaObject, MediaTimeSource, @unchecked Sendable {
    static let host = ClockObject()

    static let units: MediaTimeUnits = {
        var info = mach_timebase_info()
        mach_timebase_info(&info)
        return MediaTimeUnits(numerator: Int64(info.numer), denominator: Int64(info.denom))
    }()

    override class var type: CFTypeID { MediaType.clock }
    var time: MediaTime { Self.units.time(units: mach_absolute_time()) }
    var mediaSource: (any MediaTimeSource)? { nil }
}

/// A timer of the program's, which a timebase sets.
private enum ProgramTimer {
    case runLoop(CFRunLoopTimer)
    case dispatch(DispatchSourceTimer)

    /// Lets it go off after some seconds, or not before it is set again.
    func set(after seconds: Double?) {
        switch self {
        case .runLoop(let timer):
            CFRunLoopTimerSetNextFireDate(timer, seconds.map { CFAbsoluteTimeGetCurrent() + $0 } ?? Date.distantFuture.timeIntervalSinceReferenceDate)
        case .dispatch(let timer):
            // A moment that doesn't fit is as good as never.
            timer.schedule(deadline: seconds.flatMap { $0 < 1e9 ? .now() + $0 : nil } ?? .distantFuture)
        }
    }
}

/// The object behind CMTimebaseRef.
final class TimebaseObject: MediaObject, @unchecked Sendable {
    private let lock = NSLock()
    private var timers: [ObjectIdentifier: ProgramTimer] = [:]
    private var sourceObject: MediaObject
    private(set) var model: MediaTimebase!

    /// What the timebase follows, a clock or another timebase.
    var source: MediaObject { lock.withLock { sourceObject } }

    init(source: MediaObject) throws(MediaError) {
        guard let time = source.timeSource else { throw badTime }
        sourceObject = source
        super.init()
        model = MediaTimebase(source: time) { [weak self] _, change in self?.tell(change) }
    }

    override class var type: CFTypeID { MediaType.timebase }

    func follow(_ source: MediaObject) throws(MediaError) {
        guard let time = source.timeSource else { throw badTime }
        try model.setSource(time)
        lock.withLock { sourceObject = source }
        reschedule()
    }

    private func tell(_ change: MediaTimebase.Change) {
        reschedule()
        let info = [kCMTimebaseNotificationKey_EventTime as String: model.time.dictionary]
        for (kind, name) in [(MediaTimebase.Change.rateChanged, kCMTimebaseNotification_EffectiveRateChanged),
                             (.jumped, kCMTimebaseNotification_TimeJumped)] where change.contains(kind) {
            NotificationCenter.default.post(name: Notification.Name(name as String), object: self, userInfo: info)
        }
    }

    // MARK: Timers

    private func reschedule() { for (id, timer) in lock.withLock({ timers }) { timer.set(after: model.waitAfterChange(id)) } }

    fileprivate func add(_ timer: ProgramTimer, _ id: ObjectIdentifier) {
        lock.withLock { timers[id] = timer }
        model.addAlarm(id)
    }

    fileprivate func remove(_ id: ObjectIdentifier) throws(MediaError) {
        try model.removeAlarm(id)
        lock.withLock { timers[id] = nil }
    }

    fileprivate func setTimer(_ id: ObjectIdentifier, at time: MediaTime) throws(MediaError) {
        let wait = try model.setAlarm(id, at: time)
        lock.withLock { timers[id] }?.set(after: wait)
    }

    fileprivate func fire(_ id: ObjectIdentifier) throws(MediaError) {
        guard model.hasAlarm(id) else { throw badArgument }
        lock.withLock { timers[id] }?.set(after: 0)
    }
}

extension MediaObject {
    fileprivate var timeSource: (any MediaTimeSource)? { self as? ClockObject ?? (self as? TimebaseObject)?.model }
}

private let badTime = MediaError(kCMTimebaseError_MissingRequiredParameter), badArgument = MediaError(kCMTimebaseError_InvalidParameter)

private func timebase(_ reference: AnyObject?) throws(MediaError) -> TimebaseObject {
    guard let timebase = object(reference, as: TimebaseObject.self) else { throw badTime }
    return timebase
}

private func model(_ reference: AnyObject?) -> MediaTimebase? { object(reference, as: TimebaseObject.self)?.model }

private func change(_ reference: AnyObject?, _ body: (TimebaseObject) throws(MediaError) -> Void) -> OSStatus {
    status { () throws(MediaError) in try body(try timebase(reference)) }
}

/// The clock at the end of what a timebase follows.
private func clock(of timebase: TimebaseObject) -> ClockObject? {
    sequence(first: timebase.source, next: { ($0 as? TimebaseObject)?.source }).lazy.compactMap { $0 as? ClockObject }.first
}

// MARK: - Clocks

@c @implementation
public func CMClockGetTypeID() -> CFTypeID { MediaType.clock }

@_cdecl("CMClockGetHostTimeClock") @implementation
public func CMClockGetHostTimeClock() -> Unmanaged<CMClock> { borrowed(ClockObject.host) }

@c @implementation
public func CMClockConvertHostTimeToSystemUnits(_ hostTime: CMTime) -> UInt64 { ClockObject.units.units(of: MediaTime(hostTime)) }

@c @implementation
public func CMClockMakeHostTimeFromSystemUnits(_ hostTime: UInt64) -> CMTime { ClockObject.units.time(units: hostTime).native }

@_cdecl("CMClockGetTime") @implementation
public func CMClockGetTime(_ clock: CMClock) -> CMTime { (object(clock, as: ClockObject.self)?.time ?? .invalid).native }

@_cdecl("CMClockGetAnchorTime") @implementation
public func CMClockGetAnchorTime(_ clock: CMClock, _ clockTimeOut: UnsafeMutablePointer<CMTime>,
                                 _ referenceClockTimeOut: UnsafeMutablePointer<CMTime>) -> OSStatus {
    guard let clock = object(clock, as: ClockObject.self), !isMissing(clockTimeOut), !isMissing(referenceClockTimeOut) else {
        return kCMClockError_MissingRequiredParameter
    }
    clockTimeOut.pointee = clock.time.native
    referenceClockTimeOut.pointee = clockTimeOut.pointee
    return noError
}

@_cdecl("CMClockMightDrift") @implementation
public func CMClockMightDrift(_ clock: CMClock, _ otherClock: CMClock) -> Bool { false }

@_cdecl("CMClockInvalidate") @implementation
public func CMClockInvalidate(_ clock: CMClock) {}

// Swift isn't shown these two. The clock of the host has no time that is better to start at than another.

@_cdecl("CMClockImplementsGetPreferredStartTimePattern")
public func implementsStartTimePattern(_ clock: AnyObject?) -> DarwinBoolean { false }

@_cdecl("CMClockGetPreferredStartTimePattern")
public func getStartTimePattern(_ clock: AnyObject?, _ earliest: UnsafeMutablePointer<CMTime>?, _ interval: UnsafeMutablePointer<CMTime>?,
                                _ next: UnsafeMutablePointer<CMTime>?) -> OSStatus { -12756 }

// MARK: - Timebases

@c @implementation
public func CMTimebaseGetTypeID() -> CFTypeID { MediaType.timebase }

@_cdecl("CMTimebaseCreateWithSourceClock") @implementation
public func CMTimebaseCreateWithSourceClock(_ allocator: CFAllocator?, _ sourceClock: CMClock,
                                            _ timebaseOut: UnsafeMutablePointer<CMTimebase?>) -> OSStatus {
    create(timebaseOut, missing: badTime) { () throws(MediaError) in
        guard let clock = object(sourceClock, as: ClockObject.self) else { throw badTime }
        return try TimebaseObject(source: clock)
    }
}

@_cdecl("CMTimebaseCreateWithSourceTimebase") @implementation
public func CMTimebaseCreateWithSourceTimebase(_ allocator: CFAllocator?, _ sourceTimebase: CMTimebase,
                                               _ timebaseOut: UnsafeMutablePointer<CMTimebase?>) -> OSStatus {
    create(timebaseOut, missing: badTime) { () throws(MediaError) in try TimebaseObject(source: try timebase(sourceTimebase)) }
}

@_cdecl("CMTimebaseCopySourceTimebase") @implementation
public func CMTimebaseCopySourceTimebase(_ timebase: CMTimebase) -> Unmanaged<CMTimebase>? {
    (object(timebase, as: TimebaseObject.self)?.source as? TimebaseObject).map { .passRetained(reference($0)) }
}

@_cdecl("CMTimebaseCopySourceClock") @implementation
public func CMTimebaseCopySourceClock(_ timebase: CMTimebase) -> Unmanaged<CMClock>? {
    (object(timebase, as: TimebaseObject.self)?.source as? ClockObject).map { .passRetained(reference($0)) }
}

@_cdecl("CMTimebaseCopySource") @implementation
public func CMTimebaseCopySource(_ timebase: CMTimebase) -> Unmanaged<CMClockOrTimebase> {
    .passRetained(object(timebase, as: TimebaseObject.self)?.source ?? ClockObject.host)
}

@_cdecl("CMTimebaseCopyUltimateSourceClock") @implementation
public func CMTimebaseCopyUltimateSourceClock(_ timebase: CMTimebase) -> Unmanaged<CMClock> {
    .passRetained(reference(object(timebase, as: TimebaseObject.self).flatMap(clock) ?? .host))
}

@_cdecl("CMTimebaseGetMasterTimebase") @implementation
public func CMTimebaseGetMasterTimebase(_ timebase: CMTimebase) -> Unmanaged<CMTimebase>? {
    (object(timebase, as: TimebaseObject.self)?.source as? TimebaseObject).map(borrowed)
}

@_cdecl("CMTimebaseGetMasterClock") @implementation
public func CMTimebaseGetMasterClock(_ timebase: CMTimebase) -> Unmanaged<CMClock>? {
    (object(timebase, as: TimebaseObject.self)?.source as? ClockObject).map(borrowed)
}

@_cdecl("CMTimebaseGetMaster") @implementation
public func CMTimebaseGetMaster(_ timebase: CMTimebase) -> Unmanaged<CMClockOrTimebase>? {
    (object(timebase, as: TimebaseObject.self)?.source).map { .passUnretained($0) }
}

@_cdecl("CMTimebaseGetUltimateMasterClock") @implementation
public func CMTimebaseGetUltimateMasterClock(_ timebase: CMTimebase) -> Unmanaged<CMClock>? {
    object(timebase, as: TimebaseObject.self).flatMap(clock).map(borrowed)
}

@_cdecl("CMTimebaseSetSourceClock") @implementation
public func CMTimebaseSetSourceClock(_ timebase: CMTimebase, _ newSourceClock: CMClock) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in
        guard let clock = object(newSourceClock, as: ClockObject.self) else { throw badTime }
        try timebase.follow(clock)
    }
}

@_cdecl("CMTimebaseSetSourceTimebase") @implementation
public func CMTimebaseSetSourceTimebase(_ timebase: CMTimebase, _ newSourceTimebase: CMTimebase) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in
        guard let source = object(newSourceTimebase, as: TimebaseObject.self) else { throw badTime }
        try timebase.follow(source)
    }
}

@_cdecl("CMTimebaseGetTime") @implementation
public func CMTimebaseGetTime(_ timebase: CMTimebase) -> CMTime { (model(timebase)?.time ?? .invalid).native }

@_cdecl("CMTimebaseGetTimeWithTimeScale") @implementation
public func CMTimebaseGetTimeWithTimeScale(_ timebase: CMTimebase, _ timescale: CMTimeScale, _ method: CMTimeRoundingMethod) -> CMTime {
    (model(timebase)?.time(scale: timescale, MediaTime.Rounding(rawValue: method.rawValue) ?? .halfAwayFromZero) ?? .invalid).native
}

@_cdecl("CMTimebaseSetTime") @implementation
public func CMTimebaseSetTime(_ timebase: CMTimebase, _ time: CMTime) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.model.setTime(MediaTime(time)) }
}

@_cdecl("CMTimebaseSetAnchorTime") @implementation
public func CMTimebaseSetAnchorTime(_ timebase: CMTimebase, _ timebaseTime: CMTime, _ immediateSourceTime: CMTime) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in
        try timebase.model.setAnchor(MediaTime(timebaseTime), source: MediaTime(immediateSourceTime))
    }
}

@_cdecl("CMTimebaseGetRate") @implementation
public func CMTimebaseGetRate(_ timebase: CMTimebase) -> Float64 { model(timebase)?.rate ?? 0 }

@_cdecl("CMTimebaseGetTimeAndRate") @implementation
public func CMTimebaseGetTimeAndRate(_ timebase: CMTimebase, _ timeOut: UnsafeMutablePointer<CMTime>?,
                                     _ rateOut: UnsafeMutablePointer<Float64>?) -> OSStatus {
    change(timebase) { timebase in
        timeOut?.pointee = timebase.model.time.native
        rateOut?.pointee = timebase.model.rate
    }
}

@_cdecl("CMTimebaseSetRate") @implementation
public func CMTimebaseSetRate(_ timebase: CMTimebase, _ rate: Float64) -> OSStatus { change(timebase) { $0.model.setRate(rate) } }

@_cdecl("CMTimebaseSetRateAndAnchorTime") @implementation
public func CMTimebaseSetRateAndAnchorTime(_ timebase: CMTimebase, _ rate: Float64, _ timebaseTime: CMTime,
                                           _ immediateSourceTime: CMTime) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in
        try timebase.model.setAnchor(MediaTime(timebaseTime), source: MediaTime(immediateSourceTime), rate: rate)
    }
}

@_cdecl("CMTimebaseGetEffectiveRate") @implementation
public func CMTimebaseGetEffectiveRate(_ timebase: CMTimebase) -> Float64 { model(timebase)?.effectiveRate ?? 0 }

@_cdecl("CMTimebaseNotificationBarrier") @implementation
public func CMTimebaseNotificationBarrier(_ timebase: CMTimebase) -> OSStatus {
    // Whoever changes a timebase tells of it before returning, so there is nothing to wait for.
    change(timebase) { _ in }
}

// MARK: - Timers

@_cdecl("CMTimebaseAddTimer") @implementation
public func CMTimebaseAddTimer(_ timebase: CMTimebase, _ timer: CFRunLoopTimer, _ runloop: CFRunLoop) -> OSStatus {
    // QUIRK: the timer isn't put on the run loop, which the program does. Observed on macOS 27.0; Tests/main.m pins it.
    change(timebase) { (timebase) throws(MediaError) in
        guard !isMissing(timer), !isMissing(runloop) else { throw badTime }
        timebase.add(.runLoop(timer), ObjectIdentifier(timer))
    }
}

@_cdecl("CMTimebaseRemoveTimer") @implementation
public func CMTimebaseRemoveTimer(_ timebase: CMTimebase, _ timer: CFRunLoopTimer) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.remove(ObjectIdentifier(timer)) }
}

@_cdecl("CMTimebaseSetTimerNextFireTime") @implementation
public func CMTimebaseSetTimerNextFireTime(_ timebase: CMTimebase, _ timer: CFRunLoopTimer, _ fireTime: CMTime, _ flags: UInt32) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.setTimer(ObjectIdentifier(timer), at: MediaTime(fireTime)) }
}

@_cdecl("CMTimebaseSetTimerToFireImmediately") @implementation
public func CMTimebaseSetTimerToFireImmediately(_ timebase: CMTimebase, _ timer: CFRunLoopTimer) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.fire(ObjectIdentifier(timer)) }
}

@_cdecl("CMTimebaseAddTimerDispatchSource") @implementation
public func CMTimebaseAddTimerDispatchSource(_ timebase: CMTimebase, _ timerSource: dispatch_source_t) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in
        guard !isMissing(timerSource) else { throw badTime }
        timebase.add(.dispatch(timerSource as! DispatchSourceTimer), ObjectIdentifier(timerSource))
    }
}

@_cdecl("CMTimebaseRemoveTimerDispatchSource") @implementation
public func CMTimebaseRemoveTimerDispatchSource(_ timebase: CMTimebase, _ timerSource: dispatch_source_t) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.remove(ObjectIdentifier(timerSource)) }
}

@_cdecl("CMTimebaseSetTimerDispatchSourceNextFireTime") @implementation
public func CMTimebaseSetTimerDispatchSourceNextFireTime(_ timebase: CMTimebase, _ timerSource: dispatch_source_t, _ fireTime: CMTime,
                                                         _ flags: UInt32) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.setTimer(ObjectIdentifier(timerSource), at: MediaTime(fireTime)) }
}

@_cdecl("CMTimebaseSetTimerDispatchSourceToFireImmediately") @implementation
public func CMTimebaseSetTimerDispatchSourceToFireImmediately(_ timebase: CMTimebase, _ timerSource: dispatch_source_t) -> OSStatus {
    change(timebase) { (timebase) throws(MediaError) in try timebase.fire(ObjectIdentifier(timerSource)) }
}

// MARK: - Clocks and timebases together

private func source(_ reference: AnyObject?) -> (any MediaTimeSource)? { object(reference, as: MediaObject.self)?.timeSource }

@_cdecl("CMSyncGetTime") @implementation
public func CMSyncGetTime(_ clockOrTimebase: CMClockOrTimebase) -> CMTime { (source(clockOrTimebase)?.time ?? .invalid).native }

@_cdecl("CMSyncConvertTime") @implementation
public func CMSyncConvertTime(_ time: CMTime, _ fromClockOrTimebase: CMClockOrTimebase, _ toClockOrTimebase: CMClockOrTimebase) -> CMTime {
    guard let from = source(fromClockOrTimebase), let to = source(toClockOrTimebase) else { return MediaTime.invalid.native }
    return MediaSync.convert(MediaTime(time), from: from, to: to).native
}

@_cdecl("CMSyncGetRelativeRate") @implementation
public func CMSyncGetRelativeRate(_ ofClockOrTimebase: CMClockOrTimebase, _ relativeToClockOrTimebase: CMClockOrTimebase) -> Float64 {
    guard let one = source(ofClockOrTimebase), let other = source(relativeToClockOrTimebase) else { return 0 }
    return MediaSync.rate(of: one, relativeTo: other)
}

@_cdecl("CMSyncGetRelativeRateAndAnchorTime") @implementation
public func CMSyncGetRelativeRateAndAnchorTime(_ ofClockOrTimebase: CMClockOrTimebase, _ relativeToClockOrTimebase: CMClockOrTimebase,
                                               _ outRelativeRate: UnsafeMutablePointer<Float64>?,
                                               _ outOfClockOrTimebaseAnchorTime: UnsafeMutablePointer<CMTime>?,
                                               _ outRelativeToClockOrTimebaseAnchorTime: UnsafeMutablePointer<CMTime>?) -> OSStatus {
    guard let one = source(ofClockOrTimebase), let other = source(relativeToClockOrTimebase) else { return kCMSyncError_MissingRequiredParameter }
    let rate = MediaSync.rate(of: one, relativeTo: other)
    if rate.isNaN { return kCMSyncError_RateMustBeNonZero }
    // A timebase that follows the other has an anchor of its own. For all else, now is as good as any moment.
    let line = (one as? MediaTimebase).flatMap { $0.source === other ? $0.line : nil }
    let moment = line?.sourceAnchor ?? other.time
    outRelativeRate?.pointee = rate
    outOfClockOrTimebaseAnchorTime?.pointee = (line?.anchor ?? MediaSync.convert(moment, from: other, to: one)).native
    outRelativeToClockOrTimebaseAnchorTime?.pointee = moment.native
    return noError
}

@_cdecl("CMSyncMightDrift") @implementation
public func CMSyncMightDrift(_ clockOrTimebase1: CMClockOrTimebase, _ clockOrTimebase2: CMClockOrTimebase) -> Bool { false }
