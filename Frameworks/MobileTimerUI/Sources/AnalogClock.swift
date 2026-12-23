import MobileTimerUIPrivate
import UIKit

private let night = UIColor.black, day = UIColor.white
private let accent = UIColor.systemBlue

/// Pictures of a clock's parts.
@MainActor private enum Pictures {
    static func face(_ face: ClockFace, isNight: Bool) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: face.size, height: face.size)).image { context in
            (isNight ? night : day).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: face.size, height: face.size))
            let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: face.numeralSize, weight: .semibold), .foregroundColor: isNight ? day : night]
            for numeral in 1...12 {
                let text = numeral.formatted() as NSString, size = text.size(withAttributes: attributes)
                let center = face.center(of: numeral, sine: sin, cosine: cos)
                text.draw(at: CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2), withAttributes: attributes)
            }
        }
    }
    static func hand(_ hand: ClockFace.Hand) -> UIImage {
        // Whole pixels, so that the edges are sharp when it points up.
        let size = CGSize(width: hand.width, height: hand.length.rounded(.up))
        return UIGraphicsImageRenderer(size: size).image { _ in
            UIBezierPath(roundedRect: CGRect(x: 0, y: size.height - hand.length, width: hand.width, height: hand.length), cornerRadius: hand.width / 2).fill()
        }.withRenderingMode(.alwaysTemplate)
    }
    static func dot(_ size: Double) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { $0.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: size, height: size)) }
            .withRenderingMode(.alwaysTemplate)
    }
}

/// The parts of a clock, and what it shows.
@MainActor private final class Parts {
    let hour, minute, hourDot, second, secondDot: UIImageView
    let faces: [UIImage]
    var time: Date?
    var timeZone: TimeZone?

    init(_ face: ClockFace) {
        faces = [Pictures.face(face, isNight: false), Pictures.face(face, isNight: true)]
        let middle = CGPoint(x: face.size / 2, y: face.size / 2)
        func hand(_ hand: ClockFace.Hand) -> UIImageView {
            let view = UIImageView(image: Pictures.hand(hand))
            view.layer.anchorPoint = CGPoint(x: 0.5, y: 1 - hand.overhang / view.bounds.height)
            view.center = middle
            return view
        }
        func dot(_ size: Double) -> UIImageView {
            let view = UIImageView(image: Pictures.dot(size))
            view.center = middle
            return view
        }
        hour = hand(face.hour)
        minute = hand(face.minute)
        hourDot = dot(face.hourDot)
        second = hand(face.second)
        secondDot = dot(face.secondDot)
        second.tintColor = accent
        secondDot.tintColor = accent
    }
    var all: [UIImageView] { [hour, minute, hourDot, second, secondDot] }
}

@objc @implementation extension MTUIAnalogClockView {
    let faceView = UIImageView()
    var runMode = -1
    @nonobjc private final var isDark = false
    @objc(nighttime) var isNighttime: Bool { @objc(isNighttime) get { isDark } }
    @nonobjc private final var parts: Parts?
    @nonobjc private final var shownHour = 0
    @nonobjc private final var shownMinute = 0

    // MARK: Styles

    @objc(classForStyle:) class func `class`(forStyle style: Int) -> AnyClass? { style == 1 ? MTUICollectionCellAnalogClockView.self : nil }
    @objc(sizeForStyle:) class func size(forStyle style: Int) -> CGSize { (self.class(forStyle: style) as? MTUIAnalogClockView.Type)?.clockSize() ?? .zero }
    @objc(analogClockWithStyle:) class func analogClock(withStyle style: Int) -> MTUIAnalogClockView? {
        style == 1 ? MTUICollectionCellAnalogClockView() : nil
    }
    @objc(style) class func style() -> Int { -1 }
    @objc class func clockSize() -> CGSize { .zero }
    @objc(style) var style: Int { type(of: self).style() }

    // MARK: Time passing

    @objc(registerClock:) class func registerClock(_ clock: Any) { Keeper.shared.add(clock as AnyObject) }
    @objc(unregisterClock:) class func unregisterClock(_ clock: Any) { Keeper.shared.remove(clock as AnyObject) }
    @objc(isClockRegistered:) class func isClockRegistered(_ clock: Any) -> Bool { Keeper.shared.contains(clock as AnyObject) }

    @objc(started) var isStarted: Bool { @objc(isStarted) get { Keeper.shared.contains(self) } }
    @objc func start() {
        updateTime()
        Keeper.shared.add(self)
    }
    @objc func stop() { Keeper.shared.remove(self) }
    @objc func updateTime() { time = Date() }
    @objc func updateInterval() -> TimeInterval { 0.075 }
    @objc func coarseUpdateInterval() -> TimeInterval { 2.5 }

    // MARK: The view

    public override init(frame: CGRect) {
        super.init(frame: CGRect(origin: frame.origin, size: type(of: self).clockSize()))
        setUp()
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }
    @nonobjc private final func setUp() {
        let size = type(of: self).clockSize()
        guard size.width > 0 else { return }
        var face = ClockFace.cell
        face.size = size.width
        let parts = Parts(face)
        self.parts = parts
        faceView.frame = CGRect(origin: .zero, size: size)
        for view in [faceView] + parts.all { addSubview(view) }
        color()
    }

    public override var intrinsicContentSize: CGSize { type(of: self).clockSize() }

    /// The colors of the day or the night.
    @nonobjc private final func color() {
        guard let parts else { return }
        faceView.image = parts.faces[isNighttime ? 1 : 0]
        for view in [parts.hour, parts.minute, parts.hourDot] { view.tintColor = isNighttime ? day : night }
    }

    // MARK: What it shows

    var time: Date? {
        get { parts?.time }
        set { setTime(newValue, animated: false) }
    }
    var timeZone: TimeZone! {
        get { parts?.timeZone ?? .current }
        set {
            parts?.timeZone = newValue
            show(isAnimated: false)
        }
    }
    @objc(hour) var hour: Int { shownHour }
    @objc(minute) var minute: Int { shownMinute }

    @objc(setTime:animated:) func setTime(_ time: Date?, animated: Bool) {
        parts?.time = time
        show(isAnimated: animated)
    }

    @nonobjc private final func show(isAnimated: Bool) {
        guard let parts, let time = parts.time else { return }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let now = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: time)
        shownHour = now.hour ?? 0
        shownMinute = now.minute ?? 0
        let turns = ClockFace.turns(hour: shownHour, minute: shownMinute, second: Double(now.second ?? 0) + Double(now.nanosecond ?? 0) / 1e9)
        let move = {
            parts.hour.transform = CGAffineTransform(rotationAngle: turns.hour * 2 * .pi)
            parts.minute.transform = CGAffineTransform(rotationAngle: turns.minute * 2 * .pi)
            parts.second.transform = CGAffineTransform(rotationAngle: turns.second * 2 * .pi)
        }
        if isAnimated { UIView.animate(withDuration: 0.3, animations: move) } else { move() }
        if isNighttime != ClockFace.isNight(hour: shownHour) {
            isDark.toggle()
            color()
        }
    }
}

@objc @implementation extension MTUICollectionCellAnalogClockView {
    public override class func style() -> Int { 1 }
    public override class func clockSize() -> CGSize { CGSize(width: ClockFace.cell.size, height: ClockFace.cell.size) }
}
