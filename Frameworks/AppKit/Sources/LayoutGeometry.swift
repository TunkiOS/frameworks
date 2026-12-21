#if os(macOS)
import AppKitPrivate
import Foundation

// Conversions between the layout arithmetic of AppKitPrivate and the
// geometry types of the framework's interface.

extension LayoutRect {
    /// The layout rectangle of a rectangle.
    init(_ rect: NSRect) {
        self.init(x: Double(rect.origin.x), y: Double(rect.origin.y), width: Double(rect.size.width), height: Double(rect.size.height))
    }

    /// The rectangle of a layout rectangle.
    var rect: NSRect { NSRect(x: x, y: y, width: width, height: height) }
}

extension LayoutSize {
    /// The layout size of a size.
    init(_ size: NSSize) {
        self.init(width: Double(size.width), height: Double(size.height))
    }

    /// The size of a layout size.
    var size: NSSize { NSSize(width: width, height: height) }
}
#endif
