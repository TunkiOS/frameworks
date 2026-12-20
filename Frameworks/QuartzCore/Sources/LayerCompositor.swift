import CoreGraphics
import Foundation

/// A picture of a layer tree: 8-bit pixels, blue first in memory, alpha premultiplied, row by row.
public struct LayerFrame {
    /// The width in pixels.
    public let width: Int
    /// The height in pixels.
    public let height: Int
    /// Bytes from the start of one row to the next.
    public let stride: Int
    /// The pixels; valid for the call that receives the frame.
    public let pixels: UnsafeRawBufferPointer
}

/// What shows the frames a compositor draws: a window of the platform layer, a bitmap, a test.
public protocol LayerCompositorSink: AnyObject {
    /// Shows a frame; false when it could not be shown.
    func compositor(_ compositor: LayerCompositor, present frame: LayerFrame) -> Bool
}

/// Draws a layer tree into frames, once for each frame of a display link, and hands them to a sink.
/// A frame is drawn when something asked for one, or while any layer in the tree has an animation
/// running; an idle tree costs nothing. The platform layer's display link, or a `CADisplayLink`, calls `tick()`.
public final class LayerCompositor {
    /// The root of the tree that is drawn.
    public let root: CALayer
    /// The size of the frames, in points.
    public var size: CGSize
    /// Pixels for each point.
    public var scale: CGFloat
    /// What shows the frames.
    public weak var sink: LayerCompositorSink?

    private var wanted = true
    private var buffer: [UInt8] = []
    private var link: CADisplayLink?
    /// How many frames have been drawn.
    public private(set) var framesDrawn = 0

    /// Makes a compositor for a tree.
    public init(root: CALayer, size: CGSize, scale: CGFloat = 1, sink: LayerCompositorSink? = nil) {
        self.root = root
        self.size = size
        self.scale = scale
        self.sink = sink
    }

    /// Asks for a frame at the next tick.
    public func setNeedsFrame() { wanted = true }

    /// Whether the next tick draws a frame.
    public var needsFrame: Bool { wanted || Self.hasAnimations(root) }

    private static func hasAnimations(_ layer: CALayer) -> Bool {
        if let keys = layer.animationKeys(), !keys.isEmpty { return true }
        if layer.mask.map(hasAnimations) == true { return true }
        return layer.sublayers?.contains(where: hasAnimations) ?? false
    }

    /// Draws a frame if one is wanted and hands it to the sink; whether the sink showed it.
    @discardableResult
    public func tick() -> Bool {
        guard needsFrame else { return false }
        wanted = false
        return renderFrame()
    }

    /// Draws a frame now.
    @discardableResult
    public func renderFrame() -> Bool {
        let width = Int((size.width * scale).rounded(.up)), height = Int((size.height * scale).rounded(.up))
        guard width > 0, height > 0 else { return false }
        let stride = width * 4
        if buffer.count != stride * height { buffer = [UInt8](repeating: 0, count: stride * height) }
        for index in buffer.indices { buffer[index] = 0 }
        CATransaction.flush()
        root.layoutIfNeeded()
        let shown: Bool = buffer.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(data: bytes.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: stride,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)
            else { return false }
            context.scaleBy(x: scale, y: scale)
            root.render(in: context)
            let frame = LayerFrame(width: width, height: height, stride: stride, pixels: UnsafeRawBufferPointer(bytes))
            return sink?.compositor(self, present: frame) ?? false
        }
        framesDrawn += 1
        return shown
    }

    /// Calls `tick()` once for each frame of the display, on a run loop, until `stop()`.
    public func start(on runLoop: RunLoop = .main, mode: RunLoop.Mode = .common) {
        guard link == nil else { return }
        let target = LinkTarget(self)
        let made = CADisplayLink(target: target, selector: #selector(LinkTarget.frame(_:)))
        made.add(to: runLoop, forMode: mode)
        link = made
    }

    /// Stops the calls.
    public func stop() {
        link?.invalidate()
        link = nil
    }

    private final class LinkTarget: NSObject {
        weak var compositor: LayerCompositor?
        init(_ compositor: LayerCompositor) { self.compositor = compositor }
        @objc func frame(_ sender: CADisplayLink) { compositor?.tick() }
    }
}
