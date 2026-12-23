import Foundation
import UIKit

// UIDatePicker. Values marked "observed" were read from the system's UIKit
// on Mac Catalyst 27.0 through the same calls.

func runDatePickerTests() {
    // Observed: date and time, compact, 188 by 20, set to now, Gregorian.
    let picker = UIDatePicker()
    check(picker.frame == CGRect(x: 0, y: 0, width: 188, height: 20), "size: \(picker.frame)")
    check(picker.datePickerMode == .dateAndTime && picker.preferredDatePickerStyle == .automatic && picker.datePickerStyle == .compact, "mode and style")
    check(abs(picker.date.timeIntervalSinceNow) < 5, "now")
    check(picker.minimumDate == nil && picker.maximumDate == nil && picker.timeZone == nil && picker.locale != nil, "no limits")
    check(picker.countDownDuration == 0 && picker.minuteInterval == 1 && picker.roundsToMinuteInterval, "count-down and interval")
    picker.calendar = nil
    check(picker.calendar.identifier == Calendar.current.identifier, "calendar reset")
    check(UIDatePicker(frame: CGRect(x: 5, y: 6, width: 300, height: 300)).frame == CGRect(x: 5, y: 6, width: 188, height: 20), "frame size ignored")

    // Observed: limits apply when read; crossed limits leave the date as set.
    let base = Date(timeIntervalSinceReferenceDate: 0)
    picker.minimumDate = base.addingTimeInterval(100)
    picker.maximumDate = base.addingTimeInterval(1000)
    picker.date = base
    check(picker.date.timeIntervalSinceReferenceDate == 100, "below the minimum")
    picker.date = base.addingTimeInterval(5000)
    check(picker.date.timeIntervalSinceReferenceDate == 1000, "above the maximum")
    picker.minimumDate = base.addingTimeInterval(2000)
    check(picker.date.timeIntervalSinceReferenceDate == 5000, "crossed limits")
    picker.minimumDate = nil
    picker.maximumDate = nil

    // Observed: intervals not dividing an hour are ignored; the minute rounds down, seconds stay.
    picker.minuteInterval = 7
    check(picker.minuteInterval == 1, "7 ignored")
    picker.minuteInterval = 15
    picker.minuteInterval = 60
    check(picker.minuteInterval == 15, "60 ignored")
    picker.minuteInterval = 30
    picker.timeZone = TimeZone(identifier: "UTC")
    picker.date = base.addingTimeInterval(17 * 60 + 13)
    check(picker.date.timeIntervalSinceReferenceDate == 13, "rounded down: \(picker.date.timeIntervalSinceReferenceDate)")
    // Observed: a date set while rounding stays rounded; one set after rounding is turned off is kept.
    picker.roundsToMinuteInterval = false
    check(picker.date.timeIntervalSinceReferenceDate == 13, "stays rounded: \(picker.date.timeIntervalSinceReferenceDate)")
    picker.date = base.addingTimeInterval(17 * 60 + 13)
    check(picker.date.timeIntervalSinceReferenceDate == 17 * 60 + 13, "not rounded")
    picker.roundsToMinuteInterval = true
    check(picker.date.timeIntervalSinceReferenceDate == 13, "rounded again when read")

    // From the documentation: a count-down lasts up to 23:59, in steps of the interval. Observed: a compact
    // picker reads 0, a day or more becomes one step, and setting one moves the date to that time of today.
    picker.minuteInterval = 1
    picker.countDownDuration = 125
    check(picker.countDownDuration == 0, "a compact picker reads no count-down")
    var pickerCalendar = Calendar.current
    pickerCalendar.timeZone = picker.timeZone ?? .current
    let today = pickerCalendar.startOfDay(for: Date())
    check(picker.date == today.addingTimeInterval(120), "the date is today at the count-down: \(picker.date)")
    picker.preferredDatePickerStyle = .wheels
    picker.datePickerMode = .countDownTimer
    picker.countDownDuration = 125
    check(picker.countDownDuration == 120, "whole minutes")
    picker.countDownDuration = 86_399
    check(picker.countDownDuration == 86_340, "at most 23:59")
    picker.countDownDuration = 100_000
    check(picker.countDownDuration == 60, "a day or more is one minute")
    picker.countDownDuration = 0
    check(picker.countDownDuration == 60, "at least one minute")
    picker.datePickerMode = .dateAndTime
    picker.preferredDatePickerStyle = .automatic

    // Observed: sizes by mode and style.
    let sizes: [(UIDatePicker.Mode, CGFloat)] = [(.time, 79), (.date, 99), (.dateAndTime, 188), (.countDownTimer, 52)]
    for (mode, width) in sizes {
        let sized = UIDatePicker()
        sized.datePickerMode = mode
        check(sized.sizeThatFits(.zero) == CGSize(width: width, height: 20) && sized.frame.width == 188, "mode \(mode.rawValue) size")
    }
    let wheels = UIDatePicker()
    wheels.preferredDatePickerStyle = .wheels
    check(wheels.datePickerStyle == .wheels && wheels.sizeThatFits(.zero) == CGSize(width: 320, height: 216), "wheels")
    wheels.preferredDatePickerStyle = .inline
    check(wheels.datePickerStyle == .inline && wheels.sizeThatFits(.zero) == CGSize(width: 320, height: 366), "inline")
}
