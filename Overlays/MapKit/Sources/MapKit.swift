import Foundation

// MKCoordinateSpan bridged to NSValue, and thin Swift wrappers over the
// framework's refined-for-Swift Objective-C methods.

extension MKCoordinateSpan: _ObjectiveCBridgeable {
    /// Boxes the span in an `NSValue`.
    public func _bridgeToObjectiveC() -> NSValue {
        NSValue(mkCoordinateSpan: self)
    }

    /// Stores the span held by `source` into `result`.
    public static func _forceBridgeFromObjectiveC(_ source: NSValue, result: inout MKCoordinateSpan?) {
        result = source.mkCoordinateSpanValue
    }

    /// Stores the span held by `source` into `result` and returns true, or returns false when `source` does not hold a span.
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSValue, result: inout MKCoordinateSpan?) -> Bool {
        // Only a value holding a span (two doubles) is one.
        let type = String(cString: source.objCType)
        guard type == String(cString: _getObjCTypeEncoding(MKCoordinateSpan.self)) || type.hasPrefix("{?=dd}") || type.hasPrefix("{MKCoordinateSpan=") else {
            result = nil
            return false
        }
        result = source.mkCoordinateSpanValue
        return true
    }

    /// Returns the span held by `source`, or a zero span when it is nil.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSValue?) -> MKCoordinateSpan {
        source?.mkCoordinateSpanValue ?? MKCoordinateSpan()
    }

    /// The Objective-C class a span bridges to.
    public typealias _ObjectiveCType = NSValue
}

@available(iOS 14.0, tvOS 14.0, macOS 11.0, watchOS 7.0, *)
extension MKMultiPoint {
    /// Returns the gradient locations of the points at `indexes`.
    public func locations(at indexes: IndexSet) -> [CGFloat] {
        __locations(atPointIndexes: indexes).map { CGFloat($0.doubleValue) }
    }
}

@available(iOS 14.0, tvOS 14.0, macOS 11.0, *)
extension MKGradientPolylineRenderer {
    /// The location of each gradient color along the line, from 0 to 1.
    public var locations: [CGFloat] {
        __locations.map { CGFloat($0.doubleValue) }
    }

    #if os(macOS)
    /// Sets the gradient's colors and where each one sits along the line.
    public func setColors(_ colors: [NSColor], locations: [CGFloat]) {
        __setColors(colors, atLocations: locations.map { NSNumber(value: Double($0)) })
    }
    #else
    /// Sets the gradient's colors and where each one sits along the line.
    public func setColors(_ colors: [UIColor], locations: [CGFloat]) {
        __setColors(colors, atLocations: locations.map { NSNumber(value: Double($0)) })
    }
    #endif
}
