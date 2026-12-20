import CoreGraphics
import Foundation
import QuartzCore

private final class Capture: LayerCompositorSink {
    var frames = 0
    var last: [UInt8] = []
    var width = 0
    func compositor(_ compositor: LayerCompositor, present frame: LayerFrame) -> Bool {
        frames += 1
        width = frame.width
        last = Array(frame.pixels)
        return true
    }
    /// Blue, green, red, alpha of a pixel.
    func pixel(_ x: Int, _ y: Int) -> [UInt8] { Array(last[(y * width + x) * 4 ..< (y * width + x) * 4 + 4]) }
}

/// The compositor draws a layer tree into frames, when one is wanted.
func runLayerCompositorTests() {
    let root = CALayer()
    root.bounds = CGRect(x: 0, y: 0, width: 20, height: 10)
    root.anchorPoint = .zero
    root.backgroundColor = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    let patch = CALayer()
    patch.frame = CGRect(x: 0, y: 0, width: 10, height: 10)
    patch.backgroundColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    root.addSublayer(patch)

    let sink = Capture()
    let compositor = LayerCompositor(root: root, size: CGSize(width: 20, height: 10), scale: 2, sink: sink)
    check(compositor.needsFrame, "a first frame is wanted")
    check(compositor.tick() && sink.frames == 1, "a tick draws it")
    check(sink.width == 40 && sink.last.count == 40 * 20 * 4, "frames are in pixels")
    // The patch covers the left half of the root.
    let left = sink.pixel(5, 10), right = sink.pixel(35, 10)
    check(left[2] > 200 && left[0] < 50, "the patch shows red where it is: \(left)")
    check(right[0] > 200 && right[2] < 50, "the root shows blue elsewhere: \(right)")

    check(!compositor.needsFrame && !compositor.tick() && sink.frames == 1, "an idle tree draws nothing")
    compositor.setNeedsFrame()
    check(compositor.tick() && sink.frames == 2, "a frame asked for is drawn")

    let slide = CABasicAnimation(keyPath: "position.x")
    slide.fromValue = 0
    slide.toValue = 10
    slide.duration = 5
    patch.add(slide, forKey: "slide")
    check(compositor.needsFrame, "a running animation wants frames")
    patch.removeAllAnimations()
    check(!compositor.needsFrame, "and stops when it ends")

    check(!LayerCompositor(root: root, size: .zero, sink: sink).renderFrame(), "an empty size draws nothing")
}
