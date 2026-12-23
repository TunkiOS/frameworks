import MobileTimerUIPrivate
import UIKit

@c @implementation public func MTUIShouldUseLargePadLayout() -> Bool {
    // The size of the largest tablets, in either direction. Less than that says no on macOS 27.0.
    MainActor.assumeIsolated {
        let size = UIScreen.main.bounds.size
        return UIDevice.current.userInterfaceIdiom == .pad && min(size.width, size.height) >= 1024
    }
}

@objc @implementation extension MTUIWorldClockCellView {
    let nameLabel = UILabel()
    let combinedLabel = UILabel()
    let digitalClock = MTUIDigitalClockLabel()
    weak var delegate: AnyObject?
    var shouldStackViews = false { didSet { setNeedsLayout() } }
    @nonobjc private final var isEditing = false

    class var defaultHeight: Double { 96 }

    @objc(dayAndTimeZoneOffsetStringFromDate:withTimeZoneOffset:timeZoneAbbreviation:spaceBeforeTimeDesignator:)
    class func dayAndTimeZoneOffsetString(from date: Date, withTimeZoneOffset seconds: Int, timeZoneAbbreviation abbreviation: String?,
                                          spaceBeforeTimeDesignator space: Bool) -> String {
        let now = Calendar(identifier: .gregorian).dateComponents([.hour, .minute, .second], from: date)
        let secondOfDay = (now.hour ?? 0) * 3600 + (now.minute ?? 0) * 60 + (now.second ?? 0)
        return ClockText.dayAndDistance(secondOfDay: secondOfDay, offset: seconds, abbreviation: abbreviation, space: space)
    }
    @objc(dayAndTimeZoneOffsetStringFromDate:withTimeZoneOffset:timeZoneAbbreviation:spaceBeforeTimeDesignator:hoursOnly:)
    class func dayAndTimeZoneOffsetString(from date: Date, withTimeZoneOffset seconds: Int, timeZoneAbbreviation abbreviation: String?,
                                          spaceBeforeTimeDesignator space: Bool, hoursOnly: Bool) -> String {
        dayAndTimeZoneOffsetString(from: date, withTimeZoneOffset: seconds, timeZoneAbbreviation: abbreviation, spaceBeforeTimeDesignator: space)
    }

    // MARK: The time

    @nonobjc private final var zone: NSTimeZone?
    @objc(setTimeZone:) func setTimeZone(_ timeZone: TimeZone) {
        zone = timeZone as NSTimeZone
        digitalClock.timeZone = timeZone
        updateTime()
    }

    var started: Bool { Keeper.shared.contains(self) }
    @objc func start() {
        updateTime()
        Keeper.shared.add(self)
    }
    @objc func stop() { Keeper.shared.remove(self) }
    @objc func updateTime() {
        guard let zone else { return }
        let now = Date()
        digitalClock.date = now
        let offset = zone.secondsFromGMT(for: now) - TimeZone.current.secondsFromGMT(for: now)
        combinedLabel.text = Self.dayAndTimeZoneOffsetString(from: now, withTimeZoneOffset: offset, timeZoneAbbreviation: nil, spaceBeforeTimeDesignator: false)
        setNeedsLayout()
    }
    var runMode: Int { 2 }
    @objc func updateInterval() -> TimeInterval { 1 }
    @objc func coarseUpdateInterval() -> TimeInterval { 60 }

    // MARK: The view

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
        nameLabel.font = .systemFont(ofSize: 28)
        nameLabel.textColor = .white
        combinedLabel.font = .systemFont(ofSize: 15)
        combinedLabel.textColor = .secondaryLabel
        digitalClock.font = .systemFont(ofSize: 40, weight: .thin)
        digitalClock.timeDesignatorFont = .systemFont(ofSize: 23)
        digitalClock.textColor = .white
        for view in [digitalClock, nameLabel, combinedLabel] { addSubview(view) }
        for name in [UIApplication.significantTimeChangeNotification, NSLocale.currentLocaleDidChangeNotification, .NSSystemTimeZoneDidChange] {
            NotificationCenter.default.addObserver(self, selector: #selector(updateTime), name: name, object: nil)
        }
    }

    @objc(setEditing:animated:) func setEditing(_ editing: Bool, animated: Bool) {
        isEditing = editing
        setNeedsLayout()
        let change = { [self] in
            digitalClock.isHidden = editing
            layoutIfNeeded()
        }
        if animated { UIView.transition(with: self, duration: 0.3, options: .transitionCrossDissolve, animations: change) } else { change() }
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        let margin: CGFloat = 8, room = bounds.insetBy(dx: margin, dy: 0)
        let isRight = effectiveUserInterfaceLayoutDirection == .rightToLeft
        /// Mirrored where text goes from right to left.
        func place(_ view: UIView, _ frame: CGRect) {
            view.frame = isRight ? CGRect(x: bounds.width - frame.maxX, y: frame.minY, width: frame.width, height: frame.height) : frame
        }
        let clock = isEditing ? .zero : digitalClock.intrinsicContentSize
        let day = combinedLabel.intrinsicContentSize.height, name = nameLabel.intrinsicContentSize.height
        let below = shouldStackViews ? clock.height : 0
        var y = bounds.midY - (day + name + below) / 2
        let width = shouldStackViews || clock.width == 0 ? room.width : max(room.width - clock.width - margin, 0)
        place(combinedLabel, CGRect(x: room.minX, y: y, width: width, height: day))
        y += day
        place(nameLabel, CGRect(x: room.minX, y: y, width: width, height: name))
        // Side by side, both stand on one line.
        let beside = y + nameLabel.font.ascender - digitalClock.font.ascender
        y += name
        guard !isEditing else { return }
        place(digitalClock, shouldStackViews ? CGRect(x: room.minX, y: y, width: min(clock.width, room.width), height: clock.height)
              : CGRect(x: room.maxX - clock.width, y: beside, width: clock.width, height: clock.height))
    }
}
