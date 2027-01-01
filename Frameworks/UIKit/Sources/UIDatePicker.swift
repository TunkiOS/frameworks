import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIDatePicker {
    @nonobjc final let pickerRecord = DatePickerRecord()

    /// Reads the DatePicker's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeDatePicker(from: coder)
    }

    /// Writes the DatePicker's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeDatePicker(to: coder)
    }

    /// Makes a picker at a frame's origin, at the size a picker starts with.
    /// QUIRK: a date picker made with any frame is 188 by 20 points; observed on Mac Catalyst 27.0, pinned by runDatePickerTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: DatePickerRecord.initialSize))
        // QUIRK: observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
        layoutRecord.preservesSuperviewMargins = true
    }

    /// What the picker chooses; an inline picker going between a time and a calendar takes the new size.
    /// QUIRK: inline, a change between the time mode and a mode with a calendar sizes the frame again, keeping
    /// a wider one, and a change between calendar modes keeps it; observed on Mac Catalyst 27.0, pinned by
    /// runDateWheelTests.
    @objc var datePickerMode: UIDatePicker.Mode {
        get { pickerRecord.mode }
        set {
            DatePickerRecord.checkSupported(mode: newValue, style: datePickerStyle)
            let wasTime = pickerRecord.mode == .time
            pickerRecord.mode = newValue
            if datePickerStyle == .inline, wasTime != (newValue == .time) { fitToStyle() }
            invalidateIntrinsicContentSize()
            valuesChanged()
        }
    }

    /// The locale; the current one unless set.
    @objc var locale: Locale? {
        get { pickerRecord.locale ?? Locale.current }
        set { pickerRecord.locale = newValue; valuesChanged() }
    }

    /// The calendar; nil brings back the current one.
    @objc var calendar: Calendar! {
        get { pickerRecord.calendar ?? Calendar.current }
        set { pickerRecord.calendar = newValue; valuesChanged() }
    }

    /// The time zone.
    @objc var timeZone: TimeZone? {
        get { pickerRecord.timeZone }
        set { pickerRecord.timeZone = newValue; valuesChanged() }
    }

    /// The date inside the limits, rounded down to the minute interval when asked.
    @objc var date: Date {
        get { roundedToInterval(Date(timeIntervalSinceReferenceDate: pickerRecord.range.value)) }
        set { setDate(newValue, animated: false) }
    }

    /// Sets the date, rounded down to the minute interval when asked; the limits apply when it is read.
    /// Wheels turn to it, easing there when animated.
    /// QUIRK: a date set while rounding is on stays rounded when rounding is turned off; observed on Mac
    /// Catalyst 27.0, pinned by runDatePickerTests.
    @objc(setDate:animated:) func setDate(_ date: Date, animated: Bool) {
        pickerRecord.range.raw = date.timeIntervalSinceReferenceDate
        pickerRecord.range.raw = roundedToInterval(date).timeIntervalSinceReferenceDate
        if let wheels = pickerRecord.wheels, animated, window != nil { wheels.update(animated: true) }
        valuesChanged()
    }

    /// The earliest date.
    @objc var minimumDate: Date? {
        get { pickerRecord.range.minimum.map(Date.init(timeIntervalSinceReferenceDate:)) }
        set { pickerRecord.range.minimum = newValue?.timeIntervalSinceReferenceDate; invalidateIntrinsicContentSize(); valuesChanged() }
    }

    /// The latest date.
    @objc var maximumDate: Date? {
        get { pickerRecord.range.maximum.map(Date.init(timeIntervalSinceReferenceDate:)) }
        set { pickerRecord.range.maximum = newValue?.timeIntervalSinceReferenceDate; invalidateIntrinsicContentSize(); valuesChanged() }
    }

    /// The count-down length, from one step to 23:59 in steps of the minute interval; setting it also sets
    /// the date to that time of today.
    /// QUIRK: a compact picker reads a count-down of 0 whatever was set, and setting one moves the date to
    /// the start of today plus its whole minutes; observed on Mac Catalyst 27.0, pinned by runDatePickerTests.
    @objc var countDownDuration: TimeInterval {
        // QUIRK: a picker for dates and times answers the time of day of its date with wheels, and nothing with a calendar; observed on
        // Mac Catalyst 27.0, pinned by runDatePickerDurationTests.
        get {
            if datePickerStyle == .compact || datePickerStyle == .inline { return 0 }
            if datePickerMode == .countDownTimer { return pickerRecord.countDown }
            var calendar = self.calendar ?? Calendar.current
            if let zone = pickerRecord.timeZone { calendar.timeZone = zone }
            let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
            return TimeInterval((parts.hour ?? 0) * 3600 + (parts.minute ?? 0) * 60 + (parts.second ?? 0))
        }
        set {
            pickerRecord.countDown = DatePickerMath.countDown(newValue, interval: pickerRecord.minuteInterval)
            var calendar = self.calendar ?? Calendar.current
            if let zone = pickerRecord.timeZone { calendar.timeZone = zone }
            let minutes = newValue.isFinite ? (max(newValue, 0) / 60).rounded(.down) * 60 : 0
            pickerRecord.range.raw = calendar.startOfDay(for: Date()).addingTimeInterval(minutes).timeIntervalSinceReferenceDate
            valuesChanged()
        }
    }

    /// The minute step; values that are not allowed are ignored.
    @objc var minuteInterval: Int {
        get { pickerRecord.minuteInterval }
        set {
            guard DatePickerMath.isValidMinuteInterval(newValue) else { return }
            pickerRecord.minuteInterval = newValue
            valuesChanged()
        }
    }

    /// The style asked for; a picker whose shown style changes takes that style's size.
    /// QUIRK: a new shown style sizes the frame to fit, except that an inline picker keeps a wider frame, and
    /// the count-down and year and month modes raise NSInternalInconsistencyException inline; observed on
    /// Mac Catalyst 27.0, pinned by runDateWheelTests.
    @objc var preferredDatePickerStyle: UIDatePickerStyle {
        get { pickerRecord.preferredStyle }
        set {
            let shown = datePickerStyle
            let next = newValue == .automatic ? UIDatePickerStyle.compact : newValue
            DatePickerRecord.checkSupported(mode: pickerRecord.mode, style: next)
            pickerRecord.preferredStyle = newValue
            if next != shown { fitToStyle() }
            invalidateIntrinsicContentSize()
            valuesChanged()
        }
    }

    /// The style shown: compact unless wheels or inline were asked for.
    /// QUIRK: the automatic style shows as compact; observed on Mac Catalyst 27.0, pinned by runDatePickerTests.
    @objc var datePickerStyle: UIDatePickerStyle {
        pickerRecord.preferredStyle == .automatic ? .compact : pickerRecord.preferredStyle
    }

    /// Whether the date is rounded down to the minute interval.
    @objc var roundsToMinuteInterval: Bool {
        get { pickerRecord.roundsToMinuteInterval }
        set { pickerRecord.roundsToMinuteInterval = newValue }
    }

    /// The size of the style and mode.
    /// QUIRK: the compact style is 20 points high and 79 (time, year and month), 99 (date), 188 (date and time) or 52 (count-down) wide; wheels are 320 by 216 and inline 320 by 366; observed on Mac Catalyst 27.0, pinned by runDatePickerTests.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        switch datePickerStyle {
        case .wheels: return CGSize(width: 320, height: 216)
        case .inline:
            switch pickerRecord.mode {
            case .time: return CGSize(width: 105.5, height: 52)
            case .date: return CGSize(width: 320, height: 324)
            default: return CGSize(width: 320, height: 366)
            }
        default:
            let widths: [UIDatePicker.Mode: CGFloat] = [.time: 79, .date: 99, .dateAndTime: 188, .countDownTimer: 52]
            return CGSize(width: widths[pickerRecord.mode] ?? 79, height: 20)
        }
    }

    /// The size that fits.
    @objc public override var intrinsicContentSize: CGSize { sizeThatFits(.zero) }

    /// Shows the wheels in the wheels style, turned to the picker's value, and the calendar inline in the modes
    /// with a day; takes away what the style does not show.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        if datePickerStyle == .compact {
            let fields = pickerRecord.fields ?? DatePickerFields(datePicker: self)
            pickerRecord.fields = fields
            fields.update()
        } else if let fields = pickerRecord.fields {
            for field in fields.fields { field.removeFromSuperview() }
            pickerRecord.fields = nil
        }
        if datePickerStyle == .inline, pickerRecord.mode != .time {
            let calendar = pickerRecord.calendarView ?? DatePickerCalendar(datePicker: self)
            if pickerRecord.calendarView == nil {
                pickerRecord.calendarView = calendar
                insertSubview(calendar.calendarView, at: 0)
            }
            calendar.update()
        } else if let calendar = pickerRecord.calendarView {
            calendar.calendarView.removeFromSuperview()
            pickerRecord.calendarView = nil
        }
        guard datePickerStyle == .wheels else {
            pickerRecord.wheels?.pickerView.removeFromSuperview()
            pickerRecord.wheels = nil
            return
        }
        let wheels = pickerRecord.wheels ?? DatePickerWheels(datePicker: self)
        if pickerRecord.wheels == nil {
            pickerRecord.wheels = wheels
            insertSubview(wheels.pickerView, at: 0)
        }
        wheels.update(animated: false)
    }

    /// A rounded box behind the compact fields or an inline time, with the time as text inline; the wheels and
    /// the calendar draw themselves, and under an inline calendar the time row has a label and the time in a box.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard datePickerStyle != .wheels, let ctx = UIGraphicsGetCurrentContext() else { return }
        if datePickerStyle == .inline, pickerRecord.mode != .time {
            guard pickerRecord.mode == .dateAndTime else { return }
            drawTimeRow(in: ctx)
            return
        }
        if datePickerStyle == .compact {
            ControlDrawing.fill(bounds, radius: 6, color: ControlDrawing.track, in: ctx)
            return
        }
        ControlDrawing.fill(bounds, radius: 6, color: ControlDrawing.track, in: ctx)
        let text = NSAttributedString(string: pickerRecord.text(of: self), attributes: [
            .font: UIFont.systemFont(ofSize: 13), .foregroundColor: ControlDrawing.dimmed(UIColor.black, enabled: isEnabled)])
        let size = text.size()
        text.draw(at: CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2))
    }
}

extension UIDatePicker {
    /// A date rounded down to the minute interval while rounding is on.
    @nonobjc func roundedToInterval(_ date: Date) -> Date {
        guard pickerRecord.roundsToMinuteInterval, pickerRecord.minuteInterval > 1 else { return date }
        var calendar = self.calendar ?? Calendar.current
        if let zone = pickerRecord.timeZone { calendar.timeZone = zone }
        let minute = calendar.component(.minute, from: date)
        return date.addingTimeInterval(-DatePickerMath.secondsToRoundDown(minute: minute, interval: pickerRecord.minuteInterval))
    }

    /// Redraws the picker and brings its wheels up to date.
    @nonobjc func valuesChanged() {
        setNeedsDisplay()
        setNeedsLayout()
    }

    /// The row under an inline calendar: a label at the left and the time in a rounded box at the right.
    @nonobjc func drawTimeRow(in ctx: CGContext) {
        let top = bounds.minY + DatePickerCalendar.timeRowTop
        let label = NSAttributedString(string: DatePickerRecord.timeRowLabel(locale: locale), attributes: [
            .font: UIFont.systemFont(ofSize: 17), .foregroundColor: ControlDrawing.dimmed(UIColor.label, enabled: isEnabled)])
        label.draw(at: CGPoint(x: bounds.minX + 8, y: top + 8))
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.timeStyle = .short
        let time = NSAttributedString(string: formatter.string(from: date), attributes: [
            .font: UIFont.systemFont(ofSize: 17), .foregroundColor: ControlDrawing.dimmed(UIColor.label, enabled: isEnabled)])
        let size = time.size()
        let box = CGRect(x: bounds.maxX - 8 - (size.width + 24), y: top, width: size.width + 24, height: 36)
        ControlDrawing.fill(box, radius: 6, color: ControlDrawing.track, in: ctx)
        time.draw(at: CGPoint(x: box.midX - size.width / 2, y: box.midY - size.height / 2))
    }

    /// Sizes the frame for the style shown: to fit, keeping a wider frame inline.
    @nonobjc func fitToStyle() {
        let fit = sizeThatFits(.zero)
        let width = datePickerStyle == .inline ? max(frame.width, fit.width) : fit.width
        frame = CGRect(origin: frame.origin, size: CGSize(width: width, height: fit.height))
    }
}

/// A date picker's values.
final class DatePickerRecord {
    static let initialSize = CGSize(width: 188, height: 20)

    var mode = UIDatePicker.Mode.dateAndTime
    var locale: Locale?
    var calendar: Calendar?
    var timeZone: TimeZone?
    var range = DateRange(raw: Date().timeIntervalSinceReferenceDate)
    var countDown: TimeInterval = 0
    var minuteInterval = 1
    var preferredStyle = UIDatePickerStyle.automatic
    var roundsToMinuteInterval = true
    /// The wheels shown in the wheels style.
    var wheels: DatePickerWheels?
    /// The calendar shown inline.
    var calendarView: DatePickerCalendar?
    /// The fields shown in the compact style.
    var fields: DatePickerFields?

    /// The word before the time under an inline calendar.
    static func timeRowLabel(locale: Locale?) -> String {
        (locale?.language.languageCode?.identifier ?? "en") == "en" ? "Time" : ""
    }

    /// Raises when a mode cannot be shown in a style: the count-down and year and month modes inline.
    static func checkSupported(mode: UIDatePicker.Mode, style: UIDatePickerStyle) {
        guard style == .inline, mode == .countDownTimer || mode == .yearAndMonth else { return }
        let name = mode == .countDownTimer ? "countDownTimer" : "yearAndMonth"
        NSException(name: .internalInconsistencyException,
                    reason: "UIDatePickerMode .\(name) is unsupported when using style .inline.", userInfo: nil).raise()
    }

    /// The chosen value as the picker shows it.
    func text(of picker: UIDatePicker) -> String {
        if mode == .countDownTimer {
            let minutes = Int(countDown) / 60
            return String(format: "%d:%02d", minutes / 60, minutes % 60)
        }
        let formatter = DateFormatter()
        formatter.locale = picker.locale
        if let calendar { formatter.calendar = calendar }
        if let timeZone { formatter.timeZone = timeZone }
        switch mode {
        case .time: formatter.timeStyle = .short
        case .date: formatter.dateStyle = .medium
        case .yearAndMonth: formatter.setLocalizedDateFormatFromTemplate("MMMMy")
        default:
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
        }
        return formatter.string(from: picker.date)
    }
}
