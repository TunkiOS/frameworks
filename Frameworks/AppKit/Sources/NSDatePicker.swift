#if os(macOS)
import Foundation

// A date picker is a control over a date picker cell.

@objc @implementation
extension NSDatePicker {
    private var pickerCell: NSDatePickerCell? { cell as? NSDatePickerCell }

    /// The look.
    @objc var datePickerStyle: NSDatePicker.Style {
        get { pickerCell?.datePickerStyle ?? .textFieldAndStepper }
        set { pickerCell?.datePickerStyle = newValue; needsDisplay = true }
    }
    /// Whether the picker has a bezel.
    @objc(bezeled) var isBezeled: Bool {
        @objc(isBezeled) get { pickerCell?.isBezeled ?? false }
        set { pickerCell?.isBezeled = newValue; needsDisplay = true }
    }
    /// Whether the picker has a border.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { pickerCell?.isBordered ?? false }
        set { pickerCell?.isBordered = newValue; needsDisplay = true }
    }
    /// Whether the background is drawn.
    @objc var drawsBackground: Bool {
        get { pickerCell?.drawsBackground ?? false }
        set { pickerCell?.drawsBackground = newValue; needsDisplay = true }
    }
    /// One date or a range.
    @objc var datePickerMode: NSDatePicker.Mode {
        get { pickerCell?.datePickerMode ?? .single }
        set { pickerCell?.datePickerMode = newValue; needsDisplay = true }
    }
    /// The parts shown.
    @objc var datePickerElements: NSDatePicker.ElementFlags {
        get { pickerCell?.datePickerElements ?? [] }
        set { pickerCell?.datePickerElements = newValue; needsDisplay = true }
    }
    /// The calendar.
    @objc var calendar: Calendar? {
        get { pickerCell?.calendar }
        set { pickerCell?.calendar = newValue }
    }
    /// The locale.
    @objc var locale: Locale? {
        get { pickerCell?.locale }
        set { pickerCell?.locale = newValue }
    }
    /// The time zone.
    @objc var timeZone: TimeZone? {
        get { pickerCell?.timeZone }
        set { pickerCell?.timeZone = newValue }
    }
    /// The date.
    @objc var dateValue: Date {
        get { pickerCell?.dateValue ?? Date() }
        set { pickerCell?.dateValue = newValue; needsDisplay = true }
    }
    /// The range's length.
    @objc var timeInterval: TimeInterval {
        get { pickerCell?.timeInterval ?? 0 }
        set { pickerCell?.timeInterval = newValue }
    }
    /// The earliest date.
    @objc var minDate: Date? {
        get { pickerCell?.minDate }
        set { pickerCell?.minDate = newValue; needsDisplay = true }
    }
    /// The latest date.
    @objc var maxDate: Date? {
        get { pickerCell?.maxDate }
        set { pickerCell?.maxDate = newValue; needsDisplay = true }
    }
    /// Whether the calendar is a popover.
    @objc var presentsCalendarOverlay: Bool {
        get { pickerCell?.presentsCalendarOverlay ?? false }
        set { pickerCell?.presentsCalendarOverlay = newValue }
    }
    /// The object asked to check dates; not retained.
    @objc weak var delegate: (any NSDatePickerCellDelegate)?
}
#endif
