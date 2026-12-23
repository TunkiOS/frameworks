import Foundation
import UIKit

// A date picker in the wheels style: the picker view it shows, its columns and the rows that show the
// date. The values were observed on the system's UIKit on Mac Catalyst 27.0 through the same calls.

private func wheelsPicker(_ mode: UIDatePicker.Mode, date: Date, calendar: Calendar) -> (UIDatePicker, UIPickerView?) {
    let picker = UIDatePicker()
    picker.preferredDatePickerStyle = .wheels
    picker.datePickerMode = mode
    picker.locale = Locale(identifier: "en_US")
    picker.timeZone = calendar.timeZone
    picker.calendar = calendar
    picker.minuteInterval = 5
    picker.date = date
    picker.layoutIfNeeded()
    return (picker, picker.subviews.first as? UIPickerView)
}

private func calendarView(in view: UIView) -> UICalendarView? {
    if let calendar = view as? UICalendarView { return calendar }
    for subview in view.subviews { if let calendar = calendarView(in: subview) { return calendar } }
    return nil
}

func runDateWheelTests() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    let date = calendar.date(from: DateComponents(year: 2026, month: 5, day: 9, hour: 14, minute: 37))!

    let resized = UIDatePicker()
    resized.preferredDatePickerStyle = .wheels
    check(resized.frame.size == CGSize(width: 320, height: 216), "the wheels style resizes the picker: \(resized.frame)")

    let fitted = UIDatePicker(frame: CGRect(x: 3, y: 4, width: 10, height: 10))
    fitted.datePickerMode = .time
    fitted.preferredDatePickerStyle = .inline
    check(fitted.frame == CGRect(x: 3, y: 4, width: 188, height: 52) && fitted.sizeThatFits(.zero) == CGSize(width: 105.5, height: 52),
          "an inline time picker keeps its wider frame: \(fitted.frame)")
    fitted.datePickerMode = .date
    check(fitted.frame.size == CGSize(width: 320, height: 324), "an inline date picker: \(fitted.frame)")
    fitted.datePickerMode = .dateAndTime
    check(fitted.frame.size == CGSize(width: 320, height: 324) && fitted.sizeThatFits(.zero) == CGSize(width: 320, height: 366),
          "a calendar mode keeps the calendar's frame")
    fitted.datePickerMode = .time
    check(fitted.frame.size == CGSize(width: 320, height: 52), "back to the time")
    fitted.preferredDatePickerStyle = .compact
    check(fitted.frame.size == CGSize(width: 79, height: 20), "back to compact, at the time's size")
    fitted.datePickerMode = .dateAndTime
    check(fitted.frame.size == CGSize(width: 79, height: 20), "a compact picker keeps its frame for a new mode")

    let (time, timeWheels) = wheelsPicker(.time, date: date, calendar: calendar)
    check(timeWheels != nil && timeWheels?.frame == time.bounds, "the wheels are a picker view filling the date picker")
    if let wheels = timeWheels {
        check(wheels.numberOfComponents == 3, "hour, minute and half of the day")
        check(wheels.numberOfRows(inComponent: 0) == 10_000 && wheels.numberOfRows(inComponent: 1) == 10_000
              && wheels.numberOfRows(inComponent: 2) == 2, "the rows: \((0..<wheels.numberOfComponents).map { wheels.numberOfRows(inComponent: $0) })")
        check(wheels.selectedRow(inComponent: 0) % 12 == 1 && wheels.selectedRow(inComponent: 1) % 12 == 7
              && wheels.selectedRow(inComponent: 2) == 1, "2:35 PM is in the middle")
        check(abs(wheels.selectedRow(inComponent: 0) - 5_000) < 24, "a repeating column starts near its middle")
    }

    let (_, dateWheels) = wheelsPicker(.date, date: date, calendar: calendar)
    if let wheels = dateWheels {
        check(wheels.numberOfComponents == 3 && wheels.selectedRow(inComponent: 0) % 12 == 4 && wheels.selectedRow(inComponent: 1) % 31 == 8
              && wheels.selectedRow(inComponent: 2) == 2025, "May 9 2026: \((0..<3).map { wheels.selectedRow(inComponent: $0) })")
    } else {
        check(false, "a date picker in the date mode shows wheels")
    }

    let (both, bothWheels) = wheelsPicker(.dateAndTime, date: date, calendar: calendar)
    if let wheels = bothWheels {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: date)).day ?? 0
        check(wheels.numberOfComponents == 4 && wheels.selectedRow(inComponent: 0) == 5_000 + days,
              "the date column counts days from today: \(wheels.selectedRow(inComponent: 0))")
        both.date = calendar.date(byAdding: .hour, value: 1, to: date)!
        both.layoutIfNeeded()
        check(wheels.selectedRow(inComponent: 1) % 12 == 2, "a new date moves the wheels")
    } else {
        check(false, "a date picker in the date and time mode shows wheels")
    }

    let timer = UIDatePicker()
    timer.preferredDatePickerStyle = .wheels
    timer.datePickerMode = .countDownTimer
    timer.minuteInterval = 5
    timer.countDownDuration = 2 * 3600 + 45 * 60
    timer.layoutIfNeeded()
    if let wheels = timer.subviews.first as? UIPickerView {
        check(wheels.numberOfComponents == 2 && wheels.numberOfRows(inComponent: 0) == 24 && wheels.selectedRow(inComponent: 0) == 2
              && wheels.selectedRow(inComponent: 1) % 12 == 9, "2 hours 45 minutes")
    } else {
        check(false, "a count-down picker shows wheels")
    }

    let inline = UIDatePicker()
    inline.preferredDatePickerStyle = .inline
    inline.calendar = calendar
    inline.timeZone = calendar.timeZone
    inline.locale = Locale(identifier: "en_US")
    inline.date = date
    let earliest = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
    let latest = calendar.date(from: DateComponents(year: 2027, month: 1, day: 1))!
    inline.minimumDate = earliest
    inline.maximumDate = latest
    inline.layoutIfNeeded()
    if let view = calendarView(in: inline) {
        check(view.frame == CGRect(x: 0, y: 0, width: 320, height: 324), "the inline calendar: \(view.frame)")
        check(view.timeZone == calendar.timeZone && view.calendar.identifier == .gregorian, "with the picker's calendar")
        check(view.availableDateRange == DateInterval(start: earliest, end: latest), "limited to the picker's dates")
        check(view.visibleDateComponents.year == 2026 && view.visibleDateComponents.month == 5, "showing the date's month")
        let day = (view.selectionBehavior as? UICalendarSelectionSingleDate)?.selectedDate
        check(day?.year == 2026 && day?.month == 5 && day?.day == 9, "the date's day is selected: \(String(describing: day))")
    } else {
        check(false, "an inline picker shows a calendar view")
    }
}
