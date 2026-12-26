import Foundation
import Testing
import OpenGLPrivate

private func close(_ a: [Double], _ b: [Double], _ off: Double = 1e-6) -> Bool { a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= off } }

@Suite struct MatrixTests {
    @Test func camera() {
        let look = Matrix.looking(from: [1, 2, 3], at: [0, 0, 0], up: [0, 1, 0]).values
        #expect(close(look, [0.9486833, -0.1690308, 0.2672612, 0, 0, 0.8451542, 0.5345225, 0, -0.3162278, -0.5070925, 0.8017837, 0, 0, 0, -3.741657, 1]))
        #expect(Matrix.looking(from: [0, 0, 0], at: [0, 0, 0], up: [0, 1, 0]).values.prefix(15).allSatisfy { $0 == 0 })
    }

    @Test func views() throws {
        let perspective = try #require(Matrix.perspective(fieldOfView: 60, aspect: 1.5, near: 0.1, far: 100)).values
        #expect(close(perspective, [1.154701, 0, 0, 0, 0, 1.732051, 0, 0, 0, 0, -1.002002, -1, 0, 0, -0.2002002, 0]))
        #expect(Matrix.perspective(fieldOfView: 60, aspect: 0, near: 0.1, far: 100) == nil)
        #expect(Matrix.perspective(fieldOfView: 0, aspect: 1, near: 0.1, far: 100) == nil)
        let picking = try #require(Matrix.picking(x: 10, y: 20, width: 5, height: 6, view: [0, 0, 100, 50])).values
        #expect(close(picking, [20, 0, 0, 0, 0, 50 / 6, 0, 0, 0, 0, 1, 0, 16, 10 / 6, 0, 1]))
    }

    @Test func projection() throws {
        var identity = [Double](repeating: 0, count: 16)
        for index in 0..<4 { identity[index * 5] = 1 }
        let projection = Projection(model: identity, projection: [2, 0, 0, 0, 0, 2, 0, 0, 0, 0, -1.2, -1, 0, 0, -2.2, 0], view: [0, 0, 100, 50])
        let window = try #require(projection.window([1, 2, -3]))
        #expect(close(window, [83.3333333, 58.3333333, 0.733333333]))
        let back = try #require(projection.scene(window))
        #expect(close(back.prefix(3).map { $0 / back[3] }, [1, 2, -3]))
        #expect(projection.window([1, 2, 0]) == nil)
        #expect(close(try #require(projection.scene([30, 20, 0.4], w: 2, near: 0.2, far: 0.8)), [-0.2, -0.1, -2, 1.24242424]))
        let flat = Projection(model: identity, projection: [Double](repeating: 0, count: 16), view: [0, 0, 1, 1])
        #expect(flat.scene([0, 0, 0]) == nil)
    }
}

/// Numbers from macOS 27.0.
@Suite struct ImageTests {
    private static let ramp: [UInt8] = [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 250]

    private func scale(_ bytes: [UInt8], _ format: UInt32 = 0x1909, _ type: UInt32 = 0x1401, from: (Int, Int), to: (Int, Int), as out: UInt32 = 0x1401) throws -> [UInt8] {
        var store = PixelStore()
        store.alignment = 1
        let layout = try PixelLayout(format: format, type: out)
        var result = [UInt8](repeating: 0, count: to.0 * to.1 * layout.bytesPerPixel)
        let image = PixelImage(bytes, width: from.0, height: from.1, layout: try PixelLayout(format: format, type: type), store: store)
        image.scaled(width: to.0, height: to.1).write(to: &result, layout: layout, store: store)
        return result
    }

    @Test func sizes() throws {
        #expect(try scale(Self.ramp, from: (4, 4), to: (4, 4)) == Self.ramp)
        #expect(try scale(Self.ramp, from: (4, 4), to: (2, 2)) == [25, 45, 105, 150])
        #expect(try scale(Self.ramp, from: (4, 1), to: (8, 1)) == [7, 2, 7, 12, 17, 22, 27, 22])
        #expect(try scale(Self.ramp, from: (4, 1), to: (3, 1)) == [2, 15, 27])
        #expect(try scale(Self.ramp, from: (4, 1), to: (5, 1)) == [3, 7, 15, 23, 27])
        #expect(try scale(Self.ramp, from: (4, 1), to: (1, 1)) == [15])
        #expect(try scale(Self.ramp, from: (3, 5), to: (4, 4)) == [8, 12, 19, 23, 44, 48, 55, 59, 80, 84, 92, 95, 116, 120, 128, 132])
    }

    @Test func mipmapBases() throws {
        var store = PixelStore()
        store.alignment = 1
        let layout = try PixelLayout(format: 0x1909, type: 0x1401)
        func scale(_ bytes: [UInt8], _ from: (Int, Int), _ to: (Int, Int)) -> [UInt8] {
            var out = [UInt8](repeating: 0, count: to.0 * to.1)
            PixelImage(bytes, width: from.0, height: from.1, layout: layout, store: store).scaled(width: to.0, height: to.1, coversOnly: true)
                .write(to: &out, layout: layout, store: store)
            return out
        }
        #expect(scale([240, 0, 0], (1, 3), (1, 4)) == [240, 80, 0, 0])
        #expect(scale([0, 240, 0, 0, 0, 0, 0], (7, 1), (8, 1)) == [0, 205, 68, 0, 0, 0, 0, 0])
        #expect(scale([0, 240, 0, 0, 0], (5, 1), (4, 1)) == [48, 144, 0, 0])
        #expect(scale(Self.ramp, (3, 5), (4, 4)) == [6, 12, 19, 26, 42, 48, 55, 62, 78, 84, 91, 98, 114, 120, 127, 134])
    }

    @Test func types() throws {
        #expect(try scale(Array(Self.ramp[12...]), from: (4, 1), to: (4, 1), as: 0x1400) == [60, 65, 70, 125])
        #expect(try scale(Array(Self.ramp[..<2]), from: (2, 1), to: (2, 1), as: 0x1403) == [0, 0, 10, 10])
        #expect(try scale([0x00, 0xF8, 0xE0, 0x07], 0x1907, 0x8363, from: (2, 1), to: (1, 1)) == [127, 127, 0])
        #expect(try scale(Array(Self.ramp[10...]), 0x1907, from: (2, 1), to: (2, 1), as: 0x8363) == [111, 99, 126, 132])
        #expect(try scale([0, 10, 20, 30], 0x80E1, 0x8367, from: (1, 1), to: (1, 1)) == [0, 10, 20, 30])
        #expect(throws: UtilityError.enumerant) { try PixelLayout(format: 5, type: 0x1401) }
        #expect(throws: UtilityError.enumerant) { try PixelLayout(format: 0x1907, type: 5) }
        #expect(throws: UtilityError.operation) { try PixelLayout(format: 0x1908, type: 0x8363) }
    }

    @Test func rows() throws {
        var store = PixelStore()
        let layout = try PixelLayout(format: 0x1907, type: 0x1401)
        #expect(layout.stride(width: 3, store) == 12)
        store.rowLength = 5
        store.skippedRows = 1
        store.skippedPixels = 1
        #expect(layout.stride(width: 3, store) == 16)
        let bytes = (0..<48).map { UInt8($0) }
        let image = PixelImage(bytes, width: 1, height: 1, layout: layout, store: store)
        #expect(image.numbers == [19, 20, 21].map { $0 * 257 })
    }

    @Test func mipmaps() throws {
        #expect([3, 5, 6, 7, 8, 11, 12].map { Mipmap.size(near: $0, limit: 1024) } == [4, 4, 8, 8, 8, 8, 16])
        #expect(Mipmap.size(near: 5000, limit: 1024) == 1024)
        #expect(Mipmap.last(width: 8, height: 2) == 3)
        let layout = try PixelLayout(format: 0x1909, type: 0x1401)
        var store = PixelStore()
        store.alignment = 1
        let bytes: [UInt8] = [6, 12, 19, 26, 42, 48, 55, 62, 78, 84, 91, 98, 114, 120, 127, 134]
        var out = [UInt8](repeating: 0, count: 4)
        PixelImage(bytes, width: 4, height: 4, layout: layout, store: store).halved().write(to: &out, layout: layout, store: store)
        #expect(out == [27, 41, 99, 113])
    }
}

@Suite struct QuadricTests {
    /// Whether every face goes counterclockwise around its normals.
    private func facesNormals(_ shape: [Primitive]) -> Bool {
        shape.allSatisfy { strip in
            stride(from: 0, to: strip.corners.count - 2, by: 2).allSatisfy { first in
                let c = strip.mode == .quads ? strip.corners[(first / 4 * 4)..<(first / 4 * 4 + 4)].map { $0 } : [0, 1, 3, 2].map { strip.corners[first + $0] }
                func minus(_ a: Corner, _ b: Corner) -> [Double] { zip(a.place, b.place).map { $0 - $1 } }
                let a = minus(c[2], c[0]), b = minus(c[3], c[1])
                let normal = [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
                return c.allSatisfy { zip($0.normal!, normal).reduce(0) { $0 + $1.0 * $1.1 } >= -1e-12 } && normal.contains { abs($0) > 1e-9 }
            }
        }
    }

    @Test(arguments: [true, false], [Quadric.Normals.smooth, .flat]) func faces(_ isOutside: Bool, _ normals: Quadric.Normals) throws {
        var quadric = Quadric()
        quadric.isOutside = isOutside
        quadric.normals = normals
        #expect(facesNormals(try #require(quadric.sphere(radius: 2, slices: 7, stacks: 5))))
        #expect(facesNormals(try #require(quadric.cylinder(base: 1, top: 2, height: 3, slices: 6, stacks: 2))))
        #expect(facesNormals(try #require(quadric.disk(inner: 1, outer: 2, slices: 6, loops: 2))))
        #expect(facesNormals(try #require(quadric.disk(inner: 1, outer: 2, slices: 6, loops: 2, start: 30, sweep: -100))))
    }

    @Test func corners() throws {
        var quadric = Quadric()
        quadric.hasTexture = true
        let cylinder = try #require(quadric.cylinder(base: 1, top: 2, height: 3, slices: 4, stacks: 2))
        #expect(cylinder.count == 2)
        #expect(cylinder[0].corners.count == 10)
        #expect(close(cylinder[0].corners[3].place, [1.5, 0, 1.5]))
        #expect(close(cylinder[0].corners[3].texture!, [0.75, 0.5]))
        #expect(close(cylinder[0].corners[3].normal!, [0.9486833, 0, -0.3162278]))
        let part = try #require(quadric.disk(inner: 0, outer: 2, slices: 3, loops: 1, start: 0, sweep: 90))
        #expect(close(part[0].corners[2].place, [1, 1.7320508, 0]))
        #expect(close(part[0].corners[2].texture!, [0.75, 0.9330127]))
        quadric.normals = .none
        quadric.hasTexture = false
        #expect(quadric.sphere(radius: 1, slices: 3, stacks: 2)?.first?.corners.first == Corner([0, 0, -1]))
    }

    @Test func styles() throws {
        var quadric = Quadric()
        quadric.style = .line
        #expect(quadric.sphere(radius: 1, slices: 4, stacks: 3)?.count == 6)
        #expect(quadric.cylinder(base: 1, top: 1, height: 1, slices: 4, stacks: 2)?.count == 7)
        #expect(quadric.disk(inner: 1, outer: 2, slices: 4, loops: 2)?.count == 7)
        #expect(quadric.disk(inner: 0, outer: 2, slices: 3, loops: 1, start: 0, sweep: 90)?.count == 5)
        quadric.style = .silhouette
        #expect(quadric.cylinder(base: 1, top: 1, height: 1, slices: 4, stacks: 2)?.count == 6)
        #expect(quadric.disk(inner: 1, outer: 2, slices: 4, loops: 2)?.count == 2)
        #expect(quadric.disk(inner: 0, outer: 2, slices: 3, loops: 1, start: 0, sweep: 90)?.count == 3)
        quadric.style = .point
        #expect(quadric.sphere(radius: 1, slices: 4, stacks: 3)?.first?.corners.count == 16)
    }

    @Test func refused() {
        #expect(Quadric().sphere(radius: -1, slices: 4, stacks: 3) == nil)
        #expect(Quadric().sphere(radius: 1, slices: 1, stacks: 3) == nil)
        #expect(Quadric().cylinder(base: 1, top: 1, height: 1, slices: 4, stacks: 0) == nil)
        #expect(Quadric().disk(inner: 3, outer: 1, slices: 4, loops: 1) == nil)
    }
}
