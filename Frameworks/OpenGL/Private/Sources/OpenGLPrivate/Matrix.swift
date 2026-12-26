import Foundation

/// A matrix as OpenGL keeps it, one column after another.
public struct Matrix: Equatable, Sendable {
    public var values: [Double]

    public init(_ values: [Double]) { self.values = values }

    /// Of rows, as they are written.
    private init(rows: [[Double]]) { values = (0..<16).map { rows[$0 % 4][$0 / 4] } }

    public static func * (a: Matrix, b: Matrix) -> Matrix {
        Matrix((0..<16).map { index in (0..<4).reduce(0) { $0 + a.values[$1 * 4 + index % 4] * b.values[index / 4 * 4 + $1] } })
    }

    public static func * (a: Matrix, v: [Double]) -> [Double] {
        (0..<4).map { row in (0..<4).reduce(0) { $0 + a.values[$1 * 4 + row] * v[$1] } }
    }

    /// Nil if it has none. By elimination, with the largest pivot of each column.
    public var inverse: Matrix? {
        var rows = (0..<4).map { row in (0..<4).map { values[$0 * 4 + row] } + (0..<4).map { $0 == row ? 1 : 0 } }
        for column in 0..<4 {
            let pivot = (column..<4).max { abs(rows[$0][column]) < abs(rows[$1][column]) }!
            guard rows[pivot][column] != 0 else { return nil }
            rows.swapAt(pivot, column)
            let scale = rows[column][column]
            rows[column] = rows[column].map { $0 / scale }
            for row in 0..<4 where row != column {
                let factor = rows[row][column]
                rows[row] = zip(rows[row], rows[column]).map { $0 - factor * $1 }
            }
        }
        return Matrix(rows: rows.map { Array($0[4...]) })
    }

    /// What a camera at `eye` sees that looks at `center`. All zeros where the directions leave it open, as on macOS.
    public static func looking(from eye: [Double], at center: [Double], up: [Double]) -> Matrix {
        let forward = unit(zip(center, eye).map { $0 - $1 })
        let side = unit(cross(forward, up))
        let top = cross(side, forward)
        func moved(_ axis: [Double]) -> Double { -zip(axis, eye).reduce(0) { $0 + $1.0 * $1.1 } }
        let back = forward.map { -$0 }
        return Matrix(rows: [side + [moved(side)], top + [moved(top)], back + [moved(back)], [0, 0, 0, 1]])
    }

    /// Nil for a view that has no size.
    public static func perspective(fieldOfView: Double, aspect: Double, near: Double, far: Double) -> Matrix? {
        let half = fieldOfView * .pi / 360
        guard far != near, aspect != 0, sin(half) != 0 else { return nil }
        let scale = cos(half) / sin(half), depth = far - near
        return Matrix(rows: [
            [scale / aspect, 0, 0, 0], [0, scale, 0, 0], [0, 0, -(far + near) / depth, -2 * near * far / depth], [0, 0, -1, 0],
        ])
    }

    /// Makes a small part of the view fill it, or nil if the part has no size.
    public static func picking(x: Double, y: Double, width: Double, height: Double, view: [Int32]) -> Matrix? {
        guard width > 0, height > 0 else { return nil }
        let left = Double(view[0]), bottom = Double(view[1]), across = Double(view[2]), up = Double(view[3])
        return Matrix(rows: [
            [across / width, 0, 0, (across + 2 * (left - x)) / width], [0, up / height, 0, (up + 2 * (bottom - y)) / height],
            [0, 0, 1, 0], [0, 0, 0, 1],
        ])
    }
}

/// Points of a scene and where they are in a window.
public struct Projection: Sendable {
    public var model: Matrix, projection: Matrix, view: [Int32]

    public init(model: [Double], projection: [Double], view: [Int32]) {
        self.model = Matrix(model)
        self.projection = Matrix(projection)
        self.view = view
    }

    /// Nil for a point that has no place.
    public func window(_ point: [Double]) -> [Double]? {
        let clip = projection * (model * (point + [1]))
        guard clip[3] != 0 else { return nil }
        let unit = clip.prefix(3).map { $0 / clip[3] * 0.5 + 0.5 }
        return [Double(view[0]) + unit[0] * Double(view[2]), Double(view[1]) + unit[1] * Double(view[3]), unit[2]]
    }

    /// The point, with its fourth coordinate, which it isn't divided by. Nil if the matrices can't be undone.
    public func scene(_ window: [Double], w: Double = 1, near: Double = 0, far: Double = 1) -> [Double]? {
        guard let undone = (projection * model).inverse else { return nil }
        let point = undone * [
            (window[0] - Double(view[0])) / Double(view[2]) * 2 - 1, (window[1] - Double(view[1])) / Double(view[3]) * 2 - 1,
            (window[2] - near) / (far - near) * 2 - 1, w,
        ]
        return point[3] == 0 ? nil : point
    }
}

func cross(_ a: [Double], _ b: [Double]) -> [Double] {
    [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
}

/// Nothing changes for a vector without a length.
func unit(_ v: [Double]) -> [Double] {
    let length = v.reduce(0) { $0 + $1 * $1 }.squareRoot()
    return length > 0 ? v.map { $0 / length } : v
}
