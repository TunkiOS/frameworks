import Foundation
import MobileTimer
import NetAppsUtilities

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func result<Value>(_ future: NAFuture, as type: Value.Type = Value.self) -> Value? {
    check(future.isFinished, "future")
    var result: Value?
    future.addSuccessBlock { result = $0 as? Value }
    return result
}
func wait(_ seconds: Double = 0.05) { RunLoop.main.run(until: .now + seconds) }
func wait(for what: String, line: Int = #line, _ isDone: () -> Bool) {
    let end = Date.now + 10
    while !isDone(), .now < end { wait(0.02) }
    check(isDone(), what, line: line)
}
let silence = MTSound.toneSound(withIdentifier: "<none>", vibrationIdentifer: nil, volume: nil)

// MARK: Values. Those of Apple's framework on macOS 27.0, on which these tests pass too.

// What Apple's functions answer on macOS 27.0.
func testFunctions() {
    for (seconds, short, long, hours) in [(0, "00:00", "00:00.00", false), (0.999, "00:00", "00:00.99", false), (61.5, "01:01", "01:01.50", false),
                                          (3599.99, "59:59", "59:59.98", false), (3600, "1:00:00", "1:00:00.00", true),
                                          (3661.25, "1:01:01", "1:01:01.25", true), (360000, "100:00:00", "100:00:00.00", true),
                                          (-4000, "00:00", "00:00.00", false)] {
        var hasHours = ObjCBool(!hours)
        check(FormatTime(seconds, &hasHours, false) == short && hasHours.boolValue == hours, "\(seconds) seconds")
        hasHours = ObjCBool(!hours)
        check(FormatTime(seconds, &hasHours, true) == long && hasHours.boolValue == hours, "\(seconds) seconds with hundredths")
        check(FormatTime(seconds, nil, false) == short, "\(seconds) seconds without an answer")
    }
    check(abs(MTCurrentDateProvider()().timeIntervalSinceNow) < 1, "the time now")
    check(MTCurrentDateProvider() as AnyObject === MTCurrentDateProvider() as AnyObject, "one provider")
}

func testSounds() {
    let tone = MTSound.toneSound(withIdentifier: "system:Radar", vibrationIdentifer: "v", volume: 0.5)
    check(tone.soundType == .tone && tone.toneIdentifier == "system:Radar" && tone.vibrationIdentifier == "v" && tone.soundVolume == 0.5, "tone")
    check(tone.mediaItemIdentifier == nil && !tone.isSilent() && silence.isSilent(), "silence")
    let song = MTSound.songSound(withIdentifier: 12, vibrationIdentifier: nil, volume: 1)
    check(song.soundType == .song && song.mediaItemIdentifier == 12 && song.toneIdentifier == nil && song != tone, "song")
    let quiet = tone.updatingVolume(0.2)
    check(quiet.soundVolume == 0.2 && quiet.toneIdentifier == "system:Radar" && quiet != tone && quiet.updatingVolume(0.5) == tone, "volume")
    check((tone.copy() as! MTSound) === tone, "copy")
    let names = [MTSoundCategory.alarm, .timer, .goToSleep, .wakeUp].map(MTSound.description(for:))
    check(names == ["Alarm", "Timer", "GoToSleep", "WakeUp"], "categories")
}

func testTimers() {
    let timer = MTMutableTimer(state: .stopped, duration: 60)
    check(timer.state == .stopped && timer.duration == 60 && timer.remainingTime == 60 && timer.fireDate == nil, "new")
    check(timer.title == nil && timer.displayTitle == "Timer" && timer.hasDefaultTitle && timer.sound != nil && timer.lastModifiedDate == nil, "defaults")
    check(timer.timerURL.absoluteString == "x-apple-clock:timer?id=" + timer.timerIDString && timer.timerIDString == timer.timerID.uuidString, "address")

    let running = timer.timerByUpdating(with: .running)
    check(running.state == .running && running.timerID == timer.timerID && abs(running.fireDate!.timeIntervalSinceNow - 60) < 1 && timer.state == .stopped, "running")
    wait(0.1)
    let paused = running.timerByUpdating(with: .paused)
    let left = paused.remainingTime
    check(left < 60 && left > 50 && paused.fireDate == nil, "paused")
    wait(0.05)
    check(paused.remainingTime == left && paused.timerByUpdating(with: .stopped).remainingTime == 60, "stopped")
    check(paused.timerByRestarting().state == .running && paused.timerByRestarting().remainingTime > left, "restarted")
    paused.duration = 5
    check(paused.duration == 60, "duration while paused")
    timer.duration = 7
    timer.title = "Tea"
    check(timer.remainingTime == 7 && timer.displayTitle == "Tea" && !timer.hasDefaultTitle, "changed")

    let copy = timer.copy() as! MTTimer, mutable = copy.mutableCopy() as! MTTimer
    check(!(copy is MTMutableTimer) && mutable is MTMutableTimer && copy.isEqualIgnoringLastModifiedDate(timer) && mutable.title == "Tea", "copies")
    check(MTTimer(state: .running, duration: 60).compare(MTTimer(state: .running, duration: 30)) == .orderedDescending, "order")
    check([.unknown, .stopped, .paused, .running].map { MTTimer.isActiveTimer(MTTimer(state: $0, duration: 1)) } == [false, false, true, true], "active")
    check([.unknown, .stopped, .paused, .running].map(MTTimer.description(for:)) == ["Unknown", "Stopped", "Paused", "Running"], "states")
    check(MTTimer(state: .running, duration: -4).remainingTime == 0 && MTTimer().state == .unknown && MTTimer().sound == nil, "odd ones")

    let tea = MTTimerDuration(title: "Tea", duration: 180, sound: silence)
    check(tea == MTTimerDuration(title: "Tea", duration: 180) && tea != MTTimerDuration(title: "Egg", duration: 180) && tea.lastModified != nil, "durations")
    check(MTTimerDuration(title: nil, duration: 5).sound != nil, "duration's sound")
}

func testAlarms() {
    let alarm = MTAlarm.alarm(withHour: 7, minute: 30)
    check(!(alarm is MTMutableAlarm) && alarm.hour == 7 && alarm.minute == 30 && alarm.isEnabled && !alarm.repeats && alarm.repeatSchedule == [], "new")
    check(alarm.allowsSnooze && alarm.snoozeDuration == 9 && alarm.title == nil && alarm.displayTitle == "Alarm" && alarm.sound != nil, "defaults")
    check(!alarm.isFiring && !alarm.isSnoozed && alarm.alarmURL.absoluteString == "x-apple-clock:alarm?id=" + alarm.alarmID.uuidString, "address")
    check(MTAlarm.defaultSnoozeDuration() == 9 && alarm.compare(.alarm(withHour: 8, minute: 0)) == .orderedAscending, "order")
    check(alarm.isEqual(alarm.copy()) && alarm != MTAlarm.alarm(withHour: 7, minute: 30), "equality")

    let other = alarm.mutableCopy() as! MTAlarm
    check(other is MTMutableAlarm && !(other.copy() is MTMutableAlarm) && other.isEqual(to: alarm), "copies")
    other.title = ""
    check(other.title == nil && other == alarm, "empty title")
    other.title = "Up"
    check(other.displayTitle == "Up" && other != alarm && alarm.title == nil, "title")
    alarm.hour = 5
    check(alarm.hour == 5, "a plain one can be changed")

    let calendar = Calendar.current, noon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12))!
    func next(_ hour: UInt, _ minute: UInt, _ days: MTAlarmRepeatSchedule = []) -> DateComponents {
        let alarm = MTMutableAlarm(hour: hour, minute: minute)
        alarm.repeatSchedule = days
        return calendar.dateComponents([.day, .hour, .minute], from: alarm.nextFireDate(after: noon)!)
    }
    check(next(7, 30) == DateComponents(day: 24, hour: 7, minute: 30) && next(12, 1) == DateComponents(day: 23, hour: 12, minute: 1), "next")
    check(next(12, 0, .monday) == DateComponents(day: 28, hour: 12, minute: 0) && next(12, 1, [.wednesday, .sunday]).day == 23, "days")

    other.snoozeFireDate = .now + 60
    check(other.isSnoozed && !other.isFiring && other.nextFireDate == other.snoozeFireDate && other.nextFireDate(after: .now + 61) == nil, "snoozed")
    other.snoozeFireDate = nil
    other.firedDate = .now
    check(other.isFiring, "firing")
    other.dismissedDate = .now + 1
    check(!other.isFiring, "dismissed")
}

func testStopwatches() {
    let stopwatch = MTMutableStopwatch(id: "X")
    check(stopwatch.identifier == "X" && stopwatch.state == .stopped && stopwatch.laps == [] && stopwatch.startDate == nil && stopwatch.offset == 0, "new")
    (stopwatch.laps, stopwatch.state, stopwatch.offset) = ([2, 3], .paused, 1)
    let copy = stopwatch.copy() as! MTStopwatch
    check(!(copy is MTMutableStopwatch) && copy.laps == [2, 3] && copy.identifier == "X" && copy.isEqual(stopwatch) && copy.mutableCopy() is MTMutableStopwatch, "copies")
    check([.stopped, .paused, .running].map(MTStopwatch.description(for:)) == ["Stopped", "Paused", "Running"], "states")
}

func testCities() {
    let own = WorldClockCity(timeZone: "Europe/Paris", countryCode: "FR", name: "Ville", countryName: "Pays", unlocalizedName: "Town", unlocalizedCountryName: "Land")
    check(own.name == "Ville" && own.countryName == "Pays" && own.unlocalizedCityName == "Town" && own.unlocalizedCountryName == "Land", "names")
    check(own.countryCode == "FR" && own.timeZone == "Europe/Paris" && own.alCity == nil && own.alCityId == nil, "values")
    check(own.idUrl?.absoluteString == "x-apple-clock:world-clock?ccid=Europe/Paris$FR$Town", "address")
    check(own.properties["type"] as? Int == 1 && WorldClockCity(properties: own.properties) == own, "properties")

    let city = WorldClockCity(alCity: ALCityManager.shared().cities(matchingName: "London").first!)
    check(city.name == "London" && city.timeZone == "Europe/London" && city.countryCode == "GB" && city.properties["type"] as? Int == 2, "London")
    check(WorldClockCity(alCityIdentifier: city.alCityId!.int32Value) == city && city.idUrl?.absoluteString == "x-apple-clock:world-clock?alcid=\(city.alCityId!)", "number")
    check(WorldClockCity(properties: city.properties) == city && WorldClockCity.isWorldClockCityProperties(city.properties) && !WorldClockCity.isWorldClockCityProperties([:]), "saved")
    check(WorldClockMaximumCount == 24, "limit")
}

func testTimeTexts() {
    let formatting = MTDateFormatting.sharedInstance(), noon = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 15, minute: 9))!
    guard Locale.current.identifier.hasPrefix("en_US"), !formatting.use24HourTime else { return print("The system writes times in another way: skipped") }
    var word: NSString?
    check(formatting.localizedTimeString(from: noon, timeDesignator: &word) == "3:09" && word == "PM" && !formatting.timeDesignatorAppearsBeforeTime, "text")
}

// MARK: Managers. Not on Apple's framework, whose managers have the person's own timers and alarms.

/// Follows both kinds of data sources. It doesn't say so, and still is told.
final class Observer: NSObject {
    var calls: [String] = []
    @objc(dataSourceDidReload:) func reloaded(_ source: Any) { calls.append("reload") }
    @objc(dataSource:didAddTimers:) func added(_ source: Any, timers: [MTTimer]) { calls.append("add \(timers.count)") }
    @objc(dataSource:didUpdateAlarms:) func updated(_ source: Any, alarms: [MTAlarm]) { calls.append("update \(alarms.count)") }
    @objc(dataSourceDidReloadRecentDurations:) func reloadedRecent(_ source: Any) { calls.append("recent") }
}
/// The names of the notifications of a manager.
final class Notes {
    var names: [Notification.Name] = []
    private var token: (any NSObjectProtocol)?
    init(_ manager: AnyObject) {
        token = NotificationCenter.default.addObserver(forName: nil, object: manager, queue: nil) { [unowned self] in names.append($0.name) }
    }
    deinit { NotificationCenter.default.removeObserver(token!) }
}

func testTimerManager() {
    let manager = MTTimerManager(), notes = Notes(manager), source = MTTimerDataSource(timerManager: MTTimerManager(appIntentDonations: false)), observer = Observer()
    source.registerObserver(observer)
    let timer = MTMutableTimer(state: .running, duration: 0.3)
    (timer.title, timer.sound) = ("Tea", silence)
    check(result(manager.addTimer(timer), as: MTTimer.self)?.lastModifiedDate != nil && observer.calls == [], "add")
    check(notes.names.contains(.MTTimerManagerTimersAdded) && notes.names.contains(.MTTimerManagerTimersChanged) && notes.names.contains(.MTTimerManagerNextTimerChanged), "notes")
    wait()
    check(observer.calls.contains("add 1") && observer.calls.contains("reload") && observer.calls.contains("recent"), "observer")
    check(source.numberOfTimers == 1 && source.numberOfActiveTimers == 1 && source.row(for: timer) == 0 && source.row(for: MTTimer()) == UInt(NSNotFound), "rows")
    check(source.activeTimer(atRow: 0)?.title == "Tea" && source.timer(atRow: 9) == nil, "a row")
    check(source.getRecentDurations().map(\.duration) == [0.3] && source.getLatestDuration()?.title == "Tea", "recent")

    wait(for: "the end") { notes.names.contains(.MTTimerManagerTimerFired) }
    let over = manager.timerSync(withIdentifier: timer.timerIDString)
    check(over?.state == .stopped && over?.firedDate != nil && over?.dismissedDate == nil, "over")
    check(result(manager.dismissTimer(withIdentifier: timer.timerIDString), as: MTTimer.self)?.dismissedDate != nil, "dismissed")
    check(notes.names.contains(.MTTimerManagerFiringTimerDismissed) && result(manager.dismissTimer(withIdentifier: "x"), as: NSNull.self) != nil, "dismissed notes")
    _ = manager.repeatTimer(withIdentifier: timer.timerIDString)
    check(manager.timersSync().map(\.state) == [.running], "repeated")
    _ = source.remove(timer)
    check(source.numberOfTimers == 0 && manager.timersSync() == [], "removed")
    source.unregisterObserver(observer)
    _ = manager.removeRecentDuration(MTTimerDuration(title: "Tea", duration: 0.3))
    check(source.getRecentDurations() == [], "recent removed")
}

func testAlarmManager() {
    let manager = MTAlarmManager(), notes = Notes(manager), source = MTAlarmDataSource(alarmManager: manager), observer = Observer()
    source.registerObserver(observer)
    func alarm(_ hour: UInt) -> MTMutableAlarm {
        let alarm = MTMutableAlarm(hour: hour, minute: 0)
        alarm.sound = silence
        return alarm
    }
    let (nine, seven) = (alarm(9), alarm(7))
    _ = source.add(nine)
    _ = source.add(seven)
    check(source.numberOfAlarms == 2 && source.alarm(atRow: 0)?.hour == 7 && source.rowForAlarm(with: nine.alarmID) == 1 && manager.index(for: nine) == 1, "sorted")
    seven.isEnabled = false
    _ = source.update(seven)
    check(manager.nextAlarmSync()?.alarmID == nine.alarmID && manager.nextAlarms(forDateSync: .now, maxCount: 9).count == 1, "next")
    wait()
    check(observer.calls.contains("update 1") && observer.calls.contains("reload"), "observer")

    // A snooze is the quickest way for an alarm to go off.
    nine.snoozeFireDate = .now + 0.2
    _ = manager.updateAlarm(nine)
    check(manager.alarm(withIDString: nine.alarmIDString())?.isSnoozed == true, "snooze kept")
    wait(for: "an alarm") { notes.names.contains(.MTAlarmManagerAlarmFired) }
    func now() -> MTAlarm { manager.alarm(withIDString: nine.alarmIDString())! }
    check(now().isFiring && !now().isEnabled && !now().isSnoozed, "firing")
    _ = manager.snoozeAlarm(withIdentifier: nine.alarmIDString())
    check(now().isSnoozed && now().isEnabled && abs(now().snoozeFireDate!.timeIntervalSinceNow - 540) < 2, "snoozed")
    _ = manager.dismissAlarm(withIdentifier: nine.alarmIDString())
    check(!now().isSnoozed && !now().isEnabled && notes.names.contains(.MTAlarmManagerFiringAlarmDismissed), "dismissed")
    for alarm in manager.alarmsSync() { _ = manager.removeAlarm(alarm) }
    check(manager.alarmCount == 0 && manager.nextAlarmSync() == nil, "removed")
}

func testStopwatchManager() {
    let manager = MTStopwatchManager(), notes = Notes(manager)
    let stopwatch = result(manager.getStopwatches(), as: [MTStopwatch].self)![0].mutableCopy() as! MTStopwatch
    stopwatch.state = .running
    _ = manager.didStartLapTimer(for: stopwatch, sender: nil)
    check(result(MTStopwatchManager().getStopwatches(), as: [MTStopwatch].self) == [stopwatch.copy() as! MTStopwatch] && notes.names == [.MTStopwatchManagerDidStartLapTimer], "shared")
}

func testWorldClock() {
    let manager = WorldClockManager.shared()
    manager.loadCities()
    check(manager.cities.map(\.name) == ["Cupertino", "New York"] && !manager.checkIfCitiesModified() && manager.lastModified != nil, "first cities")
    let london = manager.cities(matchingName: "London")[0]
    check(manager.addCity(london) == 2 && manager.addCity(london) == 2 && manager.city(withIdUrl: london.idUrl) == london, "added")
    manager.moveCity(from: 0, to: 2)
    check(manager.cities.map(\.name) == ["New York", "London", "Cupertino"], "moved")
    manager.saveCities()
    manager.removeAllCities()
    manager.loadCities()
    check(manager.cities.map(\.name) == ["New York", "London", "Cupertino"], "saved")
    for city in manager.allCities().prefix(40) where manager.canAddCity() { _ = manager.addCity(city) }
    check(manager.cities.count == WorldClockMaximumCount, "full")
    manager.removeAllCities()
    manager.saveCities()
}

testFunctions()
testSounds()
testTimers()
testAlarms()
testStopwatches()
testCities()
testTimeTexts()
if ProcessInfo.processInfo.environment["ONLY_VALUES"] == nil {
    // The managers save in the preferences of this program.
    let domain = ProcessInfo.processInfo.processName
    UserDefaults.standard.removePersistentDomain(forName: domain)
    MTSound.setDefault(silence, for: .timer)
    check(MTSound.defaultSound(for: .timer) == silence, "default sound")
    MTSound.setDefault(nil, for: .timer)
    check(MTSound.defaultSound(for: .timer).toneIdentifier == "system:Radial", "usual sound")
    testTimerManager()
    testAlarmManager()
    testStopwatchManager()
    testWorldClock()
    wait()
    UserDefaults.standard.removePersistentDomain(forName: domain)
}
print("MobileTimer tests passed")
