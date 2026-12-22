import CoreGraphics
import SpriteCore

// Conversions between Core Graphics values and the engine's single-precision ones.

extension CGPoint {
    /// The point as an engine vector.
    var vector: Vector2 { Vector2(Float(x), Float(y)) }
    /// A point from an engine vector.
    init(_ vector: Vector2) { self.init(x: CGFloat(vector.x), y: CGFloat(vector.y)) }
}

extension CGSize {
    /// The size as an engine vector.
    var vector: Vector2 { Vector2(Float(width), Float(height)) }
    /// A size from an engine vector.
    init(_ vector: Vector2) { self.init(width: CGFloat(vector.x), height: CGFloat(vector.y)) }
}

extension CGRect {
    /// The rectangle as an engine rectangle.
    var engine: Rect { Rect(origin: origin.vector, size: size.vector) }
    /// A rectangle from an engine rectangle.
    init(_ rect: Rect) { self.init(origin: CGPoint(rect.origin), size: CGSize(rect.size)) }
}

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

extension SKColor {
    /// The color as an engine color, in the device RGB space.
    var engine: Color {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        (usingColorSpace(.deviceRGB) ?? self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #else
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        #endif
        return Color(red: Float(red), green: Float(green), blue: Float(blue), alpha: Float(alpha))
    }
    /// A color from an engine color.
    convenience init(engine color: Color) {
        self.init(red: CGFloat(color.red), green: CGFloat(color.green), blue: CGFloat(color.blue), alpha: CGFloat(color.alpha))
    }
}

extension CGVector {
    /// The vector as an engine vector.
    var vector: Vector2 { Vector2(Float(dx), Float(dy)) }
}

// AppKit and UIKit each have their own names for archiving geometry. What they write is the same: a point
// or a size is its string. It is written as one here, because on Mac Catalyst, which has the methods of
// both, Swift can't tell them apart.
extension NSCoder {
    /// Archives a point under a key.
    func archive(_ point: CGPoint, forKey key: String) { encode(point.archivedString as NSString, forKey: key) }
    /// Archives a size under a key.
    func archive(_ size: CGSize, forKey key: String) { encode(size.archivedString as NSString, forKey: key) }
}

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
extension NSCoder {
    /// The point archived under a key, or zero.
    func archivedPoint(forKey key: String) -> CGPoint { decodePoint(forKey: key) }
    /// The size archived under a key, or zero.
    func archivedSize(forKey key: String) -> CGSize { decodeSize(forKey: key) }
}

extension CGPoint {
    /// The point of a string such as "{1, 2}", or zero.
    init(archivedString string: String) { self = NSPointFromString(string) }
    /// The point as a string such as "{1, 2}".
    var archivedString: String { NSStringFromPoint(self) }
    /// The point an object holds.
    init(archivedValue value: NSValue) { self = value.pointValue }
    /// The point as an object.
    var archivedValue: NSValue { NSValue(point: self) }
}

extension CGSize {
    /// The size as a string such as "{1, 2}".
    var archivedString: String { NSStringFromSize(self) }
}
#else
extension NSCoder {
    /// The point archived under a key, or zero.
    func archivedPoint(forKey key: String) -> CGPoint { decodeCGPoint(forKey: key) }
    /// The size archived under a key, or zero.
    func archivedSize(forKey key: String) -> CGSize { decodeCGSize(forKey: key) }
}

extension CGPoint {
    /// The point of a string such as "{1, 2}", or zero.
    init(archivedString string: String) { self = NSCoder.cgPoint(for: string) }
    /// The point as a string such as "{1, 2}".
    var archivedString: String { NSCoder.string(for: self) }
    /// The point an object holds.
    init(archivedValue value: NSValue) { self = value.cgPointValue }
    /// The point as an object.
    var archivedValue: NSValue { NSValue(cgPoint: self) }
}

extension CGSize {
    /// The size as a string such as "{1, 2}".
    var archivedString: String { NSCoder.string(for: self) }
}
#endif
