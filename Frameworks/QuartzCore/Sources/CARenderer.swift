import CoreGraphics
import CoreVideo
import Foundation
import Metal
import QuartzCorePrivate

@objc @implementation
extension CARenderer {
    @nonobjc private var destination: MTLTexture?
    @nonobjc private var options: [AnyHashable: Any]?
    @nonobjc private let frameState = RendererFrameState<Double>()

    /// The layer rendered into the destination.
    @objc var layer: CALayer?
    /// The extent of the render target.
    @objc var bounds: CGRect {
        get {
            let r = frameState.bounds
            return CGRect(x: r.x, y: r.y, width: r.width, height: r.height)
        }
        set { frameState.bounds = .init(x: newValue.origin.x, y: newValue.origin.y, width: newValue.width, height: newValue.height) }
    }

    #if os(macOS) || targetEnvironment(macCatalyst)
    /// Creates a renderer associated with a CGL target.
    @objc(rendererWithCGLContext:options:) convenience init(cglContext: UnsafeMutableRawPointer, options: [AnyHashable: Any]?) {
        self.init()
        self.options = options
    }

    @objc(_makeRendererWithCGLContext:options:) private class func makeRenderer(cglContext: UnsafeMutableRawPointer, options: [AnyHashable: Any]?) -> CARenderer {
        let renderer = CARenderer()
        renderer.options = options
        return renderer
    }
    #endif

    /// Creates a renderer targeting a Metal texture.
    @objc(rendererWithMTLTexture:options:) convenience init(mtlTexture: MTLTexture, options: [AnyHashable: Any]?) {
        self.init()
        destination = mtlTexture
        self.options = options
    }

    @objc(_makeRendererWithMTLTexture:options:) private class func makeRenderer(mtlTexture: MTLTexture, options: [AnyHashable: Any]?) -> CARenderer {
        let renderer = CARenderer()
        renderer.destination = mtlTexture
        renderer.options = options
        return renderer
    }

    /// Starts collecting updates for a frame.
    @objc(beginFrameAtTime:timeStamp:) func beginFrame(atTime time: CFTimeInterval, timeStamp: UnsafeMutablePointer<CVTimeStamp>?) {
        frameState.begin()
    }

    /// The union of rectangles marked for the frame.
    @objc func updateBounds() -> CGRect {
        guard let r = frameState.update else { return .null }
        return CGRect(x: r.x, y: r.y, width: r.width, height: r.height)
    }

    /// Adds a changed rectangle to the frame.
    @objc(addUpdateRect:) func addUpdate(_ rect: CGRect) {
        guard !rect.isNull else { return }
        frameState.add(.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height))
    }

    /// Composites into a CPU-accessible BGRA Metal destination.
    @objc func render() {
        guard let target = destination, let layer, target.storageMode == .shared,
              target.pixelFormat == .bgra8Unorm, frameState.update != nil,
              target.width > 0, target.height > 0 else { return }
        let width = target.width, height = target.height
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return }
        context.translateBy(x: -bounds.origin.x, y: -bounds.origin.y)
        layer.render(in: context)
        if let bytes = context.data {
            target.replace(region: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0, withBytes: bytes, bytesPerRow: context.bytesPerRow)
        }
    }

    /// The renderer requires no automatic frame when no animation source is attached.
    @objc func nextFrameTime() -> CFTimeInterval { .infinity }

    /// Releases the current update region.
    @objc func endFrame() { frameState.end() }

    /// Changes the Metal destination.
    @objc(setDestination:) func setDestination(_ texture: MTLTexture) {
        destination = texture
        frameState.changedDestination()
    }
}
