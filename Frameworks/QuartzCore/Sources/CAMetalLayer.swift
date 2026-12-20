import CoreGraphics
import Foundation
import Metal
import QuartzCorePrivate

@objc @implementation
extension CAMetalLayer {
    @nonobjc private let metal = MetalLayerState()

    /// Makes the layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAMetalLayer { metal.copyValues(from: other.metal) }
    }

    /// The GPU the textures are made on.
    @objc var device: MTLDevice? {
        get { metal.device as? MTLDevice }
        set { metal.device = newValue as AnyObject? }
    }

    /// The GPU the system would choose; none here.
    @objc var preferredDevice: MTLDevice? { nil }

    /// The format of the textures' pixels.
    @objc var pixelFormat: MTLPixelFormat {
        get { MTLPixelFormat(rawValue: metal.pixelFormat) ?? .bgra8Unorm }
        set { metal.pixelFormat = newValue.rawValue }
    }

    /// Whether textures are only drawn into and shown.
    @objc var framebufferOnly: Bool {
        get { metal.framebufferOnly }
        set { metal.framebufferOnly = newValue }
    }

    /// The size of the textures in pixels; the bounds' size times the contents scale until set.
    @objc var drawableSize: CGSize {
        get { metal.drawableSize ?? CGSize(width: bounds.width * contentsScale, height: bounds.height * contentsScale) }
        set { metal.drawableSize = newValue }
    }

    /// How many drawables may be in use at once, 2 or 3.
    @objc var maximumDrawableCount: UInt {
        get { UInt(metal.maximumDrawableCount) }
        set { metal.maximumDrawableCount = Int(min(max(newValue, 2), 3)) }
    }

    /// Whether presenting waits for the layer's transaction.
    @objc var presentsWithTransaction: Bool {
        get { metal.presentsWithTransaction }
        set { metal.presentsWithTransaction = newValue }
    }

    /// The color space the contents are interpreted in.
    @objc var colorspace: CGColorSpace? {
        get { metal.colorspace }
        set { metal.colorspace = newValue }
    }

    /// Whether contents beyond the standard range are wanted.
    @objc var wantsExtendedDynamicRangeContent: Bool {
        get { metal.wantsExtendedDynamicRangeContent }
        set { metal.wantsExtendedDynamicRangeContent = newValue }
    }

    /// Whether asking for a drawable gives up after a second.
    @objc var allowsNextDrawableTimeout: Bool {
        get { metal.allowsNextDrawableTimeout }
        set { metal.allowsNextDrawableTimeout = newValue }
    }

    /// Whether presenting waits for the display's refresh.
    @objc var displaySyncEnabled: Bool {
        get { metal.displaySyncEnabled }
        set { metal.displaySyncEnabled = newValue }
    }

    /// The next texture to draw into; nil, as nothing presents it.
    @objc func nextDrawable() -> CAMetalDrawable? { nil }
}
