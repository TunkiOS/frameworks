import CoreGraphics
import CoreImagePrivate
import Foundation

/// The error this framework gives for what it does not do: Cocoa's "feature unsupported".
func unsupportedError(_ what: String) -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError, userInfo: [NSLocalizedDescriptionKey: what])
}

/// An affine transform boxed in an `NSValue`, as UIKit and the filters of the iOS family take it.
func boxedTransform(_ transform: CGAffineTransform) -> NSValue {
    var copy = transform
    return withUnsafeBytes(of: &copy) { NSValue(bytes: $0.baseAddress!, objCType: "{CGAffineTransform=dddddd}") }
}

/// The affine transform an object holds: an `NSValue` of a `CGAffineTransform`, or an `NSAffineTransform`.
func transform(from object: Any?) -> CGAffineTransform? {
    guard let object = object as? NSObject else { return nil }
    if let value = object as? NSValue {
        let type = String(cString: value.objCType)
        guard type.hasPrefix("{CGAffineTransform=") || type.hasPrefix("{_NSAffineTransformStruct=") || type.hasPrefix("{CGAffineTransform") else { return nil }
        var transform = CGAffineTransform.identity
        withUnsafeMutableBytes(of: &transform) { value.getValue($0.baseAddress!, size: MemoryLayout<CGAffineTransform>.size) }
        return transform
    }
    // NSAffineTransform keeps its six numbers in `transformStruct`, in the order a, b, c, d, tx, ty.
    guard object.responds(to: NSSelectorFromString("transformStruct")),
          let boxed = object.value(forKey: "transformStruct") as? NSValue else { return nil }
    return transform(from: boxed)
}

/// The identity transform in the class this system's filters use for transform inputs.
func identityTransformObject() -> NSObject {
    #if os(macOS)
    return NSAffineTransform()
    #else
    return boxedTransform(.identity)
    #endif
}

/// The name of the class of transform inputs: `NSAffineTransform` on macOS, `NSValue` elsewhere.
let transformClassName: String = {
    #if os(macOS)
    return "NSAffineTransform"
    #else
    return "NSValue"
    #endif
}()

/// What a filter reads of a value given for an input.
func filterValue(from object: Any?) -> FilterValue? {
    switch object {
    case let image as CIImage: return .image(image.node)
    case let sampler as CISampler: return sampler.sampledImage.map { .image($0.node) }
    case let color as CIColor:
        let c = color.components
        return .color(PixelColor(Float(c[0]), Float(c[1]), Float(c[2]), Float(c[3])))
    case let vector as CIVector: return .vector(vector.numbers)
    case let number as NSNumber: return .number(number.doubleValue)
    default:
        if let transform = transform(from: object) { return .transform(transform) }
        return nil
    }
}
