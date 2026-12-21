#if os(macOS)
import CoreGraphics
import Foundation

@objc(NSAppKitAdditions) @implementation
extension NSAffineTransform {
    /// A copy of the path, its line settings kept, with its points transformed.
    @objc(transformBezierPath:) func transform(_ path: NSBezierPath) -> NSBezierPath {
        let copy = path.copy() as! NSBezierPath
        copy.transform(using: self as AffineTransform)
        return copy
    }

    /// Puts the transform in place of the current context's transform.
    @objc func set() {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        let current = context.ctm
        guard current.a * current.d - current.b * current.c != 0 else { return }
        context.concatenate(current.inverted())
        context.concatenate(matrix)
    }

    /// Concatenates the transform with the current context's transform.
    @objc func concat() {
        NSGraphicsContext.current?.cgContext.concatenate(matrix)
    }

    @nonobjc private final var matrix: CGAffineTransform {
        let t = transformStruct
        return CGAffineTransform(a: t.m11, b: t.m12, c: t.m21, d: t.m22, tx: t.tX, ty: t.tY)
    }
}
#endif
