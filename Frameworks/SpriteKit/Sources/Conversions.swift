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
