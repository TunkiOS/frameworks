import Foundation
import MobileTimerPrivate

/// Holds the values, because a class can't have a stored property of another module's type.
private final class TimerBox {
    var record = TimerRecord(id: UUID(), course: TimerCourse(phase: .unknown, duration: 0, now: .now))
}
private extension MTTimerState {
    var phase: TimerPhase { TimerPhase(rawValue: rawValue) ?? .unknown }
}

@objc @implementation
extension MTTimer {
    private final let box = TimerBox()
    @nonobjc final var record: TimerRecord {
        get { box.record }
        set { box.record = newValue }
    }

    public override init() { super.init() }
    @objc(initWithState:duration:)
    convenience init(state: MTTimerState, duration: TimeInterval) {
        self.init()
        record.course = TimerCourse(phase: state.phase, duration: duration, now: .now)
        sound = .defaultSound(for: .timer)
    }

    var timerID: UUID { record.id }
    var timerIDString: String { record.id.uuidString }
    var timerURL: URL { URL(string: "x-apple-clock:timer?id=" + timerIDString)! }

    var state: MTTimerState {
        get { MTTimerState(rawValue: record.course.phase.rawValue) ?? .unknown }
        set { record.course.move(to: newValue.phase, now: .now) }
    }
    var duration: TimeInterval {
        get { record.course.duration }
        set { record.course.setDuration(newValue, now: .now) }
    }
    var remainingTime: TimeInterval { record.course.left(at: .now) }
    var fireDate: Date? { record.course.end }
    var title: String? { get { record.title } set { record.title = newValue } }
    var displayTitle: String { record.title.flatMap { $0.isEmpty ? nil : $0 } ?? "Timer" }
    var hasDefaultTitle: Bool { record.title?.isEmpty ?? true }
    var sound: MTSound? { get { record.sound.map(MTSound.init) } set { record.sound = newValue?.record } }
    var firedDate: Date? { get { record.fired } set { record.fired = newValue } }
    var dismissedDate: Date? { get { record.dismissed } set { record.dismissed = newValue } }
    var lastModifiedDate: Date? { get { record.modified } set { record.modified = newValue } }

    @nonobjc private final func changed(_ change: (inout TimerRecord) -> Void) -> MTMutableTimer {
        let timer = MTMutableTimer(state: .unknown, duration: 0)
        timer.record = record
        change(&timer.record)
        return timer
    }
    @objc(timerByUpdatingWithState:)
    func timerByUpdating(with state: MTTimerState) -> MTMutableTimer { changed { $0.course.move(to: state.phase, now: .now) } }
    @objc(timerByRestarting)
    func timerByRestarting() -> MTMutableTimer { changed { $0.course.restart(now: .now) } }

    @objc(isEqualToTimer:)
    func isEqual(to timer: MTTimer?) -> Bool { timer?.record == record }
    @objc(isEqualIgnoringLastModifiedDate:)
    func isEqualIgnoringLastModifiedDate(_ timer: MTTimer?) -> Bool {
        var other = timer?.record
        other?.modified = record.modified
        return other == record
    }
    public override func isEqual(_ object: Any?) -> Bool { isEqual(to: object as? MTTimer) }
    public override var hash: Int { record.id.hashValue }
    @objc(compare:)
    func compare(_ timer: MTTimer) -> ComparisonResult {
        let now = Date.now
        let (mine, other) = (record.course.left(at: now), timer.record.course.left(at: now))
        return mine < other ? .orderedAscending : mine > other ? .orderedDescending : .orderedSame
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { MTTimer(record) }
    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone? = nil) -> Any { changed { _ in } }

    @objc(isActiveTimer:)
    class func isActiveTimer(_ timer: MTTimer?) -> Bool { timer?.record.course.phase.isActive ?? false }
    @objc(descriptionForState:)
    class func description(for state: MTTimerState) -> String {
        switch state {
        case .unknown: "Unknown"
        case .stopped: "Stopped"
        case .paused: "Paused"
        case .running: "Running"
        @unknown default: "Invalid State"
        }
    }
    public override var description: String {
        "<\(type(of: self)): \(displayTitle), \(MTTimer.description(for: state)), \(remainingTime) of \(duration) s, \(timerIDString)>"
    }
}

extension MTTimer {
    convenience init(_ record: TimerRecord) {
        self.init()
        self.record = record
    }
}

@objc @implementation
extension MTMutableTimer {}

@objc @implementation
extension MTTimerDuration {
    var title: String?
    var duration: TimeInterval
    var sound: MTSound?
    private final var modified: NSDate?
    var lastModified: Date? { get { modified as Date? } set { modified = newValue as NSDate? } }

    @objc(initWithTitle:duration:)
    convenience init(title: String?, duration: TimeInterval) { self.init(title: title, duration: duration, sound: nil, lastModified: nil) }
    @objc(initWithTitle:duration:sound:)
    convenience init(title: String?, duration: TimeInterval, sound: MTSound?) { self.init(title: title, duration: duration, sound: sound, lastModified: nil) }
    @objc(initWithTitle:duration:sound:lastModified:)
    init(title: String?, duration: TimeInterval, sound: MTSound?, lastModified: Date?) {
        (self.title, self.duration, modified) = (title, duration, (lastModified ?? .now) as NSDate)
        self.sound = sound ?? .defaultSound(for: .timer)
        super.init()
    }

    @objc(isEqualToDuration:)
    func isEqual(to duration: MTTimerDuration?) -> Bool { duration?.record.isSame(as: record) ?? false }
    public override func isEqual(_ object: Any?) -> Bool { isEqual(to: object as? MTTimerDuration) }
    public override var hash: Int { duration.hashValue }
    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { MTTimerDuration(record) }
    public override var description: String { "<MTTimerDuration: \(title ?? "Timer"), \(duration) s>" }
}

extension MTTimerDuration {
    var record: DurationRecord { DurationRecord(title: title, duration: duration, sound: sound?.record, modified: lastModified ?? .now) }
    convenience init(_ record: DurationRecord) {
        self.init(title: record.title, duration: record.duration, sound: record.sound.map(MTSound.init), lastModified: record.modified)
    }
}
