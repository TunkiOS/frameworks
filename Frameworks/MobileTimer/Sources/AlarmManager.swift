import Foundation
import MobileTimerPrivate
import NetAppsUtilities

private let keeper = Keeper<AlarmRecord>(
    key: "MobileTimerAlarms",
    names: .init(fired: .MTAlarmManagerAlarmFired, firingChanged: .MTAlarmManagerFiringAlarmChanged, dismissed: .MTAlarmManagerFiringAlarmDismissed,
                 nextChanged: .MTAlarmManagerNextAlarmChanged, changed: .MTAlarmManagerAlarmsUpdated, records: MTAlarmManagerAlarmsKey,
                 next: MTAlarmManagerNextAlarmKey),
    object: { MTAlarm($0) })

@objc @implementation
extension MTAlarmManager {
    class func warmUp() { _ = keeper }

    public override init() {
        super.init()
        keeper.add(manager: self)
    }
    @objc(initWithAppIntentDonations:)
    convenience init(appIntentDonations donatesAppIntents: Bool) { self.init() }

    func alarms() -> NAFuture { .future(withResult: alarmsSync()) }
    @objc(alarmsIncludingSleepAlarm:)
    func alarms(includingSleepAlarm includeSleepAlarm: Bool) -> NAFuture { alarms() }
    func alarmsSync() -> [MTAlarm] {
        keeper.records.sorted { ($0.time.hour, $0.time.minute, $0.id.uuidString) < ($1.time.hour, $1.time.minute, $1.id.uuidString) }.map(MTAlarm.init)
    }
    @objc(alarmsSyncIncludingSleepAlarm:)
    func alarmsSync(includingSleepAlarm includeSleepAlarm: Bool) -> [MTAlarm] { alarmsSync() }
    var alarmCount: UInt { UInt(keeper.records.count) }
    @objc(alarmAtIndex:)
    func alarm(at index: UInt) -> MTAlarm? { item(alarmsSync(), index) }
    @objc(indexForAlarm:)
    func index(for alarm: MTAlarm?) -> UInt { place(alarmsSync()) { $0.alarmID == alarm?.alarmID } }
    @objc(alarmWithIDString:)
    func alarm(withIDString identifier: String?) -> MTAlarm? { identifier.flatMap(UUID.init).flatMap { keeper[$0] }.map(MTAlarm.init) }

    func nextAlarm() -> NAFuture { .future(withResult: nextAlarmSync()) }
    func nextAlarmSync() -> MTAlarm? { nextAlarms(forDateSync: .now, maxCount: 1).first }
    @objc(nextAlarmsForDate:maxCount:)
    func nextAlarms(for date: Date, maxCount: UInt) -> NAFuture { .future(withResult: nextAlarms(forDateSync: date, maxCount: maxCount)) }
    @objc(nextAlarmsForDateSync:maxCount:)
    func nextAlarms(forDateSync date: Date, maxCount: UInt) -> [MTAlarm] { keeper.upcoming(after: date).prefix(Int(clamping: maxCount)).map(MTAlarm.init) }

    @objc(addAlarm:)
    func addAlarm(_ alarm: MTAlarm) -> NAFuture { put(alarm) }
    @objc(updateAlarm:)
    func updateAlarm(_ alarm: MTAlarm) -> NAFuture { put(alarm) }
    @objc(removeAlarm:)
    func removeAlarm(_ alarm: MTAlarm) -> NAFuture {
        if let removed = keeper.remove(alarm.alarmID) { tell(.MTAlarmManagerAlarmsRemoved, MTAlarm(removed)) }
        return .future(withResult: alarm)
    }
    @objc(snoozeAlarmWithIdentifier:)
    func snoozeAlarm(withIdentifier identifier: String) -> NAFuture {
        guard let quiet = UUID(uuidString: identifier).flatMap({ keeper.quiet($0) { $0.snooze(now: .now) } }) else { return .withNoResult() }
        return tell(.MTAlarmManagerAlarmsUpdated, MTAlarm(quiet))
    }
    @objc(dismissAlarmWithIdentifier:)
    func dismissAlarm(withIdentifier identifier: String) -> NAFuture {
        let quiet = UUID(uuidString: identifier).flatMap { id in
            keeper.quiet(id) { record in
                guard record.isFiring || record.isSnoozed else { return false }
                record.dismiss(now: .now)
                return true
            }
        }
        guard let quiet else { return .withNoResult() }
        keeper.postDismissed(quiet)
        return tell(.MTAlarmManagerAlarmsUpdated, MTAlarm(quiet))
    }

    @nonobjc private final func put(_ alarm: MTAlarm) -> NAFuture {
        var record = alarm.record
        if let previous = keeper[record.id] { record.replace(previous) }
        record.modified = .now
        let isNew = keeper.put(record)
        return tell(isNew ? .MTAlarmManagerAlarmsAdded : .MTAlarmManagerAlarmsUpdated, MTAlarm(record))
    }
    @nonobjc @discardableResult private final func tell(_ name: Notification.Name, _ alarm: MTAlarm) -> NAFuture {
        for name in [name, .MTAlarmManagerAlarmsChanged] { keeper.post(name, [MTAlarmManagerAlarmsKey: [alarm]]) }
        return .future(withResult: alarm)
    }
}
