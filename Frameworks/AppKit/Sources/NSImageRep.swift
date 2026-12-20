#if os(macOS)
import Foundation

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
}
#endif
