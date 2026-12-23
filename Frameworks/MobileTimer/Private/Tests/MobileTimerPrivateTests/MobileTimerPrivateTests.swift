import Foundation
import Testing
@testable import MobileTimerPrivate

private let start = Date(timeIntervalSinceReferenceDate: 800_000_000)
private let newYork: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/New_York")!
    return calendar
}()
private func day(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
    newYork.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

/// As Apple's MTTimer on macOS 27.0.
@Suite struct TimerCourses {
    @Test func startsPausesAndGoesOn() {
        var course = TimerCourse(phase: .stopped, duration: 60, now: start)
        #expect(course.left(at: start + 5) == 60 && course.end == nil && !course.phase.isActive)
        course.move(to: .running, now: start)
        #expect(course.end == start + 60 && course.left(at: start + 20) == 40 && course.left(at: start + 99) == 0)
        course.move(to: .running, now: start + 10)
        #expect(course.end == start + 60)
        course.move(to: .paused, now: start + 20)
        #expect(course.left(at: start + 50) == 40 && course.end == nil && course.phase.isActive)
        course.move(to: .running, now: start + 100)
        #expect(course.end == start + 140)
        course.restart(now: start + 110)
        #expect(course.end == start + 170)
        course.move(to: .stopped, now: start + 120)
        #expect(course.left(at: start + 120) == 60)
    }
    @Test func hasAllOfItsTimeWhenPausedFirst() {
        var course = TimerCourse(phase: .stopped, duration: 60, now: start)
        course.move(to: .paused, now: start)
        #expect(course.left(at: start) == 60)
        #expect(TimerCourse(phase: .paused, duration: 60, now: start).left(at: start) == 60)
        #expect(TimerCourse(phase: .unknown, duration: 60, now: start).left(at: start) == 0)
        #expect(TimerCourse(phase: .running, duration: -4, now: start).left(at: start) == 0)
    }
    @Test func changesItsDurationOnlyWhenStopped() {
        for (phase, expected) in [(TimerPhase.unknown, 60.0), (.stopped, 7), (.paused, 60), (.running, 60)] {
            var course = TimerCourse(phase: phase, duration: 60, now: start)
            course.setDuration(7, now: start)
            #expect(course.duration == expected)
        }
    }
    @Test func fires() {
        var timer = TimerRecord(id: UUID(), course: TimerCourse(phase: .running, duration: 5, now: start), dismissed: start)
        timer.fire(now: start + 5)
        #expect(timer.course.phase == .stopped && timer.fired == start + 5 && timer.dismissed == nil && timer.isFiring)
        var again = timer
        again.course.restart(now: start + 6)
        timer.dismissed = start + 6
        #expect(!timer.isFiring && !again.isFiring)
    }
}

/// The times are those that Apple's MTAlarm gave on macOS 27.0, in New York.
@Suite struct AlarmTimes {
    private let noon = day(2026, 12, 23, 12, 0)

    @Test func isTodayOrTomorrow() {
        #expect(AlarmTime(hour: 7, minute: 30).next(after: noon, calendar: newYork) == day(2026, 12, 24, 7, 30))
        #expect(AlarmTime(hour: 12, minute: 0).next(after: noon, calendar: newYork) == day(2026, 12, 24, 12, 0))
        #expect(AlarmTime(hour: 12, minute: 1).next(after: noon, calendar: newYork) == day(2026, 12, 23, 12, 1))
        #expect(AlarmTime(hour: 25, minute: 1).next(after: noon, calendar: newYork) == nil)
    }
    @Test func isOnItsDays() {
        // The 23rd is a Wednesday.
        for (bit, date) in [28, 29, 23, 24, 25, 26, 27].enumerated() {
            #expect(AlarmTime(hour: 12, minute: 1, days: 1 << UInt(bit)).next(after: noon, calendar: newYork) == day(2026, 12, date, 12, 1))
        }
        #expect(AlarmTime(hour: 12, minute: 1, days: 127).next(after: noon, calendar: newYork) == day(2026, 12, 23, 12, 1))
        #expect(AlarmTime(hour: 12, minute: 0, days: 0b11).next(after: noon, calendar: newYork) == day(2026, 12, 28, 12, 0))
    }
    @Test func followsTheClocks() {
        let skipped = AlarmTime(hour: 2, minute: 30), sundays = AlarmTime(hour: 2, minute: 30, days: 64)
        for time in [skipped, sundays] { #expect(time.next(after: day(2027, 3, 13, 12, 0), calendar: newYork) == day(2027, 3, 14, 3, 30)) }
        let first = AlarmTime(hour: 1, minute: 30).next(after: day(2027, 11, 6, 12, 0), calendar: newYork)
        #expect(first == day(2027, 11, 7, 0, 30) + 3600)
        // The clocks show 1:30 twice. An alarm that goes off the first time is next on the day after, but one that is set in between has the second.
        #expect(AlarmTime(hour: 1, minute: 30).next(after: first!, calendar: newYork) == day(2027, 11, 8, 1, 30))
        #expect(AlarmTime(hour: 1, minute: 30).next(after: first! + 900, calendar: newYork) == first! + 3600)
    }
    /// The timer that wakes the program is always a little late.
    @Test func ringsOnceWhenTheClocksGoBack() {
        var alarm = AlarmRecord(id: UUID(), time: AlarmTime(hour: 1, minute: 30, days: 127))
        let due = day(2027, 11, 7, 0, 30) + 3600
        #expect(alarm.next(afterDue: due, now: due + 0.1, calendar: newYork) == day(2027, 11, 8, 1, 30))
        #expect(alarm.next(afterDue: due - 9 * 86400, now: due - 60, calendar: newYork) == due)
        alarm.isEnabled = false
        #expect(alarm.next(afterDue: due, now: due, calendar: newYork) == nil)
    }
}

@Suite struct Alarms {
    private func alarm(days: UInt = 0) -> AlarmRecord { AlarmRecord(id: UUID(), time: AlarmTime(hour: 7, minute: 30, days: days)) }

    @Test func goesOffOnce() {
        var alarm = alarm()
        #expect(alarm.isEnabled && !alarm.isFiring)
        alarm.fire(now: start)
        #expect(alarm.isFiring && !alarm.isEnabled)
        alarm.dismiss(now: start + 1)
        #expect(!alarm.isFiring && !alarm.isEnabled)
        var daily = self.alarm(days: 127)
        daily.fire(now: start)
        #expect(daily.isFiring && daily.isEnabled)
    }
    @Test func snoozes() {
        var alarm = alarm()
        let isRight1 = !alarm.snooze(now: start)
        #expect(isRight1)
        alarm.fire(now: start)
        let isRight2 = alarm.snooze(now: start) && alarm.isSnoozed && !alarm.isFiring && alarm.isEnabled
        #expect(isRight2)
        #expect(alarm.next(after: start, calendar: newYork) == start + 540 && alarm.next(after: start + 540, calendar: newYork) == nil)
        var again = alarm
        again.fire(now: start + 540)
        #expect(again.isFiring && !again.isSnoozed)
        alarm.dismiss(now: start + 60)
        #expect(!alarm.isSnoozed && !alarm.isEnabled)
        var strict = self.alarm()
        strict.allowsSnooze = false
        strict.fire(now: start)
        let isRight3 = !strict.snooze(now: start) && strict.isFiring
        #expect(isRight3)
    }
    @Test func keepsASnoozeOnlyForItsTime() {
        var alarm = alarm()
        alarm.fire(now: start)
        _ = alarm.snooze(now: start)
        func changed(_ change: (inout AlarmRecord) -> Void) -> Bool {
            var new = alarm
            change(&new)
            new.replace(alarm)
            return new.isSnoozed
        }
        #expect(changed { $0.title = "Up" } && !changed { $0.time.hour = 8 } && !changed { $0.isEnabled = false } && !changed { $0.allowsSnooze = false })
    }
}

@Suite struct Agendas {
    @Test func knowsWhatIsDue() {
        var agenda = Agenda<String>()
        let ids = (0..<3).map { _ in UUID() }
        let isRight4 = agenda.put("a", id: ids[0], due: start + 9) && agenda.put("b", id: ids[1], due: start + 3) && agenda.put("c", id: ids[2], due: nil)
        #expect(isRight4)
        #expect(agenda.nextDue == start + 3 && agenda.due(at: start) == [] && agenda.due(at: start + 9) == ["b", "a"])
        let isRight5 = !agenda.put("B", id: ids[1], due: nil) && agenda.items == ["a", "B", "c"] && agenda.nextDue == start + 9 && agenda[ids[1]] == "B"
        #expect(isRight5)
        let isRight6 = agenda.remove(ids[0]) == "a" && agenda.remove(ids[0]) == nil && agenda.nextDue == nil
        #expect(isRight6)
    }
    @Test func survivesBeingSaved() throws {
        var agenda = Agenda<AlarmRecord>()
        var alarm = AlarmRecord(id: UUID(), time: AlarmTime(hour: 7, minute: 30, days: 3))
        (alarm.title, alarm.sound) = ("Up", SoundRecord(tone: "system:Radar", volume: 0.5))
        agenda.put(alarm, id: alarm.id, due: start)
        let saved = try PropertyListDecoder().decode(Agenda<AlarmRecord>.self, from: PropertyListEncoder().encode(agenda))
        #expect(saved.items == [alarm] && saved.nextDue == start)
        let course = TimerCourse(phase: .running, duration: 60, now: start)
        #expect(try PropertyListDecoder().decode([TimerCourse].self, from: PropertyListEncoder().encode([course])) == [course])
    }
}

@Suite struct Lists {
    /// As Apple's WorldClockManager on macOS 27.0.
    @Test func hasEachOnce() {
        var list = ShortList(["Cupertino", "New York"], limit: 4)
        let isRight7 = list.add("London") == 2 && list.add("London") == 2 && !list.isFull && list.add("Paris") == 3 && list.isFull && list.add("Rome") == nil
        #expect(isRight7)
        let isRight8 = list.add("London") == 2
        #expect(isRight8)
        list.move(from: 0, to: 2)
        #expect(list.items == ["New York", "London", "Cupertino", "Paris"])
        list.move(from: 0, to: 9)
        list.remove(at: 9)
        list.remove(at: 0)
        list.remove("Cupertino")
        #expect(list.items == ["London", "Paris"])
        list.removeAll()
        #expect(list.items == [])
    }
    @Test func remembersDurations() {
        func record(_ title: String?, _ duration: Double, _ tone: String? = nil) -> DurationRecord {
            DurationRecord(title: title, duration: duration, sound: SoundRecord(tone: tone), modified: start)
        }
        var recent: [DurationRecord] = []
        for item in [record("Tea", 180), record(nil, 60), record("Tea", 180, "a"), record("Egg", 180)] { recent.remember(item) }
        #expect(recent == [record("Egg", 180), record("Tea", 180, "a"), record(nil, 60)])
        recent.forget(record("", 60))
        #expect(recent.count == 2)
    }
}

@Suite struct TimeTexts {
    private let zone = TimeZone(identifier: "America/New_York")!

    /// As Apple's MTDateFormatting on macOS 27.0.
    @Test func isInTwoParts() {
        let text = TimeText(pattern: "h:mm\u{202F}a", locale: Locale(identifier: "en_US"))
        #expect(!text.has24Hours && !text.startsWithWord && !text.usesPartsOfTheDay)
        for (hour, minute, digits, word) in [(0, 5, "12:05", "AM"), (12, 0, "12:00", "PM"), (15, 9, "3:09", "PM")] {
            let date = day(2026, 12, 23, hour, minute)
            #expect(text.digits(date, in: zone) == digits && text.word(date, in: zone) == word)
        }
        #expect(text.digits(day(2026, 12, 23, 12, 0), in: TimeZone(identifier: "Asia/Tokyo")!) == "2:00")
    }
    @Test func followsTheLanguage() {
        #expect(!TimeText(locale: Locale(identifier: "en_US")).has24Hours && TimeText(locale: Locale(identifier: "ko_KR")).startsWithWord)
        let german = TimeText(locale: Locale(identifier: "de_DE")), date = day(2026, 12, 23, 15, 9)
        #expect(german.has24Hours && german.digits(date, in: zone) == "15:09" && german.word(date, in: zone) == nil)
        #expect(TimeText(pattern: "h:mm B", locale: Locale(identifier: "en_US")).usesPartsOfTheDay)
    }
}

@Suite struct LengthTextTests {
    // Recorded from the system's framework on macOS 27.0.
    @Test func lengths() {
        let expected = [(0, "00:00", "00:00.00"), (59.999, "00:59", "00:59.99"), (3599.99, "59:59", "59:59.98"), (3600, "1:00:00", "1:00:00.00"),
                        (36000, "10:00:00", "10:00:00.00"), (-1.5, "00:00", "00:00.00")]
        for (seconds, short, long) in expected {
            let length = LengthText(seconds)
            #expect(length.text(showsHundredths: false) == short && length.text(showsHundredths: true) == long)
            #expect(length.hasHours == (seconds >= 3600))
        }
        #expect(LengthText(.nan).text(showsHundredths: true) == "00:00.00" && LengthText(.infinity).text(showsHundredths: false) == "00:00")
    }
}
