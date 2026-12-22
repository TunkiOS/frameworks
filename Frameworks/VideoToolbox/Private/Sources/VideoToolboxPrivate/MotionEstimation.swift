/// How many pixels from a block's place in a picture its place in the reference is.
public struct MotionVector: Equatable, Sendable {
    public var x: Int
    public var y: Int

    public init(x: Int = 0, y: Int = 0) {
        self.x = x
        self.y = y
    }

    /// Both numbers in half precision, x in the lower 16 bits.
    public var halfPrecisionBits: UInt32 { UInt32(Self.half(x)) | UInt32(Self.half(y)) << 16 }

    /// A whole number's IEEE 754 binary16 bits, the nearest there are. Swift has no half
    /// precision type for Intel Macs.
    static func half(_ value: Int) -> UInt16 {
        let sign: UInt16 = value < 0 ? 0x8000 : 0
        let magnitude = value.magnitude
        guard magnitude > 0 else { return 0 }
        guard magnitude < 65520 else { return sign | 0x7C00 }
        let exponent = UInt.bitWidth - 1 - magnitude.leadingZeroBitCount
        var significand = magnitude << 10
        if exponent > 0 {
            let half: UInt = 1 << (exponent - 1), rest = significand & (half * 2 - 1)
            significand >>= exponent
            if rest > half || rest == half && significand & 1 == 1 { significand += 1 }
        }
        // A significand rounded up to the next power of two carries into the exponent.
        return sign | UInt16(UInt(exponent + 15) << 10 + (significand - 1024))
    }
}

/// A picture's brightness, at the size motion is estimated at and at a quarter of it.
public final class LumaPyramid: Sendable {
    struct Level: Sendable {
        var width: Int
        var height: Int
        var samples: [UInt8]
    }

    let full: Level
    let quarter: Level

    /// Reads a picture of any size, and scales it to this one.
    public init(_ picture: Picture, width: Int, height: Int) {
        precondition(picture.width > 0 && picture.height > 0 && width > 0 && height > 0)
        var samples = [UInt8](repeating: 0, count: width * height)
        samples.withUnsafeMutableBufferPointer { out in
            if picture.width == width, picture.height == height {
                for y in 0..<height { Self.read(picture, row: y, into: out.baseAddress! + y * width) }
            } else {
                Self.scale(picture, into: out.baseAddress!, width: width, height: height)
            }
        }
        full = Level(width: width, height: height, samples: samples)
        quarter = Self.reduce(full)
    }

    /// The luma of one of the picture's rows, in 8 bits.
    private static func read(_ picture: Picture, row: Int, into out: UnsafeMutablePointer<UInt8>) {
        let plane = picture.planes[0], line = plane.base + row * plane.bytesPerRow
        let bytes = line.assumingMemoryBound(to: UInt8.self)
        switch picture.format {
        case .gray8, .planar420, .biplanar420: UnsafeMutableRawPointer(out).copyMemory(from: line, byteCount: picture.width)
        case .biplanar420TenBit:
            // The upper byte of each little-endian sample.
            for x in 0..<picture.width { out[x] = bytes[x * 2 + 1] }
        case .bgra8:
            // BT.709's weights, out of 256.
            for x in 0..<picture.width {
                let sum = Int(bytes[x * 4]) * 18 + Int(bytes[x * 4 + 1]) * 183 + Int(bytes[x * 4 + 2]) * 55
                out[x] = UInt8(sum >> 8)
            }
        }
    }

    /// Bilinear scaling, the pictures' centers over each other.
    private static func scale(_ picture: Picture, into out: UnsafeMutablePointer<UInt8>, width: Int, height: Int) {
        func places(_ count: Int, over size: Int) -> [(first: Int, second: Int, weight: Int)] {
            (0..<count).map { index in
                let place = (Double(index) + 0.5) * Double(size) / Double(count) - 0.5
                let bounded = min(max(place, 0), Double(size - 1)), first = Int(bounded)
                return (first, min(first + 1, size - 1), Int((bounded - Double(first)) * 256))
            }
        }
        let columns = places(width, over: picture.width), rows = places(height, over: picture.height)
        var above = [UInt8](repeating: 0, count: picture.width), under = above
        for (y, row) in rows.enumerated() {
            read(picture, row: row.first, into: &above)
            read(picture, row: row.second, into: &under)
            for (x, column) in columns.enumerated() {
                let top = Int(above[column.first]) * (256 - column.weight) + Int(above[column.second]) * column.weight
                let bottom = Int(under[column.first]) * (256 - column.weight) + Int(under[column.second]) * column.weight
                out[y * width + x] = UInt8((top * (256 - row.weight) + bottom * row.weight + 32768) >> 16)
            }
        }
    }

    /// The mean of each four by four samples.
    private static func reduce(_ level: Level) -> Level {
        let width = max(level.width / 4, 1), height = max(level.height / 4, 1)
        var samples = [UInt8](repeating: 0, count: width * height)
        level.samples.withUnsafeBufferPointer { from in
            for y in 0..<height {
                for x in 0..<width {
                    var sum = 0
                    for row in 0..<4 {
                        let line = min(y * 4 + row, level.height - 1) * level.width
                        for column in 0..<4 { sum += Int(from[line + min(x * 4 + column, level.width - 1)]) }
                    }
                    samples[y * width + x] = UInt8(sum / 16)
                }
            }
        }
        return Level(width: width, height: height, samples: samples)
    }
}

/// Finds where each block of a picture was in another one.
public struct MotionEstimator: Sendable {
    /// The sizes of picture it takes.
    public static let sizes = 2...16384

    public let width: Int
    public let height: Int
    /// The length of a block's side.
    public let blockSize: Int
    /// Whether every place nearby is tried, not the likely ones alone.
    public let isExhaustive: Bool

    public init(width: Int, height: Int, blockSize: Int = 16, isExhaustive: Bool = false) throws(Status) {
        guard Self.sizes.contains(width), Self.sizes.contains(height) else { throw .parameter }
        self.width = width
        self.height = height
        self.blockSize = blockSize == 4 ? 4 : 16
        self.isExhaustive = isExhaustive
    }

    public var columns: Int { (width + blockSize - 1) / blockSize }
    public var rows: Int { (height + blockSize - 1) / blockSize }

    /// A picture's brightness at the estimator's size.
    public func luma(of picture: Picture) -> LumaPyramid { LumaPyramid(picture, width: width, height: height) }

    /// The vector of each block, row by row.
    public func vectors(of current: LumaPyramid, from reference: LumaPyramid) -> [MotionVector] {
        precondition(current.full.width == width && current.full.height == height)
        precondition(reference.full.width == width && reference.full.height == height)
        var vectors: [MotionVector] = []
        vectors.reserveCapacity(columns * rows)
        for row in 0..<rows {
            for column in 0..<columns {
                // Blocks beside each other mostly move together.
                var likely: [MotionVector] = []
                if column > 0 { likely.append(vectors[vectors.count - 1]) }
                if row > 0 {
                    likely.append(vectors[vectors.count - columns])
                    if column + 1 < columns { likely.append(vectors[vectors.count - columns + 1]) }
                }
                vectors.append(vector(column: column, row: row, likely: likely, current, reference))
            }
        }
        return vectors
    }

    private func vector(column: Int, row: Int, likely: [MotionVector], _ current: LumaPyramid, _ reference: LumaPyramid) -> MotionVector {
        // Four pixels say little on their own, so a small block is compared with what is around it.
        let side = max(blockSize, 8), margin = (side - blockSize) / 2
        return Match.search(in: current.full, reference.full, x: column * blockSize - margin, y: row * blockSize - margin, side: side) { match in
            match.consider(MotionVector())
            if match.difference == 0 { return }
            for place in likely { match.consider(place) }
            for place in Self.coarsePlaces(current.quarter, reference.quarter, x: match.x / 4, y: match.y / 4, side: side / 4) {
                match.consider(around: place, within: 3)
            }
            if isExhaustive { match.consider(around: MotionVector(), within: 16) }
            match.descend()
        }
    }

    /// The four places in the small pictures that look most alike, in full-size pixels.
    private static func coarsePlaces(_ current: LumaPyramid.Level, _ reference: LumaPyramid.Level, x: Int, y: Int, side: Int) -> [MotionVector] {
        var best: [(difference: Int, place: MotionVector)] = []
        _ = Match.search(in: current, reference, x: x, y: y, side: max(side, 4)) { match in
            let reach = 12
            for dy in -reach...reach {
                for dx in -reach...reach {
                    let place = MotionVector(x: dx, y: dy)
                    let worst = best.count < 4 ? Int.max : best[3].difference
                    guard let difference = match.difference(at: place, below: worst) else { continue }
                    best.insert((difference, MotionVector(x: dx * 4, y: dy * 4)), at: best.firstIndex { $0.difference > difference } ?? best.count)
                    if best.count > 4 { best.removeLast() }
                }
            }
        }
        return best.map(\.place)
    }
}

/// A block, and the place in the reference found to differ least from it so far.
private struct Match {
    private let current: UnsafePointer<UInt8>
    private let reference: UnsafePointer<UInt8>
    private let stride: Int
    private let pictureHeight: Int
    let x: Int
    let y: Int
    private let width: Int
    private let height: Int
    private(set) var place = MotionVector()
    private(set) var difference = Int.max

    /// Runs a search for the square at `x`, `y`, moved to be inside the picture.
    static func search(
        in current: LumaPyramid.Level, _ reference: LumaPyramid.Level, x: Int, y: Int, side: Int, _ body: (inout Match) -> Void
    ) -> MotionVector {
        current.samples.withUnsafeBufferPointer { a in
            reference.samples.withUnsafeBufferPointer { b in
                var match = Match(
                    current: a.baseAddress!, reference: b.baseAddress!, stride: current.width, pictureHeight: current.height,
                    x: min(max(x, 0), max(current.width - side, 0)), y: min(max(y, 0), max(current.height - side, 0)),
                    width: min(side, current.width), height: min(side, current.height)
                )
                body(&match)
                return match.place
            }
        }
    }

    private init(
        current: UnsafePointer<UInt8>, reference: UnsafePointer<UInt8>, stride: Int, pictureHeight: Int, x: Int, y: Int, width: Int, height: Int
    ) {
        self.current = current
        self.reference = reference
        self.stride = stride
        self.pictureHeight = pictureHeight
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    /// The sum of the absolute differences at a place, if the place is in the reference and it is
    /// less than `limit`. The distance counts too, so that of two places as good the nearer is found.
    func difference(at place: MotionVector, below limit: Int) -> Int? {
        let left = x + place.x, top = y + place.y
        guard left >= 0, top >= 0, left + width <= stride, top + height <= pictureHeight else { return nil }
        var sum = abs(place.x) + abs(place.y)
        for row in 0..<height {
            let a = current + (y + row) * stride + x, b = reference + (top + row) * stride + left
            for column in 0..<width { sum += abs(Int(a[column]) - Int(b[column])) }
            if sum >= limit { return nil }
        }
        return sum
    }

    mutating func consider(_ place: MotionVector) {
        guard let found = difference(at: place, below: difference) else { return }
        difference = found
        self.place = place
    }

    mutating func consider(around center: MotionVector, within reach: Int) {
        for dy in -reach...reach {
            for dx in -reach...reach { consider(MotionVector(x: center.x + dx, y: center.y + dy)) }
        }
    }

    /// Moves a pixel at a time while that makes it better.
    mutating func descend() {
        for _ in 0..<32 {
            let from = place
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] { consider(MotionVector(x: from.x + dx, y: from.y + dy)) }
            if place == from { return }
        }
    }
}
