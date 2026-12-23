import Foundation

/// A value for each place of space, made of others.
public final class Noise: @unchecked Sendable {
    public typealias Place = SIMD3<Double>
    let value: (Place) -> Double
    public init(_ value: @escaping (Place) -> Double) { self.value = value }

    /// The value at a place of the ground, in -1...1.
    // QUIRK: a value that is no number, as a root of a negative one, is -1. Seen on macOS 27.0; pinned by "noise" in
    // the tests.
    public subscript(x: Double, y: Double) -> Double {
        let value = value(Place(x, 0, y))
        return value.isNaN ? -1 : min(max(value, -1), 1)
    }

    // MARK: Sources

    public static func constant(_ constant: Double) -> Noise { Noise { _ in constant } }

    /// 1 on shells around the origin and -1 halfway between them.
    public static func spheres(frequency: Double) -> Noise { Noise { shell(($0 * $0).sum().squareRoot() * frequency) } }
    /// The same around the axis that goes up.
    public static func cylinders(frequency: Double) -> Noise { Noise { shell(($0.x * $0.x + $0.z * $0.z).squareRoot() * frequency) } }
    private static func shell(_ distance: Double) -> Double {
        let part = distance - distance.rounded(.down)
        return 1 - 4 * min(part, 1 - part)
    }

    public static func checkerboard(size: Double) -> Noise {
        Noise { place in
            let cell = (place / size).rounded(.down)
            return cell.sum().truncatingRemainder(dividingBy: 2) == 0 ? 1 : -1
        }
    }

    public enum Shape { case perlin, billow, ridged }

    /// Smooth noise in several sizes, each finer and weaker than the one before.
    public static func coherent(_ shape: Shape, frequency: Double, octaves: Int, persistence: Double, lacunarity: Double, seed: Int32) -> Noise {
        Noise { place in
            var place = place * frequency, total = 0.0, strength = 1.0, weight = 1.0
            for octave in 0..<max(0, octaves) {
                let signal = gradientNoise(place, seed: seed &+ Int32(truncatingIfNeeded: octave))
                switch shape {
                case .perlin: total += signal * strength
                case .billow: total += (2 * abs(signal) - 1) * strength
                case .ridged:
                    // Sharp where the noise is 0, and rough only near there.
                    let ridge = (1 - abs(signal)) * (1 - abs(signal)) * weight
                    weight = min(max(2 * ridge, 0), 1)
                    total += ridge * strength
                }
                place *= lacunarity
                strength *= shape == .ridged ? 1 / max(lacunarity, 1e-9) : persistence
            }
            switch shape {
            case .perlin: return total
            case .billow: return total + 0.5
            case .ridged: return total * 1.25 - 1
            }
        }
    }

    /// Cells around random points, each with a value of its own.
    public static func voronoi(frequency: Double, displacement: Double, addsDistance: Bool, seed: Int32) -> Noise {
        Noise { place in
            let place = place * frequency, base = place.rounded(.down)
            var nearest = Double.infinity, point = Place.zero
            for z in -2...2 {
                for y in -2...2 {
                    for x in -2...2 {
                        let cell = base + Place(Double(x), Double(y), Double(z))
                        let candidate = cell + Place(random(cell, seed), random(cell, seed &+ 1), random(cell, seed &+ 2))
                        let offset = candidate - place, distance = (offset * offset).sum()
                        if distance < nearest { (nearest, point) = (distance, candidate) }
                    }
                }
            }
            return displacement * random(point.rounded(.down), seed &+ 3) + (addsDistance ? nearest.squareRoot() * 3.0.squareRoot() - 1 : 0)
        }
    }

    // MARK: Changes

    public func mapped(_ change: @escaping (Double) -> Double) -> Noise { Noise { [value] in change(value($0)) } }
    public func moved(_ change: @escaping (Place) -> Place) -> Noise { Noise { [value] in value(change($0)) } }
    public func combined(with other: Noise, _ change: @escaping (Double, Double) -> Double) -> Noise {
        Noise { [value] in change(value($0), other.value($0)) }
    }

    // QUIRK: the angles are, in turn, those around z, y and x, and turn from the second axis to the first. Seen with
    // spheres moved off the origin on macOS 27.0; pinned by "noise" in the tests.
    public func rotated(by angles: Place) -> Noise {
        func turn(_ a: Double, _ b: Double, _ angle: Double) -> (Double, Double) { (a * cos(angle) + b * sin(angle), b * cos(angle) - a * sin(angle)) }
        return moved { place in
            var place = place
            (place.x, place.y) = turn(place.x, place.y, angles.x)
            (place.z, place.x) = turn(place.z, place.x, angles.y)
            (place.y, place.z) = turn(place.y, place.z, angles.z)
            return place
        }
    }

    // QUIRK: the values are the place that is looked at, not what is added to it. Seen with constant noise on
    // macOS 27.0; pinned by "noise" in the tests.
    public func displaced(x: Noise, y: Noise, z: Noise) -> Noise { moved { Place(x.value($0), y.value($0), z.value($0)) } }

    /// Moves every place a little by noise of its own.
    public func turbulent(frequency: Double, power: Double, roughness: Int, seed: Int32) -> Noise {
        let shifts = (0..<3).map { Noise.coherent(.perlin, frequency: frequency, octaves: roughness, persistence: 0.5, lacunarity: 2, seed: seed &+ Int32($0) * 101) }
        return moved { place in place + Place(shifts[0].value(place + 0.21), shifts[1].value(place + 0.43), shifts[2].value(place + 0.77)) * power }
    }

    /// Changes values along a smooth curve through points.
    public func curved(through points: [(from: Double, to: Double)]) -> Noise {
        let points = points.sorted { $0.from < $1.from }
        guard let first = points.first, let last = points.last else { return self }
        return mapped { value in
            guard value > first.from else { return first.to }
            guard value < last.from, let next = points.firstIndex(where: { $0.from > value }) else { return last.to }
            func slope(_ index: Int) -> Double {
                let (a, b) = (points[max(0, index - 1)], points[min(points.count - 1, index + 1)])
                return (b.to - a.to) / (b.from - a.from)
            }
            let (a, b) = (points[next - 1], points[next]), width = b.from - a.from, part = (value - a.from) / width
            let (square, cube) = (part * part, part * part * part)
            return (2 * cube - 3 * square + 1) * a.to + (cube - 2 * square + part) * width * slope(next - 1)
                + (3 * square - 2 * cube) * b.to + (cube - square) * width * slope(next)
        }
    }

    /// Changes values so that they are flat near one peak and rise steeply to the next.
    public func terraced(at peaks: [Double], inverted: Bool) -> Noise {
        let peaks = peaks.sorted()
        guard let first = peaks.first, let last = peaks.last else { return self }
        return mapped { value in
            guard value > first else { return first }
            guard value < last, let next = peaks.firstIndex(where: { $0 > value }) else { return last }
            let (a, b) = (peaks[next - 1], peaks[next]), part = (value - a) / (b - a)
            return a + (b - a) * (inverted ? 1 - (1 - part) * (1 - part) : part * part)
        }
    }

    /// The noise among several that another chooses by the boundaries its value is between, mixed near them.
    public static func selected(_ noises: [Noise], by selection: Noise, boundaries: [Double], blends: [Double]) -> Noise {
        Noise { place in
            guard let first = noises.first else { return 0 }
            let value = selection.value(place)
            var result = first.value(place)
            for (index, boundary) in boundaries.enumerated() where index + 1 < noises.count {
                let blend = index < blends.count ? max(0, blends[index]) : 0
                if value < boundary - blend { break }
                let next = noises[index + 1].value(place)
                let part = blend > 0 ? min(1, (value - boundary + blend) / (2 * blend)) : 1
                result += (next - result) * part * part * (3 - 2 * part)
            }
            return result
        }
    }

    // MARK: Random places

    private static func hash(_ cell: Place, _ seed: Int32) -> UInt64 {
        var bits = UInt64(bitPattern: Int64(seed)) &* 0x9e37_79b9_7f4a_7c15
        for axis in 0..<3 {
            bits ^= UInt64(bitPattern: Int64(max(-1e15, min(1e15, cell[axis])))) &+ 0x9e37_79b9_7f4a_7c15 &+ bits << 6 &+ bits >> 2
            bits = (bits ^ bits >> 30) &* 0xbf58_476d_1ce4_e5b9
            bits = (bits ^ bits >> 27) &* 0x94d0_49bb_1331_11eb
            bits ^= bits >> 31
        }
        return bits
    }
    /// A number in 0..<1 for a cell.
    private static func random(_ cell: Place, _ seed: Int32) -> Double { Double(hash(cell, seed) >> 11) / Double(1 << 53) }

    /// Ken Perlin's gradient noise: 0 at whole numbers, and smooth between them.
    private static func gradientNoise(_ place: Place, seed: Int32) -> Double {
        let base = place.rounded(.down), part = place - base
        let ease = part * part * part * (part * (part * 6 - 15) + 10)
        func corner(_ x: Double, _ y: Double, _ z: Double) -> Double {
            let bits = hash(base + Place(x, y, z), seed)
            // A direction on the unit sphere.
            let height = Double(bits & 0xffff_ffff) / 0xffff_ffff * 2 - 1, angle = Double(bits >> 32) / 0x1_0000_0000 * 2 * .pi
            let width = (1 - height * height).squareRoot()
            return (Place(width * cos(angle), height, width * sin(angle)) * (part - Place(x, y, z))).sum()
        }
        func mix(_ a: Double, _ b: Double, _ part: Double) -> Double { a + (b - a) * part }
        func plane(_ z: Double) -> Double { mix(mix(corner(0, 0, z), corner(1, 0, z), ease.x), mix(corner(0, 1, z), corner(1, 1, z), ease.x), ease.y) }
        return 1.5 * mix(plane(0), plane(1), ease.z)
    }
}

/// The values of noise at the points of a grid.
public struct NoiseGrid {
    public let columns: Int, rows: Int
    public private(set) var values: [Float]

    // QUIRK: the points go from the origin to the size, not to the origin plus the size. Seen with spheres and three
    // origins on macOS 27.0; pinned by "noise maps" in the tests.
    public init(_ noise: Noise?, size: SIMD2<Double>, origin: SIMD2<Double>, columns: Int, rows: Int, isSeamless: Bool) {
        (self.columns, self.rows) = (max(0, columns), max(0, rows))
        values = Array(repeating: 0, count: self.columns * self.rows)
        guard let noise else { return }
        let extent = size - origin
        for row in 0..<self.rows {
            for column in 0..<self.columns {
                let part = SIMD2(Double(column) / Double(max(1, columns - 1)), Double(row) / Double(max(1, rows - 1)))
                let place = origin + extent * part
                var value = noise[place.x, place.y]
                if isSeamless {
                    // Opposite edges are the same if each value is mixed with those a whole size away.
                    let across = noise[place.x - extent.x, place.y], down = noise[place.x, place.y - extent.y]
                    let both = noise[place.x - extent.x, place.y - extent.y]
                    let top = value + (across - value) * part.x, bottom = down + (both - down) * part.x
                    value = top + (bottom - top) * part.y
                }
                values[row * self.columns + column] = Float(value)
            }
        }
    }

    /// The value of a point. One outside has that of the nearest.
    public subscript(column: Int, row: Int) -> Float {
        get { values.isEmpty ? 0 : values[index(column, row)] }
        set { if !values.isEmpty { values[index(column, row)] = min(max(newValue, -1), 1) } }
    }
    private func index(_ column: Int, _ row: Int) -> Int { min(max(row, 0), rows - 1) * columns + min(max(column, 0), columns - 1) }

    /// The value between points.
    public func value(at place: SIMD2<Float>) -> Float {
        guard place.x.isFinite, place.y.isFinite else { return 0 }
        let base = place.clamped(lowerBound: .zero, upperBound: SIMD2(Float(columns), Float(rows))).rounded(.down), part = (place - base).clamped(lowerBound: .zero, upperBound: .one)
        let column = Int(base.x), row = Int(base.y)
        let top = self[column, row] * (1 - part.x) + self[column + 1, row] * part.x
        let bottom = self[column, row + 1] * (1 - part.x) + self[column + 1, row + 1] * part.x
        return top * (1 - part.y) + bottom * part.y
    }
}
