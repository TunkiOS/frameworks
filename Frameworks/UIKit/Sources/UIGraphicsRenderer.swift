import Foundation
import CoreGraphics
import UniformTypeIdentifiers

// The renderers that make images by running drawing code: their formats, the
// context handed to the code, and the image renderer itself.

/// A format's values, in an object of their own.
final class RendererFormatRecord {
    var bounds = CGRect.zero
    var scale: CGFloat = 1
    var opaque = false
    var range = UIGraphicsImageRendererFormat.Range.automatic
    var documentInfo: [String: Any] = [:]
}

@objc @implementation
extension UIGraphicsRendererFormat {
    @nonobjc final let formatRecord = RendererFormatRecord()

    /// A format at the screen's scale, with transparency.
    @objc override init() {
        super.init()
        formatRecord.scale = UIScreen.main.scale
    }

    /// The default format: for an image format, the screen's scale and transparency.
    @objc(defaultFormat) class func `default`() -> Self { unsafeDowncast((self as NSObject.Type).init(), to: self) }

    /// The format that suits the main screen.
    @objc(preferredFormat) class func preferred() -> Self { self.default() }

    /// The rectangle drawn in.
    @objc var bounds: CGRect { formatRecord.bounds }

    /// A copy has the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIGraphicsRendererFormat
        copy.formatRecord.bounds = formatRecord.bounds
        copy.formatRecord.scale = formatRecord.scale
        copy.formatRecord.opaque = formatRecord.opaque
        copy.formatRecord.range = formatRecord.range
        copy.formatRecord.documentInfo = formatRecord.documentInfo
        return copy
    }
}

@objc @implementation
extension UIGraphicsImageRendererFormat {
    /// The format for a trait collection's display scale and gamut.
    /// Whether the range is the extended one.
    @objc var prefersExtendedRange: Bool {
        get { formatRecord.range == .extended }
        set { formatRecord.range = newValue ? .extended : .standard }
    }

    /// Nothing here renders brighter than white.
    @objc var supportsHighDynamicRange: Bool { false }

    /// Pixels per point.
    @objc var scale: CGFloat {
        get { formatRecord.scale }
        set { formatRecord.scale = newValue }
    }

    /// Whether the image is opaque.
    @objc var opaque: Bool {
        get { formatRecord.opaque }
        set { formatRecord.opaque = newValue }
    }

    /// The color range wanted.
    @objc var preferredRange: UIGraphicsImageRendererFormat.Range {
        get { formatRecord.range }
        set { formatRecord.range = newValue }
    }
}

/// A context's values, in an object of their own.
final class RendererContextRecord {
    var context: CGContext!
    var format: UIGraphicsRendererFormat!
    var bounds = CGRect.zero
}

@objc @implementation
extension UIGraphicsRendererContext {
    @nonobjc final let contextRecord = RendererContextRecord()

    @objc override init() { super.init() }

    @objc(_compatSetCGContext:format:) func _compatSetCGContext(_ context: CGContext, format: UIGraphicsRendererFormat) {
        contextRecord.context = context
        contextRecord.format = format
        contextRecord.bounds = format.bounds
    }

    /// The bitmap context; nil, though declared as never nil, in a renderer context made with `init`, as on the system.
    @objc(CGContext) var cgContext: CGContext! { contextRecord.context }
    /// The format being rendered; nil in the same case.
    @objc var format: UIGraphicsRendererFormat! { contextRecord.format }

    /// Fills a rectangle with the fill color.
    @objc(fillRect:) func fill(_ rect: CGRect) { contextRecord.context?.fill(rect) }

    /// Fills a rectangle in a blend mode.
    @objc(fillRect:blendMode:) func fill(_ rect: CGRect, blendMode: CGBlendMode) {
        guard let context = contextRecord.context else { return }
        context.saveGState()
        context.setBlendMode(blendMode)
        context.fill(rect)
        context.restoreGState()
    }

    /// Strokes a rectangle.
    @objc(strokeRect:) func stroke(_ rect: CGRect) { contextRecord.context?.stroke(rect) }

    /// Strokes a rectangle in a blend mode.
    @objc(strokeRect:blendMode:) func stroke(_ rect: CGRect, blendMode: CGBlendMode) {
        guard let context = contextRecord.context else { return }
        context.saveGState()
        context.setBlendMode(blendMode)
        context.stroke(rect)
        context.restoreGState()
    }

    /// Clips to a rectangle.
    @objc(clipToRect:) func clip(to rect: CGRect) { contextRecord.context?.clip(to: rect) }
}

@objc @implementation
extension UIGraphicsImageRendererContext {
    /// An image of the bitmap so far; nil where there is no bitmap.
    @objc var currentImage: UIImage! {
        guard let image = contextRecord.context?.makeImage() else { return nil }
        return UIImage(cgImage: image, scale: (contextRecord.format as? UIGraphicsImageRendererFormat)?.scale ?? 1, orientation: .up)
    }
}

/// A renderer's values, in an object of their own.
final class RendererRecord {
    var format: UIGraphicsRendererFormat!
}

/// The error a renderer gives when it cannot make a context.
private func noContextError() -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError,
            userInfo: [NSLocalizedDescriptionKey: "The renderer could not make a graphics context."])
}

@objc @implementation
extension UIGraphicsRenderer {
    @nonobjc final let rendererRecord = RendererRecord()

    /// A renderer of a rectangle of no size in the default format.
    ///
    /// QUIRK: the SDK gives a renderer no such initializer, and one made with
    /// it works; observed on Mac Catalyst 27.0, pinned by runNewRendererTests.
    @objc override init() {
        super.init()
        rendererRecord.format = UIGraphicsRendererFormat.default()
    }

    /// A renderer of a rectangle in the default format.
    @objc(initWithBounds:) convenience init(bounds: CGRect) {
        self.init(bounds: bounds, format: UIGraphicsRendererFormat.default())
    }

    /// A renderer of a rectangle in a format, which is copied with the bounds.
    @objc(initWithBounds:format:) init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        super.init()
        let own = format.copy() as! UIGraphicsRendererFormat
        own.formatRecord.bounds = bounds
        rendererRecord.format = own
    }

    @objc var format: UIGraphicsRendererFormat { rendererRecord.format }

    @objc var allowsImageOutput: Bool { false }
}

@objc(UIGraphicsRendererProtected) @implementation
extension UIGraphicsRenderer {
    @objc class func rendererContextClass() -> AnyClass { UIGraphicsRendererContext.self }

    /// The base renderer has nothing to draw into.
    @objc(contextWithFormat:) class func context(with format: UIGraphicsRendererFormat) -> CGContext? { nil }

    @objc(prepareCGContext:withRendererContext:) class func prepare(_ context: CGContext, with rendererContext: UIGraphicsRendererContext) {}

    @objc(runDrawingActions:completionActions:error:)
    func runDrawingActions(_ drawingActions: (UIGraphicsRendererContext) -> Void,
                           completionActions: ((UIGraphicsRendererContext) -> Void)?) throws {
        let kind = type(of: self)
        guard let context = kind.context(with: format) else { throw noContextError() }
        let handed = (kind.rendererContextClass() as! NSObject.Type).init() as! UIGraphicsRendererContext
        handed._compatSetCGContext(context, format: format)
        kind.prepare(context, with: handed)
        GraphicsContexts.drawing(in: context) {
            drawingActions(handed)
            completionActions?(handed)
        }
        GraphicsContexts.stack.scales[ObjectIdentifier(context)] = nil
    }
}

@objc @implementation
extension UIGraphicsImageRenderer {
    /// A renderer of an image of no size in the default image format.
    @objc override init() {
        super.init(bounds: .zero, format: UIGraphicsImageRendererFormat.default())
    }

    /// A renderer of a size at the default format.
    @objc(initWithSize:) convenience init(size: CGSize) {
        self.init(bounds: CGRect(origin: .zero, size: size), format: UIGraphicsImageRendererFormat.default())
    }

    /// A renderer of a size and format.
    @objc(initWithSize:format:) convenience init(size: CGSize, format: UIGraphicsImageRendererFormat) {
        self.init(bounds: CGRect(origin: .zero, size: size), format: format)
    }

    /// A renderer of a rectangle and format; a format that is not an image
    /// format gives way to the default image format.
    @objc(initWithBounds:format:) override init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        super.init(bounds: bounds, format: (format as? UIGraphicsImageRendererFormat) ?? UIGraphicsImageRendererFormat.default())
    }

    /// The rectangle drawn in.
    @objc var bounds: CGRect { format.bounds }
    /// The format.
    @objc public override var format: UIGraphicsImageRendererFormat { rendererRecord.format as! UIGraphicsImageRendererFormat }

    @objc public override var allowsImageOutput: Bool { true }

    @objc public override class func rendererContextClass() -> AnyClass { UIGraphicsImageRendererContext.self }

    /// A bitmap of the format's size and scale; extended range gives 16-bit
    /// floating-point extended sRGB.
    @objc(contextWithFormat:) public override class func context(with format: UIGraphicsRendererFormat) -> CGContext? {
        let image = format as? UIGraphicsImageRendererFormat
        let scale = (image?.scale ?? 0) > 0 ? image!.scale : UIScreen.main.scale
        return GraphicsContexts.makeBitmapContext(size: format.bounds.size, scale: scale, opaque: image?.opaque ?? false,
                                                  extended: image?.preferredRange == .extended)
    }

    /// Moves the origin to the top left of the bounds.
    @objc(prepareCGContext:withRendererContext:) public override class func prepare(_ context: CGContext, with rendererContext: UIGraphicsRendererContext) {
        context.translateBy(x: -rendererContext.format.bounds.minX, y: -rendererContext.format.bounds.minY)
        ContextBase.settle(context)
    }

    /// Draws in a new bitmap and makes an image of it. A bitmap without pixels gives an empty image.
    @objc(imageWithActions:) func image(actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
        var made: UIImage?
        try? runDrawingActions({ actions($0 as! UIGraphicsImageRendererContext) },
                               completionActions: { made = ($0 as! UIGraphicsImageRendererContext).currentImage })
        return made ?? UIImage()
    }

    @objc(PNGDataWithActions:) func pngData(actions: (UIGraphicsImageRendererContext) -> Void) -> Data {
        ImageFiles.encode(image(actions: actions), type: .png, quality: nil) ?? Data()
    }

    @objc(JPEGDataWithCompressionQuality:actions:) func jpegData(withCompressionQuality compressionQuality: CGFloat, actions: (UIGraphicsImageRendererContext) -> Void) -> Data {
        ImageFiles.encode(image(actions: actions), type: .jpeg, quality: compressionQuality) ?? Data()
    }
}
