import Foundation
import UIKit

// A compact date picker's fields: the text fields its value is written in. The values were observed on
// the system's UIKit on Mac Catalyst 27.0 through the same calls.

private func compactFields(_ mode: UIDatePicker.Mode, locale: String) -> [UITextField] {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    let picker = UIDatePicker()
    picker.locale = Locale(identifier: locale)
    picker.timeZone = calendar.timeZone
    picker.calendar = calendar
    picker.datePickerMode = mode
    picker.date = calendar.date(from: DateComponents(year: 2026, month: 5, day: 9, hour: 14, minute: 7))!
    picker.layoutIfNeeded()
    var found: [UITextField] = []
    func collect(_ view: UIView) {
        for subview in view.subviews {
            if let field = subview as? UITextField { found.append(field) } else { collect(subview) }
        }
    }
    collect(picker)
    return found.sorted { $0.convert($0.bounds, to: picker).minX < $1.convert($1.bounds, to: picker).minX }
}

private func describe(_ fields: [UITextField]) -> String {
    fields.map { ($0.text ?? "") + ($0.canBecomeFirstResponder ? "*" : "") }.joined(separator: "|")
}

private func trimmed(_ text: String) -> String {
    text.replacingOccurrences(of: "\u{202F}", with: " ")
}

func runDateFieldTests() {
    let both = compactFields(.dateAndTime, locale: "en_US")
    check(trimmed(describe(both)) == "5*|/|9*|/|2026*|, |2*|:|07*| |PM*", "date and time in en_US: \(describe(both))")
    check(both.first?.font?.pointSize == 17 && both.first?.textAlignment == .right, "17 point text, right aligned")
    let editable = both.filter { $0.canBecomeFirstResponder }.map { $0.frame.width }
    check(editable == [22, 22, 44, 22, 22, 27], "field widths: \(editable)")
    check(trimmed(describe(compactFields(.time, locale: "en_US"))) == "2*|:|07*| |PM*", "the time")
    check(describe(compactFields(.date, locale: "en_US")) == "5*|/|9*|/|2026*", "the date")
    check(describe(compactFields(.dateAndTime, locale: "en_GB")) == "09*|/|05*|/|2026*|, |14*|:|07*", "date and time in en_GB")
    check(describe(compactFields(.dateAndTime, locale: "de_DE")) == "9*|.|5*|.|2026*|, |14*|:|07*", "date and time in de_DE")
    check(trimmed(describe(compactFields(.yearAndMonth, locale: "en_US"))) == "2*|:|07*| |PM*", "the year and month mode shows the time")
}
