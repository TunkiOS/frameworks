import CoreGraphics
import CoreVideo
import Foundation
import Metal

@objc @implementation
extension CARenderer {
    @nonobjc private var destination: MTLTexture?
    @nonobjc private var options: [AnyHashable: Any]?
    @nonobjc private var region: CGRect = .null
    @nonobjc private var firstFrame = true

    /// The layer rendered into the destination.
    @objc var layer: CALayer?
    /// The extent of the render target.
    @objc var bounds = CGRect.zero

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
        region = firstFrame ? bounds : .null
        firstFrame = false
    }

    /// The union of rectangles marked for the frame.
    @objc func updateBounds() -> CGRect { region }

    /// Adds a changed rectangle to the frame.
    @objc(addUpdateRect:) func addUpdate(_ rect: CGRect) { region = region.union(rect) }

    /// Composites into a CPU-accessible BGRA Metal destination.
    @objc func render() {
        guard let target = destination, let layer, target.storageMode == .shared,
              target.pixelFormat == .bgra8Unorm, !region.isNull,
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
    @objc func endFrame() { region = .null }

    /// Changes the Metal destination.
    @objc(setDestination:) func setDestination(_ texture: MTLTexture) {
        destination = texture
        firstFrame = true
    }
}
