import Testing
@testable import vImagePrivate

@Suite struct GeometryTests {
    let bytes = Geometry.Format(.byte, 1)

    @Test func reflectionsWorkInPlace() {
        let image = Image<UInt8>(width: 3, height: 2, [1, 2, 3, 4, 5, 6])
        #expect(Geometry.reflect(image.plane, image.plane, bytes, horizontal: true) == Failure.none)
        #expect(image.values == [3, 2, 1, 6, 5, 4])
        #expect(Geometry.reflect(image.plane, image.plane, bytes, horizontal: false) == Failure.none)
        #expect(image.values == [6, 5, 4, 3, 2, 1])
        let other = Image<UInt8>(width: 2, height: 2, repeating: 0)
        #expect(Geometry.reflect(image.plane, other.plane, bytes, horizontal: true) == Failure.bufferSizeMismatch)
    }

    @Test func aQuarterTurnPutsTheRightEdgeOnTop() {
        let source = Image<UInt8>(width: 2, height: 1, [1, 2]), result = Image<UInt8>(width: 1, height: 2, repeating: 0)
        #expect(Geometry.rotate90(source.plane, result.plane, rotation: 1, bytes, color: nil) == Failure.none)
        #expect(result.values == [2, 1])
        #expect(Geometry.rotate90(source.plane, result.plane, rotation: 3, bytes, color: nil) == Failure.none)
        #expect(result.values == [1, 2])
    }

    @Test func aTurnedPictureSitsInTheMiddleOfItsBackground() {
        let source = Image<UInt8>(width: 1, height: 1, [5]), result = Image<UInt8>(width: 3, height: 1, repeating: 0)
        var color: UInt8 = 7
        #expect(Geometry.rotate90(source.plane, result.plane, rotation: 0, bytes, color: &color) == Failure.none)
        #expect(result.values == [7, 5, 7])
    }

    @Test func scalingToTheSameSizeKeepsThePicture() {
        let source = Image<UInt8>(width: 3, height: 3, [10, 20, 30, 40, 50, 60, 70, 80, 90]), result = Image<UInt8>(width: 3, height: 3, repeating: 0)
        #expect(Geometry.scale(source.plane, result.plane, bytes, flags: 0) == Failure.none)
        #expect(result.values == source.values)
    }

    @Test func scalingOneValueGivesThatValue() {
        let source = Image<Float>(width: 2, height: 2, repeating: 0.25), result = Image<Float>(width: 5, height: 3, repeating: 0)
        #expect(Geometry.scale(source.plane, result.plane, Geometry.Format(.float, 1), flags: 0) == Failure.none)
        #expect(close(result.values, .init(repeating: 0.25, count: 15)))
        let empty = Image<Float>(width: 0, height: 0, [])
        #expect(Geometry.scale(empty.plane, result.plane, Geometry.Format(.float, 1), flags: 0) == Failure.invalidParameter)
    }

    @Test func anAffineWarpThatMovesNothingKeepsThePicture() {
        let source = Image<UInt8>(width: 3, height: 2, [10, 20, 30, 40, 50, 60]), result = Image<UInt8>(width: 3, height: 2, repeating: 0)
        let identity = Geometry.Affine(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0)
        #expect(Geometry.warp(source.plane, result.plane, bytes, identity, color: nil, flags: Flag.edgeExtend) == Failure.none)
        #expect(result.values == source.values)
        let flat = Geometry.Affine(a: 1, b: 2, c: 2, d: 4, tx: 0, ty: 0)
        #expect(Geometry.warp(source.plane, result.plane, bytes, flat, color: nil, flags: 0) == Failure.invalidParameter)
    }

    @Test func movingRightByAPixelBringsInTheBackground() {
        let source = Image<UInt8>(width: 3, height: 1, [10, 20, 30]), result = Image<UInt8>(width: 3, height: 1, repeating: 0)
        var color: UInt8 = 99
        let move = Geometry.Affine(a: 1, b: 0, c: 0, d: 1, tx: 1, ty: 0)
        #expect(Geometry.warp(source.plane, result.plane, bytes, move, color: &color, flags: Flag.backgroundColorFill) == Failure.none)
        #expect(result.values[1] == 10 && result.values[2] == 20)
    }

    @Test func aShearNeedsAFilterAndARegionInsideTheSource() {
        let source = Image<UInt8>(width: 3, height: 1, [10, 20, 30]), result = Image<UInt8>(width: 3, height: 1, repeating: 0)
        #expect(Geometry.shear(source.plane, result.plane, offsetX: 0, offsetY: 0, translate: 0, slope: 0, hasFilter: false, bytes, color: nil,
                               flags: 0, horizontal: true) == Failure.nullPointerArgument)
        #expect(Geometry.shear(source.plane, result.plane, offsetX: 1, offsetY: 0, translate: 0, slope: 0, hasFilter: true, bytes, color: nil,
                               flags: 0, horizontal: true) == Failure.roiLargerThanInputBuffer)
        #expect(Geometry.shear(source.plane, result.plane, offsetX: 0, offsetY: 0, translate: 0, slope: 0, hasFilter: true, bytes, color: nil,
                               flags: Flag.edgeExtend, horizontal: true) == Failure.none)
        #expect(result.values == source.values)
    }

    @Test func aPerspectiveMapTakesEachPointToItsOwn() throws {
        let square: [Float] = [0, 0, 1, 0, 1, 1, 0, 1]
        let same = try #require(Geometry.perspective(from: square, to: square))
        #expect(close(same, [1, 0, 0, 1, 0, 0, 0, 0, 1]))
        let moved = try #require(Geometry.perspective(from: square, to: square.enumerated().map { $1 + ($0 % 2 == 0 ? 2 : 3) }))
        #expect(close(moved, [1, 0, 0, 1, 2, 3, 0, 0, 1]))
        #expect(Geometry.perspective(from: [0, 0, 0, 0, 0, 0, 0, 0], to: square) == nil)
    }

    @Test func aPerspectiveWarpThatMovesNothingKeepsThePicture() {
        let source = Image<UInt8>(width: 2, height: 2, [10, 20, 30, 40]), result = Image<UInt8>(width: 2, height: 2, repeating: 0)
        let identity: [Float] = [1, 0, 0, 1, 0, 0, 0, 0, 1]
        for interpolation: Int32 in [0, 1] {
            #expect(Geometry.warp(source.plane, result.plane, perspective: identity, interpolation: interpolation, bytes, color: nil,
                                  flags: 0) == Failure.none)
            #expect(result.values == source.values)
        }
        #expect(Geometry.warp(source.plane, result.plane, perspective: identity, interpolation: 2, bytes, color: nil, flags: 0)
            == Failure.invalidParameter)
    }
}
