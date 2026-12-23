import Foundation
import NetAppsUtilities

/// The item in a place, or nil.
func item<Item>(_ items: [Item], _ index: UInt) -> Item? { index < UInt(items.count) ? items[Int(index)] : nil }
/// The place of an item, or NSNotFound.
func place<Item>(_ items: [Item], _ isIt: (Item) -> Bool) -> UInt { UInt(items.firstIndex(where: isIt) ?? NSNotFound) }

/// The items of a data source, and who wants to know about them.
private final class Listing<Item>: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [Item] = []
    private let observers = NSHashTable<AnyObject>.weakObjects()
    private var tokens: [any NSObjectProtocol] = []

    var items: [Item] {
        get { lock.withLock { stored } }
        set { lock.withLock { stored = newValue } }
    }
    func add(_ observer: Any) { lock.withLock { observers.add(observer as AnyObject) } }
    func remove(_ observer: Any) { lock.withLock { observers.remove(observer as AnyObject) } }
    func tell(_ call: @escaping (AnyObject) -> Void) {
        nonisolated(unsafe) let call = call
        DispatchQueue.main.async { [self] in lock.withLock { observers.allObjects }.forEach(call) }
    }

    func follow(_ names: [Notification.Name], of manager: AnyObject, _ block: @escaping (Notification) -> Void) {
        nonisolated(unsafe) let block = block
        tokens += names.map { NotificationCenter.default.addObserver(forName: $0, object: manager, queue: nil) { block($0) } }
    }
    func followNothing() {
        tokens.forEach(NotificationCenter.default.removeObserver)
        tokens = []
    }
    deinit { followNothing() }
}

@objc @implementation
extension MTTimerDataSource {
    private final let listing = Listing<MTTimer>()
    var timerManager: MTTimerManager { didSet { follow() } }

    @objc(initWithTimerManager:)
    init(timerManager: MTTimerManager) {
        self.timerManager = timerManager
        super.init()
        follow()
    }
    @nonobjc private final func follow() {
        listing.followNothing()
        listing.follow([.MTTimerManagerTimersAdded, .MTTimerManagerTimersUpdated, .MTTimerManagerTimersRemoved, .MTTimerManagerStateReset], of: timerManager) { [weak self] note in
            guard let self else { return }
            let timers = note.userInfo?[MTTimerManagerTimersKey] as? [MTTimer] ?? []
            load()
            listing.tell { observer in
                switch note.name {
                case .MTTimerManagerTimersAdded: observer.dataSource?(self, didAdd: timers)
                case .MTTimerManagerTimersUpdated: observer.dataSource?(self, didUpdate: timers)
                case .MTTimerManagerTimersRemoved: observer.dataSource?(self, didRemove: timers)
                default: break
                }
            }
            tellReload()
        }
        listing.follow([.MTTimerManagerRecentDurationsUpdated, .MTTimerManagerFavoriteDurationsUpdated, .MTTimerManagerLatestDurationUpdated], of: timerManager) { [weak self] note in
            guard let self else { return }
            listing.tell { observer in
                switch note.name {
                case .MTTimerManagerRecentDurationsUpdated: observer.dataSourceDidReloadRecentDurations?(self)
                case .MTTimerManagerFavoriteDurationsUpdated: observer.dataSourceDidReloadFavoriteDurations?(self)
                default: observer.dataSourceDidReloadLatestDuration?(self)
                }
            }
        }
    }
    @nonobjc private final func load() { listing.items = timerManager.timersSync() }
    @nonobjc private final func tellReload() { listing.tell { [self] in $0.dataSourceDidReload?(self) } }

    @objc(registerObserver:)
    func registerObserver(_ observer: Any) { listing.add(observer) }
    @objc(unregisterObserver:)
    func unregisterObserver(_ observer: Any) { listing.remove(observer) }

    func reloadTimers() -> NAFuture {
        load()
        tellReload()
        return .withNoResult()
    }
    func reloadTimerDurations() {
        listing.tell { [self] observer in
            observer.dataSourceDidReloadRecentDurations?(self)
            observer.dataSourceDidReloadFavoriteDurations?(self)
            observer.dataSourceDidReloadLatestDuration?(self)
        }
    }

    @nonobjc private final var active: [MTTimer] { listing.items.filter(MTTimer.isActiveTimer) }
    var numberOfTimers: UInt { UInt(listing.items.count) }
    var numberOfActiveTimers: UInt { UInt(active.count) }
    @objc(timerAtRow:)
    func timer(atRow row: UInt) -> MTTimer? { item(listing.items, row) }
    @objc(activeTimerAtRow:)
    func activeTimer(atRow row: UInt) -> MTTimer? { item(active, row) }
    @objc(rowForTimer:)
    func row(for timer: MTTimer?) -> UInt { rowForTimer(with: timer?.timerID) }
    @objc(rowForTimerWithID:)
    func rowForTimer(with timerID: UUID?) -> UInt { place(listing.items) { $0.timerID == timerID } }

    @objc(addTimer:)
    func add(_ timer: MTTimer) -> NAFuture { add(timer, reload: true) }
    @objc(addTimer:reload:)
    func add(_ timer: MTTimer, reload: Bool) -> NAFuture { reloading(reload, timerManager.addTimer(timer)) }
    @objc(updateTimer:)
    func update(_ timer: MTTimer) -> NAFuture { update(timer, reload: true) }
    @objc(updateTimer:reload:)
    func update(_ timer: MTTimer, reload: Bool) -> NAFuture { reloading(reload, timerManager.updateTimer(timer)) }
    @objc(removeTimer:)
    func remove(_ timer: MTTimer) -> NAFuture { reloading(true, timerManager.removeTimer(timer)) }
    @nonobjc private final func reloading(_ isNeeded: Bool, _ future: NAFuture) -> NAFuture {
        if isNeeded { _ = reloadTimers() }
        return future
    }

    @nonobjc private final func durations(_ future: NAFuture) -> [MTTimerDuration] {
        var durations: [MTTimerDuration] = []
        future.addSuccessBlock { durations = $0 as? [MTTimerDuration] ?? ($0 as? MTTimerDuration).map { [$0] } ?? [] }
        return durations
    }
    func getRecentDurations() -> [MTTimerDuration] { durations(timerManager.recentDurations()) }
    func getFavoriteDurations() -> [MTTimerDuration] { durations(timerManager.favoriteDurations()) }
    func getDefaultDurations() -> [MTTimerDuration] { durations(timerManager.defaultDurations()) }
    func getLatestDuration() -> MTTimerDuration? { durations(timerManager.latestDuration()).first }
}

@objc @implementation
extension MTAlarmDataSource {
    private final let listing = Listing<MTAlarm>()
    var alarmManager: MTAlarmManager { didSet { follow() } }

    @objc(initWithAlarmManager:)
    init(alarmManager: MTAlarmManager) {
        self.alarmManager = alarmManager
        super.init()
        follow()
    }
    @nonobjc private final func follow() {
        listing.followNothing()
        listing.follow([.MTAlarmManagerAlarmsAdded, .MTAlarmManagerAlarmsUpdated, .MTAlarmManagerAlarmsRemoved, .MTAlarmManagerStateReset], of: alarmManager) { [weak self] note in
            guard let self else { return }
            let alarms = note.userInfo?[MTAlarmManagerAlarmsKey] as? [MTAlarm] ?? []
            load()
            listing.tell { observer in
                switch note.name {
                case .MTAlarmManagerAlarmsAdded: observer.dataSource?(self, didAdd: alarms)
                case .MTAlarmManagerAlarmsUpdated: observer.dataSource?(self, didUpdate: alarms)
                case .MTAlarmManagerAlarmsRemoved: observer.dataSource?(self, didRemove: alarms)
                default: break
                }
            }
            tellReload()
        }
    }
    @nonobjc private final func load() { listing.items = alarmManager.alarmsSync() }
    @nonobjc private final func tellReload() { listing.tell { [self] in $0.dataSourceDidReload?(self) } }

    @objc(registerObserver:)
    func registerObserver(_ observer: Any) { listing.add(observer) }
    @objc(unregisterObserver:)
    func unregisterObserver(_ observer: Any) { listing.remove(observer) }

    func reloadAlarms() -> NAFuture {
        load()
        tellReload()
        return .withNoResult()
    }
    var numberOfAlarms: UInt { UInt(listing.items.count) }
    @objc(alarmAtRow:)
    func alarm(atRow row: UInt) -> MTAlarm? { item(listing.items, row) }
    @objc(rowForAlarm:)
    func row(for alarm: MTAlarm?) -> UInt { rowForAlarm(with: alarm?.alarmID) }
    @objc(rowForAlarmWithID:)
    func rowForAlarm(with alarmID: UUID?) -> UInt { place(listing.items) { $0.alarmID == alarmID } }

    @objc(addAlarm:)
    func add(_ alarm: MTAlarm) -> NAFuture { reloading(true, alarmManager.addAlarm(alarm)) }
    @objc(updateAlarm:)
    func update(_ alarm: MTAlarm) -> NAFuture { update(alarm, reload: true) }
    @objc(updateAlarm:reload:)
    func update(_ alarm: MTAlarm, reload: Bool) -> NAFuture { reloading(reload, alarmManager.updateAlarm(alarm)) }
    @objc(removeAlarm:)
    func remove(_ alarm: MTAlarm) -> NAFuture { reloading(true, alarmManager.removeAlarm(alarm)) }
    @nonobjc private final func reloading(_ isNeeded: Bool, _ future: NAFuture) -> NAFuture {
        if isNeeded { _ = reloadAlarms() }
        return future
    }
}
