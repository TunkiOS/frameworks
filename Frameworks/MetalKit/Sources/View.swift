import AppKit
import Metal
import MetalKitPrivate
import QuartzCore

/// Has a view draw its frames while the view exists, without keeping it.
private final class FrameSource: NSObject {
    weak var view: MTKView?
    private var link: CADisplayLink?
    private var timer: Timer?

    /// Frames come with the display's, or from a timer when there is no display.
    @MainActor init(_ view: MTKView, screen: NSScreen?, framesPerSecond: Int) {
        super.init()
        self.view = view
        let rate = max(framesPerSecond, 1)
        if let screen {
            let link = screen.displayLink(target: self, selector: #selector(frame))
            let most = Float(max(rate, 1))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: min(most, 8), maximum: most, preferred: most)
            link.add(to: .main, forMode: .common)
            self.link = link
        } else {
            let timer = Timer(timeInterval: 1 / Double(rate), target: self, selector: #selector(frame), userInfo: nil, repeats: true)
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
    }

    @MainActor @objc private func frame() {
        guard let view else { return stop() }
        view.draw()
    }

    func stop() {
        link?.invalidate()
        timer?.invalidate()
        (link, timer) = (nil, nil)
    }
}

@objc @implementation extension MTKView {
    @nonobjc final weak var ownDelegate: (any MTKViewDelegate)?
    @nonobjc final let sizing = DrawableSize()
    @nonobjc final var frames: AnyObject?
    @nonobjc final var frameDrawable: (any CAMetalDrawable)?
    @nonobjc final var ownDepthStencil: (any MTLTexture)?
    @nonobjc final var ownMultisample: (any MTLTexture)?
    /// Whether a frame that was asked for waits for the main thread.
    @nonobjc final var isFrameWaiting = false

    var clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
    var clearDepth = 1.0
    var clearStencil: UInt32 = 0
    var depthStencilAttachmentTextureUsage: MTLTextureUsage = .renderTarget { didSet { ownDepthStencil = nil } }
    var multisampleColorAttachmentTextureUsage: MTLTextureUsage = .renderTarget { didSet { ownMultisample = nil } }
    var depthStencilPixelFormat: MTLPixelFormat = .invalid { didSet { ownDepthStencil = nil } }
    var depthStencilStorageMode: MTLStorageMode = .private { didSet { ownDepthStencil = nil } }
    var sampleCount: UInt = 1 { didSet { releaseTextures() } }
    var preferredFramesPerSecond = 60 { didSet { updateFrames(restarting: true) } }
    var enableSetNeedsDisplay = false
    @nonobjc final var pausesFrames = false { didSet { updateFrames() } }
    @objc(paused) var isPaused: Bool {
        @objc(isPaused) get { pausesFrames }
        set { pausesFrames = newValue }
    }

    @objc(initWithFrame:device:) init(frame frameRect: CGRect, device: (any MTLDevice)?) {
        super.init(frame: frameRect)
        setUp()
        self.device = device
    }

    @objc(initWithFrame:) public override convenience init(frame frameRect: NSRect) { self.init(frame: frameRect, device: nil) }

    // The keys, and what is stored for each, are those of a view that was archived on macOS 27.0.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)!
        setUp()
        func number<Value>(_ key: String, _ read: (String) -> Value) -> Value? { coder.containsValue(forKey: key) ? read(key) : nil }
        if let color = coder.decodeObject(forKey: "MTKViewClearColorCoderKey") as? Data, color.count == 32 {
            clearColor = color.withUnsafeBytes { $0.loadUnaligned(as: MTLClearColor.self) }
        }
        if let depth = number("MTKViewClearDepthCoderKey", coder.decodeDouble) { clearDepth = depth }
        if let stencil = number("MTKViewClearStencilCoderKey", coder.decodeInteger) { clearStencil = UInt32(truncatingIfNeeded: stencil) }
        if let format = number("MTKViewColorPixelFormatCoderKey", coder.decodeInteger).flatMap({ MTLPixelFormat(rawValue: UInt(bitPattern: $0)) }),
           format != .invalid {
            colorPixelFormat = format
        }
        if let format = number("MTKViewDepthStencilPixelFormatCoderKey", coder.decodeInteger).flatMap({ MTLPixelFormat(rawValue: UInt(bitPattern: $0)) }) {
            depthStencilPixelFormat = format
        }
        if let count = number("MTKViewSampleCountCoderKey", coder.decodeInteger) { sampleCount = UInt(max(count, 0)) }
        if let rate = number("MTKViewPreferredFramesPerSecondCoderKey", coder.decodeInteger) { preferredFramesPerSecond = rate }
        if let only = number("MTKViewFramebufferOnlyCoderKey", coder.decodeBool) { framebufferOnly = only }
        if let resizes = number("MTKViewAutoResizeDrawableCoderKey", coder.decodeBool) { autoResizeDrawable = resizes }
        if let enabled = number("MTKViewEnableSetNeedsDisplayCoderKey", coder.decodeBool) { enableSetNeedsDisplay = enabled }
        if let presents = number("MTKViewPresentsWithTransactionCoderKey", coder.decodeBool) { presentsWithTransaction = presents }
        if let paused = number("MTKViewPausedCoderKey", coder.decodeBool) { isPaused = paused }
    }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(withUnsafeBytes(of: clearColor) { Data($0) } as NSData, forKey: "MTKViewClearColorCoderKey")
        coder.encode(clearDepth, forKey: "MTKViewClearDepthCoderKey")
        coder.encode(Int(clearStencil), forKey: "MTKViewClearStencilCoderKey")
        coder.encode(Int(bitPattern: colorPixelFormat.rawValue), forKey: "MTKViewColorPixelFormatCoderKey")
        withUnsafeBytes(of: colorPixelFormat.rawValue) {
            coder.encodeBytes($0.bindMemory(to: UInt8.self).baseAddress, length: $0.count, forKey: "MTKViewColorPixelFormatArrayCoderKey")
        }
        coder.encode(1, forKey: "MTKViewNumberColorPixelFormatsCoderKey")
        coder.encode(0, forKey: "MTKViewDrawableAttachmentIndexCoderKey")
        coder.encode(Int(bitPattern: depthStencilPixelFormat.rawValue), forKey: "MTKViewDepthStencilPixelFormatCoderKey")
        coder.encode(Int(sampleCount), forKey: "MTKViewSampleCountCoderKey")
        coder.encode(preferredFramesPerSecond, forKey: "MTKViewPreferredFramesPerSecondCoderKey")
        coder.encode(framebufferOnly, forKey: "MTKViewFramebufferOnlyCoderKey")
        coder.encode(autoResizeDrawable, forKey: "MTKViewAutoResizeDrawableCoderKey")
        coder.encode(enableSetNeedsDisplay, forKey: "MTKViewEnableSetNeedsDisplayCoderKey")
        coder.encode(presentsWithTransaction, forKey: "MTKViewPresentsWithTransactionCoderKey")
        coder.encode(isPaused, forKey: "MTKViewPausedCoderKey")
    }

    isolated deinit { (frames as? FrameSource)?.stop() }

    // MARK: The layer

    @nonobjc final func setUp() {
        wantsLayer = true
        layerContentsRedrawPolicy = .duringViewResize
        metalLayer.pixelFormat = .bgra8Unorm
        metalLayer.framebufferOnly = true
        metalLayer.isOpaque = true
        metalLayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        resizeDrawable()
    }

    @objc(makeBackingLayer) public override func makeBackingLayer() -> CALayer { CAMetalLayer() }
    @objc public override var wantsUpdateLayer: Bool { true }

    @nonobjc final var metalLayer: CAMetalLayer {
        guard let layer = layer as? CAMetalLayer else { fatalError("MTKView: the view's layer isn't a CAMetalLayer") }
        return layer
    }

    weak var delegate: (any MTKViewDelegate)? {
        get { ownDelegate }
        set { ownDelegate = newValue }
    }
    var device: (any MTLDevice)? {
        get { metalLayer.device }
        set {
            metalLayer.device = newValue
            releaseDrawables()
        }
    }
    var preferredDevice: (any MTLDevice)? { metalLayer.preferredDevice }
    var framebufferOnly: Bool {
        get { metalLayer.framebufferOnly }
        set { metalLayer.framebufferOnly = newValue }
    }
    var presentsWithTransaction: Bool {
        get { metalLayer.presentsWithTransaction }
        set { metalLayer.presentsWithTransaction = newValue }
    }
    var colorPixelFormat: MTLPixelFormat {
        get { metalLayer.pixelFormat }
        set {
            metalLayer.pixelFormat = newValue
            ownMultisample = nil
        }
    }
    var colorspace: CGColorSpace? {
        get { metalLayer.colorspace }
        set { metalLayer.colorspace = newValue }
    }
    @available(macOS 26.4, *)
    var residencySet: any MTLResidencySet { metalLayer.residencySet }

    // MARK: Size

    var autoResizeDrawable: Bool {
        get { sizing.resizesWithView }
        set { sizing.resizesWithView = newValue }
    }

    @nonobjc final var backingScale: CGFloat { window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1 }

    var preferredDrawableSize: CGSize {
        CGSize(width: bounds.width * backingScale, height: bounds.height * backingScale)
    }

    // QUIRK: a size the program sets isn't forgotten when the view is resized: the drawable keeps the proportion it has to the view.
    // Seen through the public properties on macOS 27.0; testDrawableSize pins it.
    var drawableSize: CGSize {
        get { metalLayer.drawableSize }
        set {
            sizing.choose(width: newValue.width, height: newValue.height, viewWidth: bounds.width, viewHeight: bounds.height)
            changeDrawableSize(newValue)
        }
    }

    /// Changes the size after the delegate knows of it.
    @nonobjc final func changeDrawableSize(_ size: CGSize) {
        guard size != metalLayer.drawableSize else { return }
        ownDelegate?.mtkView(self, drawableSizeWillChange: size)
        metalLayer.drawableSize = size
        releaseTextures()
    }

    @nonobjc final func resizeDrawable() {
        if let size = sizing.size(viewWidth: bounds.width, viewHeight: bounds.height, backingScale: backingScale) {
            changeDrawableSize(CGSize(width: size.width, height: size.height))
        }
    }

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        if layer != nil { resizeDrawable() }
    }

    @objc(setBoundsSize:) public override func setBoundsSize(_ newSize: NSSize) {
        super.setBoundsSize(newSize)
        if layer != nil { resizeDrawable() }
    }

    @objc(viewDidChangeBackingProperties) public override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        metalLayer.contentsScale = backingScale
        resizeDrawable()
    }

    // MARK: Frames

    @objc(viewDidMoveToWindow) public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        resizeDrawable()
        updateFrames(restarting: true)
    }

    /// Has frames come while the view is in a window and isn't paused.
    @nonobjc final func updateFrames(restarting: Bool = false) {
        let running = frames as? FrameSource
        let isNeeded = window != nil && !isPaused
        guard restarting || isNeeded != (running != nil) else { return }
        running?.stop()
        frames = isNeeded ? FrameSource(self, screen: window?.screen ?? .main, framesPerSecond: preferredFramesPerSecond) : nil
    }

    /// Draws once, soon, if that is how the view is used.
    @nonobjc final func drawSoon() {
        guard enableSetNeedsDisplay, !isFrameWaiting else { return }
        isFrameWaiting = true
        DispatchQueue.main.async { [weak self] in
            self?.isFrameWaiting = false
            self?.draw()
        }
    }

    @objc public override var needsDisplay: Bool {
        get { super.needsDisplay }
        set {
            super.needsDisplay = newValue
            if newValue { drawSoon() }
        }
    }

    @objc(setNeedsDisplayInRect:) public override func setNeedsDisplay(_ invalidRect: NSRect) {
        super.setNeedsDisplay(invalidRect)
        drawSoon()
    }

    /// Whether a subclass draws, which then does so in place of the delegate.
    @nonobjc final var drawsItself: Bool {
        let selector = #selector(NSView.draw(_:))
        return class_getMethodImplementation(type(of: self), selector) != class_getMethodImplementation(MTKView.self, selector)
    }

    // QUIRK: this does nothing when the view is in no window, unless it's paused or draws what needs display. A view that isn't visible draws. Seen through the public method on
    // macOS 27.0; testDrawing pins it.
    @objc(draw) func draw() {
        guard window != nil || isPaused || enableSetNeedsDisplay else { return }
        autoreleasepool {
            if drawsItself {
                draw(bounds)
            } else {
                ownDelegate?.draw(in: self)
            }
            frameDrawable = nil
        }
    }

    // MARK: What is drawn into

    var currentDrawable: (any CAMetalDrawable)? {
        if frameDrawable == nil, metalLayer.device != nil { frameDrawable = metalLayer.nextDrawable() }
        return frameDrawable
    }

    @objc(releaseDrawables) func releaseDrawables() {
        frameDrawable = nil
        releaseTextures()
    }

    @nonobjc final func releaseTextures() { (ownDepthStencil, ownMultisample) = (nil, nil) }

    /// A texture that is drawn into along with the drawable.
    @nonobjc final func attachment(_ format: MTLPixelFormat, _ usage: MTLTextureUsage, _ mode: MTLStorageMode) -> (any MTLTexture)? {
        let size = metalLayer.drawableSize
        guard let device, format != .invalid, size.width >= 1, size.height >= 1 else { return nil }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: format, width: Int(size.width), height: Int(size.height), mipmapped: false)
        descriptor.usage = usage
        descriptor.storageMode = mode
        if sampleCount > 1 {
            descriptor.textureType = .type2DMultisample
            descriptor.sampleCount = Int(sampleCount)
        }
        return device.makeTexture(descriptor: descriptor)
    }

    var depthStencilTexture: (any MTLTexture)? {
        if ownDepthStencil == nil {
            ownDepthStencil = attachment(depthStencilPixelFormat, depthStencilAttachmentTextureUsage, depthStencilStorageMode)
        }
        return ownDepthStencil
    }

    var multisampleColorTexture: (any MTLTexture)? {
        if ownMultisample == nil, sampleCount > 1 {
            ownMultisample = attachment(colorPixelFormat, multisampleColorAttachmentTextureUsage, .private)
        }
        return ownMultisample
    }

    /// Fills the attachments of a pass that starts with the view's clear values. Returns whether there is a drawable for it.
    @nonobjc final func fill(_ color: MTLRenderPassColorAttachmentDescriptor, _ depth: MTLRenderPassDepthAttachmentDescriptor,
                             _ stencil: MTLRenderPassStencilAttachmentDescriptor) -> Bool {
        guard let drawable = currentDrawable else { return false }
        color.texture = drawable.texture
        color.loadAction = .clear
        color.storeAction = .store
        color.clearColor = clearColor
        if let multisampled = multisampleColorTexture {
            color.texture = multisampled
            color.resolveTexture = drawable.texture
            color.storeAction = .multisampleResolve
        }
        let format = depthStencilPixelFormat.rawValue
        depth.loadAction = .clear
        depth.storeAction = .dontCare
        depth.clearDepth = clearDepth
        if DepthStencil.hasDepth(format) { depth.texture = depthStencilTexture }
        stencil.loadAction = .clear
        stencil.storeAction = .dontCare
        stencil.clearStencil = clearStencil
        if DepthStencil.hasStencil(format) { stencil.texture = depthStencilTexture }
        return true
    }

    var currentRenderPassDescriptor: MTLRenderPassDescriptor? {
        let pass = MTLRenderPassDescriptor()
        return fill(pass.colorAttachments[0], pass.depthAttachment, pass.stencilAttachment) ? pass : nil
    }

    @available(macOS 26.0, *)
    var currentMTL4RenderPassDescriptor: MTL4RenderPassDescriptor? {
        let pass = MTL4RenderPassDescriptor()
        return fill(pass.colorAttachments[0], pass.depthAttachment, pass.stencilAttachment) ? pass : nil
    }
}
