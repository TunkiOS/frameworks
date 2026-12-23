import AudioToolboxPrivate
import Foundation

private enum ClockError {
    static let property = AudioError(-66816), size = AudioError(-66815), format = AudioError(-66814), mode = AudioError(-66813), source = AudioError(-66812)
    static let timebase = AudioError(-66811), timebaseSource = AudioError(-66810), film = AudioError(-66809)
}

/// What a `CAClockRef` stands for.
final class ClockObject: @unchecked Sendable {
    private struct Listener { let function: CAClockListenerProc, context: UnsafeMutableRawPointer? }
    private let lock = NSRecursiveLock()
    private var clock = SyncClock(), listeners: [Listener] = [], isArmed = false
    private var timebase = code("host"), mode = code("intr"), sendsPosition: UInt32 = 1, freewheel = 0.0, name: CFString?
    private var timebaseSource: [UInt8]?, syncSource: [UInt8]?, midiPlaces: [UInt32: [UInt8]] = [:]

    private func locked<Result>(_ body: () throws -> Result) rethrows -> Result { try lock.withLock(body) }
    private static var now: Double { HostClock.seconds(HostClock.now) }

    // MARK: Listeners

    func addListener(_ function: @escaping CAClockListenerProc, _ context: UnsafeMutableRawPointer?) { locked { listeners.append(Listener(function: function, context: context)) } }
    func removeListener(_ function: @escaping CAClockListenerProc, _ context: UnsafeMutableRawPointer?) {
        locked { listeners.removeAll { unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(function, to: Int.self) && $0.context == context } }
    }
    private func tell(_ message: String, _ parameter: UInt32? = nil) {
        // What the message is about may be missing, and so may the context.
        typealias Function = @convention(c) (UnsafeMutableRawPointer?, UInt32, UnsafeRawPointer?) -> Void
        for listener in locked({ listeners }) {
            let function = unsafeBitCast(listener.function, to: Function.self)
            if var parameter { function(listener.context, code(message), &parameter) } else { function(listener.context, code(message), nil) }
        }
    }

    // MARK: Times

    private func seconds(_ time: CAClockTime) throws -> Double {
        let host = Self.now, value = time.time.seconds
        switch time.format.rawValue {
        case code("host"): return clock.seconds(host: HostClock.seconds(time.time.hostTime))
        case code("asec"): return clock.seconds(host: value)
        // Without a device there is no other rate than the host's own.
        case code("samp"): return value / Self.ticksPerSecond
        case code("beat"): return clock.seconds(beats: value)
        case code("secs"): return value
        case code("smps"): return value - clock.filmOffset
        case code("smpt"):
            let film = time.time.smpte
            guard FilmTime.rate(film.mType.rawValue) != nil else { throw ClockError.format }
            return Self.film(film).time(format: film.mType.rawValue, parts: Int(film.mSubframeDivisor)) - clock.filmOffset
        default:
            _ = host
            throw ClockError.format
        }
    }
    private static let ticksPerSecond = 1 / HostClock.seconds(1)
    private func time(_ seconds: Double, _ format: UInt32) throws -> CAClockTime {
        var out = CAClockTime()
        out.format = CAClockTimeFormat(rawValue: format) ?? .seconds
        switch format {
        case code("host"): out.time.hostTime = HostClock.ticks(clock.host(seconds, now: Self.now))
        case code("asec"): out.time.seconds = clock.host(seconds, now: Self.now)
        case code("samp"): out.time.samples = seconds * Self.ticksPerSecond
        case code("beat"): out.time.beats = clock.beats(seconds)
        case code("secs"): out.time.seconds = seconds
        case code("smps"): out.time.seconds = seconds + clock.filmOffset
        default: throw ClockError.format
        }
        return out
    }
    func setTime(_ time: CAClockTime) throws {
        try locked { try clock.set(try seconds(time)) }
        tell("stim")
    }
    func currentTime(_ format: UInt32) throws -> CAClockTime { try locked { try time(clock.seconds(host: Self.now), format) } }
    func startTime(_ format: UInt32) throws -> CAClockTime { try locked { try time(clock.start, format) } }
    func translate(_ given: CAClockTime, _ format: UInt32) throws -> CAClockTime { try locked { try time(try seconds(given), format) } }

    func start() {
        locked { clock.begin(host: Self.now) }
        tell("strt")
    }
    func stop() {
        let wasRunning = locked { () -> Bool in
            defer { if clock.isRunning { clock.end(host: Self.now) } }
            return clock.isRunning
        }
        if wasRunning { tell("stop") }
    }
    func arm(_ isArmed: Bool) {
        locked { self.isArmed = isArmed }
        tell(isArmed ? "armd" : "darm")
    }
    var rate: Double {
        get { locked { clock.rate } }
    }
    func setRate(_ rate: Double) throws { try locked { try clock.setRate(rate, host: Self.now) } }
    var tempo: (tempo: Double, beat: Double) { locked { clock.tempo(host: Self.now) } }
    func setTempo(_ tempo: Double) throws { try locked { try clock.setTempo(tempo, host: Self.now) } }

    // MARK: Times of films, and bars

    private static func film(_ time: SMPTETime) -> FilmTime {
        FilmTime(hours: Int(time.mHours), minutes: Int(time.mMinutes), seconds: Int(time.mSeconds), frames: Int(time.mFrames), parts: Int(time.mSubframes))
    }
    func film(_ seconds: Double, parts: UInt16) -> SMPTETime {
        let (format, offset) = locked { (clock.filmFormat, clock.filmOffset) }, time = FilmTime(seconds + offset, format: format, parts: Int(parts))
        var out = SMPTETime()
        (out.mSubframes, out.mSubframeDivisor, out.mType, out.mFlags) = (Int16(time.parts), Int16(truncatingIfNeeded: parts), SMPTETimeType(rawValue: format)!, .valid)
        (out.mHours, out.mMinutes, out.mSeconds, out.mFrames) = (Int16(truncatingIfNeeded: time.hours), Int16(time.minutes), Int16(time.seconds), Int16(time.frames))
        return out
    }
    func seconds(_ film: SMPTETime) throws -> Double {
        guard FilmTime.rate(film.mType.rawValue) != nil else { throw ClockError.film }
        return Self.film(film).time(format: film.mType.rawValue, parts: Int(film.mSubframeDivisor)) - locked { clock.filmOffset }
    }
    var meter: MeterMap { locked { clock.meter } }

    // MARK: Properties

    func value(_ property: UInt32) throws -> (value: PropertyValue, isWritable: Bool) {
        try locked {
            switch text(of: property) {
            case "intb": return (.word(timebase), true)
            case "itbs":
                guard let timebaseSource else { throw ClockError.timebaseSource }
                return (.bytes(timebaseSource), true)
            case "synm": return (.word(mode), true)
            case "syns":
                guard let syncSource else { throw ClockError.mode }
                return (.bytes(syncSource), true)
            case "smpf": return (.word(clock.filmFormat), true)
            case "smpo": return (.bytes(raw(clock.filmOffset)), true)
            case "mbcd", "mtcd": return (.bytes(midiPlaces[property] ?? []), true)
            case "mtfw": return (.bytes(raw(freewheel)), true)
            case "tmpo": return (.bytes(clock.map.changes.flatMap { raw($0.beat) + raw($0.tempo) }), true)
            case "metr": return (.bytes(clock.meter.changes.flatMap { raw($0.beat) + raw(UInt16(truncatingIfNeeded: $0.count)) + raw(UInt16(truncatingIfNeeded: $0.unit)) + [0, 0, 0, 0] }), true)
            case "mspp": return (.word(sendsPosition), true)
            case "name": return (.object(name ?? "" as CFString), true)
            default: throw ClockError.property
            }
        }
    }
    func set(_ property: UInt32, _ bytes: [UInt8]) throws {
        func read<Value: BitwiseCopyable>(_: Value.Type = Value.self) throws -> Value { try plain(bytes, or: ClockError.size) }
        try locked {
            switch text(of: property) {
            case "intb":
                let given: UInt32 = try read()
                guard ["host", "audi", "auou"].map(code).contains(given) else { throw ClockError.timebase }
                if given != timebase { (timebase, timebaseSource) = (given, nil) }
            case "itbs":
                guard timebase != code("host") else { throw ClockError.timebaseSource }
                timebaseSource = bytes
            case "synm":
                let given: UInt32 = try read()
                guard ["intr", "mclk", "mmtc"].map(code).contains(given) else { throw ClockError.mode }
                mode = given
            case "syns":
                guard mode != code("intr") else { throw ClockError.mode }
                syncSource = bytes
            case "smpf":
                let given: UInt32 = try read()
                guard FilmTime.rate(given) != nil else { throw ClockError.film }
                clock.filmFormat = given
            case "smpo": clock.filmOffset = try read()
            case "mbcd", "mtcd":
                guard bytes.count % 4 == 0 else { throw ClockError.size }
                midiPlaces[property] = bytes
            case "mtfw": freewheel = try read()
            case "tmpo":
                guard bytes.count % 16 == 0, !bytes.isEmpty else { throw ClockError.size }
                clock.map = TempoMap(try stride(from: 0, to: bytes.count, by: 16).map { (try plain(Array(bytes[$0...])), try plain(Array(bytes[($0 + 8)...]))) })
            case "metr":
                guard bytes.count % 16 == 0, !bytes.isEmpty else { throw ClockError.size }
                clock.meter = MeterMap(try stride(from: 0, to: bytes.count, by: 16).map {
                    (try plain(Array(bytes[$0...])), Int(try plain(Array(bytes[($0 + 8)...])) as UInt16), Int(try plain(Array(bytes[($0 + 10)...])) as UInt16))
                })
            case "mspp": sendsPosition = try read()
            case "name":
                let given: UnsafeRawPointer? = try read()
                name = given.map { Unmanaged<CFString>.fromOpaque($0).takeUnretainedValue() }
            default: throw ClockError.property
            }
        }
        tell("pchg", property)
    }
}

/// A place in bars, as C has it. The part of a beat is counted in as many as the caller wants.
func barTime(_ meter: MeterMap, _ beats: Double, parts: UInt32) -> CABarBeatTime {
    let place = meter.place(beats)
    return CABarBeatTime(bar: Int32(clamping: place.bar), beat: UInt16(clamping: place.beat), subbeat: UInt16(clamping: Int(place.rest * Double(parts) + 1e-6)),
                         subbeatDivisor: UInt16(clamping: parts), reserved: 0)
}
func beats(_ meter: MeterMap, _ time: CABarBeatTime) -> Double {
    meter.beats(bar: Int(time.bar), beat: Int(time.beat), rest: time.subbeatDivisor > 0 ? Double(time.subbeat) / Double(time.subbeatDivisor) : 0)
}

private func clock(_ reference: CAClockRef?) throws -> ClockObject { try object(reference) }
private func give<Value>(_ target: UnsafeMutablePointer<Value>?, _ value: @autoclosure () throws -> Value) throws {
    guard let target else { throw AudioError.parameter }
    target.pointee = try value()
}
private func present<Value>(_ pointer: UnsafePointer<Value>?) throws -> Value {
    guard let pointer else { throw AudioError.parameter }
    return pointer.pointee
}

@_cdecl("CAClockNew") public func newClock(_ flags: UInt32, _ result: UnsafeMutablePointer<CAClockRef?>?) -> OSStatus { status { try give(result, reference(ClockObject())) } }
@_cdecl("CAClockDispose") public func disposeClock(_ clock: CAClockRef?) -> OSStatus { status { try dispose(clock, ClockObject.self) } }
@_cdecl("CAClockGetPropertyInfo")
public func clockPropertyInfo(_ clock: CAClockRef?, _ property: CAClockPropertyID, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let info = try AudioToolbox.clock(clock).value(property.rawValue)
        size?.pointee = UInt32(info.value.size)
        isWritable?.pointee = DarwinBoolean(info.isWritable)
    }
}
@_cdecl("CAClockGetProperty")
public func clockProperty(_ clock: CAClockRef?, _ property: CAClockPropertyID, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try AudioToolbox.clock(clock).value(property.rawValue).value.give(size, data, error: ClockError.size) }
}
@_cdecl("CAClockSetProperty")
public func setClockProperty(_ clock: CAClockRef?, _ property: CAClockPropertyID, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status { try AudioToolbox.clock(clock).set(property.rawValue, bytes(data, size)) }
}
@_cdecl("CAClockAddListener")
public func addClockListener(_ clock: CAClockRef?, _ function: CAClockListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.clock(clock).addListener(function, context)
    }
}
@_cdecl("CAClockRemoveListener")
public func removeClockListener(_ clock: CAClockRef?, _ function: CAClockListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.clock(clock).removeListener(function, context)
    }
}
@_cdecl("CAClockSetCurrentTime") public func setClockTime(_ clock: CAClockRef?, _ time: UnsafePointer<CAClockTime>?) -> OSStatus { status { try AudioToolbox.clock(clock).setTime(try present(time)) } }
@_cdecl("CAClockGetCurrentTime")
public func clockTime(_ clock: CAClockRef?, _ format: CAClockTimeFormat, _ time: UnsafeMutablePointer<CAClockTime>?) -> OSStatus {
    status { try give(time, try AudioToolbox.clock(clock).currentTime(format.rawValue)) }
}
@_cdecl("CAClockGetStartTime")
public func clockStartTime(_ clock: CAClockRef?, _ format: CAClockTimeFormat, _ time: UnsafeMutablePointer<CAClockTime>?) -> OSStatus {
    status { try give(time, try AudioToolbox.clock(clock).startTime(format.rawValue)) }
}
@_cdecl("CAClockTranslateTime")
public func translateClockTime(_ clock: CAClockRef?, _ time: UnsafePointer<CAClockTime>?, _ format: CAClockTimeFormat, _ result: UnsafeMutablePointer<CAClockTime>?) -> OSStatus {
    status { try give(result, try AudioToolbox.clock(clock).translate(try present(time), format.rawValue)) }
}
@_cdecl("CAClockStart") public func startClock(_ clock: CAClockRef?) -> OSStatus { status { try AudioToolbox.clock(clock).start() } }
@_cdecl("CAClockStop") public func stopClock(_ clock: CAClockRef?) -> OSStatus { status { try AudioToolbox.clock(clock).stop() } }
@_cdecl("CAClockArm") public func armClock(_ clock: CAClockRef?) -> OSStatus { status { try AudioToolbox.clock(clock).arm(true) } }
@_cdecl("CAClockDisarm") public func disarmClock(_ clock: CAClockRef?) -> OSStatus { status { try AudioToolbox.clock(clock).arm(false) } }
@_cdecl("CAClockSetPlayRate") public func setClockRate(_ clock: CAClockRef?, _ rate: Double) -> OSStatus { status { try AudioToolbox.clock(clock).setRate(rate) } }
@_cdecl("CAClockGetPlayRate") public func clockRate(_ clock: CAClockRef?, _ rate: UnsafeMutablePointer<Double>?) -> OSStatus { status { try give(rate, try AudioToolbox.clock(clock).rate) } }
@_cdecl("CAClockGetCurrentTempo")
public func clockTempo(_ clock: CAClockRef?, _ tempo: UnsafeMutablePointer<Double>?, _ time: UnsafeMutablePointer<CAClockTime>?) -> OSStatus {
    status {
        let now = try AudioToolbox.clock(clock).tempo
        try give(tempo, now.tempo)
        time?.pointee = CAClockTime()
        time?.pointee.format = .beats
        time?.pointee.time.beats = now.beat
    }
}
@_cdecl("CAClockSetCurrentTempo")
public func setClockTempo(_ clock: CAClockRef?, _ tempo: Double, _ time: UnsafePointer<CAClockTime>?) -> OSStatus { status { try AudioToolbox.clock(clock).setTempo(tempo) } }
@_cdecl("CAClockSecondsToSMPTETime")
public func filmTime(_ clock: CAClockRef?, _ seconds: Double, _ parts: UInt16, _ time: UnsafeMutablePointer<SMPTETime>?) -> OSStatus {
    status { try give(time, try AudioToolbox.clock(clock).film(seconds, parts: parts)) }
}
@_cdecl("CAClockSMPTETimeToSeconds")
public func seconds(_ clock: CAClockRef?, _ time: UnsafePointer<SMPTETime>?, _ seconds: UnsafeMutablePointer<Double>?) -> OSStatus {
    status { try give(seconds, try AudioToolbox.clock(clock).seconds(try present(time))) }
}
@_cdecl("CAClockBeatsToBarBeatTime")
public func clockBarTime(_ clock: CAClockRef?, _ beats: Double, _ parts: UInt16, _ time: UnsafeMutablePointer<CABarBeatTime>?) -> OSStatus {
    status { try give(time, barTime(try AudioToolbox.clock(clock).meter, beats, parts: UInt32(parts))) }
}
@_cdecl("CAClockBarBeatTimeToBeats")
public func clockBeats(_ clock: CAClockRef?, _ time: UnsafePointer<CABarBeatTime>?, _ beats: UnsafeMutablePointer<Double>?) -> OSStatus {
    status { try give(beats, AudioToolbox.beats(try AudioToolbox.clock(clock).meter, try present(time))) }
}
/// A clock only follows itself, so that nothing in the messages concerns it.
@_cdecl("CAClockParseMIDI") public func parseMIDI(_ clock: CAClockRef?, _ list: UnsafeRawPointer?) -> OSStatus { status { _ = try AudioToolbox.clock(clock) } }
