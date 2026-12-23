import UIKitPrivate
import Foundation
import CoreGraphics

/// The wheels of a date picker in the wheels style: a picker view filling the date picker, whose columns
/// are the fields of the mode. Spinning a column changes the date, kept inside the limits, and sends
/// value changed.
final class DatePickerWheels: NSObject, UIPickerViewDataSource, UIPickerViewDelegate {
    weak var datePicker: UIDatePicker?
    let pickerView = UIPickerView(frame: CGRect(origin: .zero, size: PickerRecord.size))
    private(set) var wheels: DateWheels
    /// The settings the wheels were made for; others make them again.
    private var settings: Settings

    private struct Settings: Equatable {
        var mode: Int
        var calendar: Calendar
        var locale: Locale
        var minuteInterval: Int
    }

    init(datePicker: UIDatePicker) {
        self.datePicker = datePicker
        settings = DatePickerWheels.settings(of: datePicker)
        wheels = DatePickerWheels.wheels(for: settings)
        super.init()
        pickerView.dataSource = self
        pickerView.delegate = self
    }

    private static func settings(of picker: UIDatePicker) -> Settings {
        var calendar = picker.calendar ?? Calendar.current
        if let zone = picker.timeZone { calendar.timeZone = zone }
        return Settings(mode: picker.datePickerMode.rawValue, calendar: calendar, locale: picker.locale ?? Locale.current,
                        minuteInterval: picker.minuteInterval)
    }

    private static func wheels(for settings: Settings) -> DateWheels {
        DateWheels(mode: DateWheels.Mode(rawValue: settings.mode) ?? .dateAndTime, calendar: settings.calendar,
                   locale: settings.locale, minuteInterval: settings.minuteInterval, reference: Date())
    }

    /// Fills the date picker, makes the columns again when the mode, calendar, locale or interval changed,
    /// and turns each column to the date or count-down the picker holds.
    func update(animated: Bool) {
        guard let datePicker else { return }
        pickerView.frame = datePicker.bounds
        let current = DatePickerWheels.settings(of: datePicker)
        if current != settings {
            settings = current
            wheels = DatePickerWheels.wheels(for: current)
            pickerView.reloadAllComponents()
        }
        let rows = wheels.mode == .countDownTimer ? wheels.rows(forCountDown: datePicker.countDownDuration) : wheels.rows(for: datePicker.date)
        for (column, row) in rows.enumerated() where pickerView.selectedRow(inComponent: column) != row {
            pickerView.selectRow(row, inComponent: column, animated: animated)
        }
    }

    // MARK: Data source and delegate

    func numberOfComponents(in pickerView: UIPickerView) -> Int { wheels.columns.count }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        wheels.columns.indices.contains(component) ? wheels.rowCount(of: wheels.columns[component]) : 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard wheels.columns.indices.contains(component) else { return nil }
        return wheels.title(of: wheels.columns[component], row: row, today: Date())
    }

    /// A column as wide as its widest value, with room around it.
    func pickerView(_ pickerView: UIPickerView, widthForComponent component: Int) -> CGFloat {
        guard wheels.columns.indices.contains(component) else { return 0 }
        let kind = wheels.columns[component]
        let samples: [Int]
        switch kind {
        case .date: samples = [DateWheels.dateReach - 3, DateWheels.dateReach + 10, DateWheels.dateReach + 120]
        case .year: samples = [2025]
        default: samples = Array(0..<min(wheels.cycle(of: kind) ?? wheels.rowCount(of: kind), 31))
        }
        let font = UIFont.systemFont(ofSize: 17)
        let widest = samples.map { (wheels.title(of: kind, row: $0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return ceil(widest) + 24
    }

    /// A settled column makes the new date; one outside the limits turns back to them.
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard let datePicker else { return }
        let rows = (0..<wheels.columns.count).map { pickerView.selectedRow(inComponent: $0) }
        if wheels.mode == .countDownTimer {
            datePicker.countDownDuration = wheels.countDown(rows: rows)
        } else {
            datePicker.pickerRecord.range.raw = wheels.date(rows: rows, keeping: datePicker.date).timeIntervalSinceReferenceDate
            datePicker.pickerRecord.range.raw = datePicker.pickerRecord.range.value
        }
        update(animated: true)
        datePicker.sendActions(for: .valueChanged)
    }
}
