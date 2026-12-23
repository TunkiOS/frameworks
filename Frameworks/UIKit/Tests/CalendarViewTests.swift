import Foundation
import UIKit

// Calendar views and their selections. The values were observed on the system's UIKit on Mac
// Catalyst 27.0.

final class CalendarWatcher: NSObject, UICalendarViewDelegate {
    var previous: [DateComponents] = []
    func calendarView(_ calendarView: UICalendarView, didChangeVisibleDateComponentsFrom previousDateComponents: DateComponents) {
        previous.append(previousDateComponents)
    }
}

func runCalendarViewTests() {
    let view = UICalendarView()
    check(view.frame == .zero && view.intrinsicContentSize == CGSize(width: 391, height: 383), "a calendar view's own size")
    check(view.sizeThatFits(CGSize(width: 320, height: 1000)) == CGSize(width: 320, height: 332)
          && view.sizeThatFits(CGSize(width: 200, height: 1000)) == CGSize(width: 280, height: 303.5)
          && view.sizeThatFits(CGSize(width: 700, height: 1000)) == CGSize(width: 391, height: 383), "sizes for widths")
    check(view.calendar == Calendar.current && view.timeZone == nil && view.wantsDateDecorations && view.selectionBehavior == nil
          && view.delegate == nil && view.fontDesign.rawValue == "NSCTFontUIFontDesignDefault", "calendar view defaults")
    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    check(utc.component(.year, from: view.availableDateRange.start) == 1 && utc.component(.year, from: view.availableDateRange.end) == 4001,
          "every date from the year 1 to 4001")
    let today = Calendar.current.dateComponents([.year, .month], from: Date())
    let shown = view.visibleDateComponents
    check(shown.year == today.year && shown.month == today.month && shown.day == nil && shown.era == 1 && shown.calendar != nil
          && shown.isLeapMonth == false, "the current month is shown")

    let watcher = CalendarWatcher()
    view.delegate = watcher
    var february = DateComponents()
    february.year = 2024
    february.month = 2
    view.visibleDateComponents = february
    check(view.visibleDateComponents.year == 2024 && view.visibleDateComponents.month == 2, "another month")
    var july = DateComponents()
    july.year = 2024
    july.month = 7
    july.day = 9
    view.setVisibleDateComponents(july, animated: false)
    check(view.visibleDateComponents.month == 7 && view.visibleDateComponents.day == nil, "the day is not kept")

    let single = UICalendarSelectionSingleDate(delegate: nil)
    check(single.selectedDate == nil && single.delegate == nil, "a new single-date selection")
    var day = DateComponents()
    day.year = 2025
    day.month = 3
    day.day = 14
    single.selectedDate = day
    check(single.selectedDate == day, "a day outside a view is kept as given")
    single.setSelected(nil, animated: false)
    check(single.selectedDate == nil, "no day")
    view.selectionBehavior = single
    single.selectedDate = day
    check(single.selectedDate?.calendar != nil && single.selectedDate?.day == 14 && view.visibleDateComponents.year == 2025
          && view.visibleDateComponents.month == 3, "a day in a view takes its calendar, and the view shows its month")

    let multiple = UICalendarSelectionMultiDate(delegate: nil)
    check(multiple.selectedDates.isEmpty, "no days at first")
    multiple.selectedDates = [day, day]
    check(multiple.selectedDates.count == 2 && multiple.selectedDates[0].calendar == nil, "repeats are kept")
    view.selectionBehavior = multiple
    check(multiple.selectedDates.count == 2 && multiple.selectedDates[0].calendar != nil, "days take the view's calendar")

    let range = DateInterval(start: Date(timeIntervalSince1970: 1.7e9), duration: 86400 * 40)
    view.availableDateRange = range
    let end = Calendar.current.dateComponents([.year, .month], from: range.end)
    check(view.visibleDateComponents.year == end.year && view.visibleDateComponents.month == end.month,
          "a month after the range moves to the range's last month")

    let dot = UICalendarView.Decoration.default(color: .red, size: .large)
    let image = UICalendarView.Decoration.image(nil)
    check(dot !== image, "decorations")
}
