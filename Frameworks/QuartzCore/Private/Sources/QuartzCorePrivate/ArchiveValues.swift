import CoreGraphics
import Foundation

/// Turning the values layers keep into ones a secure keyed archive takes, and back: colors become their components and color space name, transforms their sixteen numbers.
public enum ArchiveValues {
    private static let transformType = "{CATransform3D=dddddddddddddddd}"

    /// A value an archive can hold in place of the one given, or nil when there is none.
    public static func archivable(_ value: Any) -> Any? {
        let object = value as CFTypeRef
        if CFGetTypeID(object) == CGColor.typeID {
            let color = object as! CGColor
            return ["space": (color.colorSpace?.name as String?) ?? "", "components": (color.components ?? []).map { NSNumber(value: Double($0)) }] as NSDictionary
        }
        if let boxed = value as? NSValue, String(cString: boxed.objCType).hasPrefix("{CATransform3D") {
            var numbers = [Double](repeating: 0, count: 16)
            boxed.getValue(&numbers, size: 16 * MemoryLayout<Double>.size)
            return numbers.map { NSNumber(value: $0) } as NSArray
        }
        if let array = value as? NSArray {
            let converted = array.compactMap { archivable($0) }
            return converted.count == array.count ? converted as NSArray : nil
        }
        if value is NSNumber || value is NSString || value is NSValue || value is NSNull || value is NSData { return value }
        return value is NSSecureCoding ? value : nil
    }

    /// The value an archived one stands for: a color from its components, a list of them likewise.
    public static func restored(_ value: Any) -> Any {
        if let dictionary = value as? NSDictionary, let numbers = dictionary["components"] as? [NSNumber] {
            let name = dictionary["space"] as? String ?? ""
            let space = (name.isEmpty ? nil : CGColorSpace(name: name as CFString)) ?? CGColorSpace(name: CGColorSpace.sRGB)!
            let components = numbers.map { CGFloat($0.doubleValue) }
            if components.count == space.numberOfComponents + 1, let color = CGColor(colorSpace: space, components: components) { return color }
        }
        if let array = value as? NSArray, !array.contains(where: { !($0 is NSDictionary) }), array.count > 0 {
            return array.map { restored($0) } as NSArray
        }
        return value
    }

    /// A transform's sixteen numbers boxed the way key-value coding takes them.
    public static func boxedTransform(_ numbers: [Double]) -> NSValue? {
        guard numbers.count == 16 else { return nil }
        var copy = numbers
        return copy.withUnsafeMutableBytes { NSValue(bytes: $0.baseAddress!, objCType: transformType) }
    }
}
