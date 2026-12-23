import Testing
@testable import IOSurfacePrivate

private func layout(_ numbers: [String: Int], planes: [[String: Int]]? = nil) -> SurfaceLayout? {
    var properties = numbers.reduce(into: [String: SurfaceProperty]()) { $0["IOSurface" + $1.key] = .number($1.value) }
    if let planes {
        properties["IOSurfacePlaneInfo"] = .list(planes.map { plane in
            .record(plane.reduce(into: [:]) { $0["IOSurfacePlane" + $1.key] = .number($1.value) })
        })
    }
    return try? SurfaceLayout(properties, pageSize: 16384)
}

@Suite struct LayoutTests {
    @Test func usualValues() throws {
        let plain = try #require(layout(["Width": 100, "Height": 50]))
        #expect(plain.whole.bytesPerRow == 128 && plain.whole.bytesPerElement == 1 && plain.allocationSize == 16384)
        let colors = try #require(layout(["Width": 100, "Height": 50, "BytesPerElement": 4]))
        #expect(colors.whole.bytesPerRow == 512 && colors.allocationSize == 32768 && colors.allowsPixelSizeCasting)
        #expect(layout(["Width": 10, "Height": 100_000])?.allocationSize == 12_812_288)
        let blocks = try #require(layout(["Width": 100, "Height": 50, "BytesPerElement": 8, "ElementWidth": 4, "ElementHeight": 4]))
        #expect(blocks.whole.bytesPerRow == 256 && blocks.allocationSize == 16384)
        #expect(layout(["Width": 10, "Height": 128, "Offset": 100])?.allocationSize == 32768)
    }

    @Test func rowsAreAsLongAsTheirElements() {
        #expect(layout(["Width": 100, "Height": 50, "BytesPerElement": 4, "BytesPerRow": 401])?.whole.bytesPerRow == 401)
        #expect(layout(["Width": 100, "Height": 50, "BytesPerElement": 4, "BytesPerRow": 10]) == nil)
    }

    @Test func theLastRowMayEndEarly() {
        #expect(layout(["Width": 10, "Height": 2, "BytesPerRow": 16, "AllocSize": 26])?.allocationSize == 26)
        #expect(layout(["Width": 10, "Height": 2, "BytesPerRow": 16, "AllocSize": 25]) == nil)
        let blocks = ["Width": 16, "Height": 16, "BytesPerElement": 128, "ElementWidth": 4, "ElementHeight": 4]
        #expect(layout(blocks.merging(["AllocSize": 2048]) { $1 }) != nil)
        #expect(layout(blocks.merging(["AllocSize": 2047]) { $1 }) == nil)
    }

    @Test func aSizeIsNeeded() {
        #expect(layout(["AllocSize": 5000])?.allocationSize == 5000)
        #expect(layout(["Height": 10, "AllocSize": 4096])?.whole.height == 10)
        for numbers in [[:], ["Width": 10], ["Height": 10], ["Width": 0, "Height": 10], ["Width": -1, "Height": 10], ["Width": 10, "AllocSize": 4096],
                        ["BytesPerRow": 10, "AllocSize": 4096], ["Width": 10, "Height": 10, "AllocSize": 0], ["Width": 10, "Height": 2, "BytesPerElement": 0]] {
            #expect(layout(numbers) == nil, "\(numbers)")
        }
        #expect(throws: LayoutError.badProperty("IOSurfaceWidth")) { try SurfaceLayout(["IOSurfaceWidth": .other], pageSize: 4096) }
    }

    @Test func numbersThatOverflowAreRefused() {
        #expect(layout(["Width": .max, "Height": 2]) == nil)
        #expect(layout(["Width": 1 << 28, "Height": 2, "BytesPerElement": 1 << 28]) == nil)
        #expect(layout(["Width": 2, "Height": 2], planes: [["Width": 2, "Height": 2, "Offset": .max]]) == nil)
        #expect(layout(["Width": 2, "Height": 2], planes: [["Width": 2, "Height": 2, "Size": .max]]) == nil)
    }

    @Test func planesStartOnPages() throws {
        let video = try #require(layout(["Width": 100, "Height": 50], planes: [["Width": 100, "Height": 50], ["Width": 50, "Height": 25, "BytesPerElement": 2]]))
        #expect(video.planes.map(\.offset) == [0, 16384] && video.planes.map(\.bytesPerRow) == [128, 128] && video.allocationSize == 32768)
        #expect(video.grid(at: 1)?.width == 50 && video.grid(at: 2) == nil)
        let mixed = layout(["Width": 16, "Height": 8], planes: [["Width": 16, "Height": 8, "Offset": 256], ["Width": 16, "Height": 8]])
        #expect(mixed?.planes.map(\.offset) == [256, 16384])
    }

    @Test func planesHaveToFit() {
        let size = ["Width": 16, "Height": 8], next = ["Width": 16, "Height": 8, "Offset": 0]
        #expect(layout(size, planes: []) == nil && layout(size, planes: [[:]]) == nil && layout([:], planes: [size]) == nil)
        #expect(layout(size, planes: [next, next]) == nil)
        #expect(layout(size, planes: [["Width": 16, "Height": 8, "Size": 7 * 128 + 16]]) != nil)
        #expect(layout(size, planes: [["Width": 16, "Height": 8, "Size": 7 * 128 + 15]]) == nil)
        #expect(layout(size.merging(["AllocSize": 1024]) { $1 }, planes: [size]) != nil)
        #expect(layout(size.merging(["AllocSize": 7 * 128 + 16]) { $1 }, planes: [size]) == nil)
        #expect(layout(["Width": 4000, "Height": 4000], planes: [size])?.allocationSize == 16384)
        #expect(layout(size, planes: [["Width": 16, "Height": 8, "Base": 256]]) == nil)
    }

    @Test func components() throws {
        func read(_ lists: [String: [Int]]) -> [SurfaceComponent]? {
            try? SurfaceComponent.read(lists.reduce(into: [:]) { $0["IOSurfacePlaneComponent" + $1.key] = .list($1.value.map { .number($0) }) })
        }
        let two = try #require(read(["Names": [4, 3], "BitDepths": [8, 8], "BitOffsets": [0, 8]]))
        #expect(two.map(\.name) == [4, 3] && two.map(\.bitOffset) == [0, 8] && two.map(\.type) == [0, 0])
        #expect(read(["Names": [4], "BitDepths": [8, 8]]) == nil && read(["Names": [1, 2, 3, 4, 5]]) == nil && read([:]) == [])
    }
}

@Suite struct LockTests {
    @Test func locksAreCountedByKind() {
        var locks = SurfaceLocks()
        let write = locks.lock(0), read = locks.lock(1), other = locks.lock(2)
        #expect(write && !read && other)
        let ends = [locks.unlock(1), locks.unlock(1), locks.unlock(0), locks.unlock(0), locks.unlock(0)]
        #expect(ends == [true, false, true, true, false])
    }

    @Test func limits() {
        #expect(SurfaceLimits.align(100, for: "IOSurfaceBytesPerRow", pageSize: 4096) == 128)
        #expect(SurfaceLimits.align(100, for: "IOSurfacePlaneOffset", pageSize: 4096) == 4096)
        #expect(SurfaceLimits.align(100, for: "IOSurfaceWidth", pageSize: 4096) == 100 && SurfaceLimits.align(0, for: "IOSurfaceOffset", pageSize: 4096) == 0)
        #expect(SurfaceLimits.align(.max, for: "IOSurfaceBytesPerRow", pageSize: 4096) == .max)
        #expect(SurfaceLimits.maximum(of: "IOSurfaceWidth") == 16384 && SurfaceLimits.maximum(of: "Foo") == 0)
    }
}
