#if os(macOS)
import CoreGraphics
import CoreImage
import Foundation
import ObjectiveC

nonisolated(unsafe) private var ciContextKey: UInt8 = 0
nonisolated(unsafe) private var focusStackKey: UInt8 = 0

@objc(NSGraphicsContextAttributes) @implementation
extension NSGraphicsContext {
    /// The destination, for a window's context; empty for others.
    @objc var attributes: [NSGraphicsContext.AttributeKey: Any]? {
        var attributes: [NSGraphicsContext.AttributeKey: Any] = [:]
        if let window = contextWindow { attributes[NSGraphicsContext.AttributeKey(rawValue: "NSGraphicsContextDestinationAttributeName")] = window }
        return attributes
    }
}

@objc(NSQuartzCoreAdditions) @implementation
extension NSGraphicsContext {
    /// A Core Image context over the Core Graphics context, made once.
    @objc(CIContext) var ciContext: CIContext? {
        get {
            if let made = objc_getAssociatedObject(self, &ciContextKey) as? CIContext { return made }
            let made = CIContext(cgContext: cgContext, options: nil)
            objc_setAssociatedObject(self, &ciContextKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return made
        }
    }
}

@objc(NSGraphicsContextDeprecated) @implementation
extension NSGraphicsContext {
    /// The focus stack given.
    @objc func focusStack() -> Any! { objc_getAssociatedObject(self, &focusStackKey) }

    /// Keeps the focus stack.
    @objc(setFocusStack:) func setFocusStack(_ stack: Any!) {
        objc_setAssociatedObject(self, &focusStackKey, stack, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    /// The Core Graphics context, as a pointer.
    @objc var graphicsPort: UnsafeMutableRawPointer { Unmanaged.passUnretained(cgContext).toOpaque() }
}
#endif
