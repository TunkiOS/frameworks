import CoreGraphics
import Foundation
import ObjectiveC
import QuartzCore

// CALayer and CATransform3D as the documentation describes them. Values
// that the documentation leaves open (the order of delegate calls, what a
// conversion to nil means, the defaults) were read off the system's own
// layers through their public API.

/// A delegate that records what it is asked, and answers actions as told.
final class Recorder: NSObject, CALayerDelegate, CAAction {
    var asked: [String] = []
    var ran: [String] = []
    var drawn = 0
    var displayed = 0
    var laidOut = 0
    var willDraw = 0
    /// 0: no action (nil), 1: this object, 2: NSNull.
    var answer = 0
    /// What the layer's opacity was when asked, and when the action ran.
    var opacityWhenAsked: Float = -1
    var opacityWhenRun: Float = -1

    func action(for layer: CALayer, forKey event: String) -> CAAction? {
        asked.append(event)
        if event == "opacity" { opacityWhenAsked = layer.opacity }
        switch answer {
        case 1: return self
        case 2: return NSNull()
        default: return nil
        }
    }

    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        ran.append(event)
        if event == "opacity", let layer = anObject as? CALayer { opacityWhenRun = layer.opacity }
    }

    func layoutSublayers(of layer: CALayer) { laidOut += 1 }
    func layerWillDraw(_ layer: CALayer) { willDraw += 1 }
    func draw(_ layer: CALayer, in ctx: CGContext) {
        drawn += 1
        ctx.setFillColor(CGColor(gray: 1, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
    }
}

/// A delegate that supplies contents itself.
final class Displayer: NSObject, CALayerDelegate {
    var displayed = 0
    func display(_ layer: CALayer) { displayed += 1; layer.contents = "picture" }
}

/// A layer that draws itself.
final class SelfDrawing: CALayer {
    var drawn = 0
    override func draw(in ctx: CGContext) { drawn += 1 }
}

/// A layer that notes the geometry setters a frame change goes through.
final class Watching: CALayer {
    var calls: [String] = []
    override var position: CGPoint { get { super.position } set { calls.append("position"); super.position = newValue } }
    override var bounds: CGRect { get { super.bounds } set { calls.append("bounds"); super.bounds = newValue } }
}

private func layer(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CALayer {
    let l = CALayer()
    l.anchorPoint = .zero
    l.bounds = CGRect(x: 0, y: 0, width: w, height: h)
    l.position = CGPoint(x: x, y: y)
    return l
}

/// The image in a layer's contents, if that is what it holds.
private func image(in contents: Any?) -> CGImage? {
    guard let contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID else { return nil }
    return (contents as! CGImage)
}

private let identity = CATransform3DMakeTranslation(0, 0, 0)

private func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 1e-9 }
private func near(_ a: CGPoint, _ b: CGPoint) -> Bool { near(a.x, b.x) && near(a.y, b.y) }
private func near(_ a: CGRect, _ b: CGRect) -> Bool { near(a.origin, b.origin) && near(a.width, b.width) && near(a.height, b.height) }

func runLayerTests() {
    // The legacy flag is independent of the newer range and tone mapping settings.
    // Observed through the public API on macOS 27.0.1.
    if #available(macOS 26.0, iOS 26.0, macCatalyst 26.0, *) {
        let layer = CALayer()
        check(layer.preferredDynamicRange.rawValue == "standard", "default output range")
        check(layer.toneMapMode.rawValue == "automatic", "default tone mapping")
        check(layer.contentsHeadroom == 0, "default headroom")
        layer.wantsExtendedDynamicRangeContent = true
        layer.preferredDynamicRange = .constrainedHigh
        layer.toneMapMode = .never
        layer.contentsHeadroom = -1
        check(layer.wantsExtendedDynamicRangeContent, "legacy extended flag is independent")
        check(layer.preferredDynamicRange.rawValue == "constrainedHigh", "range stored")
        check(layer.toneMapMode.rawValue == "never", "tone map stored")
        check(layer.contentsHeadroom == -1, "headroom stored")
        let copied = layer.presentation()!
        check(copied.preferredDynamicRange == layer.preferredDynamicRange && copied.contentsHeadroom == -1,
              "copy retains display preferences")
    }
    let range = CAFrameRateRangeMake(12, 60, 30)
    check(range.minimum == 12 && range.maximum == 60 && range.preferred == 30, "C range constructor")

    // The system's QuartzCore is loaded too, and the runtime says so; the
    // checks below are of this framework's layers only if theirs win.
    let image = class_getImageName(CALayer.self).map { String(cString: $0) } ?? ""
    check(!image.hasPrefix("/System/"), "CALayer comes from the framework under test, not the system's: \(image)")
    runTransformTests()
    runDefaultTests()
    runGeometryTests()
    runTreeTests()
    runCoordinateTests()
    runHitTestTests()
    runActionTests()
    runKeyValueTests()
    runDisplayAndLayoutTests()
    runTimeTests()
    runPresentationTests()
}

private func runTransformTests() {
    check(CATransform3DIsIdentity(identity), "a zero translation is the identity")
    let move = CATransform3DMakeTranslation(1, 2, 3)
    check(move.m41 == 1 && move.m42 == 2 && move.m43 == 3 && move.m11 == 1 && move.m44 == 1, "translation lives in the fourth row")
    let scale = CATransform3DMakeScale(2, 3, 4)
    check(scale.m11 == 2 && scale.m22 == 3 && scale.m33 == 4, "scale sits on the diagonal")
    check(!CATransform3DIsAffine(move) && !CATransform3DIsAffine(scale), "depth in the transform makes it not planar")
    check(CATransform3DIsAffine(CATransform3DMakeScale(2, 3, 1)), "a planar scale is affine")

    let turn = CATransform3DMakeRotation(.pi / 2, 0, 0, 1)
    check(near(turn.m12, 1) && near(turn.m21, -1) && near(turn.m11, 0), "a quarter turn about z")
    check(CATransform3DIsIdentity(CATransform3DMakeRotation(1, 0, 0, 0)), "an axis with no length gives the identity")
    let diagonal = CATransform3DMakeRotation(.pi / 3, 1, 1, 0)
    check(near(diagonal.m12, 0.25) && near(diagonal.m13, -0.6123724356957945), "rotation about a slanted axis is normalised")

    // Concat: the first factor acts first.
    let product = CATransform3DConcat(CATransform3DMakeTranslation(1, 0, 0), CATransform3DMakeScale(2, 2, 1))
    check(product.m11 == 2 && product.m41 == 2, "translate then scale moves by the scaled distance")
    let translated = CATransform3DTranslate(CATransform3DMakeScale(2, 2, 1), 1, 0, 0)
    check(translated.m41 == 2 && translated.m11 == 2, "Translate applies the translation first")
    let rotated = CATransform3DRotate(CATransform3DMakeScale(2, 1, 1), .pi / 2, 0, 0, 1)
    check(near(rotated.m12, 1) && near(rotated.m21, -2), "Rotate applies the rotation first")
    let scaled = CATransform3DScale(CATransform3DMakeTranslation(5, 0, 0), 2, 2, 1)
    check(scaled.m41 == 5 && scaled.m11 == 2, "Scale applies the scale first")

    // Inverse.
    let both = CATransform3DConcat(CATransform3DMakeRotation(0.7, 1, 2, 3), CATransform3DMakeTranslation(4, 5, 6))
    let back = CATransform3DConcat(both, CATransform3DInvert(both))
    check(near(back.m11, 1) && near(back.m22, 1) && near(back.m33, 1) && near(back.m41, 0) && near(back.m12, 0) && near(back.m43, 0),
          "a transform times its inverse is the identity")
    let flat = CATransform3DMakeScale(0, 1, 1)
    check(CATransform3DEqualToTransform(CATransform3DInvert(flat), flat), "a transform with no inverse comes back unchanged")

    // Affine bridging.
    let planarForm = CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)
    let lifted = CATransform3DMakeAffineTransform(planarForm)
    check(lifted.m11 == 1 && lifted.m12 == 2 && lifted.m21 == 3 && lifted.m22 == 4 && lifted.m41 == 5 && lifted.m42 == 6 && lifted.m33 == 1,
          "an affine transform sits in the planar elements")
    check(CATransform3DIsAffine(lifted) && CATransform3DGetAffineTransform(lifted) == planarForm, "and reads back")
    check(CATransform3DGetAffineTransform(move) == CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 1, ty: 2), "the planar part ignores depth")
    check(CATransform3DEqualToTransform(scale, CATransform3DMakeScale(2, 3, 4)) && !CATransform3DEqualToTransform(scale, move), "equality compares elements")
}

private func runDefaultTests() {
    let l = CALayer()
    check(l.bounds == .zero && l.position == .zero && l.zPosition == 0, "geometry starts at zero")
    check(l.anchorPoint == CGPoint(x: 0.5, y: 0.5) && l.anchorPointZ == 0, "the anchor is the center")
    check(CATransform3DIsIdentity(l.transform) && CATransform3DIsIdentity(l.sublayerTransform), "transforms start as the identity")
    check(l.opacity == 1 && !l.isHidden && l.isDoubleSided && !l.isGeometryFlipped, "visibility defaults")
    check(l.backgroundColor == nil && l.borderWidth == 0 && l.cornerRadius == 0, "no background, border or rounding")
    check(l.borderColor == CGColor(gray: 0, alpha: 1) && l.shadowColor == CGColor(gray: 0, alpha: 1), "black border and shadow colors")
    check(l.shadowOpacity == 0 && l.shadowOffset == CGSize(width: 0, height: -3) && l.shadowRadius == 3 && l.shadowPath == nil, "shadow defaults")
    check(l.contents == nil && l.contentsScale == 1, "no contents, scale 1")
    // QUIRK: no header declares these two, and any number is kept (macOS 27.0).
    check(l.value(forKey: "contentsCDRStrength") as? Double == 0 && l.value(forKey: "contentsEDRStrength") as? Double == 1, "the strengths at first")
    let strong = CALayer()
    strong.setValue(-1.0, forKey: "contentsCDRStrength")
    strong.setValue(2.0, forKey: "contentsEDRStrength")
    check(strong.value(forKey: "contentsCDRStrength") as? Double == -1 && strong.value(forKey: "contentsEDRStrength") as? Double == 2, "the strengths are kept")
    check(l.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1) && l.contentsCenter == CGRect(x: 0, y: 0, width: 1, height: 1), "unit rects")
    check(l.contentsGravity.rawValue == "resize" && l.contentsFormat.rawValue == "RGBA8", "gravity and format")
    check(l.minificationFilter.rawValue == "linear" && l.magnificationFilter.rawValue == "linear", "linear filters")
    check(l.cornerCurve.rawValue == "circular" && l.maskedCorners.rawValue == 15, "all four corners, circular")
    check(l.edgeAntialiasingMask.rawValue == 15 && !l.allowsEdgeAntialiasing && l.allowsGroupOpacity, "antialiasing and group opacity")
    check(l.autoresizingMask.rawValue == 0 && !l.masksToBounds && !l.isOpaque && !l.shouldRasterize && l.rasterizationScale == 1, "flags off")
    check(l.name == nil && l.delegate == nil && l.actions == nil && l.style == nil && l.mask == nil, "no name, delegate, actions, style or mask")
    check(l.superlayer == nil && l.sublayers == nil, "no tree")
    check(l.needsLayout() && !l.needsDisplay(), "a new layer needs layout, not display")
    check(l.speed == 1 && l.beginTime == 0 && l.timeOffset == 0 && l.duration == .infinity && l.repeatCount == 0, "timing defaults")
    check(l.mask == nil && l.layoutManager == nil && !l.drawsAsynchronously && l.minificationFilterBias == 0, "more defaults")
}

private func runGeometryTests() {
    // Frame follows bounds, position, anchor and transform; the bounds' origin does not enter it.
    let l = CALayer()
    l.bounds = CGRect(x: 0, y: 0, width: 50, height: 20)
    l.position = CGPoint(x: 60, y: 40)
    check(l.frame == CGRect(x: 35, y: 30, width: 50, height: 20), "frame is the bounds around the position at the anchor")
    l.bounds = CGRect(x: 7, y: 9, width: 50, height: 20)
    check(l.frame == CGRect(x: 35, y: 30, width: 50, height: 20), "the bounds' origin does not move the frame")
    l.bounds = CGRect(x: 0, y: 0, width: 50, height: 20)
    l.setAffineTransform(CGAffineTransform(rotationAngle: .pi / 2))
    check(near(l.frame, CGRect(x: 50, y: 15, width: 20, height: 50)), "a quarter turn swaps the frame's sides")
    check(l.affineTransform() == CGAffineTransform(rotationAngle: .pi / 2), "the affine transform reads back")

    // Setting the frame sets the bounds' size and the position, through the property setters.
    l.transform = identity
    l.frame = CGRect(x: 10, y: 10, width: 30, height: 60)
    check(l.bounds == CGRect(x: 0, y: 0, width: 30, height: 60) && l.position == CGPoint(x: 25, y: 40), "frame sets size and position")
    l.anchorPoint = .zero
    check(l.position == CGPoint(x: 25, y: 40) && l.frame == CGRect(x: 25, y: 40, width: 30, height: 60), "moving the anchor leaves the position")
    l.transform = CATransform3DMakeScale(2, 2, 1)
    check(l.frame == CGRect(x: 25, y: 40, width: 60, height: 120), "scale widens the frame")
    l.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
    check(l.bounds.size == CGSize(width: 50, height: 50) && l.position == .zero, "frame under a scale sets the unscaled size")
    // The size and position a frame of (10, 10, 160, 130) gives under a transform; observed on Mac Catalyst 27.0.
    for (transform, size, position) in [
        (CGAffineTransform(rotationAngle: .pi / 6), CGSize(width: 203.564, height: 32.583), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(rotationAngle: -.pi / 6), CGSize(width: 73.564, height: 192.583), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(rotationAngle: .pi * 2 / 3), CGSize(width: 32.583, height: 203.564), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(rotationAngle: .pi / 2), CGSize(width: 130, height: 160), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(a: 1, b: 0.5, c: 0.25, d: 1, tx: 0, ty: 0), CGSize(width: 145.714, height: 57.143), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(a: 1, b: 1, c: 1, d: 1, tx: 5, ty: 3), CGSize(width: 290, height: 290), CGPoint(x: 85, y: 72)),
        (CGAffineTransform(scaleX: 0, y: 1), CGSize(width: 0, height: 130), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(scaleX: 1e-7, y: 1e-7), CGSize(width: 1_600_000_000, height: 1_300_000_000), CGPoint(x: 90, y: 75)),
        (CGAffineTransform(rotationAngle: .pi / 6).translatedBy(x: 20, y: 7), CGSize(width: 203.564, height: 32.583), CGPoint(x: 76.179, y: 58.938)),
    ] {
        let turned = CALayer()
        turned.frame = CGRect(x: 5, y: 6, width: 100, height: 60)
        turned.setAffineTransform(transform)
        turned.frame = CGRect(x: 10, y: 10, width: 160, height: 130)
        let found = turned.bounds.size
        check(abs(found.width - size.width) < 0.001 && abs(found.height - size.height) < 0.001 && abs(turned.position.x - position.x) < 0.001
              && abs(turned.position.y - position.y) < 0.001, "a frame under \(transform): \(found) at \(turned.position)")
    }
    #if os(macOS) || targetEnvironment(macCatalyst)
    // A turned layer without an autoresizing mask stays as it is when its superlayer changes size; observed on macOS 27.0.
    let outer = CALayer(), inner = CALayer()
    outer.frame = CGRect(x: 0, y: 0, width: 200, height: 200)
    inner.frame = CGRect(x: 50, y: 70, width: 100, height: 60)
    inner.setAffineTransform(CGAffineTransform(rotationAngle: .pi / 6))
    outer.addSublayer(inner)
    outer.bounds.size = CGSize(width: 241, height: 217)
    check(inner.bounds.size == CGSize(width: 100, height: 60) && inner.position == CGPoint(x: 100, y: 100), "a layer without a mask is not resized")
    #endif

    let watched = Watching()
    watched.frame = CGRect(x: 1, y: 1, width: 5, height: 5)
    check(watched.calls == ["position", "bounds"], "a frame change calls the position then the bounds setter")

    // The affine accessor is the identity for a transform that is not planar.
    l.transform = CATransform3DMakeTranslation(1, 2, 3)
    check(l.affineTransform() == .identity, "a transform with depth has no affine form")
    check(l.frame.minX == 1 && l.frame.minY == 2, "but the frame uses its planar part")
    l.setAffineTransform(CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6))
    check(l.transform.m21 == 3 && l.transform.m42 == 6 && l.transform.m33 == 1, "setAffineTransform sets the 3D form")

    // Plain values read back.
    l.zPosition = 4; l.cornerRadius = 3; l.borderWidth = 2; l.opacity = 0.5; l.isHidden = true; l.masksToBounds = true
    l.isOpaque = true; l.name = "n"; l.contentsScale = 2; l.shadowRadius = 9; l.maskedCorners = [.layerMinXMinYCorner]
    l.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
    check(l.zPosition == 4 && l.cornerRadius == 3 && l.borderWidth == 2 && l.opacity == 0.5 && l.isHidden && l.masksToBounds, "values read back")
    check(l.isOpaque && l.name == "n" && l.contentsScale == 2 && l.shadowRadius == 9 && l.maskedCorners.rawValue == 1, "more values read back")
    check(l.autoresizingMask.rawValue == 18, "autoresizing options combine")
    let red = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    l.backgroundColor = red
    check(l.backgroundColor == red, "colors read back")
    l.backgroundColor = nil
    check(l.backgroundColor == nil, "and can be cleared")
}

private func runTreeTests() {
    let root = CALayer(), a = CALayer(), b = CALayer(), c = CALayer(), d = CALayer()
    root.addSublayer(a)
    check(a.superlayer === root && root.sublayers?.count == 1, "addSublayer")
    root.addSublayer(b)
    root.insertSublayer(c, below: b)
    root.insertSublayer(d, above: b)
    check(root.sublayers! == [a, c, b, d], "below and above place by sibling")
    root.insertSublayer(a, at: 100)
    check(root.sublayers! == [c, b, d, a], "an index past the end puts the layer last, and an existing sublayer moves")
    root.insertSublayer(a, at: 0)
    check(root.sublayers! == [a, c, b, d], "index 0 puts it first")
    root.insertSublayer(b, above: nil)
    check(root.sublayers!.last === b, "above an absent sibling goes to the front")
    root.insertSublayer(b, below: nil)
    check(root.sublayers!.first === b, "below an absent sibling goes to the back")

    let e = CALayer()
    root.replaceSublayer(c, with: e)
    check(c.superlayer == nil && e.superlayer === root && root.sublayers!.contains { $0 === e } && !root.sublayers!.contains { $0 === c },
          "replaceSublayer swaps")

    // A layer has one superlayer: adding it elsewhere moves it.
    let other = CALayer()
    other.addSublayer(a)
    check(a.superlayer === other && !root.sublayers!.contains { $0 === a }, "adding to another layer moves the layer")
    root.addSublayer(root)
    check(root.sublayers!.contains { $0 === root } == false, "a layer cannot be its own sublayer")

    a.removeFromSuperlayer()
    check(a.superlayer == nil && other.sublayers == nil, "removeFromSuperlayer; a layer with no sublayers answers nil")
    a.removeFromSuperlayer()

    root.sublayers = [a, c]
    check(root.sublayers! == [a, c] && a.superlayer === root && c.superlayer === root, "setting sublayers adopts them")
    check(b.superlayer == nil && e.superlayer == nil, "and drops the old ones")
    root.sublayers = nil
    check(root.sublayers == nil && a.superlayer == nil, "setting nil clears")

    // A mask is not a sublayer; its superlayer is the layer it masks.
    let mask = CALayer()
    root.mask = mask
    check(mask.superlayer === root && root.mask === mask && root.sublayers == nil, "a mask's superlayer is the masked layer")
    root.mask = nil
    check(mask.superlayer == nil, "and is released when removed")

    // Deallocated superlayers do not leave dangling references.
    var parent: CALayer? = CALayer()
    let child = CALayer()
    parent!.addSublayer(child)
    parent = nil
    check(child.superlayer == nil, "the superlayer is not retained by its sublayers")
}

private func runCoordinateTests() {
    let root = CALayer()
    root.bounds = CGRect(x: 0, y: 0, width: 200, height: 100)
    root.position = CGPoint(x: 100, y: 50)
    let a = CALayer()
    a.bounds = CGRect(x: 0, y: 0, width: 50, height: 20)
    a.position = CGPoint(x: 60, y: 40)
    root.addSublayer(a)
    check(a.convert(CGPoint(x: 5, y: 5), to: root) == CGPoint(x: 40, y: 35), "to a superlayer")
    check(root.convert(CGPoint(x: 0, y: 0), from: a) == CGPoint(x: 35, y: 30), "from a sublayer")
    check(root.convert(CGPoint(x: 40, y: 35), to: a) == CGPoint(x: 5, y: 5), "and back")
    check(a.convert(CGRect(x: 0, y: 0, width: 10, height: 10), to: root) == CGRect(x: 35, y: 30, width: 10, height: 10), "rectangles convert")
    check(root.convert(CGRect(x: 35, y: 30, width: 10, height: 10), from: a) == CGRect(x: 70, y: 60, width: 10, height: 10), "rectangles convert from")

    // The sublayer transform acts about the layer's anchor point.
    root.sublayerTransform = CATransform3DMakeScale(2, 2, 1)
    check(a.convert(CGPoint.zero, to: root) == CGPoint(x: -30, y: 10), "sublayerTransform about the center")
    root.anchorPoint = .zero
    check(a.convert(CGPoint.zero, to: root) == CGPoint(x: 70, y: 60), "sublayerTransform about the moved anchor")
    root.sublayerTransform = identity
    root.anchorPoint = CGPoint(x: 0.5, y: 0.5)

    // nil is the space above the topmost layer, whose own transform counts.
    let top = CALayer()
    top.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    top.position = CGPoint(x: 300, y: 300)
    let inner = CALayer()
    inner.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
    inner.position = CGPoint(x: 20, y: 20)
    top.addSublayer(inner)
    check(inner.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 266, y: 266), "to nil includes the top layer's position")
    check(inner.convert(CGPoint(x: 1, y: 1), to: top) == CGPoint(x: 16, y: 16), "to the top layer does not")
    check(top.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 251, y: 251), "the top layer itself, to nil")
    check(inner.convert(CGPoint(x: 1, y: 1), from: nil) == CGPoint(x: -264, y: -264), "from nil")
    check(top.convert(CGRect(x: 1, y: 1, width: 2, height: 2), to: nil) == CGRect(x: 251, y: 251, width: 2, height: 2), "rectangles to nil")

    // Flipped geometry reflects the layer's own coordinates in its bounds.
    top.isGeometryFlipped = true
    check(top.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 251, y: 349), "a flipped layer reflects its points")
    check(inner.convert(CGPoint(x: 1, y: 1), to: top) == CGPoint(x: 16, y: 16), "points in a sublayer converted to the flipped layer itself are unchanged")
    check(inner.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 266, y: 334), "and reflected on the way out")
    inner.isGeometryFlipped = true
    check(inner.convert(CGPoint(x: 1, y: 1), to: top) == CGPoint(x: 16, y: 24), "a flipped sublayer reflects within its own bounds")
    top.isGeometryFlipped = false
    inner.isGeometryFlipped = false

    // QUIRK: a layer whose horizontal axis is flipped mirrors its own coordinates in its bounds; read on Mac Catalyst 27.0.
    top.setValue(true, forKey: "flipsHorizontalAxis")
    check(top.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 349, y: 251), "a layer flipped across reflects its points: \(top.convert(CGPoint(x: 1, y: 1), to: nil))")
    check(inner.convert(CGPoint(x: 1, y: 1), to: top) == CGPoint(x: 16, y: 16), "a sublayer's points convert to it unchanged: \(inner.convert(CGPoint(x: 1, y: 1), to: top))")
    check(inner.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 334, y: 266), "and are reflected on the way out: \(inner.convert(CGPoint(x: 1, y: 1), to: nil))")
    inner.setValue(true, forKey: "flipsHorizontalAxis")
    check(inner.convert(CGPoint(x: 1, y: 1), to: top) == CGPoint(x: 24, y: 16), "a sublayer flipped too reflects within its own bounds")
    check(inner.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 326, y: 266), "and reads as ever in a mirrored place")
    check(top.hitTest(CGPoint(x: 328, y: 268)) === inner && top.hitTest(CGPoint(x: 268, y: 268)) !== inner, "where it is hit")
    inner.setValue(false, forKey: "flipsHorizontalAxis")
    top.setValue(false, forKey: "flipsHorizontalAxis")
    check(inner.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 266, y: 266), "and is put back")

    // Transforms of the top layer apply to its own space.
    top.transform = CATransform3DMakeScale(2, 2, 1)
    check(top.convert(CGPoint(x: 1, y: 1), to: nil) == CGPoint(x: 202, y: 202), "a scaled top layer")
    let unrelated = CALayer()
    unrelated.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    check(top.convert(CGPoint(x: 1, y: 1), to: unrelated) == CGPoint(x: 252, y: 252), "layers of different trees convert through nil")
    check(unrelated.convert(CGPoint(x: 1, y: 1), from: top) == CGPoint(x: 252, y: 252), "and from")
}

private func runHitTestTests() {
    // hitTest takes a point in the superlayer's coordinates.
    let root = layer(0, 0, 100, 100)
    let p = layer(10, 10, 40, 40)
    let c = layer(30, 30, 40, 40)
    root.addSublayer(p)
    p.addSublayer(c)
    check(root.hitTest(CGPoint(x: 45, y: 45)) === c, "the deepest layer wins")
    check(root.hitTest(CGPoint(x: 20, y: 20)) === p, "a parent where no child is")
    check(root.hitTest(CGPoint(x: 90, y: 90)) === root, "the layer itself")
    check(root.hitTest(CGPoint(x: 100, y: 100)) == nil && root.hitTest(CGPoint(x: -1, y: 0)) == nil, "the maximum edges are outside, and so is everything else")
    check(root.hitTest(CGPoint(x: 0, y: 0)) === root, "the minimum edge is inside")
    check(root.hitTest(CGPoint(x: 60, y: 60)) === c, "a sublayer outside its parent's bounds can be hit")
    p.masksToBounds = true
    check(root.hitTest(CGPoint(x: 60, y: 60)) === root, "unless the parent clips")
    p.masksToBounds = false
    check(p.hitTest(CGPoint(x: 20, y: 20)) === p && p.hitTest(CGPoint(x: 5, y: 5)) == nil, "a non-root layer takes its superlayer's coordinates")
    check(root.contains(CGPoint(x: 99, y: 99)) && !root.contains(CGPoint(x: 100, y: 100)) && root.contains(.zero), "containsPoint")

    p.isHidden = true
    check(root.hitTest(CGPoint(x: 45, y: 45)) === root, "a hidden layer and its sublayers are skipped")
    p.isHidden = false
    p.opacity = 0
    check(root.hitTest(CGPoint(x: 20, y: 20)) === root, "a transparent layer is skipped")
    p.opacity = 1

    // Order: zPosition, then the later sublayer.
    let top = layer(0, 0, 100, 100)
    let a = layer(0, 0, 50, 50), b = layer(0, 0, 50, 50)
    top.addSublayer(a)
    top.addSublayer(b)
    check(top.hitTest(CGPoint(x: 5, y: 5)) === b, "the later sublayer is in front")
    a.zPosition = 1
    check(top.hitTest(CGPoint(x: 5, y: 5)) === a, "a higher zPosition is in front")
    b.zPosition = 1
    check(top.hitTest(CGPoint(x: 5, y: 5)) === b, "equal zPositions fall back to order")
    b.zPosition = 0
    a.zPosition = 0

    // Transforms.
    b.transform = CATransform3DMakeScale(0.5, 0.5, 1)
    check(near(b.frame, CGRect(x: 0, y: 0, width: 25, height: 25)), "a scaled layer's frame")
    check(top.hitTest(CGPoint(x: 10, y: 10)) === b && top.hitTest(CGPoint(x: 40, y: 40)) === a, "hit testing follows the transform")
    b.transform = identity

    // Sublayer transform.
    let host = layer(0, 0, 100, 100)
    let inside = layer(10, 10, 10, 10)
    host.addSublayer(inside)
    host.sublayerTransform = CATransform3DMakeTranslation(50, 0, 0)
    check(host.hitTest(CGPoint(x: 65, y: 15)) === inside && host.hitTest(CGPoint(x: 15, y: 15)) === host, "the sublayer transform moves sublayers for hit testing")
}

private func runActionTests() {
    let recorder = Recorder()
    let l = CALayer()
    l.delegate = recorder
    l.opacity = 0.5
    l.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
    l.position = CGPoint(x: 1, y: 1)
    l.name = "n"
    check(recorder.asked == ["opacity", "bounds", "position", "name"], "a change asks the delegate for the key, in order: \(recorder.asked)")

    recorder.asked = []
    l.opacity = 0.5
    l.frame = l.frame
    check(recorder.asked.isEmpty, "setting an equal value asks nothing")
    l.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
    check(recorder.asked == ["position", "bounds"], "a frame change asks for position and bounds")

    // Asked before the change, run after it.
    recorder.asked = []
    recorder.answer = 1
    l.opacity = 0.2
    check(recorder.ran == ["opacity"], "an action the delegate returns is run")
    check(recorder.opacityWhenAsked == 0.5 && recorder.opacityWhenRun == 0.2, "asked before the change, run after it")

    // The transaction's switch turns actions off.
    recorder.asked = []
    recorder.ran = []
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    l.opacity = 0.9
    CATransaction.commit()
    check(recorder.asked.isEmpty && recorder.ran.isEmpty && l.opacity == 0.9, "disableActions skips the actions, not the change")

    // Searching: delegate, actions, style, class default; NSNull ends it with nothing.
    recorder.answer = 0
    check(l.action(forKey: "foo") == nil, "nothing found")
    let other = Recorder()
    l.actions = ["foo": NSNull(), "bar": other]
    check(l.action(forKey: "foo") == nil, "NSNull means none")
    check(l.action(forKey: "bar") === other, "the layer's actions are searched")
    l.style = ["actions": ["baz": other], "color": 1]
    check(l.action(forKey: "baz") === other, "the style's actions are searched last")
    check(l.action(forKey: "unknown") == nil, "no default action")
    recorder.answer = 1
    check(l.action(forKey: "bar") === recorder, "the delegate comes first")
    recorder.answer = 2
    check(l.action(forKey: "bar") == nil, "a delegate's NSNull ends the search")
    recorder.answer = 0
    check(l.action(forKey: "bar") === other, "a delegate's nil lets it go on")
    NSNull().run(forKey: "x", object: l, arguments: nil)

    // Several changes ask on their own keys.
    recorder.asked = []
    l.backgroundColor = CGColor(gray: 1, alpha: 1)
    l.isHidden = true
    l.masksToBounds = true
    l.contents = "x"
    l.cornerRadius = 2
    l.isGeometryFlipped = true
    l.shadowOpacity = 1
    check(recorder.asked == ["backgroundColor", "hidden", "masksToBounds", "contents", "cornerRadius", "geometryFlipped", "shadowOpacity"],
          "property keys: \(recorder.asked)")
    recorder.asked = []
    l.transform = CATransform3DMakeScale(2, 2, 1)
    l.setAffineTransform(.identity)
    l.anchorPoint = .zero
    check(recorder.asked == ["transform", "transform", "anchorPoint"], "transform keys: \(recorder.asked)")

    // The tree asks for "sublayers"; masks for "mask".
    recorder.asked = []
    let child = CALayer()
    l.addSublayer(child)
    child.removeFromSuperlayer()
    l.mask = CALayer()
    l.mask = nil
    check(recorder.asked == ["sublayers", "sublayers", "mask", "mask"], "tree keys: \(recorder.asked)")

    // The delegate is not retained.
    var short: Recorder? = Recorder()
    let weakHolder = CALayer()
    weakHolder.delegate = short
    short = nil
    check(weakHolder.delegate == nil, "the delegate is not retained")
}

private func runKeyValueTests() {
    let l = CALayer()
    l.setValue(5, forKey: "custom")
    check(l.value(forKey: "custom") as? Int == 5, "a key the layer does not define is stored")
    check(l.value(forKey: "nothing") == nil, "and an unknown key reads nil, with no exception")
    l.setValue(nil, forKey: "custom")
    check(l.value(forKey: "custom") == nil, "storing nil removes it")

    l.setValue(NSNumber(value: Float(0.25)), forKey: "opacity")
    check(l.opacity == 0.25, "setValue:forKey: reaches the property")
    l.setValue(NSValue(point: CGPoint(x: 7, y: 8)), forKey: "position")
    check(l.position == CGPoint(x: 7, y: 8), "and a point")
    check((l.value(forKey: "opacity") as? NSNumber)?.floatValue == 0.25, "valueForKey: reads it")
    check((l.value(forKeyPath: "bounds.size") as? NSValue)?.sizeValue == .zero, "key paths reach into structures")
    check((l.value(forKeyPath: "position.x") as? NSNumber)?.doubleValue == 7 && (l.value(forKeyPath: "bounds.size.width") as? NSNumber)?.doubleValue == 0,
          "numbers inside structures")
    l.setValue(NSNumber(value: 11.0), forKeyPath: "position.y")
    l.setValue(NSNumber(value: 30.0), forKeyPath: "bounds.size.height")
    check(l.position == CGPoint(x: 7, y: 11) && l.bounds.height == 30, "and can be set alone")
    l.setValue(true, forKey: "hidden")
    check(l.isHidden, "booleans go through their getter and setter names")

    let recorder = Recorder()
    l.delegate = recorder
    l.setValue(NSNumber(value: Float(0.9)), forKey: "opacity")
    check(recorder.asked == ["opacity"], "setValue:forKey: asks for the action too")

    check((CALayer.defaultValue(forKey: "opacity") as? NSNumber)?.floatValue == 1, "default opacity")
    check((CALayer.defaultValue(forKey: "shadowRadius") as? NSNumber)?.doubleValue == 3, "default shadow radius")
    check((CALayer.defaultValue(forKey: "anchorPoint") as? NSValue)?.pointValue == CGPoint(x: 0.5, y: 0.5), "default anchor point")
    check(CALayer.defaultValue(forKey: "bounds") == nil && CALayer.defaultValue(forKey: "name") == nil, "no default for the others")
    check(!CALayer.needsDisplay(forKey: "bounds") && CALayer.defaultAction(forKey: "bounds") == nil, "class hooks have no effect by default")
}

private final class NeedsDisplayOnName: CALayer {
    override class func needsDisplay(forKey key: String) -> Bool { key == "name" }
}

private func runDisplayAndLayoutTests() {
    // Layout.
    let root = CALayer(), child = CALayer()
    root.addSublayer(child)
    let recorder = Recorder()
    root.delegate = recorder
    root.layoutIfNeeded()
    check(recorder.laidOut == 1 && !root.needsLayout(), "layoutIfNeeded asks the delegate once and clears the mark")
    root.layoutIfNeeded()
    check(recorder.laidOut == 1, "and does nothing when not marked")
    root.setNeedsLayout()
    check(root.needsLayout(), "setNeedsLayout")
    root.layoutIfNeeded()
    check(recorder.laidOut == 2 && !child.needsLayout(), "sublayers are laid out too")
    root.bounds = CGRect(x: 0, y: 0, width: 5, height: 5)
    check(root.needsLayout(), "changing the bounds marks the layer")
    root.layoutIfNeeded()
    root.addSublayer(CALayer())
    check(root.needsLayout(), "adding a sublayer marks the layer")

    final class Manager: NSObject, CALayoutManager {
        var laidOut = 0
        func layoutSublayers(of layer: CALayer) { laidOut += 1 }
        func preferredSize(of layer: CALayer) -> CGSize { CGSize(width: 3, height: 4) }
    }
    let managed = CALayer()
    let manager = Manager()
    managed.layoutManager = manager
    managed.layoutIfNeeded()
    check(manager.laidOut == 1, "without a delegate method, the layout manager lays out")
    check(managed.preferredFrameSize() == CGSize(width: 3, height: 4) && CALayer().preferredFrameSize() == .zero, "preferred size")

    // Display.
    let l = CALayer()
    l.bounds = CGRect(x: 0, y: 0, width: 8, height: 6)
    let drawer = Recorder()
    l.delegate = drawer
    check(!l.needsDisplay(), "starts clean")
    l.setNeedsDisplay()
    check(l.needsDisplay(), "setNeedsDisplay")
    l.setNeedsDisplay(CGRect(x: 0, y: 0, width: 1, height: 1))
    l.displayIfNeeded()
    check(!l.needsDisplay() && drawer.drawn == 1 && drawer.willDraw == 1, "displayIfNeeded draws through the delegate")
    let drawn = image(in: l.contents)
    check(drawn != nil && drawn!.width == 8 && drawn!.height == 6, "the drawing becomes the contents, sized to the bounds")
    l.displayIfNeeded()
    check(drawer.drawn == 1, "nothing is drawn when not marked")
    l.contentsScale = 2
    l.display()
    check(image(in: l.contents)?.width == 16, "the image has the layer's contents scale")

    let own = Displayer()
    let provided = CALayer()
    provided.bounds = CGRect(x: 0, y: 0, width: 4, height: 4)
    provided.delegate = own
    provided.display()
    check(own.displayed == 1 && provided.contents as? String == "picture", "displayLayer: supplies the contents")

    let drawing = SelfDrawing()
    drawing.bounds = CGRect(x: 0, y: 0, width: 4, height: 4)
    drawing.display()
    check(drawing.drawn == 1 && image(in: drawing.contents) != nil, "a subclass that draws is drawn")
    let plain = CALayer()
    plain.bounds = CGRect(x: 0, y: 0, width: 4, height: 4)
    plain.contents = "keep"
    plain.display()
    check(plain.contents as? String == "keep", "a layer that does not draw keeps its contents")
    let empty = CALayer()
    empty.delegate = drawer
    empty.display()
    check(empty.contents == nil, "an empty layer has nothing to draw")

    let marked = NeedsDisplayOnName()
    marked.name = "x"
    check(marked.needsDisplay(), "a key that needs display marks the layer")
    let resizing = CALayer()
    resizing.needsDisplayOnBoundsChange = true
    resizing.bounds = CGRect(x: 0, y: 0, width: 3, height: 3)
    check(resizing.needsDisplay(), "needsDisplayOnBoundsChange")
}

private func runTimeTests() {
    let t = CALayer()
    t.speed = 2
    t.timeOffset = 1
    t.beginTime = 0.5
    check(t.convertTime(10, from: nil) == 20, "root to local: (10 - begin) * speed + offset")
    check(t.convertTime(10, to: nil) == 5, "local to root")
    let child = CALayer()
    t.addSublayer(child)
    child.speed = 3
    check(child.convertTime(10, from: nil) == 60, "times combine down the tree")
    check(near(CGFloat(child.convertTime(4, to: nil)), 2.0 / 3.0), "and up it")
    check(near(CGFloat(child.convertTime(4, to: t)), 4.0 / 3.0), "to a layer on the way")
    let plain = CALayer()
    check(plain.convertTime(7, to: nil) == 7 && plain.convertTime(7, from: nil) == 7, "a layer with default timing keeps times")
}

private func runPresentationTests() {
    let l = CALayer()
    l.bounds = CGRect(x: 0, y: 0, width: 3, height: 3)
    l.opacity = 0.4
    l.name = "model"
    let shown = l.presentation()
    check(shown != nil && shown !== l, "the presentation layer is another layer")
    check(shown?.bounds == l.bounds && shown?.opacity == 0.4 && shown?.name == "model", "with the model's values")
    check(shown?.model() === l && l.model() === l, "modelLayer leads back")
    check(shown?.superlayer == nil && shown?.sublayers == nil, "and is not in the tree")
    check(type(of: SelfDrawing().presentation()!) == SelfDrawing.self, "a subclass presents as itself")
}
