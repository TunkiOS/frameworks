import Foundation
import CoreGraphics
import CoreImage

// UIImage: a Core Graphics image with a scale and an orientation, drawn
// upright into UIKit's top-left contexts, with caps for stretching, a
// rendering mode and a tint. Files and data are read in UIImage+Files.swift.

/// An image's values, in an object of their own.
///
/// Images may be shared between threads. The values are written only while the
/// image that owns them is being made, before anyone else can see it; the one
/// value filled in later, the asset, is kept under a lock.
final class ImageRecord: @unchecked Sendable {
    var cgImage: CGImage?
    var scale: CGFloat = 1
    var orientation = UIImage.Orientation.up
    var renderingMode = UIImage.RenderingMode.automatic
    var capInsets = UIEdgeInsets()
    var resizingMode = UIImage.ResizingMode.tile
    /// Whether the image was made resizable, which caps of zero and the tile mode alone do not tell.
    var isResizable = false
    var alignmentInsets = UIEdgeInsets()
    var tintColor: UIColor?
    /// The frames and time of an animated image.
    var images: [UIImage]?
    var duration: TimeInterval = 0
    /// The baseline's distance from the bottom, if the image has one.
    var baseline: CGFloat?
    /// The configuration of the image, and whether it is a symbol.
    var configuration: UIImage.Configuration? { didSet { configuredUnder = UITraitCollection.current } }
    /// The traits that were current when the image was given its configuration, or became a symbol.
    private(set) var configuredUnder: UITraitCollection?
    var isSymbol = false
    /// The system symbol the image draws, so that a new configuration can
    /// draw it again.
    var symbolName: String?
    /// The name the image was found by in a bundle, for its description.
    var fileName: String?
    var flipsForRightToLeft = false
    /// Guards the assets of all images.
    private static let assetLock = NSLock()
    private var heldAsset: UIImageAsset?
    /// The asset the image belongs to.
    var asset: UIImageAsset? {
        get { ImageRecord.assetLock.withLock { heldAsset } }
        set { ImageRecord.assetLock.withLock { heldAsset = newValue } }
    }

    /// The asset the image belongs to, or the one `make` gives, kept, when it has none.
    func asset(orMake make: () -> UIImageAsset) -> UIImageAsset {
        if let known = asset { return known }
        let made = make()
        return ImageRecord.assetLock.withLock {
            if let known = heldAsset { return known }
            heldAsset = made
            return made
        }
    }
    /// The Core Image image of an image made from one.
    var ciImage: CIImage?

    func take(from other: ImageRecord) {
        cgImage = other.cgImage
        scale = other.scale
        orientation = other.orientation
        renderingMode = other.renderingMode
        capInsets = other.capInsets
        resizingMode = other.resizingMode
        isResizable = other.isResizable
        alignmentInsets = other.alignmentInsets
        tintColor = other.tintColor
        images = other.images
        duration = other.duration
        baseline = other.baseline
        configuration = other.configuration
        configuredUnder = other.configuredUnder
        isSymbol = other.isSymbol
        symbolName = other.symbolName
        fileName = other.fileName
        flipsForRightToLeft = other.flipsForRightToLeft
        asset = other.asset
        ciImage = other.ciImage
    }
}

/// The images registered by name.
enum ImageRegistry {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var images: [String: UIImage] = [:]

    static func find(_ name: String) -> UIImage? {
        lock.lock(); defer { lock.unlock() }
        return images[name]
    }

    static func set(_ image: UIImage?, for name: String) {
        lock.lock(); defer { lock.unlock() }
        images[name] = image
    }
}

@objc @implementation
extension UIImage {
    @nonobjc final let record = ImageRecord()

    /// Where the image is from, its size and how it is drawn, as `ViewDescriptions.swift` writes it.
    @objc(_compatDescription) private func compatDescription() -> String { describedInFull }

    /// An image with no pixels, of no size.
    @objc override init() { super.init() }

    /// An upright image at scale 1.
    @objc(initWithCGImage:) convenience init(cgImage: CGImage) {
        self.init(cgImage: cgImage, scale: 1, orientation: .up)
    }

    /// An image of pixels with a scale (a scale of 0 or less is 1) and an orientation.
    @objc(initWithCGImage:scale:orientation:) init(cgImage: CGImage, scale: CGFloat, orientation: UIImage.Orientation) {
        super.init()
        record.cgImage = cgImage
        record.scale = scale > 0 ? scale : 1
        record.orientation = orientation
    }

    /// An upright image at scale 1.
    @objc(imageWithCGImage:) class func image(from cgImage: CGImage) -> UIImage { UIImage(cgImage: cgImage) }

    /// An image with a scale and orientation.
    @objc(imageWithCGImage:scale:orientation:) class func image(from cgImage: CGImage, scale: CGFloat, orientation: UIImage.Orientation) -> UIImage {
        UIImage(cgImage: cgImage, scale: scale, orientation: orientation)
    }

    // MARK: Registry

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the pixels as PNG with the scale, orientation and rendering mode.
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        if let pixels = drawableImage, let data = ImageFiles.encode(UIImage(cgImage: pixels), type: .png, quality: nil) {
            coder.encode(data, forKey: "UIImageData")
        }
        coder.encode(Double(record.scale), forKey: "UIScale")
        coder.encode(record.orientation.rawValue, forKey: "UIImageOrientation")
        coder.encode(record.renderingMode.rawValue, forKey: "UIRenderingMode")
        coder.encode(record.flipsForRightToLeft, forKey: "UIImageIsFlippedInRightToLeft")
        // QUIRK: an image made resizable writes its caps, as a string, and its mode, tile 0 and stretch 1 on
        // every ABI, even when the caps are zero and the mode is tile; any other image writes neither.
        // Observed by archiving images on Mac Catalyst 27.0 (arm64 and x86_64), pinned by
        // runAlignmentNumberingTests.
        if record.isResizable {
            coder.encode(NSString(string: __NSStringFromUIEdgeInsets(record.capInsets)), forKey: "UICapInsets")
            coder.encode(record.resizingMode.archiveNumber, forKey: "UIResizingMode")
        }
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let data = coder.decodeObject(of: NSData.self, forKey: "UIImageData") as Data?,
           let (pixels, _) = ImageFiles.decode(data) {
            record.cgImage = pixels
        }
        let scale = coder.decodeDouble(forKey: "UIScale")
        record.scale = scale > 0 ? CGFloat(scale) : 1
        record.orientation = UIImage.Orientation(rawValue: coder.decodeInteger(forKey: "UIImageOrientation")) ?? .up
        record.renderingMode = UIImage.RenderingMode(rawValue: coder.decodeInteger(forKey: "UIRenderingMode")) ?? .automatic
        record.flipsForRightToLeft = coder.decodeBool(forKey: "UIImageIsFlippedInRightToLeft")
        if let caps = coder.decodeObject(of: NSString.self, forKey: "UICapInsets") { record.capInsets = __UIEdgeInsetsFromString(caps as String) }
        record.resizingMode = UIImage.ResizingMode(archiveNumber: coder.decodeInteger(forKey: "UIResizingMode"))
        record.isResizable = coder.containsValue(forKey: "UICapInsets") || coder.containsValue(forKey: "UIResizingMode")
    }

    /// The image registered under the name.
    @objc(imageNamed:) class func _compatImage(named name: String) -> UIImage? {
        ImageRegistry.find(name) ?? ImageFiles.named(name, in: .main, traits: nil)
    }

    /// Registers an image under a name.
    @objc(_compatRegisterImage:named:) class func _compatRegister(_ image: UIImage, named name: String) { ImageRegistry.set(image, for: name) }

    /// Forgets a name.
    @objc(_compatUnregisterImageNamed:) class func _compatUnregisterImageNamed(_ name: String) { ImageRegistry.set(nil, for: name) }

    // MARK: Values

    /// Pixel size over scale, with the sides swapped when the image lies on its side.
    @objc var size: CGSize {
        let pixels: CGSize
        if let image = record.cgImage {
            pixels = CGSize(width: image.width, height: image.height)
        } else if let ci = record.ciImage, !ci.extent.isInfinite {
            pixels = ci.extent.size
        } else {
            return .zero
        }
        let width = pixels.width / record.scale, height = pixels.height / record.scale
        return record.orientation.isSideways ? CGSize(width: height, height: width) : CGSize(width: width, height: height)
    }

    /// The pixels per point.
    @objc var scale: CGFloat { record.scale }
    /// The pixels as stored.
    @objc(CGImage) var cgImage: CGImage? { record.cgImage }
    /// The stored orientation.
    @objc var imageOrientation: UIImage.Orientation { record.orientation }
    /// The rendering mode.
    @objc var renderingMode: UIImage.RenderingMode { record.renderingMode }
    /// The caps of a resizable image.
    @objc var capInsets: UIEdgeInsets { record.capInsets }
    /// The resizing mode.
    @objc var resizingMode: UIImage.ResizingMode { record.resizingMode }
    /// The alignment insets.
    @objc var alignmentRectInsets: UIEdgeInsets { record.alignmentInsets }
    /// The tint set on the image.
    @objc var _compatTintColor: UIColor? { record.tintColor }

    // MARK: Variants

    /// A copy with caps.
    @objc(resizableImageWithCapInsets:) func resizableImage(withCapInsets capInsets: UIEdgeInsets) -> UIImage {
        resizableImage(withCapInsets: capInsets, resizingMode: .tile)
    }

    /// A copy with caps and a way of filling the middle.
    @objc(resizableImageWithCapInsets:resizingMode:) func resizableImage(withCapInsets capInsets: UIEdgeInsets, resizingMode: UIImage.ResizingMode) -> UIImage {
        variant { $0.capInsets = capInsets; $0.resizingMode = resizingMode; $0.isResizable = true }
    }

    /// A copy with another rendering mode.
    @objc(imageWithRenderingMode:) func withRenderingMode(_ renderingMode: UIImage.RenderingMode) -> UIImage {
        variant { $0.renderingMode = renderingMode }
    }

    /// A copy drawn in a color.
    @objc(imageWithTintColor:) func withTintColor(_ color: UIColor) -> UIImage { variant { $0.tintColor = color } }

    /// A copy drawn in a color, with a rendering mode.
    @objc(imageWithTintColor:renderingMode:) func withTintColor(_ color: UIColor, renderingMode: UIImage.RenderingMode) -> UIImage {
        variant { $0.tintColor = color; $0.renderingMode = renderingMode }
    }

    /// A copy with other alignment insets.
    @objc(imageWithAlignmentRectInsets:) func withAlignmentRectInsets(_ alignmentInsets: UIEdgeInsets) -> UIImage {
        variant { $0.alignmentInsets = alignmentInsets }
    }

    /// A copy with the mirrored counterpart of the orientation.
    @objc(imageWithHorizontallyFlippedOrientation) func withHorizontallyFlippedOrientation() -> UIImage {
        variant { $0.orientation = $0.orientation.mirroredHorizontally }
    }

    // MARK: Drawing

    /// Draws at a point.
    @objc(drawAtPoint:) func draw(at point: CGPoint) { draw(at: point, blendMode: .normal, alpha: 1) }

    /// Draws at a point.
    @objc(drawAtPoint:blendMode:alpha:) func draw(at point: CGPoint, blendMode: CGBlendMode, alpha: CGFloat) {
        draw(in: CGRect(origin: point, size: size), blendMode: blendMode, alpha: alpha)
    }

    /// Draws in a rectangle.
    @objc(drawInRect:) func draw(in rect: CGRect) { draw(in: rect, blendMode: .normal, alpha: 1) }

    /// Draws in a rectangle. A template image, or one with a tint, is a stencil for the tint color or, with none, the fill color.
    @objc(drawInRect:blendMode:alpha:) func draw(in rect: CGRect, blendMode: CGBlendMode, alpha: CGFloat) {
        guard let context = GraphicsContexts.current, drawableImage != nil, rect.width > 0, rect.height > 0 else { return }
        context.saveGState()
        context.setBlendMode(blendMode)
        context.setAlpha(alpha)
        if record.tintColor != nil || record.renderingMode == .alwaysTemplate {
            let color = record.tintColor?.cgColor ?? GraphicsContexts.stack.fillColors[ObjectIdentifier(context)]?.cgColor ?? CGColor(gray: 0, alpha: 1)
            context.beginTransparencyLayer(in: rect, auxiliaryInfo: nil)
            context.setBlendMode(.normal)
            context.setAlpha(1)
            paint(in: rect, context: context)
            context.setBlendMode(.sourceIn)
            context.setFillColor(color)
            context.fill(rect)
            context.endTransparencyLayer()
        } else {
            paint(in: rect, context: context)
        }
        context.restoreGState()
    }

    /// Fills a rectangle with the image repeated at its own size; the tiles line up with the context's origin.
    @objc(drawAsPatternInRect:) func drawAsPattern(in rect: CGRect) {
        guard GraphicsContexts.current != nil, drawableImage != nil else { return }
        let tile = size
        guard tile.width > 0, tile.height > 0 else { return }
        GraphicsContexts.current?.saveGState()
        GraphicsContexts.current?.clip(to: rect)
        var y = (rect.minY / tile.height).rounded(.down) * tile.height
        while y < rect.maxY {
            var x = (rect.minX / tile.width).rounded(.down) * tile.width
            while x < rect.maxX {
                draw(in: CGRect(origin: CGPoint(x: x, y: y), size: tile))
                x += tile.width
            }
            y += tile.height
        }
        GraphicsContexts.current?.restoreGState()
    }
}

extension UIImage {
    /// The image registered under the name, sharing its pixels; nil if there is none.
    public convenience init?(named name: String) {
        guard let found = UIImage._compatImage(named: name) else { return nil }
        self.init()
        record.take(from: found.record)
    }

    /// The pixels to draw: the Core Graphics image, or a Core Image image rendered.
    @nonobjc final var drawableImage: CGImage? {
        if let image = record.cgImage { return image }
        guard let ci = record.ciImage, !ci.extent.isInfinite else { return nil }
        return CIContext().createCGImage(ci, from: ci.extent)
    }

    /// A copy whose record `change` has altered.
    @nonobjc final func variant(_ change: (ImageRecord) -> Void) -> UIImage {
        let other = UIImage()
        other.record.take(from: record)
        change(other.record)
        return other
    }

    /// Paints the image in a rectangle of the current (top-left) context: whole, or in nine parts if it has caps.
    @nonobjc fileprivate func paint(in rect: CGRect, context: CGContext) {
        let whole = CGRect(origin: .zero, size: size)
        let caps = record.capInsets
        let hasCaps = caps.top > 0 || caps.left > 0 || caps.bottom > 0 || caps.right > 0
        guard hasCaps, caps.left + caps.right < whole.width, caps.top + caps.bottom < whole.height else {
            drawPart(whole, into: rect, context: context)
            return
        }
        // The columns and rows of the source and the destination; the outer ones keep their size.
        let sourceX = [0, caps.left, whole.width - caps.right]
        let sourceW = [caps.left, whole.width - caps.left - caps.right, caps.right]
        let sourceY = [0, caps.top, whole.height - caps.bottom]
        let sourceH = [caps.top, whole.height - caps.top - caps.bottom, caps.bottom]
        let targetX = [rect.minX, rect.minX + caps.left, rect.maxX - caps.right]
        let targetW = [caps.left, max(0, rect.width - caps.left - caps.right), caps.right]
        let targetY = [rect.minY, rect.minY + caps.top, rect.maxY - caps.bottom]
        let targetH = [caps.top, max(0, rect.height - caps.top - caps.bottom), caps.bottom]
        for row in 0..<3 {
            for column in 0..<3 {
                let source = CGRect(x: sourceX[column], y: sourceY[row], width: sourceW[column], height: sourceH[row])
                let target = CGRect(x: targetX[column], y: targetY[row], width: targetW[column], height: targetH[row])
                guard source.width > 0, source.height > 0, target.width > 0, target.height > 0 else { continue }
                if record.resizingMode == .tile {
                    tile(source, into: target, context: context)
                } else {
                    drawPart(source, into: target, context: context)
                }
            }
        }
    }

    /// Repeats a part of the image over a target at its own size.
    @nonobjc private func tile(_ source: CGRect, into target: CGRect, context: CGContext) {
        context.saveGState()
        context.clip(to: target)
        var y = target.minY
        while y < target.maxY {
            var x = target.minX
            while x < target.maxX {
                drawPart(source, into: CGRect(origin: CGPoint(x: x, y: y), size: source.size), context: context)
                x += source.width
            }
            y += source.height
        }
        context.restoreGState()
    }

    /// Draws a part of the upright image (points, top left origin) so that it fills a target.
    @nonobjc private func drawPart(_ source: CGRect, into target: CGRect, context: CGContext) {
        guard let image = drawableImage else { return }
        let box = size
        context.saveGState()
        if source.width != box.width || source.height != box.height { context.clip(to: target) }
        let sx = target.width / source.width, sy = target.height / source.height
        context.translateBy(x: target.minX - source.minX * sx, y: target.minY - source.minY * sy)
        context.scaleBy(x: sx, y: sy)
        // Into y-up space of the upright box, then undo the orientation.
        context.translateBy(x: 0, y: box.height)
        context.scaleBy(x: 1, y: -1)
        context.concatenate(record.orientation.transform(for: box))
        let stored = record.orientation.isSideways ? CGSize(width: box.height, height: box.width) : box
        context.draw(image, in: CGRect(origin: .zero, size: stored))
        context.restoreGState()
    }
}

extension UIImage.Orientation {
    /// Whether the stored image is turned a quarter, so that width and height trade places.
    var isSideways: Bool {
        switch self {
        case .left, .right, .leftMirrored, .rightMirrored: return true
        default: return false
        }
    }

    /// The mirrored counterpart of the orientation, or the plain one of a mirrored one.
    var mirroredHorizontally: UIImage.Orientation {
        switch self {
        case .up: return .upMirrored
        case .upMirrored: return .up
        case .down: return .downMirrored
        case .downMirrored: return .down
        case .left: return .leftMirrored
        case .leftMirrored: return .left
        case .right: return .rightMirrored
        case .rightMirrored: return .right
        @unknown default: return self
        }
    }

    /// Maps the stored picture, drawn in a y-up box of the stored size, into a y-up box of the displayed size `box`.
    func transform(for box: CGSize) -> CGAffineTransform {
        var t = CGAffineTransform.identity
        switch self {
        case .down, .downMirrored: t = t.translatedBy(x: box.width, y: box.height).rotated(by: .pi)
        case .left, .leftMirrored: t = t.translatedBy(x: box.width, y: 0).rotated(by: .pi / 2)
        case .right, .rightMirrored: t = t.translatedBy(x: 0, y: box.height).rotated(by: -.pi / 2)
        default: break
        }
        switch self {
        case .upMirrored, .downMirrored: t = t.translatedBy(x: box.width, y: 0).scaledBy(x: -1, y: 1)
        case .leftMirrored, .rightMirrored: t = t.translatedBy(x: box.height, y: 0).scaledBy(x: -1, y: 1)
        default: break
        }
        return t
    }
}
