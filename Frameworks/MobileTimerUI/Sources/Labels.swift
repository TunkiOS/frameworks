import MobileTimerUIPrivate
import UIKit

@objc @implementation extension MTUITimeView {
    var time: TimeInterval = 0 { didSet { handleLocaleChange() } }
    @objc func handleLocaleChange() { text = ClockText.stopwatch(time) }
}

/// The time of day in the person's own way, and the word for morning or afternoon.
private func timeOfDay(_ date: Date, _ timeZone: TimeZone) -> (text: String, word: NSRange?) {
    let formatter = DateFormatter()
    formatter.timeZone = timeZone
    formatter.setLocalizedDateFormatFromTemplate("jmm")
    // Nothing is between the digits and the word.
    let text = formatter.string(from: date).filter { !$0.isWhitespace }
    let word = [formatter.amSymbol, formatter.pmSymbol].compactMap { $0.flatMap { text.range(of: $0.filter { !$0.isWhitespace }) } }.first
    return (text, word.map { NSRange($0, in: text) })
}

@objc @implementation extension MTUIDateLabel {
    let dateLabel = UILabel()
    @nonobjc private final var shownZone: NSTimeZone?

    var date: Date? {
        get { shownDate as Date? }
        set { shownDate = newValue as NSDate?; show() }
    }
    @nonobjc private final var shownDate: NSDate?
    var timeZone: TimeZone! {
        get { shownZone as TimeZone? ?? .current }
        set { shownZone = newValue as NSTimeZone?; show() }
    }
    var dateLabelText: String? { didSet { show() } }
    var font: UIFont = .systemFont(ofSize: 17) { didSet { show() } }
    var timeDesignatorFont: UIFont = .systemFont(ofSize: 17) { didSet { show() } }
    var textColor: UIColor = .label { didSet { show() } }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(dateLabel)
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        addSubview(dateLabel)
    }

    @nonobjc fileprivate final func show() {
        var text = dateLabelText, word: NSRange?
        if text == nil, let shownDate { (text, word) = timeOfDay(shownDate as Date, timeZone) }
        if let text {
            let shown = NSMutableAttributedString(string: text, attributes: [.font: font, .foregroundColor: textColor])
            if let word { shown.addAttribute(.font, value: timeDesignatorFont, range: word) }
            dateLabel.attributedText = shown
        } else {
            dateLabel.attributedText = nil
        }
        invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    public override var intrinsicContentSize: CGSize { dateLabel.attributedText == nil ? .zero : dateLabel.intrinsicContentSize }
    public override func sizeThatFits(_ size: CGSize) -> CGSize { dateLabel.sizeThatFits(size) }
    public override func layoutSubviews() {
        super.layoutSubviews()
        dateLabel.frame = bounds
    }
    public override var forFirstBaselineLayout: UIView { dateLabel }
    public override var forLastBaselineLayout: UIView { dateLabel }
}

@objc @implementation extension MTUIDigitalClockLabel {
    @nonobjc private final var minutes = -1

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }
    deinit { NotificationCenter.default.removeObserver(self) }

    @nonobjc private final func setUp() {
        font = .boldSystemFont(ofSize: 25)
        timeDesignatorFont = .systemFont(ofSize: 14)
        for name in [NSLocale.currentLocaleDidChangeNotification, UIApplication.significantTimeChangeNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(refreshUI), name: name, object: nil)
        }
    }

    @objc(setHour:minute:) func setHour(_ hour: Int, minute: Int) -> Bool {
        guard hour * 60 + minute != minutes else { return false }
        forceSetHour(hour, minute: minute)
        return true
    }
    @objc(forceSetHour:minute:) func forceSetHour(_ hour: Int, minute: Int) {
        minutes = hour * 60 + minute
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // A day without a change of the clocks, so that each hour is there once.
        date = calendar.date(from: DateComponents(year: 2001, month: 1, day: 15, hour: hour, minute: minute))
    }
    @objc func refreshUI() { show() }
}
