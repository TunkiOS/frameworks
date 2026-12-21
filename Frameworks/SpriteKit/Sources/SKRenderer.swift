import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import Metal
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKRenderer {
    @nonobjc final fileprivate var device: (any MTLDevice)?
    @nonobjc final fileprivate var presenter: ScenePresenter?
    @nonobjc final fileprivate var software: SoftwareRenderer?
    @nonobjc final fileprivate var pipelines: [String: any MTLRenderPipelineState] = [:]
    @nonobjc final fileprivate var uploaded: (any MTLTexture)?
    @nonobjc final fileprivate var sceneReference: SKScene?
    @nonobjc final fileprivate var siblingOrderIgnored = false
    @objc(rendererWithDevice:) convenience init(device: any MTLDevice) {
        self.init()
        self.device = device
    }
    /// Draws the scene into the render pass, in a new encoder on the command buffer.
    @objc(renderWithViewport:commandBuffer:renderPassDescriptor:) func render(withViewport viewport: CGRect, commandBuffer: any MTLCommandBuffer, renderPassDescriptor: MTLRenderPassDescriptor) {
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else { return }
        MainActor.assumeIsolated { draw(viewport: viewport, into: encoder, descriptor: renderPassDescriptor) }
        encoder.endEncoding()
    }
    /// Draws the scene through an encoder the caller has open.
    @objc(renderWithViewport:renderCommandEncoder:renderPassDescriptor:commandQueue:) func render(withViewport viewport: CGRect, renderCommandEncoder: any MTLRenderCommandEncoder, renderPassDescriptor: MTLRenderPassDescriptor, commandQueue: any MTLCommandQueue) {
        MainActor.assumeIsolated { draw(viewport: viewport, into: renderCommandEncoder, descriptor: renderPassDescriptor) }
    }
    /// Advances the scene's actions and updates to the time.
    @objc(updateAtTime:) func update(atTime currentTime: TimeInterval) {
        MainActor.assumeIsolated { advance(to: currentTime) }
    }
    /// The scene to update and draw.
    var scene: SKScene? {
        get { sceneReference }
        set {
            sceneReference = newValue
            presenter = nil
        }
    }
    /// Whether only z position and depth, not sibling order, decide the drawing order.
    var ignoresSiblingOrder: Bool { get { siblingOrderIgnored } set { siblingOrderIgnored = newValue } }
    /// Whether nodes out of view are skipped; kept, but not yet used.
    var shouldCullNonVisibleNodes: Bool = false
    /// Whether to write the draw count over the picture, at the bottom-right.
    var showsDrawCount: Bool = false
    /// Whether to write the node count over the picture, at the bottom-right.
    var showsNodeCount: Bool = false
    /// Whether to write the quad count over the picture, at the bottom-right.
    var showsQuadCount: Bool = false
    /// Whether to outline physics bodies over the picture.
    var showsPhysics: Bool = false
    /// Whether to draw the regions of physics fields over the picture.
    var showsFields: Bool = false
    @objc(init) public required override init() { super.init() }
}

extension SKRenderer {
    /// Makes the renderer draw with the Metal device.
    @objc(sk_configureWithDevice:) final func configure(device: any MTLDevice) { self.device = device }

    /// Advances the scene to the time. Advancing is what drawing is for, so a one pixel target keeps the drawing cheap.
    @MainActor @nonobjc final fileprivate func advance(to time: TimeInterval) {
        guard let presenter = currentPresenter() else { return }
        software?.resize(width: 1, height: 1)
        presenter.preferredFramesPerSecond = 0
        _ = try? presenter.renderFrame(atTime: time)
    }

    /// The presenter that advances the scene, made when the scene is first needed.
    @MainActor @nonobjc final fileprivate func currentPresenter() -> ScenePresenter? {
        if let presenter { return presenter }
        guard let scene = sceneReference, let engine = scene.engineNode as? SpriteGraph.Scene else { return nil }
        let backend = SoftwareRenderer(width: 1, height: 1)
        let made = ScenePresenter(backend: backend)
        made.presentScene(engine)
        software = backend
        presenter = made
        return made
    }

    /// Draws the scene with the software renderer and puts the picture in the viewport of the encoder's target.
    @MainActor @nonobjc final fileprivate func draw(viewport: CGRect, into encoder: any MTLRenderCommandEncoder, descriptor: MTLRenderPassDescriptor) {
        guard let device, viewport.width >= 1, viewport.height >= 1, let presenter = currentPresenter(), let backend = software,
              let engine = presenter.scene else { return }
        let width = Int(viewport.width.rounded()), height = Int(viewport.height.rounded())
        backend.resize(width: width, height: height)
        engine.ignoresSiblingOrder = siblingOrderIgnored
        let size = Vector2(Float(width), Float(height))
        guard (try? backend.render(engine.makeFrame(viewportSize: size), clearColor: engine.backgroundColor)) != nil else { return }
        var image = backend.image
        var overlays: DebugOverlayOptions = []
        if showsNodeCount { overlays.insert(.nodeCount) }
        if showsDrawCount { overlays.insert(.drawCount) }
        if showsQuadCount { overlays.insert(.quadCount) }
        if showsPhysics { overlays.insert(.physics) }
        if showsFields { overlays.insert(.fields) }
        if !overlays.isEmpty, let frame = backend.lastFrame {
            DebugOverlay.draw(overlays, scene: engine, frame: frame, framesPerSecond: nil, onto: &image)
        }
        if uploaded == nil || uploaded?.width != width || uploaded?.height != height {
            let texture = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: width, height: height, mipmapped: false)
            texture.usage = .shaderRead
            uploaded = device.makeTexture(descriptor: texture)
        }
        guard let uploaded, let state = pipeline(for: descriptor, device: device) else { return }
        image.pixels.withUnsafeBytes { bytes in
            uploaded.replace(region: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0, withBytes: bytes.baseAddress!, bytesPerRow: image.pitch)
        }
        encoder.setRenderPipelineState(state)
        encoder.setViewport(MTLViewport(originX: Double(viewport.minX), originY: Double(viewport.minY), width: Double(viewport.width), height: Double(viewport.height), znear: 0, zfar: 1))
        encoder.setFragmentTexture(uploaded, index: 0)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
    }

    /// A pipeline that draws the picture into targets of the descriptor's formats.
    @nonobjc final fileprivate func pipeline(for descriptor: MTLRenderPassDescriptor, device: any MTLDevice) -> (any MTLRenderPipelineState)? {
        guard let target = descriptor.colorAttachments[0].texture else { return nil }
        let depth = descriptor.depthAttachment.texture?.pixelFormat ?? .invalid
        let stencil = descriptor.stencilAttachment.texture?.pixelFormat ?? .invalid
        let key = "\(target.pixelFormat.rawValue)/\(target.sampleCount)/\(depth.rawValue)/\(stencil.rawValue)"
        if let existing = pipelines[key] { return existing }
        guard let library = try? device.makeLibrary(source: SKRenderer.shaderSource, options: nil),
              let vertex = library.makeFunction(name: "sk_picture_vertex"), let fragment = library.makeFunction(name: "sk_picture_fragment") else { return nil }
        let pipeline = MTLRenderPipelineDescriptor()
        pipeline.vertexFunction = vertex
        pipeline.fragmentFunction = fragment
        pipeline.rasterSampleCount = target.sampleCount
        pipeline.depthAttachmentPixelFormat = depth
        pipeline.stencilAttachmentPixelFormat = stencil
        let color = pipeline.colorAttachments[0]!
        color.pixelFormat = target.pixelFormat
        // The picture is premultiplied, so it goes over what is already in the target.
        color.isBlendingEnabled = true
        color.sourceRGBBlendFactor = .one
        color.sourceAlphaBlendFactor = .one
        color.destinationRGBBlendFactor = .oneMinusSourceAlpha
        color.destinationAlphaBlendFactor = .oneMinusSourceAlpha
        guard let state = try? device.makeRenderPipelineState(descriptor: pipeline) else { return nil }
        pipelines[key] = state
        return state
    }

    /// Draws one texture across the whole viewport.
    @nonobjc static let shaderSource = """
    #include <metal_stdlib>
    using namespace metal;
    struct PictureVertex { float4 position [[position]]; float2 uv; };
    vertex PictureVertex sk_picture_vertex(uint index [[vertex_id]]) {
        float2 corners[4] = { float2(-1, -1), float2(1, -1), float2(-1, 1), float2(1, 1) };
        PictureVertex out;
        out.position = float4(corners[index], 0, 1);
        out.uv = float2((corners[index].x + 1) * 0.5, (1 - corners[index].y) * 0.5);
        return out;
    }
    fragment float4 sk_picture_fragment(PictureVertex in [[stage_in]], texture2d<float> picture [[texture(0)]]) {
        constexpr sampler pixels(filter::nearest);
        return picture.sample(pixels, in.uv);
    }
    """
}
