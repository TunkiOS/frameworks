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
