#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// Foundation's rectangle geometry uses signed extents and a bottom-left origin.
public struct GeometryRect<Scalar: BinaryFloatingPoint & Sendable>: Equatable, Sendable {
    /// Horizontal origin.
    public var x: Scalar
    /// Vertical origin.
    public var y: Scalar
    /// Horizontal extent.
    public var width: Scalar
    /// Vertical extent.
    public var height: Scalar

    /// Creates a rectangle from an origin and two extents.
    public init(x: Scalar, y: Scalar, width: Scalar, height: Scalar) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// A rectangle with origin and extents of zero.
    public static var zero: Self { Self(x: 0, y: 0, width: 0, height: 0) }
    /// Whether there is any area inside the rectangle.
    public var isEmpty: Bool { width <= 0 || height <= 0 }
    /// The coordinate of the opposite vertical edge.
    public var maxX: Scalar { x + width }
    /// The coordinate of the opposite horizontal edge.
    public var maxY: Scalar { y + height }

    /// Insets both pairs of opposite sides by their corresponding amount.
    public func inset(dx: Scalar, dy: Scalar) -> Self {
        Self(x: x + dx, y: y + dy, width: width - 2 * dx, height: height - 2 * dy)
    }

    /// Translates the rectangle without changing its size.
    public func offset(dx: Scalar, dy: Scalar) -> Self {
        Self(x: x + dx, y: y + dy, width: width, height: height)
    }

    /// Finds the smallest integral-edged rectangle containing this one.
    public var integral: Self {
        guard !isEmpty else { return .zero }
        let left = x.rounded(.down), bottom = y.rounded(.down)
        return Self(x: left, y: bottom, width: maxX.rounded(.up) - left, height: maxY.rounded(.up) - bottom)
    }

    /// Rounds endpoints and dimensions according to the Foundation alignment mask.
    public func integral(options: UInt64) -> Self {
        guard !isEmpty else { return .zero }
        let horizontal = Self.alignedAxis(minimum: x, extent: width, options: options, offset: 0)
        let vertical = Self.alignedAxis(minimum: y, extent: height, options: options, offset: 1)
        return Self(x: horizontal.minimum, y: vertical.minimum, width: horizontal.extent, height: vertical.extent)
    }

    private static func alignedAxis(minimum: Scalar, extent: Scalar, options: UInt64, offset: Int)
        -> (minimum: Scalar, extent: Scalar) {
        func selected(_ field: Int) -> Bool {
            let bit = UInt64(1) << field
            return options & (bit | bit << 8 | bit << 16) != 0
        }
        func rounded(_ value: Scalar, field: Int, inward: FloatingPointRoundingRule, outward: FloatingPointRoundingRule) -> Scalar {
            let bit = UInt64(1) << field
            if options & (bit << 16) != 0 {
                let lower = value.rounded(.down)
                let fraction = value - lower
                let flippedY = offset == 1 && field < 4 && options & (1 << 63) != 0
                let rounded = fraction > 0.5 || (fraction == 0.5 && !flippedY) ? value.rounded(.up) : lower
                return rounded == 0 ? 0 : rounded
            }
            if options & (bit << 8) != 0 { return value.rounded(outward) }
            if options & bit != 0 { return value.rounded(inward) }
            return value
        }
        let lowField = offset, highField = offset + 2, sizeField = offset + 4
        let low = rounded(minimum, field: lowField, inward: .up, outward: .down)
        let high = rounded(minimum + extent, field: highField, inward: .down, outward: .up)
        let size = rounded(extent, field: sizeField, inward: .down, outward: .up)
        if selected(sizeField), !selected(lowField), selected(highField) {
            return (high - size, max(0, size))
        }
        if selected(sizeField) { return (low, max(0, size)) }
        return (low, max(0, high - low))
    }

    /// The smallest rectangle enclosing both nonempty inputs.
    public func union(_ other: Self) -> Self {
        if isEmpty { return other.isEmpty ? .zero : other }
        if other.isEmpty { return self }
        let left = min(x, other.x), bottom = min(y, other.y)
        return Self(x: left, y: bottom, width: max(maxX, other.maxX) - left, height: max(maxY, other.maxY) - bottom)
    }

    /// The nonempty overlap, or the zero rectangle.
    public func intersection(_ other: Self) -> Self {
        guard !isEmpty, !other.isEmpty else { return .zero }
        let left = max(x, other.x), bottom = max(y, other.y)
        let width = min(maxX, other.maxX) - left, height = min(maxY, other.maxY) - bottom
        guard width > 0, height > 0 else { return .zero }
        return Self(x: left, y: bottom, width: width, height: height)
    }

    /// Tests whether a nonempty rectangle lies entirely inside this one.
    public func contains(_ other: Self) -> Bool {
        !other.isEmpty && !isEmpty && x <= other.x && y <= other.y && maxX >= other.maxX && maxY >= other.maxY
    }

    /// Tests a point according to the selected view coordinate direction.
    public func contains(x px: Scalar, y py: Scalar, flipped: Bool = true) -> Bool {
        guard !isEmpty, px >= x && px < maxX else { return false }
        return flipped ? py >= y && py < maxY : py > y && py <= maxY
    }

    /// Divides a rectangle into a slice along the selected edge and the remainder.
    public func divided(amount: Scalar, edge: UInt) -> (slice: Self, remainder: Self) {
        let horizontal = edge == 0 || edge == 2
        let amount = min(amount, horizontal ? width : height)
        var slice = self, remainder = self
        switch edge {
        case 0:
            slice.width = amount
            remainder.x += amount
            remainder.width -= amount
        case 1:
            slice.height = amount
            remainder.y += amount
            remainder.height -= amount
        case 2:
            slice.x = x + (width - amount)
            slice.width = amount
            remainder.width -= amount
        default:
            slice.y = y + (height - amount)
            slice.height = amount
            remainder.height -= amount
        }
        return (slice, remainder)
    }
}

/// Converts geometry coordinates to and from the standard Foundation text representation.
public enum GeometryText {
    /// Formats a coordinate with enough significant digits to recover its value.
    public static func number<Scalar: BinaryFloatingPoint>(_ value: Scalar) -> String {
        var bytes = [CChar](repeating: 0, count: 48)
        let precision: Int32 = Scalar.significandBitCount <= Float.significandBitCount ? 9 : 17
        bytes.withUnsafeMutableBufferPointer { buffer in
            withVaList([precision, Double(value)]) { args in
                _ = vsnprintf(buffer.baseAddress, buffer.count, "%.*g", args)
            }
        }
        return bytes.withUnsafeBufferPointer { String(cString: $0.baseAddress!) }
    }

    /// Returns the first coordinates present in a string, padding with zeroes.
    public static func numbers(_ text: String, count: Int) -> [Double] {
        var values: [Double] = []
        text.withCString { bytes in
            var cursor = bytes
            while cursor.pointee != 0 && values.count < count {
                let byte = cursor.pointee
                guard (48...57).contains(byte) || byte == 43 || byte == 45 || byte == 46 else {
                    cursor = cursor.advanced(by: 1)
                    continue
                }
                var end: UnsafeMutablePointer<CChar>?
                let value = strtod(cursor, &end)
                if let end, end != cursor {
                    values.append(value)
                    cursor = UnsafePointer(end)
                } else {
                    cursor = cursor.advanced(by: 1)
                }
            }
        }
        values.append(contentsOf: repeatElement(0, count: max(0, count - values.count)))
        return values
    }
}
