import CoreGraphics
import Foundation

// Key paths into a point, a size or a rectangle held in an NSValue:
// "position.x", "bounds.size.width".

/// A point, size or rectangle in an NSValue, taken apart as named numbers.
public enum Structure {
    case point(CGPoint), size(CGSize), rect(CGRect)

    /// Reads the encoded geometry from a boxed value.
    public init?(_ value: Any?) {
        guard let value = value as? NSValue else { return nil }
        let encoding = String(cString: value.objCType)
        var size = 0
        NSGetSizeAndAlignment(value.objCType, &size, nil)
        switch encoding.prefix(while: { $0 != "=" }) {
        case "{CGPoint", "{NSPoint", "{_NSPoint":
            guard size == MemoryLayout<CGPoint>.size else { return nil }
            var point = CGPoint.zero
            value.getValue(&point, size: size)
            self = .point(point)
        case "{CGSize", "{NSSize", "{_NSSize":
            guard size == MemoryLayout<CGSize>.size else { return nil }
            var dimensions = CGSize.zero
            value.getValue(&dimensions, size: size)
            self = .size(dimensions)
        case "{CGRect", "{NSRect", "{_NSRect":
            guard size == MemoryLayout<CGRect>.size else { return nil }
            var rect = CGRect.zero
            value.getValue(&rect, size: size)
            self = .rect(rect)
        default:
            return nil
        }
    }

    /// The part under a dotted path ("size.width"): a number, or a smaller structure.
    public func part(_ path: ArraySlice<Substring>) -> Any? {
        guard let name = path.first else { return boxed }
        let rest = path.dropFirst()
        switch (self, name) {
        case (.point(let p), "x"): return rest.isEmpty ? NSNumber(value: Double(p.x)) : nil
        case (.point(let p), "y"): return rest.isEmpty ? NSNumber(value: Double(p.y)) : nil
        case (.size(let s), "width"): return rest.isEmpty ? NSNumber(value: Double(s.width)) : nil
        case (.size(let s), "height"): return rest.isEmpty ? NSNumber(value: Double(s.height)) : nil
        case (.rect(let r), "origin"): return Structure.point(r.origin).part(rest)
        case (.rect(let r), "size"): return Structure.size(r.size).part(rest)
        default: return nil
        }
    }

    /// This structure with the part under the path replaced; nil if the path or value does not fit.
    public func replacing(_ path: ArraySlice<Substring>, with value: Any?) -> Structure? {
        guard let name = path.first else { return Structure(value) }
        let rest = path.dropFirst()
        let number = (value as? NSNumber).map { CGFloat($0.doubleValue) }
        switch (self, name) {
        case (.point(var p), "x"): guard rest.isEmpty, let number else { return nil }; p.x = number; return .point(p)
        case (.point(var p), "y"): guard rest.isEmpty, let number else { return nil }; p.y = number; return .point(p)
        case (.size(var s), "width"): guard rest.isEmpty, let number else { return nil }; s.width = number; return .size(s)
        case (.size(var s), "height"): guard rest.isEmpty, let number else { return nil }; s.height = number; return .size(s)
        case (.rect(var r), "origin"):
            guard case .point(let p)? = Structure.point(r.origin).replacing(rest, with: value) else { return nil }
            r.origin = p
            return .rect(r)
        case (.rect(var r), "size"):
            guard case .size(let s)? = Structure.size(r.size).replacing(rest, with: value) else { return nil }
            r.size = s
            return .rect(r)
        default: return nil
        }
    }

    public var boxed: NSValue {
        switch self {
        case .point(let p): return boxedValue(p)
        case .size(let s): return boxedValue(s)
        case .rect(let r): return boxedValue(r)
        }
    }
}
