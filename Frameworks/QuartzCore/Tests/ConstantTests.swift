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

/// The Swift view of a frame rate range: no preferred rate reads as nil, and ranges compare by their three rates.
func runFrameRateRangeTests() {
    let open = CAFrameRateRange(minimum: 10, maximum: 60)
    check(open.preferred == nil && open.minimum == 10 && open.maximum == 60, "a range without a preferred rate reports nil")
    var range = CAFrameRateRange(minimum: 10, maximum: 60, preferred: 30)
    check(range.preferred == 30, "a preferred rate reads back")
    range.preferred = nil
    check(range == open, "clearing the preferred rate matches a range made without one")
    range.preferred = 24
    check(range != open && range == CAFrameRateRange(minimum: 10, maximum: 60, preferred: 24), "ranges differ by their preferred rate")
}

/// CAValueFunction's two protected instance variables are found through exported offset symbols, after the isa pointer.
func runInstanceVariableOffsetTests() {
    let handle = dlopen(nil, RTLD_NOW)
    let string = dlsym(handle, "OBJC_IVAR_$_CAValueFunction._string")
    let impl = dlsym(handle, "OBJC_IVAR_$_CAValueFunction._impl")
    check(string != nil && impl != nil, "the ivar offset symbols are exported")
    if let string, let impl {
        check(string.load(as: UInt.self) == UInt(MemoryLayout<UnsafeRawPointer>.size), "_string follows the isa pointer")
        check(impl.load(as: UInt.self) == UInt(2 * MemoryLayout<UnsafeRawPointer>.size), "_impl follows _string")
    }
    check(class_getInstanceSize(CAValueFunction.self) >= 3 * MemoryLayout<UnsafeRawPointer>.size, "an instance has room for both")
}
