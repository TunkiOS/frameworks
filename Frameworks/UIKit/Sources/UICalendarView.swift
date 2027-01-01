import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICalendarView {
    @nonobjc final let calendarRecord = CalendarViewRecord()

    /// Makes a calendar view in a frame, showing the current month.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        // QUIRK: observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
        layoutRecord.margins = UIEdgeInsets(top: 16, left: 8, bottom: 16, right: 8)
        layoutRecord.preservesSuperviewMargins = true
    }

    /// Reads the view's own values from an archive; the calendar's settings start at their defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// The object asked for decorations.
    @objc weak var delegate: (any UICalendarViewDelegate)?

    /// What tapping a day does.
    @objc var selectionBehavior: UICalendarSelection? {
        get { calendarRecord.selection }
        set {
            guard newValue !== calendarRecord.selection else { return }
            calendarRecord.selection?.calendarView = nil
            calendarRecord.selection = newValue
            newValue?.calendarView = self
            newValue?.didMoveToCalendarView()
            setNeedsDisplay()
        }
    }

    /// The locale of the names drawn.
    @objc var locale: Locale {
        get { calendarRecord.locale }
        set { calendarRecord.locale = newValue; setNeedsDisplay() }
    }

    /// The calendar the days are laid out by.
    @objc var calendar: Calendar {
        get { calendarRecord.calendar }
        set { calendarRecord.calendar = newValue; setNeedsDisplay() }
    }

    /// The time zone of the days, or nil for the calendar's.
    @objc var timeZone: TimeZone? {
        get { calendarRecord.timeZone }
        set { calendarRecord.timeZone = newValue; setNeedsDisplay() }
    }

    /// The system font design the view draws with.
    @objc var fontDesign: UIFontDescriptor.SystemDesign {
        get { calendarRecord.fontDesign }
        set { calendarRecord.fontDesign = newValue; setNeedsDisplay() }
    }

    /// The dates the view can show.
    /// QUIRK: a shown month outside the new range moves to the range's nearest end; observed on Mac
    /// Catalyst 27.0, pinned by runCalendarViewTests. Days that were selected outside it are no longer selected, and the
    /// delegate is not told; observed the same way, pinned by runCalendarRangeTests.
    @objc var availableDateRange: DateInterval {
        get { calendarRecord.availableRange }
        set {
            calendarRecord.availableRange = newValue
            calendarRecord.selection?.keepDays { isInRange($0) }
            let shown = firstDayShown()
            if let shown, shown > newValue.end { show(dayOf: newValue.end) }
            else if let shown, let last = workingCalendar.date(byAdding: .month, value: 1, to: shown), last <= newValue.start { show(dayOf: newValue.start) }
            setNeedsDisplay()
        }
    }

    /// The month shown, with the view's calendar and no time zone, as observed on Mac Catalyst 27.0.
    @objc var visibleDateComponents: DateComponents {
        get {
            var month = DateComponents()
            month.calendar = calendar
            month.era = calendarRecord.era
            month.year = calendarRecord.year
            month.month = calendarRecord.month
            month.isLeapMonth = false
            return month
        }
        set { setVisibleDateComponents(newValue, animated: false) }
    }

    /// Shows the month of some components; the day is ignored.
    @objc(setVisibleDateComponents:animated:) func setVisibleDateComponents(_ dateComponents: DateComponents, animated: Bool) {
        show(dateComponents)
    }

    /// Whether days get decorations.
    @objc var wantsDateDecorations: Bool {
        get { calendarRecord.wantsDecorations }
        set { calendarRecord.wantsDecorations = newValue; reloadAllDecorations() }
    }

    /// Asks again for some days' decorations.
    @objc(reloadDecorationsForDateComponents:animated:) func reloadDecorations(forDateComponents dates: [DateComponents], animated: Bool) {
        for date in dates { calendarRecord.decorations.removeValue(forKey: CalendarViewRecord.key(date)) }
        setNeedsLayout()
        setNeedsDisplay()
    }

    // MARK: Size and drawing

    /// The size at its widest, 391 by 383 points.
    @objc public override var intrinsicContentSize: CGSize { CalendarGrid.size(fittingWidth: CalendarGrid.maximumWidth) }

    /// The size for a width: between 280 and 391 points wide, and as tall as that width needs.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CalendarGrid.size(fittingWidth: size.width)
    }

    /// Places the custom views of the decorations under their days.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        for view in calendarRecord.decorationViews { view.removeFromSuperview() }
        calendarRecord.decorationViews = []
        guard let grid = currentGrid() else { return }
        for day in 1...max(grid.days, 1) where grid.days > 0 {
            guard let place = grid.place(ofDay: day), let decoration = decoration(forDay: day),
                  let provider = decoration.decorationRecord.provider else { continue }
            let view = provider()
            let cell = CalendarGrid.cellRect(row: place.row, column: place.column, in: bounds)
            let size = view.sizeThatFits(cell.size)
            view.frame = CGRect(x: cell.midX - size.width / 2, y: cell.maxY - size.height - 2, width: size.width, height: size.height)
            addSubview(view)
            calendarRecord.decorationViews.append(view)
        }
    }

    /// The header with the month and the arrows, the weekday names, and the days, the selected ones
    /// on a tint circle and today in the tint.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(), let grid = currentGrid() else { return }
        let tint = tintColor ?? UIColor.systemBlue
        let header = CGRect(x: bounds.minX + 16, y: bounds.minY, width: bounds.width - 104, height: CalendarGrid.headerHeight)
        drawText(monthTitle(), in: header, font: font(size: 17, bold: true), color: .black, centered: false)
        drawText("‹", in: CGRect(x: bounds.maxX - 88, y: bounds.minY, width: 44, height: CalendarGrid.headerHeight), font: font(size: 24, bold: false), color: tint, centered: true)
        drawText("›", in: CGRect(x: bounds.maxX - 44, y: bounds.minY, width: 44, height: CalendarGrid.headerHeight), font: font(size: 24, bold: false), color: tint, centered: true)
        let symbols = weekdaySymbols()
        for column in 0..<CalendarGrid.columns {
            let name = symbols[(grid.weekday(ofColumn: column) - 1) % symbols.count]
            drawText(name, in: CalendarGrid.weekdayRect(column: column, in: bounds), font: font(size: 13, bold: true), color: ControlDrawing.secondary, centered: true)
        }
        let today = workingCalendar.dateComponents([.era, .year, .month, .day], from: Date())
        for day in 1...max(grid.days, 1) where grid.days > 0 {
            guard let place = grid.place(ofDay: day) else { continue }
            let cell = CalendarGrid.cellRect(row: place.row, column: place.column, in: bounds)
            let components = dayComponents(day)
            let selected = calendarRecord.selection?.isSelected(components) ?? false
            let isToday = CalendarDay.same(today, components)
            let enabled = isSelectable(components)
            var color: UIColor = isToday ? tint : .black
            if selected {
                let side = min(cell.width, cell.height) - 4
                ControlDrawing.fillCircle(CGRect(x: cell.midX - side / 2, y: cell.midY - side / 2, width: side, height: side),
                                          color: isToday ? tint : tint.withAlphaComponent(0.15), in: ctx)
                color = isToday ? .white : tint
            }
            if !enabled { color = ControlDrawing.secondary }
            drawText(String(day), in: cell, font: font(size: 20, bold: selected || isToday), color: color, centered: true)
            if let decoration = decoration(forDay: day), decoration.decorationRecord.provider == nil {
                draw(decoration, under: cell, in: ctx)
            }
        }
    }

    // MARK: Touches

    /// A tap on a day hands it to the selection; a tap on an arrow shows the month before or after.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return super.touchesEnded(touches, with: event) }
        let point = touch.location(in: self)
        if let step = CalendarGrid.headerButton(at: point, in: bounds) {
            let moved = CalendarGrid.month(calendarRecord.month, ofYear: calendarRecord.year, movedBy: step)
            var month = DateComponents()
            month.year = moved.year
            month.month = moved.month
            show(month)
            return
        }
        guard let cell = CalendarGrid.cell(at: point, in: bounds), let grid = currentGrid(),
              let day = grid.day(row: cell.row, column: cell.column) else { return }
        let components = dayComponents(day)
        guard isSelectable(components) else { return }
        calendarRecord.selection?.userTapped(components)
    }
}

extension UICalendarView {
    /// The calendar with the view's time zone.
    @nonobjc var workingCalendar: Calendar {
        var calendar = calendarRecord.calendar
        if let zone = calendarRecord.timeZone { calendar.timeZone = zone }
        return calendar
    }

    /// The layout of the month shown.
    @nonobjc func currentGrid() -> CalendarGrid? {
        CalendarGrid(year: calendarRecord.year, month: calendarRecord.month, era: calendarRecord.era, calendar: workingCalendar)
    }

    /// The first moment of the month shown.
    @nonobjc func firstDayShown() -> Date? {
        var components = DateComponents()
        components.era = calendarRecord.era
        components.year = calendarRecord.year
        components.month = calendarRecord.month
        components.day = 1
        return workingCalendar.date(from: components)
    }

    /// Shows the month of a date.
    @nonobjc func show(dayOf date: Date) {
        show(workingCalendar.dateComponents([.era, .year, .month], from: date))
    }

    /// Shows the month of some components, telling the delegate when the month changes.
    @nonobjc func show(_ components: DateComponents) {
        guard let year = components.year ?? components.yearForWeekOfYear, let month = components.month else { return }
        let previous = visibleDateComponents
        var era = components.era
        if era == nil {
            var probe = DateComponents()
            probe.year = year
            probe.month = month
            probe.day = 1
            era = workingCalendar.date(from: probe).map { workingCalendar.component(.era, from: $0) }
        }
        guard era != calendarRecord.era || year != calendarRecord.year || month != calendarRecord.month else { return }
        calendarRecord.era = era ?? calendarRecord.era
        calendarRecord.year = year
        calendarRecord.month = month
        reloadAllDecorations()
        delegate?.calendarView?(self, didChangeVisibleDateComponentsFrom: previous)
    }

    /// Forgets every decoration so that the delegate is asked again.
    @nonobjc func reloadAllDecorations() {
        calendarRecord.decorations = [:]
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// The components of a day of the month shown.
    @nonobjc func dayComponents(_ day: Int) -> DateComponents {
        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = workingCalendar.timeZone
        components.era = calendarRecord.era
        components.year = calendarRecord.year
        components.month = calendarRecord.month
        components.day = day
        return components
    }

    /// Whether a day is in the available range and the selection lets it be picked.
    @nonobjc func isSelectable(_ day: DateComponents) -> Bool {
        isInRange(day) && calendarRecord.selection?.canSelect(day) ?? true
    }

    /// Whether any of a day is in the available range.
    @nonobjc func isInRange(_ day: DateComponents) -> Bool {
        guard let date = workingCalendar.date(from: day) else { return false }
        let range = calendarRecord.availableRange
        guard let end = workingCalendar.date(byAdding: .day, value: 1, to: date) else { return false }
        return end > range.start && date <= range.end
    }

    /// The decoration of a day, asked of the delegate once until reloaded.
    @nonobjc func decoration(forDay day: Int) -> UICalendarView.Decoration? {
        guard calendarRecord.wantsDecorations, let delegate else { return nil }
        let components = dayComponents(day)
        let key = CalendarViewRecord.key(components)
        if let cached = calendarRecord.decorations[key] { return cached }
        let decoration = delegate.calendarView?(self, decorationFor: components)
        calendarRecord.decorations[key] = .some(decoration)
        return decoration
    }

    /// Draws a dot or an image decoration under a day's number.
    @nonobjc func draw(_ decoration: UICalendarView.Decoration, under cell: CGRect, in ctx: CGContext) {
        let record = decoration.decorationRecord
        let side = CalendarViewRecord.decorationSide(record.size, image: record.image != nil)
        let frame = CGRect(x: cell.midX - side / 2, y: cell.maxY - side - 3, width: side, height: side)
        let color = record.color ?? ControlDrawing.secondary
        if let image = record.image {
            image.withTintColor(color).draw(in: frame)
        } else {
            ControlDrawing.fillCircle(frame, color: color, in: ctx)
        }
    }

    /// The month and year, as the locale names them.
    @nonobjc func monthTitle() -> String {
        let formatter = DateFormatter()
        formatter.calendar = workingCalendar
        formatter.timeZone = workingCalendar.timeZone
        formatter.locale = calendarRecord.locale
        formatter.setLocalizedDateFormatFromTemplate("LLLLy")
        return firstDayShown().map { formatter.string(from: $0) } ?? ""
    }

    /// The short weekday names, Sunday first, in capitals.
    @nonobjc func weekdaySymbols() -> [String] {
        let formatter = DateFormatter()
        formatter.locale = calendarRecord.locale
        formatter.calendar = workingCalendar
        let symbols = formatter.shortStandaloneWeekdaySymbols ?? ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        return symbols.map { $0.uppercased(with: calendarRecord.locale) }
    }

    /// The system font of a size, in the view's design.
    @nonobjc func font(size: CGFloat, bold: Bool) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular)
        guard let descriptor = base.fontDescriptor.withDesign(calendarRecord.fontDesign) else { return base }
        return UIFont(descriptor: descriptor, size: size)
    }

    /// Draws a line of text in a rectangle, centered up and down.
    @nonobjc func drawText(_ text: String, in rect: CGRect, font: UIFont, color: UIColor, centered: Bool) {
        let style = NSMutableParagraphStyle()
        style.alignment = centered ? .center : .left
        let string = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .paragraphStyle: style])
        let height = ceil(font.lineHeight)
        string.draw(in: CGRect(x: rect.minX, y: rect.midY - height / 2, width: rect.width, height: height))
    }
}

@objc @implementation
extension UICalendarView.Decoration {
    @nonobjc final let decorationRecord = CalendarDecorationRecord()

    /// A medium dot in the default color.
    @objc override init() {
        super.init()
    }

    /// An image, or a dot when there is none, in a color and size.
    @objc(initWithImage:color:size:) init(__image image: UIImage?, color: UIColor?, size: UICalendarView.DecorationSize) {
        decorationRecord.image = image
        decorationRecord.color = color
        decorationRecord.size = size
        super.init()
    }

    /// A view made by a block when the day is shown.
    @objc(initWithCustomViewProvider:) init(__customViewProvider customViewProvider: @escaping () -> UIView) {
        decorationRecord.provider = customViewProvider
        super.init()
    }
}

/// A calendar view's values, in an object of their own.
final class CalendarViewRecord {
    var selection: UICalendarSelection?
    var locale = Locale.current
    var calendar = Calendar.current
    var timeZone: TimeZone?
    var fontDesign = UIFontDescriptor.SystemDesign.default
    /// QUIRK: the range runs from the start of the year 1 to the start of the year 4001, UTC; observed
    /// on Mac Catalyst 27.0, pinned by runCalendarViewTests.
    var availableRange = DateInterval(start: CalendarViewRecord.startOfYear(1), end: CalendarViewRecord.startOfYear(4001))
    var era: Int?
    var year: Int
    var month: Int
    var wantsDecorations = true
    var decorations: [String: UICalendarView.Decoration?] = [:]
    var decorationViews: [UIView] = []

    init() {
        let today = Calendar.current.dateComponents([.era, .year, .month], from: Date())
        era = today.era
        year = today.year ?? 2001
        month = today.month ?? 1
    }

    /// The first moment of a Gregorian year in UTC.
    static func startOfYear(_ year: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? calendar.timeZone
        return calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date.distantPast
    }

    /// The key a day's decoration is kept under.
    static func key(_ day: DateComponents) -> String {
        "\(day.era ?? -1)-\(day.year ?? 0)-\(day.month ?? 0)-\(day.day ?? 0)"
    }

    /// The side of a decoration's dot or image for its size.
    static func decorationSide(_ size: UICalendarView.DecorationSize, image: Bool) -> CGFloat {
        switch size {
        case .small: return image ? 10 : 4
        case .large: return image ? 18 : 8
        default: return image ? 14 : 6
        }
    }
}

/// A decoration's values, in an object of their own.
final class CalendarDecorationRecord {
    var image: UIImage?
    var color: UIColor?
    var size = UICalendarView.DecorationSize.medium
    var provider: (() -> UIView)?
}
