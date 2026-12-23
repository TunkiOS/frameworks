#if os(macOS)
import AppKitPrivate
import Foundation

// A date picker's cell: a date inside optional limits, and settings of how
// it is shown.

@objc @implementation
extension NSDatePickerCell {
    private var dateEarliest: NSDate?
    private var dateLatest: NSDate?
    private var dateStyle = NSDatePicker.Style.textFieldAndStepper
    private var dateMode = NSDatePicker.Mode.single
    private var dateElements = NSDatePicker.ElementFlags([.yearMonthDay, .hourMinuteSecond])
    private var dateCalendar: NSCalendar?
    private var dateLocale: NSLocale?
    private var dateZone: NSTimeZone?
    private var dateInterval: TimeInterval = 0
    private var dateOverlay = false
    private var dateDrawsBackground = false
    private var dateTextColor = NSColor.controlTextColor
    private var dateBackgroundColor = NSColor.controlBackgroundColor

    /// Makes a date picker cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUpDate()
        applyArchivedDateState(coder)
    }

    /// Makes a cell holding the current time.
    @objc override init() {
        super.init()
        setUpDate()
    }

    /// Makes a cell holding the current time; the text is not shown.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUpDate()
    }

    /// Makes a cell holding the current time; the image is not shown.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUpDate()
    }

    /// QUIRK: a new date picker holds the current time, shows year, month, day, hour, minute and second as a text field with a stepper, has a bezel and no border, and is not continuous; observed on macOS 27.0.1, pinned by DatePickerTests.
    private func setUpDate() {
        super.objectValue = NSDate()
        isBezeled = true
    }

    @nonobjc private final var range: DateRange { DateRange(earliest: dateEarliest as Date?, latest: dateLatest as Date?) }

    /// The date, kept inside the limits.
    @objc var dateValue: Date {
        get { (super.objectValue as? Date) ?? Date() }
        set { super.objectValue = range.clamped(newValue) as NSDate }
    }

    /// The value is a date.
    @objc public override var objectValue: Any? {
        get { super.objectValue }
        set { if let date = newValue as? Date { dateValue = date } }
    }

    /// The earliest date; the date is brought inside.
    @objc var minDate: Date? {
        get { dateEarliest as Date? }
        set { dateEarliest = newValue as NSDate?; dateValue = dateValue }
    }
    /// The latest date; the date is brought inside.
    @objc var maxDate: Date? {
        get { dateLatest as Date? }
        set { dateLatest = newValue as NSDate?; dateValue = dateValue }
    }
    /// The look.
    @objc var datePickerStyle: NSDatePicker.Style {
        get { dateStyle }
        set { dateStyle = newValue }
    }
    /// One date or a range.
    @objc var datePickerMode: NSDatePicker.Mode {
        get { dateMode }
        set { dateMode = newValue }
    }
    /// The parts shown.
    @objc var datePickerElements: NSDatePicker.ElementFlags {
        get { dateElements }
        set { dateElements = newValue }
    }
    /// The calendar.
    @objc var calendar: Calendar? {
        get { dateCalendar as Calendar? }
        set { dateCalendar = newValue as NSCalendar? }
    }
    /// The locale.
    @objc var locale: Locale? {
        get { dateLocale as Locale? }
        set { dateLocale = newValue as NSLocale? }
    }
    /// The time zone.
    @objc var timeZone: TimeZone? {
        get { dateZone as TimeZone? }
        set { dateZone = newValue as NSTimeZone? }
    }
    /// The length of the range.
    @objc var timeInterval: TimeInterval {
        get { dateInterval }
        set { dateInterval = newValue }
    }
    /// Whether the calendar is a popover.
    @objc var presentsCalendarOverlay: Bool {
        get { dateOverlay }
        set { dateOverlay = newValue }
    }
    /// Whether the background is drawn.
    @objc var drawsBackground: Bool {
        get { dateDrawsBackground }
        set { dateDrawsBackground = newValue }
    }

    /// The color of the date's text.
    @objc var textColor: NSColor {
        get { dateTextColor }
        set { dateTextColor = newValue.copy() as! NSColor }
    }
    /// The color behind the date.
    @objc var backgroundColor: NSColor {
        get { dateBackgroundColor }
        set { dateBackgroundColor = newValue.copy() as! NSColor }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeDatePickerCellState(coder)
    }
}
#endif
