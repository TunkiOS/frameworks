#if os(macOS)
import CoreGraphics
import Foundation
import ObjectiveC

private final class CustomImageRepState {
    var handler: ((NSRect) -> Bool)?
    var flipped = false
    var selector: Selector?
    weak var delegate: AnyObject?
}

@objc @implementation
extension NSCustomImageRep {
    @nonobjc private var custom = CustomImageRepState()

    /// A picture the block draws into its own rectangle, the context
    /// scaled to fit wherever it is drawn.
    @objc(initWithSize:flipped:drawingHandler:)
    init(size: NSSize, flipped drawingHandlerShouldBeCalledWithFlippedContext: Bool, drawingHandler: @escaping (NSRect) -> Bool) {
        super.init()
        custom.handler = drawingHandler
        custom.flipped = drawingHandlerShouldBeCalledWithFlippedContext
        self.size = size
    }

    /// A picture the delegate draws.
    @objc(initWithDrawSelector:delegate:) init(draw selector: Selector, delegate: Any) {
        super.init()
        custom.selector = selector
        custom.delegate = delegate as AnyObject
    }

    /// The block.
    @objc var drawingHandler: ((NSRect) -> Bool)? { custom.handler }

    /// The selector sent to the delegate.
    @objc var drawSelector: Selector? { custom.selector }

    /// The delegate.
    @objc weak var delegate: AnyObject? { custom.delegate }

    /// Calls the block with the picture's rectangle, turning the context
    /// over first when asked to, or sends the delegate its selector.
    @objc public override func draw() -> Bool {
        let rect = NSRect(origin: .zero, size: size)
        if let handler = custom.handler {
            guard custom.flipped, let context = NSGraphicsContext.current else { return handler(rect) }
            let cg = context.cgContext
            cg.saveGState()
            cg.translateBy(x: 0, y: rect.height)
            cg.scaleBy(x: 1, y: -1)
            let drawn = handler(rect)
            cg.restoreGState()
            return drawn
        }
        guard let selector = custom.selector, let delegate = custom.delegate as? NSObject, delegate.responds(to: selector) else { return false }
        _ = delegate.perform(selector, with: self)
        return true
    }
}

/// Whether the block draws in a flipped context, for the Objective-C parts that copy a representation.
extension NSCustomImageRep {
    @objc(_appKitDrawsFlipped) var _appKitDrawsFlipped: Bool { custom.flipped }
}
#endif
