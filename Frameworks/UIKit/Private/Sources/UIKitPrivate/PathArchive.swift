// The bytes an archived Bezier path keeps its outline in: for each element,
// its kind and its number of points as 32-bit little-endian integers, then
// each point as two 32-bit floats. The kinds are those of Core Graphics:
// move 0, line 1, quadratic curve 2, cubic curve 3, close 4.

public enum PathArchive {
    public struct Element: Equatable, Sendable {
        public var kind: Int
        public var points: [Point]
        public init(kind: Int, points: [Point]) { self.kind = kind; self.points = points }
    }

    public struct Point: Equatable, Sendable {
        public var x: Double
        public var y: Double
        public init(x: Double, y: Double) { self.x = x; self.y = y }
    }

    /// The points each kind has.
    static func pointCount(of kind: Int) -> Int? {
        switch kind {
        case 0, 1: return 1
        case 2: return 2
        case 3: return 3
        case 4: return 0
        default: return nil
        }
    }

    public static func encode(_ elements: [Element]) -> [UInt8] {
        var bytes: [UInt8] = []
        func put(_ word: UInt32) { for shift in stride(from: 0, to: 32, by: 8) { bytes.append(UInt8(truncatingIfNeeded: word >> UInt32(shift))) } }
        for element in elements {
            put(UInt32(element.kind))
            put(UInt32(element.points.count))
            for point in element.points {
                put(Float(point.x).bitPattern)
                put(Float(point.y).bitPattern)
            }
        }
        return bytes
    }

    /// The elements of the bytes, or nil when they are not a whole outline.
    public static func decode(_ bytes: [UInt8]) -> [Element]? {
        var offset = 0
        func take() -> UInt32? {
            guard offset + 4 <= bytes.count else { return nil }
            var word: UInt32 = 0
            for index in 0..<4 { word |= UInt32(bytes[offset + index]) << UInt32(index * 8) }
            offset += 4
            return word
        }
        var elements: [Element] = []
        while offset < bytes.count {
            guard let kind = take(), let count = take(), pointCount(of: Int(kind)) == Int(count) else { return nil }
            var points: [Point] = []
            for _ in 0..<count {
                guard let x = take(), let y = take() else { return nil }
                points.append(Point(x: Double(Float(bitPattern: x)), y: Double(Float(bitPattern: y))))
            }
            elements.append(Element(kind: Int(kind), points: points))
        }
        return elements
    }
}
