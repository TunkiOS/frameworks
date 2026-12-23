import Foundation
import CoreGraphics

@objc @implementation
extension UIActivityIndicatorView {
    @nonobjc final let indicatorRecord = ActivityIndicatorRecord()

    /// Reads the ActivityIndicatorView's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)!
        decodeActivityIndicator(from: coder)
    }

    /// Writes the ActivityIndicatorView's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeActivityIndicator(to: coder)
    }

    /// Makes a stopped, hidden indicator of a style, sized for it.
    @objc(initWithActivityIndicatorStyle:) init(style: UIActivityIndicatorView.Style) {
        super.init(frame: CGRect(origin: .zero, size: ActivityIndicatorRecord.size(for: style)))
        indicatorRecord.style = style
        isHidden = true
    }

    /// Makes a stopped, hidden, medium indicator at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
    }

    /// The style's size.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { ActivityIndicatorRecord.size(for: style) }
    @objc public override var intrinsicContentSize: CGSize { ActivityIndicatorRecord.size(for: style) }

    /// The indicator's size; changing it keeps the frame.
    /// QUIRK: changing the style leaves the frame as it was; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc(activityIndicatorViewStyle) var style: UIActivityIndicatorView.Style {
        get { indicatorRecord.style }
        set { indicatorRecord.style = newValue; setNeedsDisplay() }
    }

    /// Whether it hides while stopped; turning it on hides a stopped indicator, off shows it.
    @objc var hidesWhenStopped: Bool {
        get { indicatorRecord.hidesWhenStopped }
        set {
            indicatorRecord.hidesWhenStopped = newValue
            if !indicatorRecord.animating { isHidden = newValue }
        }
    }

    /// The spokes' color.
    @objc var color: UIColor! {
        get { indicatorRecord.color ?? ControlDrawing.secondary }
        set { indicatorRecord.color = newValue; setNeedsDisplay() }
    }

    /// Starts spinning and shows the indicator.
    @objc func startAnimating() {
        indicatorRecord.animating = true
        isHidden = false
    }

    /// Stops spinning, hiding the indicator if it hides when stopped.
    @objc func stopAnimating() {
        indicatorRecord.animating = false
        if hidesWhenStopped { isHidden = true }
    }

    /// Whether it is spinning.
    @objc(isAnimating) final func animatingGetter() -> Bool { indicatorRecord.animating }
    @objc(animating) var isAnimating: Bool { indicatorRecord.animating }

    /// Eight spokes around the middle, fading one after another.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let side = min(bounds.width, bounds.height)
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let outer = side / 2, inner = side / 4
        ctx.setLineCap(.round)
        ctx.setLineWidth(max(side / 10, 1))
        for spoke in 0..<8 {
            let angle = CGFloat(spoke) * .pi / 4
            ctx.setStrokeColor(color.withAlphaComponent(0.25 + 0.75 * CGFloat(spoke) / 7).cgColor)
            ctx.move(to: CGPoint(x: center.x + inner * cos(angle), y: center.y + inner * sin(angle)))
            ctx.addLine(to: CGPoint(x: center.x + (outer - 1) * cos(angle), y: center.y + (outer - 1) * sin(angle)))
            ctx.strokePath()
        }
    }
}

/// An activity indicator's values, in an object of their own.
final class ActivityIndicatorRecord {
    /// The size of a style: 37 points across for large ones, 20 for others.
    /// QUIRK: a large indicator is 37 points across and a medium one 20; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    static func size(for style: UIActivityIndicatorView.Style) -> CGSize {
        style == .large || style == .whiteLarge ? CGSize(width: 37, height: 37) : CGSize(width: 20, height: 20)
    }

    var style: UIActivityIndicatorView.Style = .medium
    var hidesWhenStopped = true
    var color: UIColor?
    var animating = false
}
