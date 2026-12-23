import UIKitPrivate
import Foundation
import CoreGraphics

/// The calendar of a date picker in the inline style: a calendar view whose single selected day is the
/// picker's, limited to the picker's dates. Choosing a day keeps the time of day and sends value changed.
final class DatePickerCalendar: NSObject, UICalendarSelectionSingleDateDelegate {
    weak var datePicker: UIDatePicker?
    let calendarView = UICalendarView(frame: CGRect(x: 0, y: 0, width: 320, height: DatePickerCalendar.calendarHeight))
    private(set) var selection: UICalendarSelectionSingleDate!

    /// The calendar's height above the time row in the date and time mode.
    /// QUIRK: an inline date and time picker shows a 320 by 324 calendar view with the time row from 320 down,
    /// and in the date mode the calendar fills the picker; observed on Mac Catalyst 27.0, pinned by runDateWheelTests.
    static let calendarHeight: CGFloat = 324
    /// Where the time row of the date and time mode starts.
    static let timeRowTop: CGFloat = 320

    init(datePicker: UIDatePicker) {
        self.datePicker = datePicker
        super.init()
        selection = UICalendarSelectionSingleDate(delegate: self)
        calendarView.selectionBehavior = selection
    }

    /// The calendar the picker's days are in, in its time zone.
    private func calendar(of picker: UIDatePicker) -> Calendar {
        var calendar = picker.calendar ?? Calendar.current
        if let zone = picker.timeZone { calendar.timeZone = zone }
        return calendar
    }

    /// Places the calendar, gives it the picker's calendar, locale, time zone and limits, and selects its day.
    func update() {
        guard let picker = datePicker else { return }
        let height = picker.datePickerMode == .dateAndTime ? DatePickerCalendar.calendarHeight : picker.bounds.height
        calendarView.frame = CGRect(x: 0, y: 0, width: picker.bounds.width, height: height)
        let calendar = calendar(of: picker)
        calendarView.calendar = calendar
        calendarView.locale = picker.locale ?? Locale.current
        calendarView.timeZone = calendar.timeZone
        let earliest = picker.minimumDate ?? .distantPast
        let latest = max(picker.maximumDate ?? .distantFuture, earliest)
        calendarView.availableDateRange = DateInterval(start: earliest, end: latest)
        var day = calendar.dateComponents([.era, .year, .month, .day], from: picker.date)
        day.calendar = calendar
        day.timeZone = calendar.timeZone
        let current = selection.selectedDate
        if current?.era != day.era || current?.year != day.year || current?.month != day.month || current?.day != day.day {
            selection.setSelected(day, animated: false)
        }
    }

    /// A day the limits allow can be chosen.
    func dateSelection(_ selection: UICalendarSelectionSingleDate, canSelectDate dateComponents: DateComponents?) -> Bool {
        guard let picker = datePicker, let dateComponents, let start = calendar(of: picker).date(from: dateComponents) else { return true }
        let calendar = calendar(of: picker)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        if let minimum = picker.minimumDate, end <= minimum { return false }
        if let maximum = picker.maximumDate, start > maximum { return false }
        return true
    }

    /// The chosen day, at the picker's time of day, becomes the date.
    func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
        guard let picker = datePicker, let dateComponents else { return }
        let calendar = calendar(of: picker)
        var parts = calendar.dateComponents([.hour, .minute, .second], from: picker.date)
        parts.era = dateComponents.era
        parts.year = dateComponents.year
        parts.month = dateComponents.month
        parts.day = dateComponents.day
        guard let date = calendar.date(from: parts) else { return }
        picker.pickerRecord.range.raw = date.timeIntervalSinceReferenceDate
        picker.pickerRecord.range.raw = picker.pickerRecord.range.value
        picker.setNeedsDisplay()
        picker.sendActions(for: .valueChanged)
    }
}
