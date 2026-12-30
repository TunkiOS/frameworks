#if os(macOS)
import CoreGraphics
import CoreImage
import Foundation

@objc @implementation
extension NSCIImageRep {
    @nonobjc private var image = CIImage.empty()

    /// Sized to the image's extent, in points of one pixel each; an infinite or empty extent leaves no size.
    @objc(initWithCIImage:) init(ciImage image: CIImage) {
        super.init()
        self.image = image
        let extent = image.extent
        hasAlpha = true
        if !extent.isInfinite, !extent.isEmpty {
            size = extent.size
            pixelsWide = Int(extent.width.rounded(.up))
            pixelsHigh = Int(extent.height.rounded(.up))
        }
    }

    /// The image given.
    @objc(CIImage) var ciImage: CIImage { image }

    /// Renders the image's extent into the representation's rectangle in the current context.
    @objc public override func draw() -> Bool {
        guard let context = NSGraphicsContext.current, let rendered = renderedImage() else { return false }
        context.cgContext.draw(rendered, in: CGRect(origin: .zero, size: size))
        return true
    }

    /// The image's extent rendered as a Core Graphics image.
    @objc(CGImageForProposedRect:context:hints:)
    public override func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context referenceContext: NSGraphicsContext?, hints: [NSImageRep.HintKey: Any]?) -> CGImage? {
        renderedImage()
    }

    @nonobjc private final func renderedImage() -> CGImage? {
        let extent = image.extent
        guard !extent.isInfinite, !extent.isEmpty else { return nil }
        return CIContext(options: nil).createCGImage(image, from: extent)
    }
}
#endif
