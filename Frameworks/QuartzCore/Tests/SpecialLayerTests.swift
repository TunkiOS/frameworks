import CoreGraphics
import Foundation
import ObjectiveC
import QuartzCore

// The layer subclasses as the documentation describes them. Defaults,
// the scroll rules and the name spellings were read off the system's own
// layers through their public API.

private func clearAsked(_ recorder: Recorder) { recorder.asked = [] }

func runSpecialLayerTests() {
    for cls in [CAShapeLayer.self, CATextLayer.self, CAGradientLayer.self, CAScrollLayer.self, CATiledLayer.self,
                CAReplicatorLayer.self, CATransformLayer.self, CAEmitterLayer.self] as [AnyClass] {
        let image = class_getImageName(cls).map { String(cString: $0) } ?? ""
        check(!image.hasPrefix("/System/"), "\(cls) comes from the framework under test, not the system's: \(image)")
        check(class_getSuperclass(cls) == CALayer.self || cls == CATransformLayer.self, "\(cls) is a CALayer subclass")
    }
    check(class_getImageName(CAEmitterCell.self).map { !String(cString: $0).hasPrefix("/System/") } ?? false, "CAEmitterCell is ours")
    runShapeTests()
    runTextTests()
    runGradientTests()
    runScrollTests()
    runTiledTests()
    runReplicatorTests()
    runTransformLayerTests()
    runEmitterTests()
}

private func runShapeTests() {
    let shape = CAShapeLayer()
    check(shape.path == nil && shape.strokeColor == nil && shape.lineDashPattern == nil, "no path, stroke or dashes at first")
    check(shape.fillColor?.components == [0, 0, 0, 1], "the fill starts opaque black")
    check(shape.lineWidth == 1 && shape.miterLimit == 10 && shape.strokeStart == 0 && shape.strokeEnd == 1 && shape.lineDashPhase == 0,
          "numeric defaults")
    check(shape.lineCap.rawValue == "butt" && shape.lineJoin.rawValue == "miter" && shape.fillRule.rawValue == "non-zero", "name defaults")
    check(shape.value(forKey: "lineWidth") as? Double == 1 && shape.value(forKey: "strokeEnd") as? Double == 1, "keyed access reads the properties")
    check(CAShapeLayer.defaultValue(forKey: "lineWidth") as? Double == 1 && CAShapeLayer.defaultValue(forKey: "miterLimit") as? Double == 10
          && CAShapeLayer.defaultValue(forKey: "lineCap") as? String == "butt" && CAShapeLayer.defaultValue(forKey: "fillRule") as? String == "non-zero",
          "class defaults")
    check(CAShapeLayer.defaultValue(forKey: "opacity") as? Float == 1, "the layer's own defaults still answer")
    check(CAShapeLayer.defaultValue(forKey: "strokeColor") == nil, "no default for a stroke color")
    check(!CAShapeLayer.needsDisplay(forKey: "path") && !CAShapeLayer.needsDisplay(forKey: "lineWidth"), "a shape's properties do not ask for display")

    let path = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
    shape.path = path
    shape.strokeColor = CGColor(gray: 1, alpha: 1)
    shape.fillColor = nil
    shape.lineWidth = 4; shape.miterLimit = 2; shape.strokeStart = 0.25; shape.strokeEnd = 0.75; shape.lineDashPhase = 3
    shape.lineCap = CAShapeLayerLineCap(rawValue: "round")
    shape.lineJoin = CAShapeLayerLineJoin(rawValue: "bevel")
    shape.fillRule = CAShapeLayerFillRule(rawValue: "even-odd")
    shape.lineDashPattern = [3, 4]
    check(shape.path == path && shape.strokeColor != nil && shape.fillColor == nil, "path and colors read back")
    check(shape.lineWidth == 4 && shape.miterLimit == 2 && shape.strokeStart == 0.25 && shape.strokeEnd == 0.75 && shape.lineDashPhase == 3, "numbers read back")
    check(shape.lineCap.rawValue == "round" && shape.lineJoin.rawValue == "bevel" && shape.fillRule.rawValue == "even-odd", "names read back")
    check(shape.lineDashPattern == [3, 4], "dash pattern reads back")
    shape.lineDashPattern = []
    check(shape.lineDashPattern == [], "an empty dash pattern is kept as empty")
    shape.setValue(7, forKey: "lineWidth")
    check(shape.lineWidth == 7, "keyed writes reach the property")

    // Changes ask for an action first, once, and an equal value asks nothing.
    let watcher = Recorder()
    let watched = CAShapeLayer()
    watched.delegate = watcher
    watched.lineWidth = 2; watched.lineWidth = 2
    watched.strokeEnd = 0.5
    watched.fillColor = nil; watched.fillColor = CGColor(gray: 1, alpha: 1)
    watched.lineCap = CAShapeLayerLineCap(rawValue: "round")
    watched.lineDashPattern = [1, 2]; watched.lineDashPattern = [1, 2]
    watched.path = path
    check(watcher.asked == ["lineWidth", "strokeEnd", "fillColor", "fillColor", "lineCap", "lineDashPattern", "path"],
          "each change asks for its action once: \(watcher.asked)")
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    clearAsked(watcher)
    watched.lineWidth = 9
    CATransaction.commit()
    check(watcher.asked.isEmpty && watched.lineWidth == 9, "disabled actions ask nothing but the value still changes")

    // A presentation layer carries the shape's values.
    shape.fillColor = CGColor(gray: 0.5, alpha: 1)
    if let shown = shape.presentation() {
        check(type(of: shown) == CAShapeLayer.self, "a shape layer presents as a shape layer")
        check(shown.lineWidth == 7 && shown.lineCap.rawValue == "round" && shown.path == path && shown.lineDashPattern == [] && shown.strokeEnd == 0.75,
              "the presentation layer has the shape's values")
        check(shown.fillColor?.components == [0.5, 1], "including colors")
    } else {
        check(false, "a shape layer has a presentation layer")
    }
}

private func runTextTests() {
    let text = CATextLayer()
    check(text.string == nil && text.fontSize == 36 && !text.isWrapped && !text.allowsFontSubpixelQuantization, "text defaults")
    check(text.foregroundColor?.components == [1, 1, 1, 1], "the text starts white")
    check(text.alignmentMode.rawValue == "natural" && text.truncationMode.rawValue == "none", "name defaults")
    check(text.font != nil, "a font is reported before one is set")
    check(CATextLayer.defaultValue(forKey: "fontSize") as? Double == 36 && CATextLayer.defaultValue(forKey: "alignmentMode") as? String == "natural",
          "class defaults")

    for key in ["string", "font", "fontSize", "foregroundColor", "alignmentMode", "truncationMode", "wrapped", "allowsFontSubpixelQuantization"] {
        check(CATextLayer.needsDisplay(forKey: key), "\(key) asks for display")
    }
    check(!CATextLayer.needsDisplay(forKey: "bounds") && !CATextLayer.needsDisplay(forKey: "contents"), "the layer's own keys still do not")

    check(!text.needsDisplay(), "a new text layer has nothing to display yet")
    text.string = "hello"
    check(text.needsDisplay(), "setting the string marks the layer for display")
    check(text.string as? String == "hello", "the string reads back")
    let attributed = NSAttributedString(string: "styled")
    text.string = attributed
    check((text.string as? NSAttributedString)?.string == "styled", "an attributed string is kept as it is")

    let mutable = NSMutableString(string: "abc")
    text.string = mutable
    mutable.append("d")
    check(text.string as? String == "abc", "the string is copied when set")

    text.font = "Courier" as CFString
    check((text.font as? String) == "Courier", "a font given by name reads back")
    text.font = nil
    check(text.font == nil, "a font set to nil is nil, not the default again")

    text.fontSize = 12; text.isWrapped = true; text.allowsFontSubpixelQuantization = true
    text.alignmentMode = CATextLayerAlignmentMode(rawValue: "center")
    text.truncationMode = CATextLayerTruncationMode(rawValue: "middle")
    text.foregroundColor = CGColor(gray: 0, alpha: 1)
    check(text.fontSize == 12 && text.isWrapped && text.allowsFontSubpixelQuantization, "numbers and flags read back")
    check(text.alignmentMode.rawValue == "center" && text.truncationMode.rawValue == "middle" && text.foregroundColor?.components == [0, 1], "names and color read back")
    check(text.value(forKey: "wrapped") as? Bool == true && text.value(forKey: "fontSize") as? Double == 12, "keyed access reaches the properties")

    let watcher = Recorder()
    let watched = CATextLayer()
    watched.delegate = watcher
    watched.string = "a"; watched.fontSize = 10; watched.isWrapped = true
    watched.alignmentMode = CATextLayerAlignmentMode(rawValue: "center"); watched.foregroundColor = nil
    watched.fontSize = 10
    check(watcher.asked == ["string", "fontSize", "wrapped", "alignmentMode", "foregroundColor"], "each change asks once: \(watcher.asked)")

    if let shown = text.presentation() {
        check(type(of: shown) == CATextLayer.self && shown.fontSize == 12 && shown.isWrapped && shown.font == nil, "the presentation layer has the text's values")
    } else {
        check(false, "a text layer has a presentation layer")
    }
}

private func runGradientTests() {
    let gradient = CAGradientLayer()
    check(gradient.colors == nil && gradient.locations == nil, "no stops at first")
    check(gradient.startPoint == CGPoint(x: 0.5, y: 0) && gradient.endPoint == CGPoint(x: 0.5, y: 1), "the gradient runs from top to bottom")
    check(gradient.type.rawValue == "axial", "axial at first")
    check(CAGradientLayer.defaultValue(forKey: "type") as? String == "axial", "class default for the type")
    let start = CAGradientLayer.defaultValue(forKey: "startPoint") as? NSValue
    check(start?.pointValue == CGPoint(x: 0.5, y: 0), "class default for the start point")

    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), blue = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    gradient.colors = [red, blue]
    gradient.locations = [0, 0.7]
    gradient.startPoint = .zero
    gradient.endPoint = CGPoint(x: 1, y: 1)
    gradient.type = CAGradientLayerType(rawValue: "conic")
    check((gradient.colors?.count ?? 0) == 2 && (gradient.colors?[1] as! CGColor) == blue, "colors read back in order")
    check(gradient.locations == [0, 0.7], "locations read back")
    check(gradient.startPoint == .zero && gradient.endPoint == CGPoint(x: 1, y: 1) && gradient.type.rawValue == "conic", "points and type read back")
    gradient.colors = [1, "mixed"]
    check(gradient.colors?.count == 2, "the list is kept as given, whatever it holds")

    let watcher = Recorder()
    let watched = CAGradientLayer()
    watched.delegate = watcher
    watched.colors = [red]; watched.colors = [red]
    watched.locations = [0]; watched.startPoint = .zero; watched.type = CAGradientLayerType(rawValue: "radial")
    check(watcher.asked == ["colors", "locations", "startPoint", "type"], "changes ask once, equal ones not at all: \(watcher.asked)")

    if let shown = gradient.presentation() {
        check(type(of: shown) == CAGradientLayer.self && shown.type.rawValue == "conic" && shown.locations == [0, 0.7], "presentation has the values")
    } else {
        check(false, "a gradient layer has a presentation layer")
    }
}

private func scrolling(_ x: CGFloat = 0, _ y: CGFloat = 0, _ w: CGFloat = 100, _ h: CGFloat = 100) -> CAScrollLayer {
    let scroll = CAScrollLayer()
    scroll.anchorPoint = .zero
    scroll.bounds = CGRect(x: x, y: y, width: w, height: h)
    return scroll
}

private func runScrollTests() {
    let scroll = scrolling()
    check(scroll.scrollMode.rawValue == "both" && scroll.masksToBounds, "a scroll layer scrolls both ways and clips")
    check(CAScrollLayer.defaultValue(forKey: "scrollMode") as? String == "both", "class default for the mode")

    scroll.scroll(to: CGPoint(x: 30, y: 40))
    check(scroll.bounds == CGRect(x: 30, y: 40, width: 100, height: 100), "scrollToPoint moves the bounds' origin")
    scroll.scroll(to: CGPoint(x: -50, y: -50))
    check(scroll.bounds.origin == CGPoint(x: -50, y: -50), "nothing limits the origin")

    // scrollToRect: least movement.
    scroll.bounds = CGRect(x: 30, y: 40, width: 100, height: 100)
    scroll.scroll(to: CGRect(x: 50, y: 50, width: 10, height: 10))
    check(scroll.bounds.origin == CGPoint(x: 30, y: 40), "a rectangle already in view moves nothing")
    scroll.scroll(to: CGRect(x: 200, y: 200, width: 10, height: 10))
    check(scroll.bounds.origin == CGPoint(x: 110, y: 110), "a rectangle past the far edge scrolls to put its far edge at the view's")
    scroll.scroll(to: CGRect(x: 0, y: 0, width: 10, height: 10))
    check(scroll.bounds.origin == .zero, "a rectangle before the near edge scrolls to put its near edge there")
    scroll.scroll(to: CGRect(x: 120, y: 120, width: 300, height: 300))
    check(scroll.bounds.origin == CGPoint(x: 120, y: 120), "a rectangle larger than the view lines up by its near edge")
    scroll.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    scroll.scroll(to: CGRect(x: 95, y: 95, width: 20, height: 20))
    check(scroll.bounds.origin == CGPoint(x: 15, y: 15), "a rectangle partly in view scrolls just enough")
    scroll.bounds = CGRect(x: 50, y: 50, width: 100, height: 100)
    scroll.scroll(to: CGRect(x: 40, y: 40, width: 200, height: 20))
    check(scroll.bounds.origin == CGPoint(x: 40, y: 40), "a wide rectangle starting before the view lines up at its near edge")

    // The mode limits the axes.
    scroll.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    scroll.scrollMode = CAScrollLayerScrollMode(rawValue: "horizontally")
    scroll.scroll(to: CGPoint(x: 5, y: 6))
    check(scroll.bounds.origin == CGPoint(x: 5, y: 0), "horizontal scrolling leaves y alone")
    scroll.scrollMode = CAScrollLayerScrollMode(rawValue: "vertically")
    scroll.scroll(to: CGPoint(x: 9, y: 10))
    check(scroll.bounds.origin == CGPoint(x: 5, y: 10), "vertical scrolling leaves x alone")
    scroll.bounds = CGRect(x: 0, y: 0, width: 100, height: 100)
    scroll.scroll(to: CGRect(x: 500, y: 500, width: 10, height: 10))
    check(scroll.bounds.origin == CGPoint(x: 0, y: 410), "scrolling to a rectangle follows the mode too")
    scroll.scrollMode = CAScrollLayerScrollMode(rawValue: "none")
    scroll.scroll(to: CGPoint(x: 1, y: 1))
    check(scroll.bounds.origin == CGPoint(x: 0, y: 410), "no scrolling moves nothing")

    // Changes ask for actions: the bounds when they move, the mode when it changes.
    let watcher = Recorder()
    let watched = scrolling()
    watched.delegate = watcher
    watched.scroll(to: CGPoint(x: 1, y: 1))
    watched.scroll(to: CGPoint(x: 1, y: 1))
    watched.scrollMode = CAScrollLayerScrollMode(rawValue: "vertically")
    check(watcher.asked == ["bounds", "scrollMode"], "scrolling asks for the bounds action once: \(watcher.asked)")

    // From a layer inside a scroll layer.
    let host = CAScrollLayer()
    host.anchorPoint = .zero
    host.bounds = CGRect(x: 50, y: 50, width: 100, height: 80)
    let inner = CALayer()
    inner.anchorPoint = .zero
    inner.bounds = CGRect(x: 0, y: 0, width: 30, height: 30)
    inner.position = CGPoint(x: 60, y: 70)
    host.addSublayer(inner)
    check(CALayer().visibleRect == .zero && CALayer().visibleRect == CALayer().bounds, "with no scroll layer the whole layer shows")
    check(host.visibleRect == host.bounds, "a scroll layer shows its own bounds")
    check(inner.visibleRect == CGRect(x: 0, y: 0, width: 30, height: 30), "a layer within the view is fully visible")
    inner.scroll(CGPoint(x: 1, y: 2))
    check(host.bounds.origin == CGPoint(x: 61, y: 72), "scrollPoint puts the point, converted, at the scroll layer's origin")
    host.bounds = CGRect(x: 0, y: 0, width: 100, height: 80)
    inner.scrollRectToVisible(CGRect(x: 100, y: 0, width: 10, height: 10))
    check(host.bounds.origin == CGPoint(x: 70, y: 0), "scrollRectToVisible converts the rectangle and scrolls the least")
    check(inner.visibleRect == CGRect(x: 10, y: 0, width: 20, height: 10), "the visible part is clipped by the scroll layer's view")
    host.scroll(CGPoint(x: 4, y: 5))
    check(host.bounds.origin == CGPoint(x: 4, y: 5), "a scroll layer scrolls itself")

    host.bounds = CGRect(x: 500, y: 500, width: 10, height: 10)
    check(inner.visibleRect.isNull, "a layer wholly out of view has a null visible rectangle")

    // Only the nearest scroll layer scrolls and clips.
    let outer = scrolling(0, 0, 50, 50)
    let middle = scrolling(0, 0, 100, 100)
    middle.position = CGPoint(x: 20, y: 20)
    outer.addSublayer(middle)
    let leaf = CALayer()
    leaf.anchorPoint = .zero
    leaf.bounds = CGRect(x: 0, y: 0, width: 200, height: 200)
    middle.addSublayer(leaf)
    check(leaf.visibleRect == CGRect(x: 0, y: 0, width: 100, height: 100), "only the nearest scroll layer clips the visible rectangle")
    leaf.scroll(CGPoint(x: 10, y: 10))
    check(middle.bounds.origin == CGPoint(x: 10, y: 10) && outer.bounds.origin == .zero, "only the nearest scroll layer scrolls")

    let copy = CAScrollLayer(layer: watched)
    check(copy.scrollMode.rawValue == "vertically", "a copy made for presentation keeps the mode")
}

private func runTiledTests() {
    let tiled = CATiledLayer()
    check(tiled.tileSize == CGSize(width: 256, height: 256) && tiled.levelsOfDetail == 1 && tiled.levelsOfDetailBias == 0, "tiling defaults")
    check(CATiledLayer.fadeDuration() == 0.25, "tiles fade in over a quarter of a second")
    check(!tiled.masksToBounds, "a tiled layer does not clip at first")
    tiled.tileSize = CGSize(width: 100, height: 50)
    tiled.levelsOfDetail = 3
    tiled.levelsOfDetailBias = 2
    check(tiled.tileSize == CGSize(width: 100, height: 50) && tiled.levelsOfDetail == 3 && tiled.levelsOfDetailBias == 2, "values read back")
    tiled.tileSize = CGSize(width: -1, height: 0)
    check(tiled.tileSize == CGSize(width: -1, height: 0), "an odd size is kept as given")
    check(!CATiledLayer.needsDisplay(forKey: "tileSize") && !CATiledLayer.needsDisplay(forKey: "bounds"), "no key asks for display")
    check((CATiledLayer.defaultValue(forKey: "tileSize") as? NSValue)?.sizeValue == CGSize(width: 256, height: 256)
          && CATiledLayer.defaultValue(forKey: "levelsOfDetail") as? Int == 1, "class defaults")
    let watcher = Recorder()
    let watched = CATiledLayer()
    watched.delegate = watcher
    watched.levelsOfDetail = 4; watched.levelsOfDetail = 4; watched.tileSize = CGSize(width: 8, height: 8)
    check(watcher.asked == ["levelsOfDetail", "tileSize"], "changes ask for actions: \(watcher.asked)")
    if let shown = tiled.presentation() {
        check(type(of: shown) == CATiledLayer.self && shown.levelsOfDetail == 3 && shown.levelsOfDetailBias == 2, "presentation has the values")
    } else {
        check(false, "a tiled layer has a presentation layer")
    }
}

private func runReplicatorTests() {
    let replicator = CAReplicatorLayer()
    check(replicator.instanceCount == 1 && !replicator.preservesDepth && replicator.instanceDelay == 0, "replication defaults")
    check(CATransform3DIsIdentity(replicator.instanceTransform), "the instance transform is the identity")
    check(replicator.instanceColor?.components == [1, 1, 1, 1], "the instance color is opaque white")
    check(replicator.instanceRedOffset == 0 && replicator.instanceGreenOffset == 0 && replicator.instanceBlueOffset == 0 && replicator.instanceAlphaOffset == 0,
          "no offsets at first")
    check(CAReplicatorLayer.defaultValue(forKey: "instanceCount") as? Int == 1 && CAReplicatorLayer.defaultValue(forKey: "instanceColor") != nil, "class defaults")

    replicator.instanceCount = 5
    replicator.instanceDelay = 0.5
    replicator.preservesDepth = true
    replicator.instanceTransform = CATransform3DMakeTranslation(10, 0, 0)
    replicator.instanceColor = nil
    replicator.instanceRedOffset = -0.1; replicator.instanceGreenOffset = 0.2; replicator.instanceBlueOffset = -0.3; replicator.instanceAlphaOffset = 0.4
    check(replicator.instanceCount == 5 && replicator.instanceDelay == 0.5 && replicator.preservesDepth, "count, delay and depth read back")
    check(replicator.instanceTransform.m41 == 10 && replicator.instanceColor == nil, "transform and color read back")
    check(replicator.instanceRedOffset == -0.1 && replicator.instanceGreenOffset == 0.2 && replicator.instanceBlueOffset == -0.3 && replicator.instanceAlphaOffset == 0.4,
          "offsets read back")
    replicator.instanceCount = 0
    check(replicator.instanceCount == 0, "a count of zero is kept")
    replicator.instanceCount = -3
    check(replicator.instanceCount == -3, "a negative count is kept")

    let watcher = Recorder()
    let watched = CAReplicatorLayer()
    watched.delegate = watcher
    watched.instanceCount = 3
    watched.instanceTransform = CATransform3DMakeTranslation(0, 0, 0)
    watched.instanceTransform = CATransform3DMakeTranslation(1, 0, 0)
    watched.instanceDelay = 1
    check(watcher.asked == ["instanceCount", "instanceTransform", "instanceDelay"], "an equal transform asks nothing: \(watcher.asked)")

    replicator.instanceCount = 5
    if let shown = replicator.presentation() {
        check(type(of: shown) == CAReplicatorLayer.self && shown.instanceCount == 5 && shown.instanceTransform.m41 == 10 && shown.preservesDepth,
              "presentation has the values")
    } else {
        check(false, "a replicator layer has a presentation layer")
    }
}

private func runTransformLayerTests() {
    let transformLayer = CATransformLayer()
    transformLayer.opacity = 0.5
    transformLayer.transform = CATransform3DMakeTranslation(1, 2, 3)
    check(transformLayer.opacity == 0.5 && transformLayer.transform.m43 == 3, "it keeps the layer's own state")
    let child = CALayer()
    transformLayer.addSublayer(child)
    check(child.superlayer === transformLayer && transformLayer.sublayers?.count == 1, "it holds sublayers")
    if let shown = transformLayer.presentation() {
        check(type(of: shown) == CATransformLayer.self && shown.opacity == 0.5, "it presents as a transform layer")
    } else {
        check(false, "a transform layer has a presentation layer")
    }
}

private func runEmitterTests() {
    let emitter = CAEmitterLayer()
    check(emitter.emitterCells == nil && emitter.birthRate == 1 && emitter.lifetime == 1, "emitter defaults")
    check(emitter.emitterPosition == .zero && emitter.emitterZPosition == 0 && emitter.emitterSize == .zero && emitter.emitterDepth == 0, "no position or size")
    check(emitter.emitterShape.rawValue == "point" && emitter.emitterMode.rawValue == "volume" && emitter.renderMode.rawValue == "unordered", "name defaults")
    check(!emitter.preservesDepth && emitter.velocity == 1 && emitter.scale == 1 && emitter.spin == 1 && emitter.seed == 0, "multiplier defaults")
    check(CAEmitterLayer.defaultValue(forKey: "birthRate") as? Float == 1 && CAEmitterLayer.defaultValue(forKey: "emitterShape") as? String == "point", "class defaults")

    let cell = CAEmitterCell()
    emitter.emitterCells = [cell]
    emitter.birthRate = -1
    emitter.lifetime = 2; emitter.velocity = 3; emitter.scale = 4; emitter.spin = 5; emitter.seed = 99
    emitter.emitterPosition = CGPoint(x: 5, y: 6); emitter.emitterZPosition = 7; emitter.emitterSize = CGSize(width: 8, height: 9); emitter.emitterDepth = 10
    emitter.emitterShape = CAEmitterLayerEmitterShape(rawValue: "circle")
    emitter.emitterMode = CAEmitterLayerEmitterMode(rawValue: "outline")
    emitter.renderMode = CAEmitterLayerRenderMode(rawValue: "additive")
    emitter.preservesDepth = true
    check(emitter.emitterCells?.first === cell && emitter.birthRate == -1, "cells and a negative rate read back")
    check(emitter.lifetime == 2 && emitter.velocity == 3 && emitter.scale == 4 && emitter.spin == 5 && emitter.seed == 99, "multipliers read back")
    check(emitter.emitterPosition == CGPoint(x: 5, y: 6) && emitter.emitterZPosition == 7 && emitter.emitterSize == CGSize(width: 8, height: 9) && emitter.emitterDepth == 10,
          "geometry reads back")
    check(emitter.emitterShape.rawValue == "circle" && emitter.emitterMode.rawValue == "outline" && emitter.renderMode.rawValue == "additive" && emitter.preservesDepth,
          "names and flag read back")

    let watcher = Recorder()
    let watched = CAEmitterLayer()
    watched.delegate = watcher
    watched.birthRate = 2; watched.birthRate = 2; watched.emitterCells = [cell]; watched.emitterCells = [cell]
    check(watcher.asked == ["birthRate", "emitterCells"], "changes ask once: \(watcher.asked)")
    if let shown = emitter.presentation() {
        check(type(of: shown) == CAEmitterLayer.self && shown.seed == 99 && shown.emitterShape.rawValue == "circle", "presentation has the values")
    } else {
        check(false, "an emitter layer has a presentation layer")
    }

    // The cell.
    let fresh = CAEmitterCell()
    check(fresh.name == nil && fresh.isEnabled && fresh.birthRate == 0 && fresh.lifetime == 0 && fresh.lifetimeRange == 0, "cell defaults")
    check(fresh.scale == 1 && fresh.contentsScale == 1 && fresh.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1), "scale and contents defaults")
    check(fresh.color?.components == [1, 1, 1, 1], "a cell's color is opaque white")
    check(fresh.minificationFilter == "linear" && fresh.magnificationFilter == "linear" && fresh.minificationFilterBias == 0, "filter defaults")
    check(fresh.emissionLatitude == 0 && fresh.emissionLongitude == 0 && fresh.emissionRange == 0 && fresh.velocity == 0 && fresh.velocityRange == 0
          && fresh.xAcceleration == 0 && fresh.yAcceleration == 0 && fresh.zAcceleration == 0 && fresh.spin == 0 && fresh.spinRange == 0
          && fresh.scaleRange == 0 && fresh.scaleSpeed == 0, "motion defaults are zero")
    check(fresh.redRange == 0 && fresh.greenRange == 0 && fresh.blueRange == 0 && fresh.alphaRange == 0
          && fresh.redSpeed == 0 && fresh.greenSpeed == 0 && fresh.blueSpeed == 0 && fresh.alphaSpeed == 0, "color defaults are zero")
    check(fresh.contents == nil && fresh.emitterCells == nil && fresh.style == nil, "no contents, children or style")
    check(CAEmitterCell.defaultValue(forKey: "scale") as? Double == 1 && CAEmitterCell.defaultValue(forKey: "minificationFilter") as? String == "linear"
          && CAEmitterCell.defaultValue(forKey: "lifetime") == nil && CAEmitterCell.defaultValue(forKey: "birthRate") == nil, "class defaults exist only for some keys")
    check(CAEmitterCell().isEnabled, "a new cell is enabled")

    check(!fresh.shouldArchiveValue(forKey: "birthRate"), "an unset value is not archived")
    fresh.birthRate = 3
    check(fresh.shouldArchiveValue(forKey: "birthRate") && !fresh.shouldArchiveValue(forKey: "lifetime"), "a set value is archived")
    fresh.scale = 1
    check(fresh.shouldArchiveValue(forKey: "scale"), "even when it equals the default")

    fresh.name = "spark"; fresh.isEnabled = false
    fresh.lifetime = 4; fresh.lifetimeRange = 1; fresh.emissionLatitude = 0.1; fresh.emissionLongitude = 0.2; fresh.emissionRange = 0.3
    fresh.velocity = 50; fresh.velocityRange = 5; fresh.xAcceleration = 1; fresh.yAcceleration = 2; fresh.zAcceleration = 3
    fresh.scaleRange = 0.5; fresh.scaleSpeed = -0.1; fresh.spin = 1; fresh.spinRange = 2
    fresh.redRange = 0.1; fresh.greenRange = 0.2; fresh.blueRange = 0.3; fresh.alphaRange = 0.4
    fresh.redSpeed = -0.1; fresh.greenSpeed = -0.2; fresh.blueSpeed = -0.3; fresh.alphaSpeed = -0.4
    fresh.contentsScale = 2; fresh.contentsRect = CGRect(x: 0, y: 0, width: 0.5, height: 0.5)
    fresh.minificationFilter = "nearest"; fresh.magnificationFilter = "trilinear"; fresh.minificationFilterBias = 0.5
    fresh.color = nil; fresh.contents = "image"; fresh.style = ["a": 1]
    let child = CAEmitterCell()
    fresh.emitterCells = [child]
    check(fresh.name == "spark" && !fresh.isEnabled && fresh.value(forKey: "enabled") as? Bool == false, "name and enabled read back")
    check(fresh.birthRate == 3 && fresh.lifetime == 4 && fresh.lifetimeRange == 1 && fresh.emissionLatitude == 0.1 && fresh.emissionLongitude == 0.2 && fresh.emissionRange == 0.3,
          "life and direction read back")
    check(fresh.velocity == 50 && fresh.velocityRange == 5 && fresh.xAcceleration == 1 && fresh.yAcceleration == 2 && fresh.zAcceleration == 3, "speed and acceleration read back")
    check(fresh.scale == 1 && fresh.scaleRange == 0.5 && fresh.scaleSpeed == -0.1 && fresh.spin == 1 && fresh.spinRange == 2, "scale and spin read back")
    check(fresh.redRange == 0.1 && fresh.greenRange == 0.2 && fresh.blueRange == 0.3 && fresh.alphaRange == 0.4
          && fresh.redSpeed == -0.1 && fresh.greenSpeed == -0.2 && fresh.blueSpeed == -0.3 && fresh.alphaSpeed == -0.4, "color ranges and speeds read back")
    check(fresh.contentsScale == 2 && fresh.contentsRect.width == 0.5 && fresh.minificationFilter == "nearest" && fresh.magnificationFilter == "trilinear"
          && fresh.minificationFilterBias == 0.5, "contents values read back")
    check(fresh.color == nil && fresh.contents as? String == "image" && fresh.style?["a"] as? Int == 1 && fresh.emitterCells?.first === child, "color, contents, style and children read back")
    fresh.setValue(3, forKey: "lifetime")
    check(fresh.lifetime == 3, "keyed writes reach a property")
    fresh.setValue(5, forKey: "somethingElse")
    check(fresh.value(forKey: "somethingElse") as? Int == 5, "a key the cell does not define is stored and read back")
    check(fresh.value(forKey: "neverSet") == nil, "an unknown key that was never set reads as nil")
    check(type(of: CAEmitterCell.emitterCell()) == CAEmitterCell.self, "the factory makes a cell")
}
