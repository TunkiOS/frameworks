import Darwin
import Foundation
import QuartzCore

/// The named constants carry the strings the typed enums are built from, and the identity transform is the identity.
func runConstantTests() {
    check(CATransform3DIsIdentity(CATransform3DIdentity), "CATransform3DIdentity is the identity")
    check(CALayerContentsGravity.resizeAspectFill.rawValue == "resizeAspectFill", "gravity names")
    check(CALayerContentsFilter.trilinear.rawValue == "trilinear", "filter names")
    check(CALayerContentsFormat.RGBA8Uint.rawValue == "RGBA8", "format names")
    check(CALayerCornerCurve.continuous.rawValue == "continuous", "corner curve names")
    check(CAShapeLayerFillRule.evenOdd.rawValue == "even-odd", "fill rule names")
    check(CAShapeLayerLineCap.round.rawValue == "round" && CAShapeLayerLineJoin.bevel.rawValue == "bevel", "line cap and join names")
    check(CAGradientLayerType.conic.rawValue == "conic", "gradient type names")
    check(CAScrollLayerScrollMode.vertically.rawValue == "vertically", "scroll mode names")
    check(CATextLayerTruncationMode.middle.rawValue == "middle", "truncation names")
    check(CATextLayerAlignmentMode.justified.rawValue == "justified", "alignment names")
    check(CAEmitterLayerEmitterShape.sphere.rawValue == "sphere", "emitter shape names")
    check(CAEmitterLayerEmitterMode.outline.rawValue == "outline", "emitter mode names")
    check(CAEmitterLayerRenderMode.backToFront.rawValue == "backToFront", "render mode names")
    check(kCATransactionDisableActions == "disableActions" && kCATransactionCompletionBlock == "completionBlock", "transaction keys")
    check(kCAOnOrderIn == "onOrderIn" && kCAOnOrderOut == "onOrderOut" && kCATransition == "transition", "action keys")

    // They are data symbols of the framework itself.
    for symbol in ["kCAFillModeBoth", "kCAGravityCenter", "kCATransactionDisableActions", "CATransform3DIdentity"] {
        var info = Dl_info()
        let address = dlsym(UnsafeMutableRawPointer(bitPattern: -2), symbol)
        check(address != nil && dladdr(address, &info) != 0 && String(cString: info.dli_fname).contains("QuartzCore.framework"), "\(symbol) is exported")
    }

    // A layer's defaults are the named values.
    check(CALayer().contentsGravity == .resize, "a layer's default gravity")
    check(CAShapeLayer().lineCap == .butt && CAShapeLayer().fillRule == .nonZero, "a shape layer's defaults")
}
