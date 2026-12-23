import Foundation
import MobileTimerPrivate
import NetAppsUtilities

private let keeper = Keeper<TimerRecord>(
    key: "MobileTimerTimers",
    names: .init(fired: .MTTimerManagerTimerFired, firingChanged: .MTTimerManagerFiringTimerChanged, dismissed: .MTTimerManagerFiringTimerDismissed,
                 nextChanged: .MTTimerManagerNextTimerChanged, changed: .MTTimerManagerTimersUpdated, records: MTTimerManagerTimersKey,
                 next: MTTimerManagerNextTimerKey),
    object: { MTTimer($0) })

/// A list of durations in the program's preferences.
private enum Durations: String {
    case recent = "MobileTimerRecentDurations", favorite = "MobileTimerFavoriteDurations", latest = "MobileTimerLatestDuration"

    var records: [DurationRecord] {
        UserDefaults.standard.data(forKey: rawValue).flatMap { try? PropertyListDecoder().decode([DurationRecord].self, from: $0) } ?? []
    }
    var objects: [MTTimerDuration] { records.map(MTTimerDuration.init) }
    private var name: Notification.Name {
        switch self {
        case .recent: .MTTimerManagerRecentDurationsUpdated
        case .favorite: .MTTimerManagerFavoriteDurationsUpdated
        case .latest: .MTTimerManagerLatestDurationUpdated
        }
    }
    func change(_ change: (inout [DurationRecord]) -> Void) {
        var records = records
        change(&records)
        UserDefaults.standard.set(try? PropertyListEncoder().encode(records), forKey: rawValue)
        keeper.post(name, [MTTimerManagerDurationsKey: records.map(MTTimerDuration.init)])
    }
}
private let defaultDurationKey = "MobileTimerDefaultDuration"

@objc @implementation
extension MTTimerManager {
    class func warmUp() { _ = keeper }
    class var defaultDuration: TimeInterval {
        get { UserDefaults.standard.object(forKey: defaultDurationKey) as? Double ?? 900 }
        set { UserDefaults.standard.set(newValue, forKey: defaultDurationKey) }
    }

    public override init() {
        super.init()
        keeper.add(manager: self)
    }
    @objc(initWithAppIntentDonations:)
    convenience init(appIntentDonations donatesAppIntents: Bool) { self.init() }

    func timers() -> NAFuture { .future(withResult: timersSync()) }
    func timersSync() -> [MTTimer] { keeper.records.map(MTTimer.init) }
    @objc(timerWithIdentifier:)
    func timer(withIdentifier identifier: String) -> NAFuture { .future(withResult: timerSync(withIdentifier: identifier)) }
    @objc(timerSyncWithIdentifier:)
    func timerSync(withIdentifier identifier: String) -> MTTimer? { UUID(uuidString: identifier).flatMap { keeper[$0] }.map(MTTimer.init) }
    func nextTimer() -> NAFuture { .future(withResult: keeper.upcoming(after: .now).first.map(MTTimer.init)) }

    @objc(addTimer:)
    func addTimer(_ timer: MTTimer) -> NAFuture { put(timer.record) }
    @objc(updateTimer:)
    func updateTimer(_ timer: MTTimer) -> NAFuture { put(timer.record) }
    @objc(removeTimer:)
    func removeTimer(_ timer: MTTimer) -> NAFuture {
        if let removed = keeper.remove(timer.timerID) { tell(.MTTimerManagerTimersRemoved, MTTimer(removed)) }
        return .future(withResult: timer)
    }
    @objc(dismissTimerWithIdentifier:)
    func dismissTimer(withIdentifier identifier: String) -> NAFuture {
        let quiet = UUID(uuidString: identifier).flatMap { id in
            keeper.quiet(id) { record in
                defer { record.dismissed = .now }
                return record.isFiring
            }
        }
        guard let quiet else { return .withNoResult() }
        keeper.postDismissed(quiet)
        return tell(.MTTimerManagerTimersUpdated, MTTimer(quiet))
    }
    @objc(repeatTimerWithIdentifier:)
    func repeatTimer(withIdentifier identifier: String) -> NAFuture {
        guard var record = UUID(uuidString: identifier).flatMap({ keeper[$0] }) else { return .withNoResult() }
        if record.isFiring { record.dismissed = .now }
        record.course.restart(now: .now)
        return put(record)
    }

    @nonobjc private final func put(_ timer: TimerRecord) -> NAFuture {
        var record = timer
        record.modified = .now
        let isNew = keeper.put(record)
        // What the person starts is what they may want again.
        if isNew, record.course.phase.isActive {
            let used = DurationRecord(title: record.title, duration: record.course.duration, sound: record.sound, modified: .now)
            Durations.recent.change { $0.remember(used) }
            Durations.latest.change { $0 = [used] }
        }
        return tell(isNew ? .MTTimerManagerTimersAdded : .MTTimerManagerTimersUpdated, MTTimer(record))
    }
    @nonobjc @discardableResult private final func tell(_ name: Notification.Name, _ timer: MTTimer) -> NAFuture {
        for name in [name, .MTTimerManagerTimersChanged] { keeper.post(name, [MTTimerManagerTimersKey: [timer]]) }
        return .future(withResult: timer)
    }

    func recentDurations() -> NAFuture { .future(withResult: Durations.recent.objects) }
    func favoriteDurations() -> NAFuture { .future(withResult: Durations.favorite.objects) }
    func defaultDurations() -> NAFuture { .future(withResult: [1, 3, 5, 10, 15, 30].map { MTTimerDuration(title: nil, duration: $0 * 60) }) }
    func latestDuration() -> NAFuture { .future(withResult: Durations.latest.objects.first) }
    @objc(addRecentDuration:)
    func addRecentDuration(_ duration: MTTimerDuration) -> NAFuture { change(.recent, duration) { $0.remember($1) } }
    @objc(removeRecentDuration:)
    func removeRecentDuration(_ duration: MTTimerDuration) -> NAFuture { change(.recent, duration) { $0.forget($1) } }
    @objc(addFavoriteDuration:)
    func addFavoriteDuration(_ duration: MTTimerDuration) -> NAFuture { change(.favorite, duration) { $0.remember($1) } }
    @objc(removeFavoriteDuration:)
    func removeFavoriteDuration(_ duration: MTTimerDuration) -> NAFuture { change(.favorite, duration) { $0.forget($1) } }
    @objc(saveLatestDuration:)
    func saveLatestDuration(_ duration: MTTimerDuration) -> NAFuture { change(.latest, duration) { $0 = [$1] } }

    @nonobjc private final func change(_ list: Durations, _ duration: MTTimerDuration, _ body: (inout [DurationRecord], DurationRecord) -> Void) -> NAFuture {
        list.change { body(&$0, duration.record) }
        return .future(withResult: duration)
    }
}
