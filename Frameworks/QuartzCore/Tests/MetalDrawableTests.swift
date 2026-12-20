import Foundation
import Metal
import QuartzCore

/// With a device, a Metal layer hands out drawables up to its maximum, and takes them back when presented or let go.
func runMetalDrawableTests() {
    guard let device = MTLCreateSystemDefaultDevice() else { return }   // no GPU on this machine
    let layer = CAMetalLayer()
    layer.device = device
    layer.drawableSize = CGSize(width: 16, height: 8)
    layer.maximumDrawableCount = 2
    layer.allowsNextDrawableTimeout = true
    layer.displaySyncEnabled = false

    guard let first = layer.nextDrawable() else { check(false, "a drawable is handed out"); return }
    check(first.texture.width == 16 && first.texture.height == 8 && first.texture.pixelFormat == .bgra8Unorm, "its texture is the drawable size and format")
    check(first.layer === layer, "it knows its layer")
    check(first.texture.usage.contains(.renderTarget), "it can be drawn into")
    var second = layer.nextDrawable()
    check(second != nil && second?.drawableID != first.drawableID, "a second drawable is handed out, and drawables are numbered")

    let started = Date()
    check(layer.nextDrawable() == nil, "a third is not handed out while two are out")
    check(Date().timeIntervalSince(started) >= 0.9, "asking waits a second first")

    var presented = false
    first.addPresentedHandler { _ in presented = true }
    first.present()
    check(presented && first.presentedTime > 0, "presenting calls the handlers and sets the time")
    var third = layer.nextDrawable()
    check(third != nil, "a presented drawable's place comes free")
    check(third?.texture === first.texture, "and its texture is reused")

    // Letting go of the two that are out gives their places back.
    second = nil
    third = nil
    check(layer.nextDrawable() != nil, "drawables let go come back")

    layer.drawableSize = CGSize(width: 0, height: 4)
    check(layer.nextDrawable() == nil, "a size under a pixel gives none")
}

/// A presented drawable's pixels show where the layer is drawn.
func runMetalPresentTests() {
    guard let device = MTLCreateSystemDefaultDevice() else { return }
    let layer = CAMetalLayer()
    layer.device = device
    layer.framebufferOnly = false
    layer.bounds = CGRect(x: 0, y: 0, width: 4, height: 4)
    layer.drawableSize = CGSize(width: 4, height: 4)
    layer.displaySyncEnabled = false
    guard let drawable = layer.nextDrawable(), drawable.texture.storageMode != .private else { return }
    // Blue, green, red, alpha of a solid orange picture.
    let pixel: [UInt8] = [0, 128, 255, 255]
    let bytes = (0..<16).flatMap { _ in pixel }
    drawable.texture.replace(region: MTLRegionMake2D(0, 0, 4, 4), mipmapLevel: 0, withBytes: bytes, bytesPerRow: 16)
    drawable.present()

    var out = [UInt8](repeating: 0, count: 4 * 4 * 4)
    out.withUnsafeMutableBytes { raw in
        guard let ctx = CGContext(data: raw.baseAddress, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 16,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue) else { return }
        layer.render(in: ctx)
    }
    check(out[2] > 240 && out[1] > 100 && out[1] < 160 && out[0] < 10 && out[3] == 255, "the presented pixels are drawn: \(Array(out[0..<4]))")
}
