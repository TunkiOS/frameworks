import CoreGraphics
import Foundation

/// A Metal layer's own values. The device is held as an object, the pixel format as its raw number.
public final class MetalLayerState {
    /// Makes the state with its defaults.
    public init() {}
    /// The GPU device, if one was set.
    public var device: AnyObject?
    /// The pixel format's raw value; 80 is 8-bit BGRA.
    public var pixelFormat: UInt = 80
    /// Whether textures are used only as render targets.
    public var framebufferOnly = true
    /// The size of the textures, once set; otherwise the layer's bounds in pixels.
    public var drawableSize: CGSize?
    /// How many drawables may be in use at once.
    public var maximumDrawableCount = 3
    /// Whether presenting waits for the layer's transaction.
    public var presentsWithTransaction = false
    /// The color space of the textures.
    public var colorspace: CGColorSpace?
    /// Whether content beyond the standard range is wanted.
    public var wantsExtendedDynamicRangeContent = false
    /// The producer's HDR metadata.
    public var edrMetadata: AnyObject?
    /// Options for the developer display.
    public var developerHUDProperties: [AnyHashable: Any]?
    /// The device's current drawable residency set.
    public var residencySet: AnyObject?
    /// Whether asking for a drawable gives up after a second.
    public var allowsNextDrawableTimeout = true
    /// Whether presenting waits for the display.
    public var displaySyncEnabled = true

    /// The texture of the drawable presented last, which the layer shows.
    public var presentedTexture: AnyObject?

    /// The drawables out and the textures kept for reuse.
    public let pool = DrawablePool<AnyObject>()
    private var counter: UInt = 0
    /// The next drawable's number, from 1.
    public func nextDrawableID() -> UInt { counter += 1; return counter }

    /// Takes every value from another state.
    public func copyValues(from o: MetalLayerState) {
        device = o.device; pixelFormat = o.pixelFormat; presentedTexture = o.presentedTexture; framebufferOnly = o.framebufferOnly
        drawableSize = o.drawableSize; maximumDrawableCount = o.maximumDrawableCount
        presentsWithTransaction = o.presentsWithTransaction; colorspace = o.colorspace
        wantsExtendedDynamicRangeContent = o.wantsExtendedDynamicRangeContent
        edrMetadata = o.edrMetadata
        developerHUDProperties = o.developerHUDProperties
        allowsNextDrawableTimeout = o.allowsNextDrawableTimeout; displaySyncEnabled = o.displaySyncEnabled
    }
}
