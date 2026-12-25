import Foundation
import CoreGraphics

// NSShadow, the offset, blur and color of a text shadow, is UIFoundation's
// class. String drawing and TextKit drawing read it from the shadow attribute
// and set it on the context here.

extension NSShadow {
    /// Sets the shadow on a context whose base space has its y axis up, as bitmap contexts do.
    final func apply(to context: CGContext) {
        let offset = shadowOffset
        context.setShadow(offset: CGSize(width: offset.width, height: -offset.height), blur: shadowBlurRadius, color: (shadowColor as? UIColor)?.cgColor)
    }
}
