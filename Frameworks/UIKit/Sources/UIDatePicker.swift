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

    /// Makes a picker of the date and time, set to now.
    @objc override init() {
        super.init(frame: CGRect(origin: .zero, size: DatePickerRecord.initialSize))
    }

    /// Makes a picker at a frame's origin, at the size a picker starts with.
    /// QUIRK: a date picker made with any frame is 188 by 20 points; observed on Mac Catalyst 27.0, pinned by runDatePickerTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: DatePickerRecord.initialSize))
    }

    /// What the picker chooses.
    @objc var datePickerMode: UIDatePicker.Mode {
        get { pickerRecord.mode }
        set { pickerRecord.mode = newValue; invalidateIntrinsicContentSize(); setNeedsDisplay() }
    }

    /// The locale; the current one unless set.
    @objc var locale: Locale? {
        get { pickerRecord.locale ?? Locale.current }
        set { pickerRecord.locale = newValue; setNeedsDisplay() }
    }

    /// The calendar; nil brings back the current one.
    @objc var calendar: Calendar! {
        get { pickerRecord.calendar ?? Calendar.current }
        set { pickerRecord.calendar = newValue; setNeedsDisplay() }
    }

    /// The time zone.
    @objc var timeZone: TimeZone? {
        get { pickerRecord.timeZone }
        set { pickerRecord.timeZone = newValue; setNeedsDisplay() }
    }

    /// The date inside the limits, rounded down to the minute interval when asked.
    @objc var date: Date {
        get {
            let limited = Date(timeIntervalSinceReferenceDate: pickerRecord.range.value)
            guard pickerRecord.roundsToMinuteInterval, pickerRecord.minuteInterval > 1 else { return limited }
            var calendar = self.calendar ?? Calendar.current
            if let zone = pickerRecord.timeZone { calendar.timeZone = zone }
            let minute = calendar.component(.minute, from: limited)
            return limited.addingTimeInterval(-DatePickerMath.secondsToRoundDown(minute: minute, interval: pickerRecord.minuteInterval))
        }
        set { setDate(newValue, animated: false) }
    }

    /// Sets the date; the limits apply when it is read.
    @objc(setDate:animated:) func setDate(_ date: Date, animated: Bool) {
        pickerRecord.range.raw = date.timeIntervalSinceReferenceDate
        setNeedsDisplay()
    }

    /// The earliest date.
    @objc var minimumDate: Date? {
        get { pickerRecord.range.minimum.map(Date.init(timeIntervalSinceReferenceDate:)) }
        set { pickerRecord.range.minimum = newValue?.timeIntervalSinceReferenceDate; invalidateIntrinsicContentSize(); setNeedsDisplay() }
    }

    /// The latest date.
    @objc var maximumDate: Date? {
        get { pickerRecord.range.maximum.map(Date.init(timeIntervalSinceReferenceDate:)) }
        set { pickerRecord.range.maximum = newValue?.timeIntervalSinceReferenceDate; invalidateIntrinsicContentSize(); setNeedsDisplay() }
    }

    /// The count-down length, from 0 to 23:59 in steps of the minute interval.
    @objc var countDownDuration: TimeInterval {
        get { pickerRecord.countDown }
        set { pickerRecord.countDown = DatePickerMath.countDown(newValue, interval: pickerRecord.minuteInterval); setNeedsDisplay() }
    }

    /// The minute step; values that are not allowed are ignored.
    @objc var minuteInterval: Int {
        get { pickerRecord.minuteInterval }
        set {
            guard DatePickerMath.isValidMinuteInterval(newValue) else { return }
            pickerRecord.minuteInterval = newValue
            setNeedsDisplay()
        }
    }

    /// The style asked for.
    @objc var preferredDatePickerStyle: UIDatePickerStyle {
        get { pickerRecord.preferredStyle }
        set { pickerRecord.preferredStyle = newValue; invalidateIntrinsicContentSize(); setNeedsDisplay() }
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
        case .inline: return CGSize(width: 320, height: 366)
        default:
            let widths: [UIDatePicker.Mode: CGFloat] = [.time: 79, .date: 99, .dateAndTime: 188, .countDownTimer: 52]
            return CGSize(width: widths[pickerRecord.mode] ?? 79, height: 20)
        }
    }

    /// The size that fits.
    @objc public override var intrinsicContentSize: CGSize { sizeThatFits(.zero) }

    /// The chosen value as text in a rounded box.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ControlDrawing.fill(bounds, radius: 6, color: ControlDrawing.track, in: ctx)
        let text = NSAttributedString(string: pickerRecord.text(of: self), attributes: [
            .font: UIFont.systemFont(ofSize: 13), .foregroundColor: ControlDrawing.dimmed(UIColor.black, enabled: isEnabled)])
        let size = text.size()
        text.draw(at: CGPoint(x: bounds.midX - size.width / 2, y: bounds.midY - size.height / 2))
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
