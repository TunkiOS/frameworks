import Foundation
import SceneCore

/// A mesh: its vertices, and the triangles of each of its parts.
public struct ShapeMesh: Equatable, Sendable {

    public var positions: [SIMD3<Float>] = []
    public var normals: [SIMD3<Float>] = []
    public var textureCoordinates: [SIMD2<Float>] = []

    /// Three indices a triangle, for each part, which can have a material of its own.
    public var parts: [[UInt32]] = []

    public init() {}

    /// The vertices' numbers one after another: position, normal, then texture coordinates.
    public var interleaved: [Float] {
        var result: [Float] = []
        result.reserveCapacity(positions.count * 8)
        for i in positions.indices {
            let p = positions[i], n = normals[i], t = textureCoordinates[i]
            result += [p.x, p.y, p.z, n.x, n.y, n.z, t.x, t.y]
        }
        return result
    }

    /// The corners of the smallest box around the vertices.
    public var bounds: (min: SIMD3<Float>, max: SIMD3<Float>)? {
        guard let first = positions.first else { return nil }
        return positions.reduce((first, first)) { (pointwiseMin($0.0, $1), pointwiseMax($0.1, $1)) }
    }

    fileprivate mutating func add(_ position: Vector3, _ normal: Vector3, _ u: Double, _ v: Double) {
        positions.append(SIMD3<Float>(position))
        normals.append(SIMD3<Float>(normal.normalized))
        textureCoordinates.append(SIMD2(Float(u), Float(v)))
    }

    /// A sheet of vertices, `columns` + 1 across and `rows` + 1 up in each, and the triangles between them. Triangles
    /// without an area are left out. `isTurned` faces them the other way.
    fileprivate mutating func addSheet(columns: Int, rows: Int, part: Int, isTurned: Bool = false,
                                       _ vertex: (Double, Double) -> (Vector3, Vector3)) {
        let first = UInt32(positions.count)
        for column in 0...columns {
            for row in 0...rows {
                let u = Double(column) / Double(columns), v = Double(row) / Double(rows)
                let (position, normal) = vertex(u, v)
                add(position, normal, u, 1 - v)
            }
        }
        while parts.count <= part { parts.append([]) }
        let height = UInt32(rows + 1)
        for column in 0..<UInt32(columns) {
            for row in 0..<UInt32(rows) {
                let a = first + column * height + row, b = a + 1, c = a + height, d = c + 1
                addTriangle(a, d, b, part, isTurned)
                addTriangle(a, c, d, part, isTurned)
            }
        }
    }

    /// The same with the vertices going across first, then up.
    fileprivate mutating func addRows(columns: Int, rows: Int, part: Int, _ vertex: (Double, Double) -> (Vector3, Vector3)) {
        let first = UInt32(positions.count), width = UInt32(columns + 1)
        for row in 0...rows {
            for column in 0...columns {
                let u = Double(column) / Double(columns), v = Double(row) / Double(rows)
                let (position, normal) = vertex(u, v)
                add(position, normal, u, 1 - v)
            }
        }
        while parts.count <= part { parts.append([]) }
        for row in 0..<UInt32(rows) {
            for column in 0..<UInt32(columns) {
                let a = first + row * width + column, c = a + width
                addTriangle(a, a + 1, c + 1, part, false)
                addTriangle(a, c + 1, c, part, false)
            }
        }
    }

    private mutating func addTriangle(_ a: UInt32, _ b: UInt32, _ c: UInt32, _ part: Int, _ isTurned: Bool) {
        func close(_ i: UInt32, _ j: UInt32) -> Bool {
            let d = positions[Int(i)] - positions[Int(j)]
            return (d * d).sum() < 1e-14
        }
        guard !close(a, b), !close(b, c), !close(a, c) else { return }
        parts[part] += isTurned ? [a, c, b] : [a, b, c]
    }

    /// Gives normals to a mesh with none, each vertex's the average of its triangles'.
    public static func normals(positions: [SIMD3<Float>], triangles: [UInt32]) -> [SIMD3<Float>] {
        var sums = [Vector3](repeating: .zero, count: positions.count)
        for i in stride(from: 0, to: triangles.count - 2, by: 3) {
            let corners = (Int(triangles[i]), Int(triangles[i + 1]), Int(triangles[i + 2]))
            guard max(corners.0, corners.1, corners.2) < positions.count else { continue }
            let a = Vector3(positions[corners.0])
            let normal = (Vector3(positions[corners.1]) - a).cross(Vector3(positions[corners.2]) - a)
            sums[corners.0] += normal
            sums[corners.1] += normal
            sums[corners.2] += normal
        }
        return sums.map { SIMD3<Float>($0.normalized) }
    }
}

// MARK: - Shapes

extension ShapeMesh {

    /// A rectangle in the xy plane, facing +z, its corners rounded by a radius.
    public static func plane(width: Double, height: Double, widthSegments: Int = 1, heightSegments: Int = 1,
                             cornerRadius: Double = 0, cornerSegments: Int = 10) -> ShapeMesh {
        var mesh = ShapeMesh()
        let radius = min(cornerRadius, width / 2, height / 2)
        guard radius > 0 else {
            mesh.addRows(columns: max(widthSegments, 1), rows: max(heightSegments, 1), part: 0) { u, v in
                (Vector3((u - 0.5) * width, (v - 0.5) * height, 0), Vector3(0, 0, 1))
            }
            return mesh
        }
        // The outline of the corners, joined to the middle.
        mesh.parts = [[]]
        let steps = max(cornerSegments, 1)
        func add(_ x: Double, _ y: Double) {
            mesh.add(Vector3(x, y, 0), Vector3(0, 0, 1), x / width + 0.5, 0.5 - y / height)
        }
        add(0, 0)
        for corner in 0..<4 {
            let x = (corner == 0 || corner == 3 ? 1 : -1) * (width / 2 - radius)
            let y = (corner < 2 ? 1 : -1) * (height / 2 - radius)
            for step in 0...steps {
                let angle = (Double(corner) + Double(step) / Double(steps)) * .pi / 2
                add(x + cos(angle) * radius, y + sin(angle) * radius)
            }
        }
        let rim = UInt32(mesh.positions.count - 1)
        for i in 0..<rim { mesh.parts[0] += [0, i + 1, (i + 1) % rim + 1] }
        return mesh
    }

    /// A box around the origin, its edges and corners rounded by a radius: one part, faces front (+z), right, back,
    /// left, top, bottom.
    public static func box(width: Double, height: Double, length: Double, chamferRadius: Double = 0,
                           widthSegments: Int = 1, heightSegments: Int = 1, lengthSegments: Int = 1, chamferSegments: Int = 10) -> ShapeMesh {
        var mesh = ShapeMesh()
        let half = Vector3(width, height, length) / 2
        let radius = max(min(chamferRadius, half.x, half.y, half.z), 0)
        let faces: [(across: Vector3, up: Vector3, columns: Int, rows: Int)] = [
            (Vector3(1, 0, 0), Vector3(0, 1, 0), widthSegments, heightSegments),
            (Vector3(0, 0, -1), Vector3(0, 1, 0), lengthSegments, heightSegments),
            (Vector3(-1, 0, 0), Vector3(0, 1, 0), widthSegments, heightSegments),
            (Vector3(0, 0, 1), Vector3(0, 1, 0), lengthSegments, heightSegments),
            (Vector3(1, 0, 0), Vector3(0, 0, -1), widthSegments, lengthSegments),
            (Vector3(1, 0, 0), Vector3(0, 0, 1), widthSegments, lengthSegments),
        ]
        for face in faces {
            let normal = face.across.cross(face.up)
            let columns = max(face.columns, 1), rows = max(face.rows, 1)
            guard radius > 0 else {
                mesh.addSheet(columns: columns, rows: rows, part: 0) { u, v in
                    ((face.across * (2 * u - 1) + face.up * (2 * v - 1) + normal) * half, normal)
                }
                continue
            }
            // Half of each rounded edge belongs to each of the faces beside it.
            let steps = max(chamferSegments / 2, 1)
            func places(_ segments: Int, _ size: Double) -> [Double] {
                let inner = size - radius
                let edge = (0..<steps).map { inner + radius * tan(.pi / 4 * Double($0 + 1) / Double(steps)) }
                return edge.reversed().map { -$0 } + (0...segments).map { inner * (2 * Double($0) / Double(segments) - 1) } + edge
            }
            let xs = places(columns, abs((face.across * half).sum())), ys = places(rows, abs((face.up * half).sum()))
            mesh.addSheet(columns: xs.count - 1, rows: ys.count - 1, part: 0) { u, v in
                let x = xs[Int((u * Double(xs.count - 1)).rounded())], y = ys[Int((v * Double(ys.count - 1)).rounded())]
                let point = face.across * x + face.up * y + normal * half
                let core = half - Vector3(repeating: radius)
                let inner = Vector3(min(max(point.x, -core.x), core.x), min(max(point.y, -core.y), core.y), min(max(point.z, -core.z), core.z))
                let outward = (point - inner).normalized
                return (inner + outward * radius, outward)
            }
        }
        return mesh
    }

    /// A pyramid on the xz plane, its point up: four sides, then the base, a part each.
    public static func pyramid(width: Double, height: Double, length: Double,
                               widthSegments: Int = 1, heightSegments: Int = 1, lengthSegments: Int = 1) -> ShapeMesh {
        var mesh = ShapeMesh()
        let x = width / 2, z = length / 2, top = Vector3(0, height, 0)
        let corners = [Vector3(-x, 0, z), Vector3(x, 0, z), Vector3(x, 0, -z), Vector3(-x, 0, -z)]
        for side in 0..<4 {
            let a = corners[side], b = corners[(side + 1) % 4]
            let normal = (b - a).cross(top - a)
            mesh.addSheet(columns: max(side % 2 == 0 ? widthSegments : lengthSegments, 1), rows: max(heightSegments, 1), part: side) { u, v in
                ((a + (b - a) * u) * (1 - v) + top * v, normal)
            }
        }
        mesh.addRows(columns: max(widthSegments, 1), rows: max(lengthSegments, 1), part: 4) { u, v in
            (Vector3((2 * u - 1) * x, 0, (2 * v - 1) * z), Vector3(0, -1, 0))
        }
        return mesh
    }

    /// The surface a line makes turning about the y axis, from -z over -x, or over +x when `isMirrored`. `profile` gives the
    /// distance from the axis, the height and the normal's two parts, up the line.
    private mutating func addTurned(segments: Int, profile: [(Double, Double, Double, Double)], part: Int, isMirrored: Bool = false) {
        addSheet(columns: max(segments, 3), rows: profile.count - 1, part: part) { u, v in
            let point = profile[Int((v * Double(profile.count - 1)).rounded())]
            let angle = u * 2 * .pi
            let around = Vector3(isMirrored ? sin(angle) : -sin(angle), 0, -cos(angle))
            return (around * point.0 + Vector3(0, point.1, 0), around * point.2 + Vector3(0, point.3, 0))
        }
    }

    /// A ball of rings and slices.
    public static func sphere(radius: Double, segments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        let count = max(segments, 3)
        mesh.addTurned(segments: count, profile: (0...count).map {
            let angle = (Double($0) / Double(count) - 0.5) * .pi
            // The ends are on the axis, so that the triangles there have no area.
            let out = $0 == 0 || $0 == count ? 0 : cos(angle)
            return (radius * out, radius * sin(angle), out, sin(angle))
        }, part: 0)
        return mesh
    }

    /// A ball of triangles of about one size, from an icosahedron.
    public static func geodesicSphere(radius: Double, segments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        mesh.parts = [[]]
        let golden = (1 + 5.0.squareRoot()) / 2
        let corners = [(-1, golden, 0), (1, golden, 0), (-1, -golden, 0), (1, -golden, 0), (0, -1, golden), (0, 1, golden),
                       (0, -1, -golden), (0, 1, -golden), (golden, 0, -1), (golden, 0, 1), (-golden, 0, -1), (-golden, 0, 1)]
            .map { Vector3($0.0, $0.1, $0.2).normalized }
        let faces = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
                     (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
        let steps = max(segments / 3, 1)
        for face in faces {
            let a = corners[face.0], b = corners[face.1], c = corners[face.2]
            let first = UInt32(mesh.positions.count)
            let center = a + b + c, middle = atan2(center.x, center.z) / (2 * .pi) + 0.5
            for row in 0...steps {
                for column in 0...(steps - row) {
                    let u = Double(column) / Double(steps), v = Double(row) / Double(steps)
                    let direction = (a * (1 - u - v) + b * u + c * v).normalized
                    // A face over the seam goes on past the texture's edge, and doesn't go back across all of it.
                    let across = atan2(direction.x, direction.z) / (2 * .pi) + 0.5
                    mesh.add(direction * radius, direction, across - (across - middle).rounded(), 0.5 - asin(direction.y) / .pi)
                }
            }
            func index(_ row: Int, _ column: Int) -> UInt32 { first + UInt32(row * (steps + 1) - row * (row - 1) / 2 + column) }
            for row in 0..<steps {
                for column in 0..<(steps - row) {
                    mesh.parts[0] += [index(row, column), index(row, column + 1), index(row + 1, column)]
                    if column < steps - row - 1 {
                        mesh.parts[0] += [index(row, column + 1), index(row + 1, column + 1), index(row + 1, column)]
                    }
                }
            }
        }
        return mesh
    }

    /// A cone, or a cylinder when both radii are the same: the side, then an end for each radius above 0, the top
    /// first, a part each.
    public static func cone(topRadius: Double, bottomRadius: Double, height: Double, radialSegments: Int, heightSegments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        let rows = max(heightSegments, 1)
        mesh.addTurned(segments: radialSegments, profile: (0...rows).map {
            let v = Double($0) / Double(rows)
            // QUIRK: the side's normals are level, whatever its slope. Observed on macOS 27 with a cone of four sides; pinned by
            // the cone in SceneKitPrivateTests.
            return (bottomRadius + (topRadius - bottomRadius) * v, (v - 0.5) * height, 1, 0)
        }, part: 0)
        if topRadius > 0 { mesh.addRing(inner: 0, outer: topRadius, y: height / 2, isTop: true, segments: radialSegments) }
        if bottomRadius > 0 { mesh.addRing(inner: 0, outer: bottomRadius, y: -height / 2, isTop: false, segments: radialSegments) }
        return mesh
    }

    private mutating func addRing(inner: Double, outer: Double, y: Double, isTop: Bool, segments: Int) {
        let normal = isTop ? 1.0 : -1.0
        let first = positions.count
        addTurned(segments: segments, profile: [(outer, y, 0, normal), (inner, y, 0, normal)], part: parts.count, isMirrored: !isTop)
        for i in first..<positions.count {
            textureCoordinates[i] = SIMD2(0.5 - positions[i].z / Float(2 * outer), 0.5 - positions[i].x / Float(2 * outer) * Float(normal))
        }
    }

    /// A pipe: its outside, its inside, its top and its bottom, a part each.
    public static func tube(innerRadius: Double, outerRadius: Double, height: Double, radialSegments: Int, heightSegments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        let rows = max(heightSegments, 1)
        func side(_ v: Double) -> Double { (v - 0.5) * height }
        mesh.addTurned(segments: radialSegments, profile: (0...rows).map { (outerRadius, side(Double($0) / Double(rows)), 1, 0) }, part: 0)
        // The inside goes down, which faces it inward.
        let first = mesh.positions.count
        mesh.addTurned(segments: radialSegments, profile: (0...rows).map { (innerRadius, -side(Double($0) / Double(rows)), -1, 0) }, part: 1)
        for i in first..<mesh.positions.count { mesh.textureCoordinates[i] = 1 - mesh.textureCoordinates[i] }
        mesh.addRing(inner: innerRadius, outer: outerRadius, y: height / 2, isTop: true, segments: radialSegments)
        mesh.addRing(inner: innerRadius, outer: outerRadius, y: -height / 2, isTop: false, segments: radialSegments)
        return mesh
    }

    /// A cylinder with half a ball at each end; the height is the whole's.
    public static func capsule(capRadius: Double, height: Double, radialSegments: Int, heightSegments: Int, capSegments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        let middle = max(height / 2 - capRadius, 0), caps = max(capSegments, 1), rows = max(heightSegments, 1)
        var profile: [(Double, Double, Double, Double)] = []
        for i in 0...caps {
            let angle = (Double(i) / Double(caps) - 1) * .pi / 2
            let out = i == 0 ? 0 : cos(angle)
            profile.append((capRadius * out, capRadius * sin(angle) - middle, out, sin(angle)))
        }
        for i in 0...rows { profile.append((capRadius, (2 * Double(i) / Double(rows) - 1) * middle, 1, 0)) }
        for i in 0...caps {
            let angle = Double(i) / Double(caps) * .pi / 2
            let out = i == caps ? 0 : cos(angle)
            profile.append((capRadius * out, capRadius * sin(angle) + middle, out, sin(angle)))
        }
        mesh.addTurned(segments: radialSegments, profile: profile, part: 0)
        // A texture goes up the balls and the side by their share of the height.
        let share = Float(height > 0 ? min(capRadius / height, 0.5) : 0.5)
        let up = (0...caps).map { share * Float($0) / Float(caps) } + (0...rows).map { share + (1 - 2 * share) * Float($0) / Float(rows) }
            + (0...caps).map { 1 - share + share * Float($0) / Float(caps) }
        for i in mesh.positions.indices { mesh.textureCoordinates[i].y = 1 - up[i % up.count] }
        return mesh
    }

    /// A ring around the y axis.
    public static func torus(ringRadius: Double, pipeRadius: Double, ringSegments: Int, pipeSegments: Int) -> ShapeMesh {
        var mesh = ShapeMesh()
        let count = max(pipeSegments, 3)
        mesh.addTurned(segments: ringSegments, profile: (0...count).map {
            let angle = Double($0) / Double(count) * 2 * .pi - .pi
            return (ringRadius + pipeRadius * cos(angle), pipeRadius * sin(angle), cos(angle), sin(angle))
        }, part: 0)
        return mesh
    }

    /// A level surface of ten by ten squares. One with no size is as wide as a renderer can show.
    public static func floor(width: Double, length: Double) -> ShapeMesh {
        var mesh = ShapeMesh()
        let x = width > 0 ? width : 2000, z = length > 0 ? length : 2000
        mesh.addRows(columns: 10, rows: 10, part: 0) { u, v in
            (Vector3((u - 0.5) * x, 0, (0.5 - v) * z), Vector3(0, 1, 0))
        }
        return mesh
    }

    /// Outlines given thickness: the front, the back and the sides, a part each; with no depth, the front alone.
    /// Outlines within others are holes. The front and back edges slope by `chamferRadius`.
    public static func extrusion(of outlines: [[SIMD2<Double>]], depth: Double, chamferRadius: Double = 0,
                                 chamfersFront: Bool = true, chamfersBack: Bool = true) -> ShapeMesh {
        var mesh = ShapeMesh()
        let outlines = outlines.map(Self.withoutRepeats).filter { $0.count > 2 }
        guard !outlines.isEmpty else { return mesh }
        // An outline inside an odd number of others is a hole, and goes round the other way.
        let turned: [[SIMD2<Double>]] = outlines.enumerated().map { index, outline in
            let depth = outlines.enumerated().filter { $0.offset != index && contains($0.element, outline[0]) }.count
            return (area(outline) > 0) == (depth % 2 == 0) ? outline : outline.reversed()
        }
        let points = turned.flatMap { $0 }
        let low = points.reduce(points[0]) { pointwiseMin($0, $1) }, high = points.reduce(points[0]) { pointwiseMax($0, $1) }
        let size = pointwiseMax(high - low, SIMD2(repeating: 1e-9))
        let chamfer = min(max(chamferRadius, 0), depth / 2)
        let faces: [(z: Double, isFront: Bool, inset: Double)] = depth > 0
            ? [(depth / 2, true, chamfersFront ? chamfer : 0), (-depth / 2, false, chamfersBack ? chamfer : 0)] : [(0, true, 0)]
        for face in faces {
            let contours = turned.map { inset($0, by: face.inset) }
            let flat = contours.flatMap { $0 }
            let first = UInt32(mesh.positions.count)
            for point in flat {
                let place = (point - low) / size
                mesh.add(Vector3(point.x, point.y, face.z), Vector3(0, 0, face.isFront ? 1 : -1), place.x, 1 - place.y)
            }
            mesh.parts.append(Triangulation.triangulate(contours.map { $0.map { SIMD2<Float>($0) } }).flatMap { triangle -> [UInt32] in
                let a = flat[triangle.x], b = flat[triangle.y], c = flat[triangle.z]
                let isLeft = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) > 0
                let corners = isLeft == face.isFront ? [triangle.x, triangle.y, triangle.z] : [triangle.x, triangle.z, triangle.y]
                return corners.map { first + UInt32($0) }
            })
        }
        guard depth > 0 else { return mesh }
        mesh.parts.append([])
        let front = chamfersFront ? chamfer : 0, back = chamfersBack ? chamfer : 0
        var bands: [(from: (z: Double, inset: Double), to: (z: Double, inset: Double))] = [((-depth / 2 + back, 0), (depth / 2 - front, 0))]
        if back > 0 { bands.append(((-depth / 2, back), (-depth / 2 + back, 0))) }
        if front > 0 { bands.append(((depth / 2 - front, 0), (depth / 2, front))) }
        for contour in turned {
            for band in bands {
                let lower = inset(contour, by: band.from.inset), upper = inset(contour, by: band.to.inset)
                for i in contour.indices {
                    let j = (i + 1) % contour.count
                    let a = Vector3(lower[i].x, lower[i].y, band.from.z), b = Vector3(lower[j].x, lower[j].y, band.from.z)
                    let c = Vector3(upper[j].x, upper[j].y, band.to.z), d = Vector3(upper[i].x, upper[i].y, band.to.z)
                    let normal = (c - a).cross(d - b)
                    guard normal.length > 0 else { continue }
                    let first = UInt32(mesh.positions.count)
                    let u = Double(i) / Double(contour.count), next = Double(i + 1) / Double(contour.count)
                    mesh.add(a, normal, u, 1)
                    mesh.add(b, normal, next, 1)
                    mesh.add(c, normal, next, 0)
                    mesh.add(d, normal, u, 0)
                    mesh.parts[mesh.parts.count - 1] += [first, first + 1, first + 2, first, first + 2, first + 3]
                }
            }
        }
        return mesh
    }

    private static func withoutRepeats(_ outline: [SIMD2<Double>]) -> [SIMD2<Double>] {
        var result: [SIMD2<Double>] = []
        func isSame(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> Bool { let d = a - b; return (d * d).sum() < 1e-16 }
        for point in outline where result.last.map({ !isSame($0, point) }) ?? true { result.append(point) }
        while result.count > 1, isSame(result[0], result[result.count - 1]) { result.removeLast() }
        return result
    }

    private static func area(_ outline: [SIMD2<Double>]) -> Double {
        outline.indices.reduce(0) {
            let a = outline[$1], b = outline[($1 + 1) % outline.count]
            return $0 + (a.x * b.y - b.x * a.y) / 2
        }
    }

    private static func contains(_ outline: [SIMD2<Double>], _ p: SIMD2<Double>) -> Bool {
        var isInside = false
        for i in outline.indices {
            let a = outline[i], b = outline[(i + 1) % outline.count]
            if (a.y > p.y) != (b.y > p.y), p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x { isInside.toggle() }
        }
        return isInside
    }

    /// An outline that goes round to the left, moved in on itself.
    private static func inset(_ outline: [SIMD2<Double>], by distance: Double) -> [SIMD2<Double>] {
        guard distance > 0 else { return outline }
        func left(_ a: SIMD2<Double>, _ b: SIMD2<Double>) -> SIMD2<Double> {
            let d = b - a, length = (d * d).sum().squareRoot()
            return SIMD2(-d.y, d.x) / length
        }
        return outline.indices.map { i in
            let before = outline[(i + outline.count - 1) % outline.count], point = outline[i], after = outline[(i + 1) % outline.count]
            let a = left(before, point), b = left(point, after)
            // Where the two moved sides meet, kept from running away at a sharp corner.
            let turn = 1 + (a * b).sum()
            return point + (a + b) * (distance / max(turn, 0.25))
        }
    }

    /// The points of a cubic curve after its start, close enough that none is further from it than a flatness.
    public static func flatten(from a: SIMD2<Double>, _ b: SIMD2<Double>, _ c: SIMD2<Double>, to d: SIMD2<Double>, flatness: Double) -> [SIMD2<Double>] {
        func size(_ v: SIMD2<Double>) -> Double { (v * v).sum().squareRoot() }
        let bend = max(size(a - 2 * b + c), size(b - 2 * c + d))
        let steps = min(max(Int((0.75 * bend / max(flatness, 1e-4)).squareRoot().rounded(.up)), 1), 64)
        return (1...steps).map {
            let t = Double($0) / Double(steps), s = 1 - t
            let start = a * (s * s * s) + b * (3 * s * s * t)
            return start + c * (3 * s * t * t) + d * (t * t * t)
        }
    }
}
