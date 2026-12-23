import Foundation

/// What a timer or an alarm sounds like.
public struct SoundRecord: Codable, Equatable, Sendable {
    public var tone: String?
    /// The number of a song, in place of a tone.
    public var song: UInt64?
    public var vibration: String?
    public var volume: Double?

    public init(tone: String? = nil, song: UInt64? = nil, vibration: String? = nil, volume: Double? = nil) {
        (self.tone, self.song, self.vibration, self.volume) = (tone, song, vibration, volume)
    }
}

/// All there is to save of a timer.
public struct TimerRecord: Codable, Equatable, Sendable {
    public var id: UUID
    public var course: TimerCourse
    public var title: String?
    public var sound: SoundRecord?
    public var fired: Date?
    public var dismissed: Date?
    public var modified: Date?

    public init(id: UUID, course: TimerCourse, title: String? = nil, sound: SoundRecord? = nil, fired: Date? = nil, dismissed: Date? = nil, modified: Date? = nil) {
        (self.id, self.course, self.title, self.sound) = (id, course, title, sound)
        (self.fired, self.dismissed, self.modified) = (fired, dismissed, modified)
    }

    /// Whether it is over and nobody did anything about it.
    public var isFiring: Bool {
        guard let fired, course.phase == .stopped else { return false }
        return dismissed.map { $0 < fired } ?? true
    }

    /// It is over: it stops, and remembers when.
    public mutating func fire(now: Date) {
        course.move(to: .stopped, now: now)
        (fired, dismissed) = (now, nil)
    }
}

/// A duration that the person used or likes.
public struct DurationRecord: Codable, Equatable, Sendable {
    public var title: String?
    public var duration: Double
    public var sound: SoundRecord?
    public var modified: Date

    public init(title: String?, duration: Double, sound: SoundRecord?, modified: Date) {
        (self.title, self.duration, self.sound, self.modified) = (title, duration, sound, modified)
    }
    /// The same title and time, whatever the sound.
    public func isSame(as other: Self) -> Bool { title ?? "" == other.title ?? "" && duration == other.duration }
}

public extension [DurationRecord] {
    /// Puts one first. It is there once.
    mutating func remember(_ record: DurationRecord) {
        forget(record)
        insert(record, at: 0)
    }
    mutating func forget(_ record: DurationRecord) { removeAll { $0.isSame(as: record) } }
}

/// All there is to save of an alarm.
public struct AlarmRecord: Codable, Equatable, Sendable {
    public var id: UUID
    public var time: AlarmTime
    public var isEnabled = true
    public var allowsSnooze = true
    /// How long it is quiet after a snooze.
    public var snoozeMinutes: UInt = 9
    public var title: String?
    public var sound: SoundRecord?
    /// When it goes off again after a snooze.
    public var snooze: Date?
    public var fired: Date?
    public var dismissed: Date?
    public var modified: Date?

    public init(id: UUID, time: AlarmTime) { (self.id, self.time) = (id, time) }

    public var isSnoozed: Bool { snooze != nil }
    /// Whether it went off and nobody did anything about it.
    public var isFiring: Bool {
        guard let fired, !isSnoozed else { return false }
        return dismissed.map { $0 < fired } ?? true
    }

    /// The next time that it goes off, whether it is on or not. After a snooze, that is the only time.
    public func next(after date: Date, calendar: Calendar) -> Date? {
        if let snooze { return snooze > date ? snooze : nil }
        return time.next(after: date, calendar: calendar)
    }

    /// When to go off next, if it is on. `due` is when it last had to, which may be long ago.
    public func next(afterDue due: Date?, now: Date, calendar: Calendar) -> Date? {
        guard isEnabled else { return nil }
        // From `now`, an alarm that is a moment late would find its time again when the clocks go back.
        if let due, let next = next(after: due, calendar: calendar), next > now { return next }
        return next(after: now, calendar: calendar)
    }

    public mutating func fire(now: Date) {
        (fired, dismissed, snooze) = (now, nil, nil)
        // An alarm without days is for one time.
        if time.days == 0 { isEnabled = false }
    }
    /// Goes off again in some minutes, if it may.
    public mutating func snooze(now: Date) -> Bool {
        guard allowsSnooze, isFiring else { return false }
        (snooze, isEnabled) = (now + Double(snoozeMinutes) * 60, true)
        return true
    }
    public mutating func dismiss(now: Date) {
        if isSnoozed, time.days == 0 { isEnabled = false }
        (dismissed, snooze) = (now, nil)
    }
    /// The person changed it. A snooze only stays if it is still about the same time.
    public mutating func replace(_ previous: Self) {
        if !isEnabled || !allowsSnooze || time != previous.time { snooze = nil }
    }
}
