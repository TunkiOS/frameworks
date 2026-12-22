import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UISlider {
    @nonobjc final let sliderRecord = SliderRecord()

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UISlider initWithCoder: is declared but has no implementation yet")
    }

    /// Makes a slider 100 points wide and as high as a slider is.
    /// QUIRK: a slider made with no frame is 100 by 34 points; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc override init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 100, height: SliderGeometry.height))
    }

    /// Makes a slider at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    // MARK: Value

    /// The value.
    @objc var value: Float {
        get { sliderRecord.range.value }
        set { setValue(newValue, animated: false) }
    }

    /// Sets the value without an action.
    @objc(setValue:animated:) func setValue(_ value: Float, animated: Bool) {
        sliderRecord.range.setValue(value)
        setNeedsDisplay()
    }

    /// The lowest value.
    @objc var minimumValue: Float {
        get { sliderRecord.range.minimum }
        set { sliderRecord.range.setMinimum(newValue); setNeedsDisplay() }
    }

    /// The highest value.
    @objc var maximumValue: Float {
        get { sliderRecord.range.maximum }
        set { sliderRecord.range.setMaximum(newValue); setNeedsDisplay() }
    }

    /// The picture at the minimum end.
    @objc var minimumValueImage: UIImage? {
        get { sliderRecord.minimumImage }
        set { sliderRecord.minimumImage = newValue; setNeedsDisplay() }
    }

    /// The picture at the maximum end.
    @objc var maximumValueImage: UIImage? {
        get { sliderRecord.maximumImage }
        set { sliderRecord.maximumImage = newValue; setNeedsDisplay() }
    }

    /// Whether value changed goes out while dragging.
    @objc(isContinuous) final func continuousGetter() -> Bool { sliderRecord.continuous }
    @objc(continuous) var isContinuous: Bool {
        get { sliderRecord.continuous }
        set { sliderRecord.continuous = newValue }
    }

    /// How the slider is drawn.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var sliderStyle: UISlider.Style {
        get { UISlider.Style(rawValue: sliderRecord.style) ?? .default }
        set { sliderRecord.style = newValue.rawValue; setNeedsDisplay() }
    }

    /// The track's color before the thumb.
    @objc var minimumTrackTintColor: UIColor? {
        get { sliderRecord.minimumTint }
        set { sliderRecord.minimumTint = newValue; setNeedsDisplay() }
    }

    /// The track's color after the thumb.
    @objc var maximumTrackTintColor: UIColor? {
        get { sliderRecord.maximumTint }
        set { sliderRecord.maximumTint = newValue; setNeedsDisplay() }
    }

    /// The thumb's color.
    @objc var thumbTintColor: UIColor? {
        get { sliderRecord.thumbTint }
        set { sliderRecord.thumbTint = newValue; setNeedsDisplay() }
    }

    // MARK: Images

    /// Sets the thumb's image for a state.
    @objc(setThumbImage:forState:) func setThumbImage(_ image: UIImage?, for state: UIControl.State) {
        sliderRecord.thumbImages.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// Sets the image of the track before the thumb for a state.
    @objc(setMinimumTrackImage:forState:) func setMinimumTrackImage(_ image: UIImage?, for state: UIControl.State) {
        sliderRecord.minimumTrackImages.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// Sets the image of the track after the thumb for a state.
    @objc(setMaximumTrackImage:forState:) func setMaximumTrackImage(_ image: UIImage?, for state: UIControl.State) {
        sliderRecord.maximumTrackImages.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// The thumb's image for a state, or the normal state's.
    @objc(thumbImageForState:) func thumbImage(for state: UIControl.State) -> UIImage? { sliderRecord.thumbImages.value(for: state.rawValue) }
    /// The image of the track before the thumb for a state, or the normal state's.
    @objc(minimumTrackImageForState:) func minimumTrackImage(for state: UIControl.State) -> UIImage? { sliderRecord.minimumTrackImages.value(for: state.rawValue) }
    /// The image of the track after the thumb for a state, or the normal state's.
    @objc(maximumTrackImageForState:) func maximumTrackImage(for state: UIControl.State) -> UIImage? { sliderRecord.maximumTrackImages.value(for: state.rawValue) }

    /// The images for the current state.
    @objc var currentThumbImage: UIImage? { thumbImage(for: state) }
    @objc var currentMinimumTrackImage: UIImage? { minimumTrackImage(for: state) }
    @objc var currentMaximumTrackImage: UIImage? { maximumTrackImage(for: state) }

    // MARK: Geometry

    /// The minimum value image's place, at the left end.
    @objc(minimumValueImageRectForBounds:) func minimumValueImageRect(forBounds bounds: CGRect) -> CGRect {
        let size = minimumValueImage?.size ?? .zero
        return SliderGeometry.valueImageRect(bounds: Box(bounds), imageWidth: Double(size.width), imageHeight: Double(size.height), atMaximumEnd: false).cgRect
    }

    /// The maximum value image's place, at the right end.
    @objc(maximumValueImageRectForBounds:) func maximumValueImageRect(forBounds bounds: CGRect) -> CGRect {
        let size = maximumValueImage?.size ?? .zero
        return SliderGeometry.valueImageRect(bounds: Box(bounds), imageWidth: Double(size.width), imageHeight: Double(size.height), atMaximumEnd: true).cgRect
    }

    /// The track, between any value images.
    @objc(trackRectForBounds:) func trackRect(forBounds bounds: CGRect) -> CGRect {
        SliderGeometry.trackRect(bounds: Box(bounds), minimumImageWidth: Double(minimumValueImageRect(forBounds: bounds).width),
                                 maximumImageWidth: Double(maximumValueImageRect(forBounds: bounds).width)).cgRect
    }

    /// The thumb for a value.
    @objc(thumbRectForBounds:trackRect:value:) func thumbRect(forBounds bounds: CGRect, trackRect rect: CGRect, value: Float) -> CGRect {
        var range = sliderRecord.range
        range.setValue(value)
        return SliderGeometry.thumbRect(bounds: Box(bounds), track: Box(rect), fraction: Double(range.fraction)).cgRect
    }

    /// A slider's own size: its thumb's width and height when asked for nothing.
    /// QUIRK: sizeThatFits: answers 37 by 34 points; observed on Mac Catalyst 27.0, pinned by runValueControlTests.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: SliderGeometry.thumbWidth, height: SliderGeometry.height)
    }

    /// No width of its own, the slider's height.
    @objc public override var intrinsicContentSize: CGSize { CGSize(width: -1, height: SliderGeometry.height) }

    // MARK: Tracking

    /// A touch on the thumb starts a drag; one elsewhere does nothing.
    @objc(beginTrackingWithTouch:withEvent:) public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        let point = touch.location(in: self)
        let thumb = thumbRect(forBounds: bounds, trackRect: trackRect(forBounds: bounds), value: value)
        guard thumb.insetBy(dx: -SliderRecord.grabMargin, dy: -SliderRecord.grabMargin).contains(point) else { return false }
        sliderRecord.grabOffset = point.x - thumb.midX
        sliderRecord.changedDuringDrag = false
        return true
    }

    /// The thumb follows the touch; a continuous slider sends value changed as the value moves.
    @objc(continueTrackingWithTouch:withEvent:) public override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        drag(to: touch.location(in: self).x)
        return true
    }

    /// The drag ends; a slider that is not continuous sends value changed now if the value moved.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if let touch { drag(to: touch.location(in: self).x) }
        if !isContinuous && sliderRecord.changedDuringDrag { sendActions(for: .valueChanged) }
        sliderRecord.changedDuringDrag = false
    }

    /// Moves the value to where the thumb's middle is dragged to.
    @nonobjc final func drag(to x: CGFloat) {
        let track = trackRect(forBounds: bounds)
        let fraction = SliderGeometry.fraction(atThumbCenter: Double(x - sliderRecord.grabOffset), track: Box(track))
        let old = value
        setValue(sliderRecord.range.value(atFraction: Float(fraction)), animated: false)
        guard value != old else { return }
        sliderRecord.changedDuringDrag = true
        if isContinuous { sendActions(for: .valueChanged) }
    }

    // MARK: Drawing

    /// Redraws the track, whose part before the thumb takes the tint unless it has a color of its own.
    @objc open override func tintColorDidChange() {
        super.tintColorDidChange()
        setNeedsDisplay()
    }

    /// The track in two colors split at the thumb, and a round thumb.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let track = trackRect(forBounds: bounds)
        let thumb = thumbRect(forBounds: bounds, trackRect: track, value: value)
        let split = sliderRecord.style == SliderRecord.thumbless ? track.minX + track.width * CGFloat(sliderRecord.range.fraction) : thumb.midX
        let before = CGRect(x: track.minX, y: track.minY, width: max(split - track.minX, 0), height: track.height)
        ControlDrawing.fill(track, radius: track.height / 2, color: maximumTrackTintColor ?? ControlDrawing.track, in: ctx)
        ControlDrawing.fill(before, radius: track.height / 2, color: ControlDrawing.dimmed(minimumTrackTintColor ?? tintColor, enabled: isEnabled), in: ctx)
        guard sliderRecord.style != SliderRecord.thumbless else { return }
        if let image = currentThumbImage {
            image.draw(in: thumb)
        } else {
            ControlDrawing.fill(thumb, radius: thumb.height / 2, color: thumbTintColor ?? ControlDrawing.knob, in: ctx)
        }
    }
}

/// A slider's values, in an object of their own.
final class SliderRecord {
    /// How far outside the thumb a touch can land and still grab it.
    static let grabMargin: CGFloat = 8

    var range = ValueRange<Float>(minimum: 0, maximum: 1, value: 0)
    var minimumImage: UIImage?
    var maximumImage: UIImage?
    var continuous = true
    var style = 0
    /// The raw value of the style drawn without a thumb.
    static let thumbless = 1
    var minimumTint: UIColor?
    var maximumTint: UIColor?
    var thumbTint: UIColor?
    var thumbImages = StateValueTable<UIImage>(fallback: .normal)
    var minimumTrackImages = StateValueTable<UIImage>(fallback: .normal)
    var maximumTrackImages = StateValueTable<UIImage>(fallback: .normal)
    var grabOffset: CGFloat = 0
    var changedDuringDrag = false
}
