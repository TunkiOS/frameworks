import UIKitPrivate
import Foundation

@objc @implementation
extension UICalendarSelection {
    @nonobjc final let selectionRecord = CalendarSelectionRecord()

    /// Makes a selection; the subclasses' initializers are the way in.
    @objc override init() {
        super.init()
    }

    /// Redraws the calendar view, which asks the delegate again which dates can be selected.
    @objc func updateSelectableDates() {
        selectionRecord.calendarView?.setNeedsDisplay()
    }
}

extension UICalendarSelection {
    /// The calendar view the selection belongs to.
    @nonobjc var calendarView: UICalendarView? {
        get { selectionRecord.calendarView }
        set { selectionRecord.calendarView = newValue }
    }

    /// Handles a tap on a day; the subclasses say what it does.
    @nonobjc func userTapped(_ day: DateComponents) {
        if let single = self as? UICalendarSelectionSingleDate { single.singleDayTapped(day) }
        else if let multiple = self as? UICalendarSelectionMultiDate { multiple.multipleDayTapped(day) }
        else if #available(iOS 18.0, macCatalyst 18.0, *), let week = self as? UICalendarSelectionWeekOfYear { week.weekDayTapped(day) }
    }

    /// Whether a day is drawn as selected.
    @nonobjc func isSelected(_ day: DateComponents) -> Bool {
        if let single = self as? UICalendarSelectionSingleDate { return single.selectedDate.map { CalendarDay.same($0, day) } ?? false }
        if let multiple = self as? UICalendarSelectionMultiDate { return multiple.selectedDates.contains { CalendarDay.same($0, day) } }
        if #available(iOS 18.0, macCatalyst 18.0, *), let week = self as? UICalendarSelectionWeekOfYear, let selected = week.selectedWeekOfYear,
           let calendar = calendarView?.calendar {
            return CalendarDay.weekOfYear(of: day, in: calendar).map { CalendarDay.sameWeek($0, selected) } ?? false
        }
        return false
    }

    /// Whether the delegate lets a day be picked.
    @nonobjc func canSelect(_ day: DateComponents) -> Bool {
        if let single = self as? UICalendarSelectionSingleDate { return single.delegate?.dateSelection?(single, canSelectDate: day) ?? true }
        if let multiple = self as? UICalendarSelectionMultiDate { return multiple.delegate?.multiDateSelection?(multiple, canSelectDate: day) ?? true }
        if #available(iOS 18.0, macCatalyst 18.0, *), let week = self as? UICalendarSelectionWeekOfYear, let calendar = calendarView?.calendar {
            return week.delegate?.week?(ofYearSelection: week, canSelectWeekOfYear: CalendarDay.weekOfYear(of: day, in: calendar)) ?? true
        }
        return true
    }

    /// Gives a day the view's calendar, as days the view holds have.
    /// QUIRK: they have no time zone, the view's own included; observed on Mac Catalyst 27.0, pinned by runCalendarRangeTests.
    @nonobjc func placed(_ day: DateComponents) -> DateComponents {
        guard let view = calendarView else { return day }
        var placed = day
        placed.calendar = view.calendar
        return placed
    }

    /// Forgets the selected days that do not pass.
    @nonobjc func keepDays(where passes: (DateComponents) -> Bool) {
        if let single = self as? UICalendarSelectionSingleDate, let day = single.selectedDate, !passes(day) { single.selectionDates.single = nil }
        if let multiple = self as? UICalendarSelectionMultiDate { multiple.selectionDates.multiple.removeAll { !passes($0) } }
    }

    /// Called when the selection is given to a calendar view.
    @nonobjc func didMoveToCalendarView() {
        if let single = self as? UICalendarSelectionSingleDate, let day = single.selectedDate {
            single.selectionDates.single = placed(day)
            calendarView?.show(day)
        } else if let multiple = self as? UICalendarSelectionMultiDate {
            multiple.selectionDates.multiple = multiple.selectionDates.multiple.map(placed)
        }
    }
}

@objc @implementation
extension UICalendarSelectionSingleDate {
    @nonobjc final let selectionDates = CalendarSelectionDates()

    /// Makes a selection of nothing, with no delegate.
    @objc override init() {
        super.init()
    }

    /// Makes a selection with a delegate.
    @objc(initWithDelegate:) init(delegate: (any UICalendarSelectionSingleDateDelegate)?) {
        self.delegate = delegate
        super.init()
    }

    /// The object told about the selection, which is not retained.
    @objc public private(set) weak var delegate: (any UICalendarSelectionSingleDateDelegate)?

    /// The selected day.
    /// QUIRK: in a calendar view, the day takes the view's calendar and time zone and the view shows
    /// its month; observed on Mac Catalyst 27.0, pinned by runCalendarViewTests.
    @objc var selectedDate: DateComponents? {
        get { selectionDates.single }
        set { setSelected(newValue, animated: false) }
    }

    /// Sets the selected day.
    @objc(setSelectedDate:animated:) func setSelected(_ selectedDate: DateComponents?, animated: Bool) {
        selectionDates.single = selectedDate.map(placed)
        if let selectedDate { calendarView?.show(selectedDate) }
        calendarView?.setNeedsDisplay()
    }
}

extension UICalendarSelectionSingleDate {
    /// A tap picks the day, if the delegate lets it, and tells the delegate.
    @nonobjc func singleDayTapped(_ day: DateComponents) {
        guard canSelect(day) else { return }
        selectionDates.single = placed(day)
        calendarView?.setNeedsDisplay()
        delegate?.dateSelection(self, didSelectDate: selectionDates.single)
    }
}

@objc @implementation
extension UICalendarSelectionMultiDate {
    @nonobjc final let selectionDates = CalendarSelectionDates()

    /// Makes a selection of nothing, with no delegate.
    /// QUIRK: this one is made by `initWithDelegate:`, unlike the other selections; observed with a subclass on Mac
    /// Catalyst 27.0, pinned by runMadeConfigurationTests.
    @objc override convenience init() {
        self.init(delegate: nil)
    }

    /// Makes a selection with a delegate.
    @objc(initWithDelegate:) init(delegate: (any UICalendarSelectionMultiDateDelegate)?) {
        self.delegate = delegate
        super.init()
    }

    /// The object told about the selection, which is not retained.
    @objc public private(set) weak var delegate: (any UICalendarSelectionMultiDateDelegate)?

    /// The selected days, kept as given, repeats included.
    /// QUIRK: the same day given twice is kept twice; observed on Mac Catalyst 27.0, pinned by
    /// runCalendarViewTests.
    @objc var selectedDates: [DateComponents] {
        get { selectionDates.multiple }
        set { setSelectedDates(newValue, animated: false) }
    }

    /// Sets the selected days.
    @objc(setSelectedDates:animated:) func setSelectedDates(_ selectedDates: [DateComponents], animated: Bool) {
        selectionDates.multiple = selectedDates.map(placed)
        calendarView?.setNeedsDisplay()
    }
}

extension UICalendarSelectionMultiDate {
    /// A tap adds the day, or takes it away when it is selected, if the delegate lets it.
    @nonobjc func multipleDayTapped(_ day: DateComponents) {
        let day = placed(day)
        if selectionDates.multiple.contains(where: { CalendarDay.same($0, day) }) {
            guard delegate?.multiDateSelection?(self, canDeselectDate: day) ?? true else { return }
            selectionDates.multiple.removeAll { CalendarDay.same($0, day) }
            calendarView?.setNeedsDisplay()
            delegate?.multiDateSelection(self, didDeselectDate: day)
        } else {
            guard canSelect(day) else { return }
            selectionDates.multiple.append(day)
            calendarView?.setNeedsDisplay()
            delegate?.multiDateSelection(self, didSelectDate: day)
        }
    }
}

@available(iOS 18.0, macCatalyst 18.0, *)
@objc @implementation
extension UICalendarSelectionWeekOfYear {
    @nonobjc final let selectionDates = CalendarSelectionDates()

    /// Makes a selection of nothing, with no delegate.
    @objc override init() {
        super.init()
    }

    /// Makes a selection with a delegate.
    @objc(initWithDelegate:) init(delegate: (any UICalendarSelectionWeekOfYearDelegate)?) {
        self.delegate = delegate
        super.init()
    }

    /// The object told about the selection, which is not retained.
    @objc public private(set) weak var delegate: (any UICalendarSelectionWeekOfYearDelegate)?

    /// The selected week, as its year for weeks and week of the year.
    @objc var selectedWeekOfYear: DateComponents? {
        get { selectionDates.single }
        set { setSelected(newValue, animated: false) }
    }

    /// Sets the selected week.
    @objc(setSelectedWeekOfYear:animated:) func setSelected(_ selectedWeekOfYear: DateComponents?, animated: Bool) {
        selectionDates.single = selectedWeekOfYear
        calendarView?.setNeedsDisplay()
    }
}

@available(iOS 18.0, macCatalyst 18.0, *)
extension UICalendarSelectionWeekOfYear {
    /// A tap picks the day's week, if the delegate lets it, and tells the delegate.
    @nonobjc func weekDayTapped(_ day: DateComponents) {
        guard let calendar = calendarView?.calendar, let week = CalendarDay.weekOfYear(of: day, in: calendar), canSelect(day) else { return }
        selectionDates.single = week
        calendarView?.setNeedsDisplay()
        delegate?.week(ofYearSelection: self, didSelectWeekOfYear: week)
    }
}

/// What a calendar selection belongs to.
final class CalendarSelectionRecord {
    weak var calendarView: UICalendarView?
}

/// A calendar selection's dates and delegate.
final class CalendarSelectionDates {
    var single: DateComponents?
    var multiple: [DateComponents] = []
}

/// Comparing days and weeks given as date components.
enum CalendarDay {
    /// Whether two components name the same day: the same era (when both have one), year, month and day.
    static func same(_ a: DateComponents, _ b: DateComponents) -> Bool {
        if let ea = a.era, let eb = b.era, ea != eb { return false }
        return a.year == b.year && a.month == b.month && a.day == b.day
    }

    /// Whether two components name the same week of a year.
    static func sameWeek(_ a: DateComponents, _ b: DateComponents) -> Bool {
        a.yearForWeekOfYear == b.yearForWeekOfYear && a.weekOfYear == b.weekOfYear
    }

    /// The week of the year a day is in.
    static func weekOfYear(of day: DateComponents, in calendar: Calendar) -> DateComponents? {
        guard let date = calendar.date(from: day) else { return nil }
        var week = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        week.calendar = calendar
        return week
    }
}
