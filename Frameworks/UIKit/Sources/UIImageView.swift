import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// An image view: the image it shows goes into its layer's contents, placed by
// the content mode through the layer's gravity, and an animation swaps the
// contents on a timer.

/// What an image view holds besides the view's own state.
final class ImageViewRecord {
    /// Whether the image is shown darker, as in a custom button that is pressed.
    var darkens = false
    /// Whether an image that leaves it to the view is shown as a template, as in a system button.
    var prefersTemplate = false
    var image: UIImage?
    var highlightedImage: UIImage?
    var symbolConfiguration: UIImage.SymbolConfiguration?
    var highlighted = false
    var animationImages: [UIImage]?
    var highlightedAnimationImages: [UIImage]?
    var animationDuration: TimeInterval = 0
    var animationRepeatCount = 0
    /// Whether the view asks for a larger size at the accessibility text sizes.
    var adjustsImageSize = false
    var preferredDynamicRange = UIImage.DynamicRange.unspecified
    /// The running animation: its timer, timing and start.
    var timer: Timer?
    var animation: ImageAnimation?
    var started: Date?
}

@objc @implementation
extension UIImageView {
    @nonobjc final let imageRecord = ImageViewRecord()

    /// Reads the ImageView's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeImageView(from: coder)
    }

    /// Writes the ImageView's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeImageView(to: coder)
    }

    /// An empty image view at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
    }

    /// A view the size of the image, showing it.
    @objc(initWithImage:) init(image: UIImage?) {
        super.init(frame: CGRect(origin: .zero, size: image?.size ?? .zero))
        isUserInteractionEnabled = false
        imageRecord.image = image
        refresh()
    }

    /// A view the size of the image, with an image for its highlighted state.
    @objc(initWithImage:highlightedImage:) init(image: UIImage?, highlightedImage: UIImage?) {
        super.init(frame: CGRect(origin: .zero, size: image?.size ?? .zero))
        isUserInteractionEnabled = false
        imageRecord.image = image
        imageRecord.highlightedImage = highlightedImage
        refresh()
    }

    @objc var image: UIImage? {
        get { imageRecord.image }
        set { imageRecord.image = newValue; refresh() }
    }

    @objc var highlightedImage: UIImage? {
        get { imageRecord.highlightedImage }
        set { imageRecord.highlightedImage = newValue; refresh() }
    }

    @objc var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
        get { imageRecord.symbolConfiguration }
        set { imageRecord.symbolConfiguration = newValue; refresh() }
    }

    @objc(userInteractionEnabled) public override var isUserInteractionEnabled: Bool {
        @objc(isUserInteractionEnabled) get { super.isUserInteractionEnabled }
        set { super.isUserInteractionEnabled = newValue }
    }

    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { imageRecord.highlighted }
        set { imageRecord.highlighted = newValue; refresh() }
    }

    @objc var animationImages: [UIImage]? {
        get { imageRecord.animationImages }
        set { imageRecord.animationImages = newValue }
    }

    @objc var highlightedAnimationImages: [UIImage]? {
        get { imageRecord.highlightedAnimationImages }
        set { imageRecord.highlightedAnimationImages = newValue }
    }

    @objc var animationDuration: TimeInterval {
        get { imageRecord.animationDuration }
        set { imageRecord.animationDuration = newValue }
    }

    @objc var animationRepeatCount: Int {
        get { imageRecord.animationRepeatCount }
        set { imageRecord.animationRepeatCount = newValue }
    }

    @objc public override var tintColor: UIColor! {
        get { super.tintColor ?? inheritedTintColor }
        set { super.tintColor = newValue; refresh() }
    }

    @objc func startAnimating() {
        stopTimer()
        guard let frames = currentAnimationImages, !frames.isEmpty else { return }
        let animation = ImageAnimation(frameCount: frames.count, duration: imageRecord.animationDuration,
                                       repeatCount: imageRecord.animationRepeatCount)
        imageRecord.animation = animation
        imageRecord.started = Date()
        let timer = Timer(timeInterval: animation.frameInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.advance() }
        }
        RunLoop.main.add(timer, forMode: .common)
        imageRecord.timer = timer
        show(frames[0])
    }

    @objc func stopAnimating() {
        stopTimer()
        refresh()
    }

    @objc(animating) var isAnimating: Bool {
        @objc(isAnimating) get { imageRecord.timer != nil }
    }

    @objc var preferredImageDynamicRange: UIImage.DynamicRange {
        get { imageRecord.preferredDynamicRange }
        set { imageRecord.preferredDynamicRange = newValue }
    }

    /// The preferred range, or the standard one when none is preferred.
    @objc var imageDynamicRange: UIImage.DynamicRange {
        imageRecord.preferredDynamicRange == .unspecified ? .standard : imageRecord.preferredDynamicRange
    }

    /// The image's size, whatever the size offered; an empty view keeps none.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        shownSize ?? .zero
    }

    /// The image's size without what its alignment leaves out, or no intrinsic size without an image.
    @objc public override var intrinsicContentSize: CGSize {
        guard let size = shownSize else { return CGSize(width: -1, height: -1) }
        let insets = alignmentRectInsets
        return CGSize(width: size.width - insets.left - insets.right, height: size.height - insets.top - insets.bottom)
    }

    /// The image's alignment insets, as they are whatever the size of the view.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runBaselineTests.
    @objc public override var alignmentRectInsets: UIEdgeInsets { imageRecord.image?.alignmentRectInsets ?? .zero }
}

extension UIImageView {
    /// The size the view asks for: the image's, larger at the accessibility text sizes when the view adjusts it.
    @nonobjc var shownSize: CGSize? {
        guard let image = imageRecord.image else { return nil }
        return imageRecord.adjustsImageSize ? image.size(adjustedFor: traitCollection) : image.size
    }

    /// The images an animation shows now: the highlighted ones while
    /// highlighted, if there are any.
    @nonobjc var currentAnimationImages: [UIImage]? {
        if imageRecord.highlighted, let frames = imageRecord.highlightedAnimationImages, !frames.isEmpty { return frames }
        return imageRecord.animationImages
    }

    /// The tint of the nearest superview that has one, else the system's.
    @nonobjc var inheritedTintColor: UIColor {
        var view = superview
        while let current = view {
            if let tint = current.tintColor { return tint }
            view = current.superview
        }
        return .systemBlue
    }

    /// Shows the still image for the state, unless an animation is running.
    @nonobjc func refresh() {
        guard imageRecord.timer == nil else { return }
        let still = imageRecord.highlighted ? (imageRecord.highlightedImage ?? imageRecord.image) : imageRecord.image
        show(still)
    }

    /// Puts an image in the layer: a template or symbol image painted in the tint color.
    @nonobjc func show(_ image: UIImage?) {
        guard let image, image.cgImage != nil else {
            layer.contents = nil
            return
        }
        layer.contentsScale = image.scale
        let shown = image.drawsAsTemplate || (imageRecord.prefersTemplate && image.renderingMode == .automatic) ? tintColor.flatMap { tinted(image, with: $0) } ?? image.cgImage : image.cgImage
        layer.contents = imageRecord.darkens ? shown.map { UIImage(cgImage: $0, scale: image.scale, orientation: .up).darkened(at: image.size).cgImage } ?? shown : shown
    }

    /// Whether the image is shown darker.
    @nonobjc var darkensImage: Bool {
        get { imageRecord.darkens }
        set {
            guard newValue != imageRecord.darkens else { return }
            imageRecord.darkens = newValue
            refresh()
        }
    }

    /// Whether an image with the automatic rendering mode is shown as a template.
    @nonobjc var prefersTemplate: Bool {
        get { imageRecord.prefersTemplate }
        set {
            guard newValue != imageRecord.prefersTemplate else { return }
            imageRecord.prefersTemplate = newValue
            refresh()
        }
    }

    /// A template image filled with a color, at the image's scale.
    @nonobjc func tinted(_ image: UIImage, with color: UIColor) -> CGImage? {
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        let rendered = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.withTintColor(color.resolvedColor(with: UITraitCollection.current)).draw(in: CGRect(origin: .zero, size: image.size))
        }
        return rendered.cgImage
    }

    /// Moves the animation to the frame for the time since it started, and
    /// stops it after its last cycle.
    @nonobjc func advance() {
        guard let animation = imageRecord.animation, let started = imageRecord.started,
              let frames = currentAnimationImages, !frames.isEmpty else {
            stopAnimating()
            return
        }
        guard let index = animation.frame(at: Date().timeIntervalSince(started)) else {
            stopAnimating()
            return
        }
        show(frames[index % frames.count])
    }

    @nonobjc func stopTimer() {
        imageRecord.timer?.invalidate()
        imageRecord.timer = nil
        imageRecord.animation = nil
        imageRecord.started = nil
    }
}

extension UIImage {
    /// The image drawn at a size, with its colors at 136 of 255 of their light, as opaque as it was.
    /// QUIRK: the share was read from the pixels of a custom button that is pressed, with images of four colors, on Mac
    /// Catalyst 27.0, pinned by runPressedButtonTests.
    @nonobjc func darkened(at size: CGSize) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let whole = CGRect(origin: .zero, size: size)
            draw(in: whole)
            context.cgContext.setBlendMode(.sourceAtop)
            context.cgContext.setFillColor(UIColor(white: 0, alpha: 119.0 / 255).cgColor)
            context.cgContext.fill(whole)
        }.withRenderingMode(.alwaysOriginal)
    }
}
