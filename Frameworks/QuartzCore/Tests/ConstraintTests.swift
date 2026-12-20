import CoreGraphics
import Foundation
import Metal
import QuartzCore

/// Constraints place sublayers through the constraint layout manager; the Metal and OpenGL ES layers keep their settings.
func runConstraintTests() {
    let parent = CALayer()
    parent.bounds = CGRect(x: 0, y: 0, width: 200, height: 100)
    parent.layoutManager = CAConstraintLayoutManager.layoutManager()
    let a = CALayer()
    a.name = "a"
    a.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
    a.addConstraint(CAConstraint.constraint(attribute: .midX, relativeTo: "superlayer", attribute: .midX))
    a.addConstraint(CAConstraint.constraint(attribute: .minY, relativeTo: "superlayer", attribute: .minY, offset: 5))
    a.addConstraint(CAConstraint.constraint(attribute: .width, relativeTo: "superlayer", attribute: .width, scale: 0.5, offset: 0))
    let b = CALayer()
    b.bounds = CGRect(x: 0, y: 0, width: 10, height: 10)
    b.addConstraint(CAConstraint.constraint(attribute: .minX, relativeTo: "a", attribute: .maxX, offset: 4))
    b.addConstraint(CAConstraint.constraint(attribute: .height, relativeTo: "superlayer", attribute: .height, scale: 0.25, offset: 0))
    parent.addSublayer(a)
    parent.addSublayer(b)
    check(a.constraints?.count == 3, "constraints are kept in order")
    parent.layoutIfNeeded()
    parent.layoutSublayers()
    // Width is set first by the third constraint, after the midX centered the old width; later ones read the frame as it is.
    check(a.frame.width == 100 && a.frame.minY == 5, "size and edge constraints apply: \(a.frame)")
    check(b.frame.minX == a.frame.maxX + 4 && b.frame.height == 25, "a constraint can read a sibling by name: \(b.frame)")
    let c = a.constraints![0]
    check(c.attribute == .midX && c.sourceName == "superlayer" && c.scale == 1 && c.offset == 0, "a constraint reads back")

    let metal = CAMetalLayer()
    metal.bounds = CGRect(x: 0, y: 0, width: 30, height: 20)
    metal.contentsScale = 2
    check(metal.pixelFormat == .bgra8Unorm && metal.framebufferOnly && metal.maximumDrawableCount == 3, "Metal layer defaults")
    check(metal.drawableSize == CGSize(width: 60, height: 40), "the drawable size follows the bounds until set")
    metal.drawableSize = CGSize(width: 8, height: 8)
    metal.maximumDrawableCount = 9
    check(metal.drawableSize.width == 8 && metal.maximumDrawableCount == 3, "settings are kept and clamped")
    check(metal.nextDrawable() == nil, "with no device no drawable is handed out")

    let eagl = CAEAGLLayer()
    check(eagl.drawableProperties == nil, "an OpenGL ES layer starts with none")
    eagl.drawableProperties = ["x": 1]
    check(eagl.drawableProperties?["x"] as? Int == 1, "drawable properties are kept")

    // A backdrop layer reads what its filters ask for.
    let backdrop = CABackdropLayer()
    check(backdrop.scale == 1 && backdrop.windowServerAware && !backdrop.allowsInPlaceFiltering && backdrop.groupName == nil, "backdrop defaults")
    check(backdrop._compatBlurRadius() == 0 && backdrop._compatSaturation() == 1, "no filters ask for nothing")
    let blur = CAFilter.filter(type: "gaussianBlur")
    blur.setValue(NSNumber(value: 20.0), forKey: "inputRadius")
    let saturate = CAFilter.filter(name: "colorSaturate")
    saturate.setValue(NSNumber(value: 1.8), forKey: "inputAmount")
    check(blur.type == "gaussianBlur" && blur.value(forKey: "inputRadius") as? Double == 20, "filter inputs are kept by key")
    backdrop.filters = [blur, saturate]
    check(backdrop._compatBlurRadius() == 20 && abs(backdrop._compatSaturation() - 1.8) < 1e-9, "the blur and saturation are read")
    blur.isEnabled = false
    check(backdrop._compatBlurRadius() == 0, "a disabled filter asks for nothing")
    check((blur.copy() as? CAFilter)?.value(forKey: "inputRadius") as? Double == 20, "a filter copies with its inputs")
}
