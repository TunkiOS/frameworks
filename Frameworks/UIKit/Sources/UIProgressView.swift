import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIProgressView {
    @nonobjc final let progressRecord = ProgressRecord()

    /// Reads the ProgressView's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeProgressView(from: coder)
    }

    /// Writes the ProgressView's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeProgressView(to: coder)
    }

    /// Makes an empty bar with no width.
    @objc override init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 0, height: ProgressRecord.height(for: .default)))
    }

    /// Makes an empty bar at a frame, at the bar's own height.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: ProgressRecord.height(for: .default)))
    }

    /// Makes an empty bar of a style, 160 points wide.
    /// QUIRK: a progress view made for a style is 160 points wide, 4 high for the default style and 2.5 for the bar; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc(initWithProgressViewStyle:) convenience init(progressViewStyle style: UIProgressView.Style) {
        self.init(frame: CGRect(x: 0, y: 0, width: 160, height: 0))
        progressViewStyle = style
    }

    /// The frame; its height is always the bar's own.
    @objc public override var frame: CGRect {
        get { super.frame }
        set { super.frame = CGRect(x: newValue.minX, y: newValue.minY, width: newValue.width, height: ProgressRecord.height(for: progressRecord.style)) }
    }

    /// The bar's own height, and no width of its own.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { CGSize(width: 0, height: ProgressRecord.height(for: progressViewStyle)) }
    @objc public override var intrinsicContentSize: CGSize { CGSize(width: -1, height: ProgressRecord.height(for: progressViewStyle)) }

    /// How the bar is drawn; the height follows.
    @objc var progressViewStyle: UIProgressView.Style {
        get { progressRecord.style }
        set {
            progressRecord.style = newValue
            frame = super.frame
            setNeedsDisplay()
        }
    }

    /// How full the bar is.
    @objc var progress: Float {
        get { progressRecord.fraction.value }
        set { setProgress(newValue, animated: false) }
    }

    /// Sets how full the bar is, kept between 0 and 1.
    @objc(setProgress:animated:) func setProgress(_ progress: Float, animated: Bool) {
        progressRecord.fraction.setValue(progress)
        setNeedsDisplay()
    }

    /// The filled part's color.
    @objc var progressTintColor: UIColor? {
        get { progressRecord.progressTint }
        set { progressRecord.progressTint = newValue; setNeedsDisplay() }
    }

    /// The empty part's color.
    @objc var trackTintColor: UIColor? {
        get { progressRecord.trackTint }
        set { progressRecord.trackTint = newValue; setNeedsDisplay() }
    }

    /// The filled part's image.
    @objc var progressImage: UIImage? {
        get { progressRecord.progressImage }
        set { progressRecord.progressImage = newValue; setNeedsDisplay() }
    }

    /// The empty part's image.
    @objc var trackImage: UIImage? {
        get { progressRecord.trackImage }
        set { progressRecord.trackImage = newValue; setNeedsDisplay() }
    }

    /// The progress object followed: a change of its fraction completed becomes the bar's.
    /// QUIRK: setting a progress object leaves the bar as it was until the object's fraction changes; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc var observedProgress: Progress? {
        get { progressRecord.observed }
        set {
            progressRecord.observation = nil
            progressRecord.observed = newValue
            guard let newValue else { return }
            progressRecord.observation = newValue.observe(\.fractionCompleted) { [weak self] object, _ in
                let fraction = Float(object.fractionCompleted)
                if Thread.isMainThread {
                    self?.progress = fraction
                } else {
                    DispatchQueue.main.async { self?.progress = fraction }
                }
            }
        }
    }

    /// Redraws the filled part, which takes the tint unless it has a color of its own.
    @objc open override func tintColorDidChange() {
        super.tintColorDidChange()
        setNeedsDisplay()
    }

    /// The track, and the filled part from the left.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let radius = bounds.height / 2
        let filled = CGRect(x: bounds.minX, y: bounds.minY, width: bounds.width * CGFloat(progress), height: bounds.height)
        if let trackImage { trackImage.draw(in: bounds) } else {
            ControlDrawing.fill(bounds, radius: radius, color: trackTintColor ?? ControlDrawing.track, in: ctx)
        }
        if let progressImage { progressImage.draw(in: filled) } else {
            ControlDrawing.fill(filled, radius: radius, color: progressTintColor ?? tintColor, in: ctx)
        }
    }
}

/// A progress view's values, in an object of their own.
final class ProgressRecord {
    /// The bar's height for a style.
    static func height(for style: UIProgressView.Style) -> CGFloat { style == .bar ? 2.5 : 4 }

    var style: UIProgressView.Style = .default
    var fraction = ValueRange<Float>(minimum: 0, maximum: 1, value: 0)
    var progressTint: UIColor?
    var trackTint: UIColor?
    var progressImage: UIImage?
    var trackImage: UIImage?
    var observed: Progress?
    var observation: NSKeyValueObservation?
}
