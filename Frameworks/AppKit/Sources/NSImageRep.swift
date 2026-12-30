#if os(macOS)
import Foundation
import CoreGraphics

// The numbers every representation of a picture has. A plain representation
// has no pixels of its own: it is what a subclass fills in.
@objc @implementation
extension NSImageRep {
    private var repSize = NSSize.zero
    private var repPixelsWide = 0
    private var repPixelsHigh = 0
    private var repBitsPerSample = 0
    private var repAlpha = false
    private var repOpaque = false
    private var repColorSpace = NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace")

    /// Makes a representation with no size, no pixels and no alpha.
    @objc override init() { super.init() }

    /// The size in points.
    @objc var size: NSSize {
        get { repSize }
        set { repSize = newValue }
    }
    /// The width in pixels.
    @objc var pixelsWide: Int {
        get { repPixelsWide }
        set { repPixelsWide = newValue }
    }
    /// The height in pixels.
    @objc var pixelsHigh: Int {
        get { repPixelsHigh }
        set { repPixelsHigh = newValue }
    }
    /// The bits of each sample.
    @objc var bitsPerSample: Int {
        get { repBitsPerSample }
        set { repBitsPerSample = newValue }
    }
    /// Whether there is an alpha channel.
    /// QUIRK: setting the alpha does not change isOpaque, and setting isOpaque does not change the alpha; observed on macOS 27.0.1 with a plain NSImageRep, pinned by ImageTests.
    @objc(alpha) var hasAlpha: Bool {
        @objc(hasAlpha) get { repAlpha }
        set { repAlpha = newValue }
    }
    /// The opaque flag, kept as given.
    @objc(opaque) var isOpaque: Bool {
        @objc(isOpaque) get { repOpaque }
        set { repOpaque = newValue }
    }
    /// The color space name of the samples.
    @objc var colorSpaceName: NSColorSpaceName {
        get { repColorSpace }
        set { repColorSpace = newValue }
    }

    // MARK: Drawing

    /// A plain representation has nothing to draw.
    @objc func draw() -> Bool { false }

    /// Draws the picture into the rectangle.
    @objc(drawInRect:) func draw(in rect: NSRect) -> Bool {
        draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }

    /// Draws the picture with its lower left corner at the point, at its size.
    @objc(drawAtPoint:) func draw(at point: NSPoint) -> Bool {
        draw(in: NSRect(origin: point, size: size), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
    }

    /// Draws its image, or whatever a subclass draws, into the rectangle.
    @objc(drawInRect:fromRect:operation:fraction:respectFlipped:hints:)
    func draw(in dstSpacePortionRect: NSRect, from srcSpacePortionRect: NSRect, operation op: NSCompositingOperation, fraction requestedAlpha: CGFloat, respectFlipped: Bool, hints: [NSImageRep.HintKey: Any]?) -> Bool {
        guard let context = NSGraphicsContext.current else { return false }
        if let image = cgImage(forProposedRect: nil, context: context, hints: hints) {
            drawImage(image, imageSize: size, in: dstSpacePortionRect, from: srcSpacePortionRect, operation: op, fraction: requestedAlpha,
                      flipped: respectFlipped && context.isFlipped, context: context)
            return true
        }
        guard size.width > 0, size.height > 0 else { return false }
        // No pixels of its own: let it draw itself, scaled into the rectangle.
        let cg = context.cgContext
        cg.saveGState()
        cg.setAlpha(requestedAlpha)
        cg.setBlendMode(blendMode(for: op))
        cg.translateBy(x: dstSpacePortionRect.minX, y: dstSpacePortionRect.minY)
        if respectFlipped && context.isFlipped {
            cg.translateBy(x: 0, y: dstSpacePortionRect.height)
            cg.scaleBy(x: 1, y: -1)
        }
        cg.scaleBy(x: dstSpacePortionRect.width / size.width, y: dstSpacePortionRect.height / size.height)
        let drawn = draw()
        cg.restoreGState()
        return drawn
    }

    /// A plain representation has no image.
    @objc(CGImageForProposedRect:context:hints:) func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey: Any]?) -> CGImage? { nil }
}

/// Draws the part of the image, a rectangle in the points of an image that is `imageSize` large, into the destination rectangle. The picture is turned over first when `flipped` is set.
func drawImage(_ image: CGImage, imageSize: NSSize, in destination: NSRect, from source: NSRect, operation: NSCompositingOperation,
               fraction: CGFloat, flipped: Bool, context: NSGraphicsContext) {
    var image = image
    let width = CGFloat(image.width), height = CGFloat(image.height)
    guard destination.width != 0, destination.height != 0, imageSize.width > 0, imageSize.height > 0 else { return }
    var part = source
    if part.width == 0 && part.height == 0 { part = NSRect(origin: .zero, size: imageSize) }
    part = part.intersection(NSRect(origin: .zero, size: imageSize))
    guard part.width > 0, part.height > 0 else { return }
    if part != NSRect(origin: .zero, size: imageSize) {
        let scaleX = width / imageSize.width, scaleY = height / imageSize.height
        let pixels = CGRect(x: part.minX * scaleX, y: (imageSize.height - part.maxY) * scaleY, width: part.width * scaleX, height: part.height * scaleY)
        guard let cropped = image.cropping(to: pixels.integral) else { return }
        image = cropped
    }
    let cg = context.cgContext
    cg.saveGState()
    cg.setAlpha(fraction)
    cg.setBlendMode(blendMode(for: operation))
    if flipped {
        cg.translateBy(x: 0, y: destination.minY + destination.maxY)
        cg.scaleBy(x: 1, y: -1)
    }
    cg.draw(image, in: destination)
    cg.restoreGState()
}
#endif
