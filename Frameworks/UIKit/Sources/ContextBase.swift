import CoreGraphics
import Foundation
import ObjectiveC

/// The base space of a context: what the offsets and blurs of shadows, and the tiles of patterns, are measured in, whatever the
/// context's own matrix has become.
///
/// QUIRK: a bitmap or a layer's contents that UIKit makes to draw in has the space its drawing starts in, points with y growing
/// downward, so that a shadow with a height of 3 is 3 points below what casts it. No public function sets it, so this takes Core
/// Graphics' own by name. A context a program made keeps its own space, a unit to a pixel with y growing upward, and a PDF
/// page has y growing downward too. Observed with the matrices of contexts and with drawn shadows on Mac Catalyst 27.0 (macOS
/// 27.0.1), pinned by runContextShadowTests.
///
/// Over a Core Graphics without the two functions, as this repository's is for now, the base space stays the bitmap's own. Patterns
/// are made for the space the drawing started in then (see `UIColor`), and shadows are measured in pixels.
enum ContextBase {
    private typealias Getter = @convention(c) (CGContext) -> CGAffineTransform
    private typealias Setter = @convention(c) (CGContext, CGAffineTransform) -> Void
    private static let everywhere = UnsafeMutableRawPointer(bitPattern: -2)
    private static let getter = dlsym(everywhere, "CGContextGetBaseCTM").map { unsafeBitCast($0, to: Getter.self) }
    private static let setter = dlsym(everywhere, "CGContextSetBaseCTM").map { unsafeBitCast($0, to: Setter.self) }

    /// The base space of a context.
    static func of(_ context: CGContext) -> CGAffineTransform { getter?(context) ?? .identity }

    /// Makes a space the base space of a context: the one it draws in now, if no other is given.
    static func settle(_ context: CGContext, as space: CGAffineTransform? = nil) {
        if let setter { return setter(context, space ?? context.ctm) }
        objc_setAssociatedObject(context, &startKey, Held(context.ctm), .OBJC_ASSOCIATION_RETAIN)
    }

    private nonisolated(unsafe) static var startKey: UInt8 = 0

    /// The space the drawing in a context UIKit made started in, where it could not be made the base space.
    static func start(of context: CGContext) -> CGAffineTransform? {
        setter == nil ? (objc_getAssociatedObject(context, &startKey) as? Held<CGAffineTransform>)?.value : nil
    }

    /// An offset and a blur in pixels, as the context takes them.
    static func shadow(offset: CGSize, blur: CGFloat, in context: CGContext) -> (offset: CGSize, blur: CGFloat) {
        let base = of(context), area = abs(base.a * base.d - base.b * base.c)
        guard area > 0 else { return (offset, blur) }
        let back = CGAffineTransform(a: base.a, b: base.b, c: base.c, d: base.d, tx: 0, ty: 0).inverted()
        return (offset.applying(back), blur / area.squareRoot())
    }
}
