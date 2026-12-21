#if os(macOS)
import AppKitPrivate
import Foundation

// Conversions between the framework's geometry and the layout geometry of
// AppKitPrivate.

extension CGRect {
    init(_ rect: ViewRect) { self.init(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height) }
    var viewRect: ViewRect { ViewRect(x: Double(minX), y: Double(minY), width: Double(width), height: Double(height)) }
}

extension CGPoint {
    init(_ point: ViewPoint) { self.init(x: point.x, y: point.y) }
    var viewPoint: ViewPoint { ViewPoint(x: Double(x), y: Double(y)) }
}

extension CGSize {
    init(_ size: ViewSize) { self.init(width: size.width, height: size.height) }
    var viewSize: ViewSize { ViewSize(width: Double(width), height: Double(height)) }
}

extension NSEdgeInsets {
    var edgeInsets: EdgeInsets { EdgeInsets(top: Double(top), left: Double(left), bottom: Double(bottom), right: Double(right)) }
}
#endif
