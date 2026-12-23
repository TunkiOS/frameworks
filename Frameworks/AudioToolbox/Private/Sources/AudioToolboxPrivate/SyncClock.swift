/// A time of a film: hours, minutes, seconds, and frames with their parts.
public struct FilmTime: Equatable, Sendable {
    public var hours: Int, minutes: Int, seconds: Int, frames: Int, parts: Int
    public init(hours: Int = 0, minutes: Int = 0, seconds: Int = 0, frames: Int = 0, parts: Int = 0) {
        (self.hours, self.minutes, self.seconds, self.frames, self.parts) = (hours, minutes, seconds, frames, parts)
    }
    /// How many frames a second has in a format, and whether two of them are left out in most minutes. Nil if there is no such format.
    ///
    /// QUIRK: the formats of 29.97 and 59.94 frames are reckoned with 30 and 60 to a second. Seen in what CAClockSecondsToSMPTETime makes of
    /// some seconds, on macOS 27.0. Pinned by testClock.
    public static func rate(_ format: UInt32) -> (frames: Int, drops: Bool)? {
        switch format {
        case 0: (24, false)
        case 1: (25, false)
        case 2, 5: (30, true)
        case 3, 4: (30, false)
        case 6, 7: (60, false)
        default: nil
        }
    }
    public init(_ time: Double, format: UInt32, parts divisor: Int) {
        let (rate, drops) = Self.rate(format) ?? (30, false), exact = max(0, time) * Double(rate)
        var count = Int(exact + 1e-7)
        let rest = max(0, exact - Double(count))
        if drops {
            // Two numbers are left out in every minute but each tenth.
            let (tens, left) = (count / 17982, count % 17982)
            count += tens * 18 + (left < 2 ? 0 : (left - 2) / 1798 * 2)
        }
        self.init(hours: count / rate / 3600, minutes: count / rate / 60 % 60, seconds: count / rate % 60, frames: count % rate, parts: Int(rest * Double(divisor) + 1e-6))
    }
    public func time(format: UInt32, parts divisor: Int) -> Double {
        let (rate, drops) = Self.rate(format) ?? (30, false), minutes = hours * 60 + minutes
        var count = (minutes * 60 + seconds) * rate + frames
        if drops { count -= 2 * (minutes - minutes / 10) }
        return (Double(count) + Double(parts) / Double(max(1, divisor))) / Double(rate)
    }
}

/// A clock that starts and stops, at some speed, and counts seconds, beats and samples. The host's clock is given to it in seconds.
public struct SyncClock: Sendable {
    public enum Failure {
        public static let time = AudioError(-66805), rate = AudioError(-66806), format = AudioError(-66814)
    }
    /// Its time when the host's was `host`; while it stands, the first is all that counts.
    private var anchor = (seconds: 0.0, host: 0.0)
    public private(set) var isRunning = false, start = 0.0, rate = 1.0
    public var map = TempoMap(), meter = MeterMap(), filmOffset = 0.0, filmFormat: UInt32 = 3
    /// A tempo that was set while it ran, and where that was.
    private var ownTempo: (tempo: Double, seconds: Double, beats: Double)?
    public init() {}

    public func seconds(host: Double) -> Double { isRunning ? anchor.seconds + (host - anchor.host) * rate : anchor.seconds }
    /// The host's time at some seconds of it, as if it ran on.
    public func host(_ seconds: Double, now: Double) -> Double { (isRunning ? anchor.host : now) + (seconds - anchor.seconds) / rate }

    public mutating func set(_ seconds: Double) throws {
        guard !isRunning else { throw Failure.time }
        (anchor.seconds, start) = (seconds, seconds)
    }
    public mutating func begin(host: Double) {
        guard !isRunning else { return }
        (start, anchor.host, isRunning) = (anchor.seconds, host, true)
    }
    public mutating func end(host: Double) {
        anchor.seconds = seconds(host: host)
        (start, isRunning, ownTempo) = (anchor.seconds, false, nil)
    }
    public mutating func setRate(_ rate: Double, host: Double) throws {
        guard rate > 0, rate.isFinite else { throw Failure.rate }
        anchor = (seconds(host: host), host)
        self.rate = rate
    }
    /// Another tempo from now on, until it stops.
    public mutating func setTempo(_ tempo: Double, host: Double) throws {
        guard isRunning, tempo > 0 else { throw Failure.time }
        let now = seconds(host: host)
        ownTempo = (tempo, now, beats(now))
    }
    public func beats(_ seconds: Double) -> Double { ownTempo.map { $0.beats + (seconds - $0.seconds) * $0.tempo / 60 } ?? map.beats(seconds) }
    public func seconds(beats: Double) -> Double { ownTempo.map { $0.seconds + (beats - $0.beats) * 60 / $0.tempo } ?? map.seconds(beats) }
    /// The tempo at some moment, and the beat at which it began.
    public func tempo(host: Double) -> (tempo: Double, beat: Double) {
        if let ownTempo { return (ownTempo.tempo, ownTempo.beats) }
        let beats = beats(seconds(host: host)), change = map.changes.last { $0.beat <= beats } ?? map.changes[0]
        return (change.tempo, change.beat)
    }
}
