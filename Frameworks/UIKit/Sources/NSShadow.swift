import Foundation
import CoreGraphics

// NSShadow, the offset, blur and color of a text shadow, is UIFoundation's
// class. String drawing and TextKit drawing read it from the shadow attribute
// and set it on the context here.

extension NSShadow {
    /// Sets the shadow on a context, below the text where the height is positive.
    final func apply(to context: CGContext) {
        let offset = shadowOffset, isDownward = ContextBase.of(context).d < 0
        context.setShadow(offset: CGSize(width: offset.width, height: isDownward ? offset.height : -offset.height), blur: shadowBlurRadius, color: (shadowColor as? UIColor)?.cgColor)
    }
}
