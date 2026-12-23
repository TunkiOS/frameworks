import Foundation
import Testing
@testable import UIKitPrivate

private func utcCalendar() -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}

private func utcDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
    utcCalendar().date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

@Test func dateWheelColumns() {
    let us = Locale(identifier: "en_US")
    let uk = Locale(identifier: "en_GB")
    #expect(DateWheels.columns(mode: .time, locale: us) == [.hour, .minute, .period])
    #expect(DateWheels.columns(mode: .time, locale: uk) == [.hour, .minute])
    #expect(DateWheels.columns(mode: .date, locale: us) == [.month, .day, .year])
    #expect(DateWheels.columns(mode: .date, locale: uk) == [.day, .month, .year])
    #expect(DateWheels.columns(mode: .dateAndTime, locale: us) == [.date, .hour, .minute, .period])
    #expect(DateWheels.columns(mode: .countDownTimer, locale: us) == [.countDownHours, .countDownMinutes])
    #expect(DateWheels.columns(mode: .yearAndMonth, locale: us) == [.month, .year])
}

@Test func dateWheelRows() {
    let date = utcDate(2026, 5, 9, 14, 37)
    let today = utcDate(2026, 12, 23, 9, 0)
    let us = Locale(identifier: "en_US")
    let wheels = DateWheels(mode: .time, calendar: utcCalendar(), locale: us, minuteInterval: 5, reference: today)
    let rows = wheels.rows(for: date)
    #expect(rows.map { wheels.value(of: [.hour, .minute, .period][rows.firstIndex(of: $0)!], row: $0) } == [1, 7, 1])
    #expect(wheels.rowCount(of: .hour) == 10_000 && wheels.rowCount(of: .minute) == 10_000 && wheels.rowCount(of: .period) == 2)
    #expect(wheels.cycle(of: .minute) == 12 && wheels.cycle(of: .hour) == 12)
    #expect(abs(rows[0] - 5_000) < 12 && abs(rows[1] - 5_000) < 12, "a repeating column starts near its middle")
    #expect(wheels.title(of: .hour, row: rows[0]) == "2" && wheels.title(of: .minute, row: rows[1]) == "35" && wheels.title(of: .period, row: 1) == "PM")
    #expect(wheels.date(rows: rows, keeping: date) == utcDate(2026, 5, 9, 14, 35))
    #expect(wheels.date(rows: [wheels.row(of: .hour, value: 11), rows[1] + 12 * 3 - 7, 0], keeping: date) == utcDate(2026, 5, 9, 0, 0))
    #expect(wheels.date(rows: [wheels.row(of: .hour, value: 11), rows[1] - 7, 1], keeping: date) == utcDate(2026, 5, 9, 12, 0))

    let days = DateWheels(mode: .date, calendar: utcCalendar(), locale: us, minuteInterval: 1, reference: today)
    let dayRows = days.rows(for: date)
    #expect(days.value(of: .month, row: dayRows[0]) == 4 && days.value(of: .day, row: dayRows[1]) == 8 && dayRows[2] == 2025)
    #expect(days.title(of: .month, row: dayRows[0]) == "May" && days.title(of: .year, row: 2025) == "2026")
    #expect(days.date(rows: [days.row(of: .month, value: 1), days.row(of: .day, value: 30), 2025], keeping: date) == utcDate(2026, 2, 28, 14, 37),
            "a day past the month's end is its last")

    let both = DateWheels(mode: .dateAndTime, calendar: utcCalendar(), locale: us, minuteInterval: 1, reference: today)
    let bothRows = both.rows(for: date)
    #expect(bothRows[0] == 4_772, "the date column's middle row is today, so a date 228 days earlier is 228 rows above it")
    #expect(both.title(of: .date, row: 4_773) == "Sun, May 10")
    #expect(both.title(of: .date, row: 5_000, today: today) == "Today")
    #expect(both.title(of: .date, row: 5_001, today: today) == "Thu, Dec 24")
    let later = DateWheels(mode: .dateAndTime, calendar: utcCalendar(), locale: Locale(identifier: "fr_FR"), minuteInterval: 1,
                           reference: utcDate(2031, 3, 4, 23, 59))
    #expect(later.title(of: .date, row: 5_000, today: utcDate(2031, 3, 4, 23, 59)) == "Aujourd’hui",
            "today's row is named in the locale's words, whatever the system clock says")
    #expect(both.date(rows: [4_773, bothRows[1], bothRows[2], 0], keeping: date) == utcDate(2026, 5, 10, 2, 37))

    let timer = DateWheels(mode: .countDownTimer, calendar: utcCalendar(), locale: us, minuteInterval: 5, reference: today)
    let timerRows = timer.rows(forCountDown: 2 * 3600 + 45 * 60)
    #expect(timerRows[0] == 2 && timer.value(of: .countDownMinutes, row: timerRows[1]) == 9)
    #expect(timer.countDown(rows: timerRows) == 2 * 3600 + 45 * 60)
    #expect(timer.rowCount(of: .countDownMinutes) == 10_000 && timer.rowCount(of: .countDownHours) == 24)
}
