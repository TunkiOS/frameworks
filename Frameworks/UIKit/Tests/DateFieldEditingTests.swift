import Foundation
import UIKit

// Typing into a compact date picker's fields, from the documented editing of the compact style: digits set
// the field being edited and move on once it is full, A and P choose the half of the day, and each change
// becomes the date and sends value changed. The keys come through the text input calls, as typing does.

final class DateFieldTarget: NSObject {
    var changes = 0
    @objc func changed() { changes += 1 }
}

func runDateFieldEditingTests() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    let picker = UIDatePicker()
    picker.locale = Locale(identifier: "en_US")
    picker.timeZone = calendar.timeZone
    picker.calendar = calendar
    picker.date = calendar.date(from: DateComponents(year: 2026, month: 5, day: 9, hour: 14, minute: 7))!
    let target = DateFieldTarget()
    picker.addTarget(target, action: #selector(DateFieldTarget.changed), for: .valueChanged)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    window.addSubview(picker)
    window.makeKeyAndVisible()
    picker.layoutIfNeeded()
    let fields = picker.subviews.compactMap { $0 as? UITextField }.sorted { $0.frame.minX < $1.frame.minX }
    guard fields.count == 11 else {
        check(false, "a date and time picker has eleven fields: \(fields.count)")
        return
    }
    let minute = fields[8], period = fields[10], day = fields[2]
    check(minute.becomeFirstResponder(), "a number field can be edited")
    minute.insertText("4")
    check(calendar.component(.minute, from: picker.date) == 4 && target.changes == 1 && minute.text == "04",
          "a digit sets the minute: \(picker.date) \(minute.text ?? "")")
    minute.insertText("5")
    check(calendar.component(.minute, from: picker.date) == 45 && target.changes == 2, "a second digit makes 45")
    check(period.isFirstResponder, "a full field moves on")
    period.insertText("a")
    check(calendar.component(.hour, from: picker.date) == 2 && period.text == "AM", "A makes it morning: \(picker.date)")
    period.insertText("x")
    check(target.changes == 3, "other letters do nothing")

    check(day.becomeFirstResponder(), "the day")
    day.insertText("3")
    day.insertText("1")
    check(calendar.component(.day, from: picker.date) == 31, "the day 31")
    let month = fields[0]
    check(month.becomeFirstResponder(), "the month")
    month.insertText("2")
    check(calendar.component(.month, from: picker.date) == 2 && calendar.component(.day, from: picker.date) == 28,
          "a day past the month's end becomes its last: \(picker.date)")
    month.insertText("9")
    check(calendar.component(.month, from: picker.date) == 9, "a digit that cannot follow starts again: \(picker.date)")

    picker.maximumDate = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1))!
    check(month.becomeFirstResponder(), "the month again")
    month.insertText("1")
    month.insertText("2")
    check(picker.date == picker.maximumDate, "the limits hold: \(picker.date)")
    check(!fields[1].canBecomeFirstResponder && !fields[1].becomeFirstResponder(), "text between fields is not edited")
}
