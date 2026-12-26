import SwiftText

extension SizedFont {

    /// Where a glyph's outline is between two heights: for each part of a contour that is connected without going above them, how far left and right it goes.
    public func inkExtents(_ glyph: UInt16, between heights: ClosedRange<Double>) -> [ClosedRange<Double>] {
        outline(glyph).map { Self.extents(of: $0, between: heights) } ?? []
    }

    /// Curves are taken as short straight pieces. What only touches one of the heights isn't between them.
    static func extents(of outline: [PathElement], between heights: ClosedRange<Double>) -> [ClosedRange<Double>] {
        let pieces = 24
        var extents: [ClosedRange<Double>] = []
        // Those of the contour: whether it went above the heights since it started, and what it had before that.
        var part: ClosedRange<Double>?, first: ClosedRange<Double>?, wentAbove = false
        var last = Point(x: 0, y: 0), start = last

        func union(_ one: ClosedRange<Double>?, _ other: ClosedRange<Double>?) -> ClosedRange<Double>? {
            guard let one, let other else { return one ?? other }
            return min(one.lowerBound, other.lowerBound) ... max(one.upperBound, other.upperBound)
        }

        /// The contour is above the heights here, so what follows is another part.
        func endPart() {
            if wentAbove {
                if let part { extents.append(part) }
            } else {
                first = part
            }
            (part, wentAbove) = (nil, true)
        }

        func add(_ end: Point) {
            defer { last = end }
            let low = max(min(last.y, end.y), heights.lowerBound), high = min(max(last.y, end.y), heights.upperBound)
            if last.y > heights.upperBound { endPart() }
            // A level line is the edge of what others beside it are around.
            if low < high {
                let ends = [low, high].map { last.x + (end.x - last.x) * ($0 - last.y) / (end.y - last.y) }
                part = union(part, min(ends[0], ends[1]) ... max(ends[0], ends[1]))
            }
            if end.y > heights.upperBound { endPart() }
        }

        /// Goes back to where the contour started; one that isn't closed is filled as if it were.
        func close() {
            add(start)
            if let whole = union(first, part) { extents.append(whole) }
            (part, first, wentAbove) = (nil, nil, false)
        }

        for element in outline {
            let from = last
            switch element {
            case .move(let to):
                close()
                (start, last) = (to, to)
            case .line(let to):
                add(to)
            case .quadCurve(let to, let control):
                for piece in 1 ... pieces {
                    let t = Double(piece) / Double(pieces), s = 1 - t
                    add(Point(x: s * s * from.x + 2 * s * t * control.x + t * t * to.x, y: s * s * from.y + 2 * s * t * control.y + t * t * to.y))
                }
            case .curve(let to, let first, let second):
                for piece in 1 ... pieces {
                    let t = Double(piece) / Double(pieces), s = 1 - t
                    let (a, b, c, d) = (s * s * s, 3 * s * s * t, 3 * s * t * t, t * t * t)
                    add(Point(x: a * from.x + b * first.x + c * second.x + d * to.x, y: a * from.y + b * first.y + c * second.y + d * to.y))
                }
            case .close:
                close()
            }
        }
        close()
        return extents
    }
}

extension Unicode.Scalar {

    /// Whether it is written in Han characters, kana or hangul.
    public var isEastAsian: Bool {
        Self.eastAsian.contains { $0.contains(value) }
    }

    /// Those that Unicode gives these scripts. https://www.unicode.org/reports/tr24/
    private static let eastAsian: [ClosedRange<UInt32>] = [
        // Hangul.
        0x1100 ... 0x11FF, 0x302E ... 0x302F, 0x3131 ... 0x318E, 0x3200 ... 0x321E, 0x3260 ... 0x327E, 0xA960 ... 0xA97C, 0xAC00 ... 0xD7FB, 0xFFA0 ... 0xFFDC,
        // Han.
        0x2E80 ... 0x2FD5, 0x3005 ... 0x3005, 0x3007 ... 0x3007, 0x3021 ... 0x3029, 0x3038 ... 0x303B, 0x3400 ... 0x4DBF, 0x4E00 ... 0x9FFF, 0xF900 ... 0xFAD9, 0x20000 ... 0x3FFFF,
        // Hiragana and katakana.
        0x3041 ... 0x3096, 0x309D ... 0x309F, 0x30A1 ... 0x30FA, 0x30FD ... 0x30FF, 0x31F0 ... 0x31FF, 0x32D0 ... 0x32FE, 0x3300 ... 0x3357, 0xFF66 ... 0xFF6F, 0xFF71 ... 0xFF9D,
        0x1AFF0 ... 0x1B167,
    ]
}
