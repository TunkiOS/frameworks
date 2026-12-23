import MobileTimerUIPrivate
import QuartzCore
import UIKit

private let animationKey = "MTUITimerCountdownViewAnimationKey"
private final class Ring { var countdown = Countdown() }

@objc @implementation extension MTUITimerCountdownView {
    var mainLayer = CALayer()
    var backgroundCircleLayer = CAShapeLayer()
    var countdownCircleLayer = CAShapeLayer()
    var barColor: UIColor? { didSet { color() } }
    var backgroundBarColor: UIColor? { didSet { color() } }
    var barWidth: Double = 0 {
        didSet {
            color()
            setNeedsLayout()
        }
    }
    @nonobjc private final let ring = Ring()

    @objc(initWithBarColor:backgroundBarColor:barWidth:) convenience init(barColor: UIColor?, backgroundBarColor: UIColor?, barWidth: Double) {
        self.init(barColor: barColor, backgroundBarColor: backgroundBarColor, barWidth: barWidth, remainingTime: 0, duration: 0)
    }
    @objc(initWithBarColor:backgroundBarColor:barWidth:remainingTime:duration:)
    init(barColor: UIColor?, backgroundBarColor: UIColor?, barWidth: Double, remainingTime: Double, duration: Double) {
        self.barColor = barColor
        self.backgroundBarColor = backgroundBarColor
        self.barWidth = barWidth
        super.init(frame: .zero)
        ring.countdown.remaining = remainingTime
        ring.countdown.duration = duration
        setUp()
    }
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    @nonobjc private final func setUp() {
        layer.addSublayer(mainLayer)
        for circle in [backgroundCircleLayer, countdownCircleLayer] {
            circle.fillColor = UIColor.clear.cgColor
            mainLayer.addSublayer(circle)
        }
        countdownCircleLayer.lineCap = .round
        color()
    }

    @nonobjc private final func color() {
        backgroundCircleLayer.strokeColor = backgroundBarColor?.cgColor
        countdownCircleLayer.strokeColor = barColor?.cgColor
        backgroundCircleLayer.lineWidth = barWidth
        countdownCircleLayer.lineWidth = barWidth
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        mainLayer.frame = bounds
        for circle in [backgroundCircleLayer, countdownCircleLayer] { circle.frame = mainLayer.bounds }
        backgroundCircleLayer.path = arc(to: 270)
        countdownCircleLayer.path = arc(to: Countdown.angle(remainingTime, of: duration))
        CATransaction.commit()
    }

    /// A line around the middle, from the top to an angle. It is as wide as the view.
    @nonobjc private final func arc(to degrees: Double) -> CGPath {
        UIBezierPath(arcCenter: CGPoint(x: bounds.midX, y: bounds.midY), radius: max((bounds.width - barWidth) / 2, 0),
                     startAngle: -.pi / 2, endAngle: degrees * .pi / 180, clockwise: true).cgPath
    }

    // MARK: Times

    var remainingTime: Double {
        get { ring.countdown.remaining }
        set {
            ring.countdown.remaining = newValue
            setNeedsLayout()
        }
    }
    var duration: Double {
        get { ring.countdown.duration }
        set {
            ring.countdown.duration = newValue
            setNeedsLayout()
        }
    }
    @objc(setAnimationRemainingTime:totalTime:) func setAnimationRemainingTime(_ remainingTime: Double, totalTime: Double) {
        self.remainingTime = remainingTime
        duration = totalTime
        if state == .running { apply(.begin) }
    }

    // MARK: What it does

    var state: MTUITimerCountdownState { MTUITimerCountdownState(rawValue: ring.countdown.state.rawValue)! }
    @objc func isStarted() -> Bool { state != .stopped }
    @objc func start() { apply(ring.countdown.start()) }
    @objc func pause() { apply(ring.countdown.pause()) }
    @objc func resume() { apply(ring.countdown.resume()) }
    @objc func stop() { apply(ring.countdown.stop()) }

    @nonobjc private final func apply(_ change: Countdown.Change) {
        let layer = countdownCircleLayer
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        switch change {
        case .none: break
        case .begin:
            layoutIfNeeded()
            run(layer, from: 0)
            layer.removeAnimation(forKey: animationKey)
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = 1
            animation.toValue = 0
            animation.duration = remainingTime
            animation.timingFunction = CAMediaTimingFunction(name: .linear)
            animation.isRemovedOnCompletion = false
            layer.strokeEnd = 0
            layer.add(animation, forKey: animationKey)
        case .hold:
            // The layer's own time stands still.
            let now = layer.convertTime(CACurrentMediaTime(), from: nil)
            layer.speed = 0
            layer.timeOffset = now
        case .goOn: run(layer, from: layer.timeOffset)
        case .end:
            run(layer, from: 0)
            layer.removeAnimation(forKey: animationKey)
        @unknown default: break
        }
    }

    /// Lets a layer's time go on from where it was held.
    @nonobjc private final func run(_ layer: CALayer, from held: Double) {
        layer.speed = 1
        layer.timeOffset = 0
        layer.beginTime = 0
        if held > 0 { layer.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil) - held }
    }
}
