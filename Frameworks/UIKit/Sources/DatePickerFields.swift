import UIKitPrivate
import Foundation
import CoreGraphics

/// The editor of a date picker in the compact style: its value as a row of text fields, one for each part of
/// the locale's short format. A field being edited takes typed digits, or A and P for the half of the day;
/// each change becomes the picker's date and sends value changed.
final class DatePickerFields: NSObject, UITextFieldDelegate {
    weak var datePicker: UIDatePicker?
    private(set) var fields: [UITextField] = []
    private var parts: [DateFields.Part] = []
    private var format = ""
    /// The digits typed into the field being edited.
    private var typed = ""

    /// A number field's width, and the year's.
    /// QUIRK: number fields are 22 points wide, the year 44 and the half of the day 27, the text 17 points and
    /// right aligned; observed on Mac Catalyst 27.0, pinned by runDateFieldTests.
    static let numberWidth: CGFloat = 22
    static let yearWidth: CGFloat = 44
    static let periodWidth: CGFloat = 27
    static let font = UIFont.systemFont(ofSize: 17)

    init(datePicker: UIDatePicker) {
        self.datePicker = datePicker
        super.init()
    }

    private func calendar(of picker: UIDatePicker) -> Calendar {
        var calendar = picker.calendar ?? Calendar.current
        if let zone = picker.timeZone { calendar.timeZone = zone }
        return calendar
    }

    /// Makes the fields again when the format changed, then writes the value in them and lays them out in a row.
    func update() {
        guard let picker = datePicker else { return }
        let mode = DateFields.Mode(rawValue: picker.datePickerMode.rawValue) ?? .dateAndTime
        let wanted = DateFields.format(mode: mode, locale: picker.locale ?? Locale.current)
        if wanted != format {
            format = wanted
            parts = DateFields.parts(of: wanted)
            for field in fields { field.removeFromSuperview() }
            fields = parts.map { part in
                let field: UITextField
                switch part {
                case .field: field = DateFieldSegment(frame: .zero)
                case .literal: field = DateLiteralSegment(frame: .zero)
                }
                field.font = DatePickerFields.font
                field.textAlignment = .right
                field.borderStyle = .none
                field.delegate = self
                picker.addSubview(field)
                return field
            }
        }
        let formatter = DateFormatter()
        formatter.locale = picker.locale ?? Locale.current
        formatter.calendar = calendar(of: picker)
        formatter.timeZone = calendar(of: picker).timeZone
        let date = picker.date
        var x = picker.bounds.minX
        for (field, part) in zip(fields, parts) {
            let width: CGFloat
            switch part {
            case let .field(pattern):
                formatter.dateFormat = pattern
                field.text = formatter.string(from: date)
                width = DateFields.isPeriod(pattern) ? DatePickerFields.periodWidth
                    : DateFields.unit(of: pattern) == .year ? DatePickerFields.yearWidth : DatePickerFields.numberWidth
            case let .literal(text):
                field.text = text
                width = ceil((text as NSString).size(withAttributes: [.font: DatePickerFields.font]).width)
            }
            field.frame = CGRect(x: x, y: picker.bounds.minY, width: width, height: picker.bounds.height)
            x += width
        }
    }

    // MARK: Editing

    private func pattern(of field: UITextField) -> String? {
        guard let index = fields.firstIndex(where: { $0 === field }), case let .field(pattern) = parts[index] else { return nil }
        return pattern
    }

    /// Sets a field's value, or the half of the day, into the date, inside the limits, and tells the targets.
    private func apply(_ value: Int, pattern: String) {
        guard let picker = datePicker, let unit = DateFields.unit(of: pattern) else { return }
        let calendar = calendar(of: picker)
        var parts = calendar.dateComponents([.era, .year, .month, .day, .hour, .minute, .second], from: picker.date)
        let hour = parts.hour ?? 0
        if DateFields.isPeriod(pattern) {
            parts.hour = hour % 12 + (value == 1 ? 12 : 0)
        } else if unit == .hour {
            parts.hour = DateFields.hourOfDay(value, pattern: pattern, current: hour)
        } else {
            parts.setValue(value, for: unit)
        }
        if let year = parts.year, let month = parts.month, let day = parts.day,
           let first = calendar.date(from: DateComponents(era: parts.era, year: year, month: month, day: 1)),
           let days = calendar.range(of: .day, in: .month, for: first) {
            parts.day = min(day, days.upperBound - 1)
        }
        guard let date = calendar.date(from: parts) else { return }
        picker.pickerRecord.range.raw = date.timeIntervalSinceReferenceDate
        picker.pickerRecord.range.raw = picker.pickerRecord.range.value
        picker.setNeedsDisplay()
        update()
        picker.sendActions(for: .valueChanged)
    }

    /// Moves editing to the next field that can be edited.
    private func advance(from field: UITextField) {
        typed = ""
        guard let index = fields.firstIndex(where: { $0 === field }) else { return }
        if let next = fields[(index + 1)...].first(where: { $0 is DateFieldSegment }) { _ = next.becomeFirstResponder() }
    }

    /// An arrow key in a field: up and down change its value by a step, going round at the ends, and left and
    /// right go to the field on that side, if there is one.
    func press(_ arrow: KeyStroke.Arrow, in field: UITextField) {
        guard let index = fields.firstIndex(where: { $0 === field }), let pattern = pattern(of: field), let picker = datePicker else { return }
        typed = ""
        switch arrow {
        case .up, .down:
            let parts = calendar(of: picker).dateComponents([.year, .month, .day, .hour, .minute], from: picker.date)
            apply(DateFields.stepped(pattern, from: parts, up: arrow == .up, minuteInterval: picker.minuteInterval), pattern: pattern)
        case .left:
            _ = fields[..<index].last { $0 is DateFieldSegment }?.becomeFirstResponder()
        case .right:
            _ = fields[(index + 1)...].first { $0 is DateFieldSegment }?.becomeFirstResponder()
        }
    }

    func textFieldDidBeginEditing(_ textField: UITextField) { typed = "" }

    func textFieldDidEndEditing(_ textField: UITextField) {
        typed = ""
        update()
    }

    /// Typing goes to the date, not the text: digits make the field's number, A and P the half of the day.
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard let pattern = pattern(of: textField), let picker = datePicker else { return false }
        if string.isEmpty {
            typed = String(typed.dropLast())
            return false
        }
        if DateFields.isPeriod(pattern) {
            switch string.lowercased().first {
            case "a": apply(0, pattern: pattern)
            case "p": apply(1, pattern: pattern)
            default: break
            }
            return false
        }
        for character in string where character.isASCII && character.isNumber {
            let digits = typed + String(character)
            if let value = DateFields.typed(digits, pattern: pattern, minuteInterval: picker.minuteInterval) {
                typed = digits
                apply(value, pattern: pattern)
                if typed.count >= DateFields.maximumDigits(of: pattern) { advance(from: textField) }
            } else if let value = DateFields.typed(String(character), pattern: pattern, minuteInterval: picker.minuteInterval) {
                typed = String(character)
                apply(value, pattern: pattern)
            }
        }
        return false
    }
}

/// A field of a compact date picker that can be edited. Its arrow keys change the value and go between fields.
final class DateFieldSegment: UITextField, KeyEventHandling {
    func handleKey(_ stroke: KeyStroke) -> Bool {
        guard let arrow = stroke.arrow, stroke.modifiers & ~(KeyStroke.numericPad | KeyStroke.alphaShift) == 0,
              let editor = delegate as? DatePickerFields else { return false }
        editor.press(arrow, in: self)
        return true
    }
}

/// Text between the fields of a compact date picker; it is never edited, and focus passes it over.
final class DateLiteralSegment: UITextField {
    override var canBecomeFirstResponder: Bool { false }
    override var canBecomeFocused: Bool { false }
}
