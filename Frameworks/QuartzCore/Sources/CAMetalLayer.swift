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
        set {
            if metal.device !== newValue as AnyObject? { metal.residencySet = nil }
            metal.device = newValue as AnyObject?
        }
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
    @objc public override var wantsExtendedDynamicRangeContent: Bool {
        get { metal.wantsExtendedDynamicRangeContent }
        set { metal.wantsExtendedDynamicRangeContent = newValue }
    }

    /// HDR metadata for the next drawable.
    @objc(EDRMetadata) var edrMetadata: CAEDRMetadata? {
        get { metal.edrMetadata as? CAEDRMetadata }
        set { metal.edrMetadata = newValue }
    }

    /// Developer HUD options.
    @objc var developerHUDProperties: [AnyHashable: Any]? {
        get { metal.developerHUDProperties }
        set { metal.developerHUDProperties = newValue }
    }

    /// The current device's residency set, if supported.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, *)
    @objc var residencySet: MTLResidencySet? {
        if let existing = metal.residencySet as? MTLResidencySet { return existing }
        guard let device, let created = try? device.makeResidencySet(descriptor: MTLResidencySetDescriptor()) else { return nil }
        metal.residencySet = created as AnyObject
        return created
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

    /// Draws the texture of the drawable presented last, over the layer's bounds.
    @objc(_compatDrawOwnContentsInContext:) public override func _compatDrawOwnContents(in ctx: CGContext) {
        guard let texture = metal.presentedTexture as? MTLTexture, let image = Self.image(of: texture) else { return }
        ctx.saveGState()
        standContentsUpright(in: ctx, over: bounds)
        ctx.draw(image, in: bounds)
        ctx.restoreGState()
    }

    /// A picture of a texture's pixels, for the 8-bit formats; nil for others or for textures the CPU cannot read.
    @nonobjc private final class func image(of texture: MTLTexture) -> CGImage? {
        let bitmap: CGBitmapInfo
        switch texture.pixelFormat {
        case .bgra8Unorm, .bgra8Unorm_srgb: bitmap = [.byteOrder32Little, CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue)]
        case .rgba8Unorm, .rgba8Unorm_srgb: bitmap = [.byteOrder32Big, CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)]
        default: return nil
        }
        guard texture.storageMode != .private else { return nil }
        let width = texture.width, height = texture.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        pixels.withUnsafeMutableBytes { texture.getBytes($0.baseAddress!, bytesPerRow: width * 4, from: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0) }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                       space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: bitmap, provider: provider, decode: nil,
                       shouldInterpolate: false, intent: .defaultIntent)
    }

    /// The next texture to draw into: nil when there is no device or drawable size, or when
    /// none comes free in a second (or at all, with timeouts off).
    @objc func nextDrawable() -> CAMetalDrawable? {
        guard let device = device else { return nil }
        let size = drawableSize
        guard size.width >= 1, size.height >= 1 else { return nil }
        let usage: MTLTextureUsage = framebufferOnly ? [.renderTarget] : [.renderTarget, .shaderRead, .shaderWrite]
        let key = DrawablePool<AnyObject>.Key(width: UInt(size.width), height: UInt(size.height), format: metal.pixelFormat, usage: usage.rawValue)
        let limit = metal.maximumDrawableCount
        guard metal.pool.take(limit: limit, timeout: metal.allowsNextDrawableTimeout ? 1 : nil) else { return nil }
        let texture: MTLTexture
        if let kept = metal.pool.reuse(key) as? MTLTexture {
            texture = kept
        } else {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: pixelFormat, width: Int(key.width), height: Int(key.height), mipmapped: false)
            descriptor.usage = usage
            guard let made = device.makeTexture(descriptor: descriptor) else {
                metal.pool.give(nil, key: key, limit: limit)
                return nil
            }
            texture = made
        }
        var assignedResidencySet: AnyObject?
        if #available(macOS 26.0, iOS 26.0, tvOS 26.0, *), let set = residencySet {
            set.addAllocation(texture)
            set.commit()
            assignedResidencySet = set as AnyObject
        }
        return MetalDrawable(texture: texture, key: key, layer: self, id: metal.nextDrawableID(), state: metal,
                             residencySet: assignedResidencySet)
    }
}

/// A texture a Metal layer hands out. Presenting it, or letting it go, gives its place back:
/// a presented one comes free as the display would let go of it, a refresh after the last.
final class MetalDrawable: NSObject, CAMetalDrawable {
    let texture: MTLTexture
    let layer: CAMetalLayer
    let drawableID: Int
    private let key: DrawablePool<AnyObject>.Key
    private let state: MetalLayerState
    private let drawableResidencySet: AnyObject?
    private let lock = NSLock()
    private var finished = false
    private var handlers: [MTLDrawablePresentedHandler] = []
    private(set) var presentedTime: CFTimeInterval = 0

    init(texture: MTLTexture, key: DrawablePool<AnyObject>.Key, layer: CAMetalLayer, id: UInt, state: MetalLayerState, residencySet: AnyObject?) {
        self.texture = texture
        self.key = key
        self.layer = layer
        self.drawableID = Int(id)
        self.state = state
        drawableResidencySet = residencySet
    }

    deinit { finish(presented: false) }

    /// Gives the place back, once.
    private func finish(presented: Bool) {
        guard let handlers: [MTLDrawablePresentedHandler] = lock.withLock({
            guard !finished else { return nil }
            finished = true
            return self.handlers
        }) else { return }
        if #available(macOS 26.0, iOS 26.0, tvOS 26.0, *), let set = drawableResidencySet as? MTLResidencySet {
            set.removeAllocation(texture)
            set.commit()
        }
        let limit = state.maximumDrawableCount
        if presented {
            presentedTime = CACurrentMediaTime()
            state.presentedTexture = texture
            state.pool.givePresented(texture, key: key, limit: limit, interval: state.displaySyncEnabled ? 16_666_667 : 0)
            for handler in handlers { handler(self) }
        } else {
            state.pool.give(texture, key: key, limit: limit)
        }
    }

    /// Shows the drawable at the next refresh.
    func present() { finish(presented: true) }
    /// Shows the drawable at a time.
    func present(at presentationTime: CFTimeInterval) { finish(presented: true) }
    /// Shows the drawable, no sooner than a time after the one before.
    func present(afterMinimumDuration duration: CFTimeInterval) { finish(presented: true) }

    /// Calls the handler once the drawable has been presented.
    func addPresentedHandler(_ block: @escaping MTLDrawablePresentedHandler) {
        let now = lock.withLock { () -> Bool in
            if finished { return true }
            handlers.append(block)
            return false
        }
        if now { block(self) }
    }
}
