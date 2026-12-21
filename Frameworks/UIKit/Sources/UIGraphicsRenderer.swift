import Foundation
import CoreGraphics

// The renderers that make images by running drawing code: their formats, the
// context handed to the code, and the image renderer itself.

/// A format's values, in an object of their own.
final class RendererFormatRecord {
    var bounds = CGRect.zero
    var scale: CGFloat = 1
    var opaque = false
    var range = UIGraphicsImageRendererFormat.Range.automatic
}

@objc @implementation
extension UIGraphicsRendererFormat {
    @nonobjc fileprivate let formatRecord = RendererFormatRecord()

    @objc override init() { super.init() }

    /// The default format: the screen's scale and transparency.
    @objc(defaultFormat) class func `default`() -> Self {
        let format = (self == UIGraphicsRendererFormat.self ? UIGraphicsImageRendererFormat.self : self as NSObject.Type).init() as! UIGraphicsRendererFormat
        (format as? UIGraphicsImageRendererFormat)?.scale = UIScreen.main.scale
        return unsafeDowncast(format, to: self)
    }

    /// The rectangle drawn in.
    @objc var bounds: CGRect { formatRecord.bounds }

    /// A copy has the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIGraphicsRendererFormat
        copy.formatRecord.bounds = formatRecord.bounds
        copy.formatRecord.scale = formatRecord.scale
        copy.formatRecord.opaque = formatRecord.opaque
        copy.formatRecord.range = formatRecord.range
        return copy
    }
}

@objc @implementation
extension UIGraphicsImageRendererFormat {
    /// The format of the main screen.
    @objc(preferredFormat) class func preferred() -> Self {
        let format = (self as NSObject.Type).init() as! UIGraphicsImageRendererFormat
        format.scale = UIScreen.main.scale
        return unsafeDowncast(format, to: self)
    }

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
    @nonobjc fileprivate let contextRecord = RendererContextRecord()

    @objc override init() { super.init() }

    /// The bitmap context.
    @objc(CGContext) var cgContext: CGContext { contextRecord.context }
    /// The format being rendered.
    @objc var format: UIGraphicsRendererFormat { contextRecord.format }

    /// Fills a rectangle with the fill color.
    @objc(fillRect:) func fill(_ rect: CGRect) { contextRecord.context.fill(rect) }

    /// Fills a rectangle in a blend mode.
    @objc(fillRect:blendMode:) func fill(_ rect: CGRect, blendMode: CGBlendMode) {
        let context = contextRecord.context!
        context.saveGState()
        context.setBlendMode(blendMode)
        context.fill(rect)
        context.restoreGState()
    }

    /// Strokes a rectangle.
    @objc(strokeRect:) func stroke(_ rect: CGRect) { contextRecord.context.stroke(rect) }

    /// Strokes a rectangle in a blend mode.
    @objc(strokeRect:blendMode:) func stroke(_ rect: CGRect, blendMode: CGBlendMode) {
        let context = contextRecord.context!
        context.saveGState()
        context.setBlendMode(blendMode)
        context.stroke(rect)
        context.restoreGState()
    }

    /// Clips to a rectangle.
    @objc(clipToRect:) func clip(to rect: CGRect) { contextRecord.context.clip(to: rect) }
}

@objc @implementation
extension UIGraphicsImageRendererContext {
    /// An image of the bitmap so far.
    @objc var currentImage: UIImage {
        let context = contextRecord.context!
        let image = context.makeImage()!
        return UIImage(cgImage: image, scale: (format as? UIGraphicsImageRendererFormat)?.scale ?? 1, orientation: .up)
    }
}

/// A renderer's values, in an object of their own.
final class RendererRecord {
    var bounds = CGRect.zero
    var format: UIGraphicsImageRendererFormat!
}

@objc @implementation
extension UIGraphicsImageRenderer {
    @nonobjc private let record = RendererRecord()

    /// A renderer of a size at the default format.
    @objc(initWithSize:) convenience init(size: CGSize) {
        self.init(bounds: CGRect(origin: .zero, size: size), format: UIGraphicsImageRendererFormat.default())
    }

    /// A renderer of a size and format.
    @objc(initWithSize:format:) convenience init(size: CGSize, format: UIGraphicsImageRendererFormat) {
        self.init(bounds: CGRect(origin: .zero, size: size), format: format)
    }

    /// A renderer of a rectangle and format; the format is copied.
    @objc(initWithBounds:format:) override init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        super.init(bounds: bounds, format: format)
        let own = (format.copy() as? UIGraphicsImageRendererFormat) ?? UIGraphicsImageRendererFormat.default()
        own.formatRecord.bounds = bounds
        record.bounds = bounds
        record.format = own
    }

    /// The rectangle drawn in.
    @objc var bounds: CGRect { record.bounds }
    /// The format.
    @objc public override var format: UIGraphicsImageRendererFormat { record.format }

    /// Draws in a new bitmap and makes an image of it. A bitmap without pixels gives an empty image.
    @objc(imageWithActions:) func image(actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
        let format = record.format!
        let scale = format.scale > 0 ? format.scale : UIScreen.main.scale
        guard let context = GraphicsContexts.makeBitmapContext(size: record.bounds.size, scale: scale, opaque: format.opaque) else {
            return UIImage()
        }
        defer { GraphicsContexts.stack.scales[ObjectIdentifier(context)] = nil }
        context.translateBy(x: -record.bounds.minX, y: -record.bounds.minY)
        let handed = UIGraphicsImageRendererContext()
        handed.contextRecord.context = context
        handed.contextRecord.format = format
        handed.contextRecord.bounds = record.bounds
        GraphicsContexts.drawing(in: context) { actions(handed) }
        return UIImage(cgImage: context.makeImage()!, scale: scale, orientation: .up)
    }
}
