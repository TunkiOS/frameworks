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

/// Names that no header declares, with what they hold.
private let privateNames: KeyValuePairs = [
    "kCAFilterAlphaThreshold": "alphaThreshold", "kCAFilterAverageColor": "averageColor", "kCAFilterBox": "box",
    "kCAFilterColorBrightness": "colorBrightness", "kCAFilterColorContrast": "colorContrast",
    "kCAFilterColorHueRotate": "colorHueRotate", "kCAFilterColorInvert": "colorInvert",
    "kCAFilterColorMatrix": "colorMatrix", "kCAFilterColorMonochrome": "colorMonochrome",
    "kCAFilterColorSaturate": "colorSaturate", "kCAFilterCurves": "curves", "kCAFilterGaussianBlur": "gaussianBlur",
    "kCAFilterLuminanceCurveMap": "luminanceCurveMap", "kCAFilterLuminanceToAlpha": "luminanceToAlpha",
    "kCAFilterMultiplyColor": "multiplyColor", "kCAFilterVariableBlur": "variableBlur",
    "kCAFilterVibrantColorMatrix": "vibrantColorMatrix", "kCAFilterClear": "clear",
    "kCAFilterColorBlendMode": "colorBlendMode", "kCAFilterColorBurnBlendMode": "colorBurnBlendMode",
    "kCAFilterColorDodgeBlendMode": "colorDodgeBlendMode", "kCAFilterCopy": "copy",
    "kCAFilterDarkenBlendMode": "darkenBlendMode", "kCAFilterDarkenSourceOver": "darkenSourceOver",
    "kCAFilterDestAtop": "destAtop", "kCAFilterDestIn": "destIn", "kCAFilterDestOut": "destOut",
    "kCAFilterDestOver": "destOver", "kCAFilterDifferenceBlendMode": "differenceBlendMode",
    "kCAFilterDivideBlendMode": "divideBlendMode", "kCAFilterExclusionBlendMode": "exclusionBlendMode",
    "kCAFilterHardLightBlendMode": "hardLightBlendMode", "kCAFilterHueBlendMode": "hueBlendMode",
    "kCAFilterLightenBlendMode": "lightenBlendMode", "kCAFilterLightenSourceOver": "lightenSourceOver",
    "kCAFilterLinearBurnBlendMode": "linearBurnBlendMode", "kCAFilterLinearDodgeBlendMode": "linearDodgeBlendMode",
    "kCAFilterLinearLightBlendMode": "linearLightBlendMode", "kCAFilterLuminosityBlendMode": "luminosityBlendMode",
    "kCAFilterMaximum": "maximum", "kCAFilterMultiplyBlendMode": "multiplyBlendMode",
    "kCAFilterOverlayBlendMode": "overlayBlendMode", "kCAFilterPinLightBlendMode": "pinLightBlendMode",
    "kCAFilterPlusD": "plusD", "kCAFilterPlusL": "plusL", "kCAFilterSaturationBlendMode": "saturationBlendMode",
    "kCAFilterScreenBlendMode": "screenBlendMode", "kCAFilterSoftLightBlendMode": "softLightBlendMode",
    "kCAFilterSourceAtop": "sourceAtop", "kCAFilterSourceIn": "sourceIn", "kCAFilterSourceOut": "sourceOut",
    "kCAFilterSubtractBlendMode": "subtractBlendMode", "kCAFilterXor": "xor",
    "kCAFilterInputAlphaValues": "inputAlphaValues", "kCAFilterInputAmount": "inputAmount",
    "kCAFilterInputAngle": "inputAngle", "kCAFilterInputBias": "inputBias",
    "kCAFilterInputBlueValues": "inputBlueValues", "kCAFilterInputColor": "inputColor",
    "kCAFilterInputColorMatrix": "inputColorMatrix", "kCAFilterInputDither": "inputDither",
    "kCAFilterInputGreenValues": "inputGreenValues", "kCAFilterInputHardEdges": "inputHardEdges",
    "kCAFilterInputNormalizeEdges": "inputNormalizeEdges",
    "kCAFilterInputPremultipliedValues": "inputPremultipliedValues", "kCAFilterInputRadius": "inputRadius",
    "kCAFilterInputRedValues": "inputRedValues", "kCAFilterInputValues": "inputValues", "kCAContentsFormatA8": "A8",
    "kCAContentsScalingRepeat": "repeat", "kCAContentsScalingStretch": "stretch",
    "kCALayerContentsSwizzleAAAA": "AAAA", "kCALayerContentsSwizzleRGBA": "RGBA",
]

/// SwiftUICore is bound to these exports of QuartzCore. The strings are those of the system's library on macOS and Mac
/// Catalyst 27.0, which is asked too where a library of the system's has loaded it beside this one.
func runPrivateNameTests() {
    guard let own = class_getImageName(CALayer.self), let library = dlopen(own, RTLD_NOW | RTLD_NOLOAD) else { return check(false, "QuartzCore is loaded") }
    let system = dlopen("/System/Library/Frameworks/QuartzCore.framework/QuartzCore", RTLD_NOW | RTLD_NOLOAD)
    for (name, value) in privateNames {
        let held = dlsym(library, name)?.load(as: NSString.self)
        check(held as String? == value, "\(name) is \(held ?? "missing")")
        if let system { check(dlsym(system, name)?.load(as: NSString.self) as String? == value, "\(name) is the system's") }
    }
    typealias Superlayer = @convention(c) (CALayer) -> CALayer?
    guard let address = dlsym(library, "CALayerGetSuperlayer") else { return check(false, "CALayerGetSuperlayer is exported") }
    let superlayer = unsafeBitCast(address, to: Superlayer.self), inner = CALayer(), outer = CALayer()
    check(superlayer(inner) == nil, "a layer alone is in none")
    outer.addSublayer(inner)
    check(superlayer(inner) === outer, "a sublayer is in its layer")
}
