import Foundation

/// A corner of something to draw.
public struct Corner: Equatable, Sendable {
    public var place: [Double]
    public var normal: [Double]?
    public var texture: [Double]?

    public init(_ place: [Double], normal: [Double]? = nil, texture: [Double]? = nil) {
        self.place = place
        self.normal = normal
        self.texture = texture
    }
}

/// What `glBegin` and `glEnd` enclose.
public struct Primitive: Equatable, Sendable {
    public enum Mode: UInt32, Sendable {
        case points, lines, lineLoop, lineStrip, triangles, triangleStrip, triangleFan, quads, quadStrip, polygon
    }
    public var mode: Mode
    public var corners: [Corner]
}

/// Spheres, cylinders and disks (`GLUquadric`).
///
/// They go around the z axis from +y toward +x. Texture coordinates and the lines of each style were compared with macOS 27.0.
public struct Quadric: Sendable {
    public enum Style: Int32, Sendable { case point = 100010, line, fill, silhouette }
    public enum Normals: Int32, Sendable { case smooth = 100000, flat, none }

    public var style = Style.fill
    public var normals = Normals.smooth
    /// Whether the normals and front faces are on the outside.
    public var isOutside = true
    public var hasTexture = false

    public init() {}

    /// Rows of corners, from one end to the other. Each goes around, and ends where it began if the shape is closed.
    private struct Grid {
        var rows: [[Corner]]
        var isClosed: Bool
        /// The rows whose outline is drawn, and whether a silhouette has the lines between the rows too.
        var ends: [Int]
        var spokesInSilhouette: Bool
    }

    /// Nil if the numbers make no sphere.
    public func sphere(radius: Double, slices: Int, stacks: Int) -> [Primitive]? {
        guard slices >= 2, stacks >= 1, radius >= 0 else { return nil }
        let rows = (0...stacks).map { stack in
            let height = -Double.pi / 2 + .pi * Double(stack) / Double(stacks)
            let isPole = stack == 0 || stack == stacks
            let across = isPole ? 0 : cos(height), up = stack == 0 ? -1 : isPole ? 1 : sin(height)
            return (0...slices).map { slice in
                let (x, y) = Self.around(slice, slices)
                let normal = [x * across, y * across, up]
                return Corner(normal.map { $0 * radius }, normal: normal,
                              texture: [1 - Double(slice) / Double(slices), Double(stack) / Double(stacks)])
            }
        }
        return draw(Grid(rows: rows, isClosed: true, ends: Array(0...stacks), spokesInSilhouette: true))
    }

    /// Nil if the numbers make no cylinder.
    public func cylinder(base: Double, top: Double, height: Double, slices: Int, stacks: Int) -> [Primitive]? {
        guard slices >= 2, stacks >= 1, base >= 0, top >= 0, height >= 0 else { return nil }
        let slant = unit([height, base - top])
        let rows = (0...stacks).map { stack in
            let part = Double(stack) / Double(stacks), radius = base + (top - base) * part
            return (0...slices).map { slice in
                let (x, y) = Self.around(slice, slices)
                return Corner([x * radius, y * radius, height * part], normal: [x * slant[0], y * slant[0], slant[1]],
                              texture: [1 - Double(slice) / Double(slices), part])
            }
        }
        return draw(Grid(rows: rows, isClosed: true, ends: [0, stacks], spokesInSilhouette: true))
    }

    /// A disk or, with a sweep, a part of one. Nil if the numbers make none.
    public func disk(inner: Double, outer: Double, slices: Int, loops: Int, start: Double = 0, sweep: Double = 360) -> [Primitive]? {
        guard slices >= 2, loops >= 1, outer > 0, inner >= 0, inner <= outer else { return nil }
        let isClosed = abs(sweep) >= 360
        let first = isClosed ? start : sweep < 0 ? start + sweep : start, extent = isClosed ? 360 : abs(sweep)
        let rows = (0...loops).map { loop in
            let radius = loop == loops ? inner : outer - (outer - inner) * Double(loop) / Double(loops)
            return (0...slices).map { slice in
                let (x, y) = start == 0 && isClosed ? Self.around(slice, slices)
                    : Self.direction((first + extent * Double(slice) / Double(slices)) * .pi / 180)
                return Corner([x * radius, y * radius, 0], normal: [0, 0, 1],
                              texture: [x * radius / outer / 2 + 0.5, y * radius / outer / 2 + 0.5])
            }
        }
        return draw(Grid(rows: rows, isClosed: isClosed, ends: [0, loops], spokesInSilhouette: !isClosed))
    }

    private static func direction(_ angle: Double) -> (Double, Double) { (sin(angle), cos(angle)) }

    /// The last is the first again, exactly.
    private static func around(_ slice: Int, _ slices: Int) -> (Double, Double) {
        slice == slices ? (0, 1) : direction(2 * .pi * Double(slice) / Double(slices))
    }

    private func draw(_ grid: Grid) -> [Primitive] {
        let rows = grid.rows.map { $0.map(fitted) }
        let count = rows[0].count - 1
        switch style {
        case .point: return [Primitive(mode: .points, corners: rows.flatMap { $0.prefix(grid.isClosed ? count : count + 1) })]
        case .fill: return zip(rows, rows.dropFirst()).flatMap(band)
        case .line, .silhouette:
            func hasSize(_ row: [Corner]) -> Bool { row.contains { $0.place[0] != 0 || $0.place[1] != 0 } }
            let drawn = style == .line ? Array(rows.indices) : grid.ends
            var lines = drawn.map { rows[$0] }.filter(hasSize).map { Primitive(mode: .lineStrip, corners: $0) }
            if style == .line || grid.spokesInSilhouette {
                let spokes = grid.isClosed ? Array(0..<count) : style == .line ? Array(0...count) : [0, count]
                lines += spokes.map { spoke in Primitive(mode: .lineStrip, corners: rows.map { $0[spoke] }) }
            }
            return lines
        }
    }

    private func fitted(_ corner: Corner) -> Corner {
        var corner = corner
        corner.normal = normals == .none ? nil : isOutside ? corner.normal : corner.normal?.map { -$0 }
        if !hasTexture { corner.texture = nil }
        return corner
    }

    /// The faces between two rows. Flat ones each have the normal of their middle.
    private func band(_ low: [Corner], _ high: [Corner]) -> [Primitive] {
        let (first, second) = isOutside ? (low, high) : (high, low)
        guard normals == .flat else {
            return [Primitive(mode: .quadStrip, corners: zip(first, second).flatMap { [$0, $1] })]
        }
        return [Primitive(mode: .quads, corners: (0..<low.count - 1).flatMap { index in
            let face = [first[index], second[index], second[index + 1], first[index + 1]]
            let normal = unit(face.reduce([0, 0, 0]) { sum, corner in zip(sum, corner.normal!).map { $0 + $1 } })
            return face.map { Corner($0.place, normal: normal, texture: $0.texture) }
        })]
    }
}
