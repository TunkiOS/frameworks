import Foundation
import MobileTimerPrivate

/// Holds the values, because a class can't have a stored property of another module's type.
private final class AlarmBox {
    var record: AlarmRecord
    init(_ time: AlarmTime) { record = AlarmRecord(id: UUID(), time: time) }
}

@objc @implementation
extension MTAlarm {
    private final let box: AlarmBox
    @nonobjc final var record: AlarmRecord {
        get { box.record }
        set { box.record = newValue }
    }

    @objc(initWithHour:minute:)
    init(hour: UInt, minute: UInt) {
        box = AlarmBox(AlarmTime(hour: hour, minute: minute))
        super.init()
        sound = .defaultSound(for: .alarm)
    }
    public override convenience init() {
        let now = Calendar.current.dateComponents([.hour, .minute], from: .now)
        self.init(hour: UInt(now.hour ?? 0), minute: UInt(now.minute ?? 0))
    }
    // QUIRK: these make a plain alarm, although one is meant to be changed, and its setters work. Observed on macOS 27.0;
    // testAlarms in Tests/main.swift pins it.
    @objc(alarm)
    class func now() -> Self { unsafeDowncast(MTAlarm(), to: self) }
    @objc(alarmWithHour:minute:)
    class func alarm(withHour hour: UInt, minute: UInt) -> Self { unsafeDowncast(MTAlarm(hour: hour, minute: minute), to: self) }
    class func defaultSnoozeDuration() -> UInt { AlarmRecord(id: UUID(), time: AlarmTime(hour: 0, minute: 0)).snoozeMinutes }

    var alarmID: UUID { record.id }
    func alarmIDString() -> String { record.id.uuidString }
    var alarmURL: URL { URL(string: "x-apple-clock:alarm?id=" + alarmIDString())! }

    var hour: UInt { get { record.time.hour } set { record.time.hour = newValue } }
    var minute: UInt { get { record.time.minute } set { record.time.minute = newValue } }
    var repeatSchedule: MTAlarmRepeatSchedule { get { MTAlarmRepeatSchedule(rawValue: record.time.days) } set { record.time.days = newValue.rawValue } }
    var repeats: Bool { record.time.days != 0 }
    @objc(enabled) var isEnabled: Bool { @objc(isEnabled) get { record.isEnabled } @objc(setEnabled:) set { record.isEnabled = newValue } }
    // QUIRK: an empty title is none. Observed on macOS 27.0; testAlarms in Tests/main.swift pins it.
    var title: String? { get { record.title } set { record.title = newValue.flatMap { $0.isEmpty ? nil : $0 } } }
    var displayTitle: String { record.title ?? "Alarm" }
    var sound: MTSound? { get { record.sound.map(MTSound.init) } set { record.sound = newValue?.record } }

    var allowsSnooze: Bool { get { record.allowsSnooze } set { record.allowsSnooze = newValue } }
    var snoozeDuration: UInt { get { record.snoozeMinutes } set { record.snoozeMinutes = newValue } }
    var snoozeFireDate: Date? { get { record.snooze } set { record.snooze = newValue } }
    var firedDate: Date? { get { record.fired } set { record.fired = newValue } }
    var dismissedDate: Date? { get { record.dismissed } set { record.dismissed = newValue } }
    var lastModifiedDate: Date? { get { record.modified } set { record.modified = newValue } }
    @objc(firing) var isFiring: Bool { @objc(isFiring) get { record.isFiring } }
    @objc(snoozed) var isSnoozed: Bool { @objc(isSnoozed) get { record.isSnoozed } }

    var nextFireDate: Date? { nextFireDate(after: .now) }
    @objc(nextFireDateAfterDate:)
    func nextFireDate(after date: Date) -> Date? { record.next(after: date, calendar: .current) }

    @objc(isEqualToAlarm:)
    func isEqual(to alarm: MTAlarm?) -> Bool { alarm?.record == record }
    @objc(isEqualIgnoringLastModifiedDate:)
    func isEqualIgnoringLastModifiedDate(_ alarm: MTAlarm?) -> Bool {
        var other = alarm?.record
        other?.modified = record.modified
        return other == record
    }
    public override func isEqual(_ object: Any?) -> Bool { isEqual(to: object as? MTAlarm) }
    public override var hash: Int { record.id.hashValue }
    @objc(compare:)
    func compare(_ alarm: MTAlarm) -> ComparisonResult {
        let (mine, other) = (hour * 60 + minute, alarm.hour * 60 + alarm.minute)
        return mine < other ? .orderedAscending : mine > other ? .orderedDescending : .orderedSame
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone? = nil) -> Any { MTAlarm(record) }
    @objc(mutableCopyWithZone:)
    func mutableCopy(with zone: NSZone? = nil) -> Any {
        let alarm = MTMutableAlarm(hour: hour, minute: minute)
        alarm.record = record
        return alarm
    }
    public override var description: String {
        "<\(type(of: self)): \(displayTitle), \(hour):\(minute), days \(record.time.days), \(isEnabled ? "on" : "off"), \(alarmIDString())>"
    }
}

extension MTAlarm {
    convenience init(_ record: AlarmRecord) {
        self.init(hour: record.time.hour, minute: record.time.minute)
        self.record = record
    }
}

@objc @implementation
extension MTMutableAlarm {}
