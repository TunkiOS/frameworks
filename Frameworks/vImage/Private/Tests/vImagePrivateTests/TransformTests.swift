import Foundation
import Testing
@testable import vImagePrivate

@Suite struct TransformTests {
    @Test func aMatrixMixesTheChannels() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 4, [1, 2, 3, 4]), result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 9)
        // Each row is an input's weights in the four outputs: this turns the channels about.
        let reverse: [Int16] = [0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0]
        #expect(Transform.multiply8(source.plane, result.plane, matrix: reverse, outputs: 4, divisor: 1, preBias: nil, postBias: nil) == Failure.none)
        #expect(result.values == [4, 3, 2, 1])
        #expect(Transform.multiply8(source.plane, result.plane, matrix: nil, outputs: 4, divisor: 1, preBias: nil, postBias: nil)
            == Failure.nullPointerArgument)
    }

    @Test func theDivisorRoundsAndTheResultIsKeptInAByte() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 4, [3, 100, 200, 255]), result = Image<UInt8>(width: 1, height: 1, repeating: 9)
        let halves: [Int16] = [1, 0, 0, 0]
        #expect(Transform.multiply8(source.plane, result.plane, matrix: halves, outputs: 1, divisor: 2, preBias: nil, postBias: nil) == Failure.none)
        #expect(result.values == [2])
        let sum: [Int16] = [1, 1, 1, 1], bias: [Int32] = [-1000]
        #expect(Transform.multiply8(source.plane, result.plane, matrix: sum, outputs: 1, divisor: 1, preBias: nil, postBias: nil) == Failure.none)
        #expect(result.values == [255])
        #expect(Transform.multiply8(source.plane, result.plane, matrix: sum, outputs: 1, divisor: 1, preBias: nil, postBias: bias) == Failure.none)
        #expect(result.values == [0])
    }

    @Test func planesMayBeBothSourceAndDestination() {
        let a = Image<Float>(width: 2, height: 1, [1, 2]), b = Image<Float>(width: 2, height: 1, [10, 20])
        // Two inputs, two outputs: the planes change places.
        let swap: [Float] = [0, 1, 1, 0]
        #expect(Transform.multiplyF(planes: [a.plane, b.plane], into: [a.plane, b.plane], matrix: swap, preBias: nil, postBias: nil) == Failure.none)
        #expect(a.values == [10, 20] && b.values == [1, 2])
        #expect(Transform.multiplyF(planes: [], into: [a.plane], matrix: swap, preBias: nil, postBias: nil) == Failure.invalidParameter)
        #expect(Transform.multiplyF(planes: nil, into: [a.plane], matrix: swap, preBias: nil, postBias: nil) == Failure.nullPointerArgument)
    }

    @Test func aPowerCurveKeepsTheSign() throws {
        let square = try #require(Transform.Gamma(power: 2, kind: 0))
        #expect(square(0.5) == 0.25)
        #expect(square(-0.5) == -0.25)
        #expect(Transform.Gamma(power: 2, kind: 12) == nil)
        #expect(Transform.Gamma(power: 2, kind: -1) == nil)
    }

    @Test func theFixedCurvesAreOfValuesFromZeroToOne() throws {
        let linear = try #require(Transform.Gamma(power: 0, kind: 6)), encoded = try #require(Transform.Gamma(power: 0, kind: 7))
        #expect(linear(1) == 1 && linear(2) == 1 && linear(-1) == 0)
        #expect(abs(linear(0.04045) - 0.04045 / 12.92) < 1e-7)
        for value: Float in [0.001, 0.2, 0.5, 0.9] { #expect(abs(encoded(linear(value)) - value) < 1e-5) }
        let fixed = try #require(Transform.Gamma(power: 99, kind: 3))
        #expect(abs(fixed(0.5) - Float(pow(0.5, 1.8))) < 1e-6)
    }

    @Test func gammaGoesBetweenBytesAndFloats() throws {
        let same = try #require(Transform.Gamma(power: 1, kind: 0))
        let bytes = Image<UInt8>(width: 3, height: 1, [0, 51, 255]), floats = Image<Float>(width: 3, height: 1, repeating: 9)
        #expect(Transform.gamma(bytes.plane, floats.plane, same, .bytesToFloats) == Failure.none)
        #expect(close(floats.values, [0, 0.2, 1]))
        let back = Image<UInt8>(width: 3, height: 1, repeating: 9)
        #expect(Transform.gamma(floats.plane, back.plane, same, .floatsToBytes) == Failure.none)
        #expect(back.values == bytes.values)
        #expect(Transform.gamma(floats.plane, back.plane, nil, .floatsToBytes) == Failure.nullPointerArgument)
    }

    @Test func aCurveInTwoPiecesIsALineBelowItsBoundary() {
        let source = Image<Float>(width: 2, height: 1, [0.1, 0.5]), result = Image<Float>(width: 2, height: 1, repeating: 9)
        #expect(Transform.piecewiseGammaF(source.plane, result.plane, exponential: [1, 0, 0.5], gamma: 2, linear: [3, 1], boundary: 0.25,
                                          flags: 0) == Failure.none)
        #expect(close(result.values, [1.3, 0.75]))
    }

    @Test func polynomialsInPiecesKeepValuesWithinTheirBoundaries() {
        let source = Image<Float>(width: 3, height: 1, [0.25, 2, -5]), result = Image<Float>(width: 3, height: 1, repeating: 9)
        let line: [Float] = [1, 2], boundaries: [Float] = [0, 1]
        line.withUnsafeBufferPointer { line in
            let pieces: [UnsafePointer<Float>?] = [line.baseAddress]
            #expect(Transform.piecewisePolynomial(source.plane, result.plane, coefficients: pieces, boundaries: boundaries, order: 1,
                                                  log2segments: 0, .floats) == Failure.none)
            #expect(Transform.piecewisePolynomial(source.plane, result.plane, coefficients: pieces, boundaries: boundaries, order: 1,
                                                  log2segments: 17, .floats) == Failure.invalidParameter)
        }
        #expect(close(result.values, [1.5, 3, 1]))
    }

    @Test func tablesGiveEachSampleItsEntry() {
        let bytes = Image<UInt8>(width: 2, height: 1, [0, 1]), three = Image<UInt8>(width: 2, height: 1, channels: 3, repeating: 9)
        var entries = [UInt32](repeating: 0, count: 256)
        entries.withUnsafeMutableBytes { raw in
            for i in 0..<4 { (raw[i], raw[4 + i]) = (UInt8(10 + i), UInt8(20 + i)) }
        }
        #expect(Transform.lookup(bytes.plane, three.plane, table: entries, .bytesToThree) == Failure.none)
        #expect(three.values == [11, 12, 13, 21, 22, 23])
        let floats = Image<Float>(width: 3, height: 1, [-1, 0.5, 7]), result = Image<UInt8>(width: 3, height: 1, repeating: 9)
        let table = (0..<4096).map { UInt8($0 >> 4) }
        #expect(Transform.lookup(floats.plane, result.plane, table: table, .floatsToBytes) == Failure.none)
        #expect(result.values == [0, 128, 255])
        #expect(Transform.lookup(floats.plane, result.plane, table: nil, .floatsToBytes) == Failure.nullPointerArgument)
    }

    @Test func aGridIsReadBetweenItsPoints() throws {
        let data: [UInt16] = [0, 65535], counts: [UInt8] = [2]
        let (made, failure) = Transform.Grid.make(data: data, inputs: 1, outputs: 1, entries: counts, hint: 2)
        #expect(failure == Failure.none)
        let grid = try #require(made)
        let source = Image<Float>(width: 3, height: 1, [0, 0.25, 1]), result = Image<Float>(width: 3, height: 1, repeating: 9)
        #expect(Transform.lookup({ _ in source.plane }, { _ in result.plane }, hasPlanes: true, grid: grid, method: 1, flags: 0) == Failure.none)
        #expect(close(result.values, [0, 0.25, 1]))
        #expect(Transform.lookup({ _ in source.plane }, { _ in result.plane }, hasPlanes: true, grid: grid, method: 3, flags: 0)
            == Failure.invalidParameter)
        #expect(Transform.Grid.make(data: data, inputs: 1, outputs: 1, entries: counts, hint: 0).1 == Failure.invalidParameter)
        #expect(Transform.Grid.make(data: data, inputs: 1, outputs: 1, entries: [1], hint: 2).1 == Failure.invalidParameter)
        #expect(Transform.Grid.make(data: nil, inputs: 1, outputs: 1, entries: counts, hint: 2).1 == Failure.nullPointerArgument)
    }

    @Test func floodFillStopsAtOtherValues() {
        let pixels: [UInt8] = [0, 1, 0,
                               1, 0, 1,
                               0, 1, 0]
        var value: UInt8 = 5
        // By its sides the middle touches nothing like itself.
        let sides = Image<UInt8>(width: 3, height: 3, pixels)
        #expect(Transform.floodFill(sides.plane, seedX: 1, seedY: 1, value: &value, bytes: 1, connectivity: 4, flags: 0) == Failure.none)
        #expect(sides.values == [0, 1, 0, 1, 5, 1, 0, 1, 0])
        // By its corners it touches all four.
        let corners = Image<UInt8>(width: 3, height: 3, pixels)
        #expect(Transform.floodFill(corners.plane, seedX: 1, seedY: 1, value: &value, bytes: 1, connectivity: 8, flags: 0) == Failure.none)
        #expect(corners.values == [5, 1, 5, 1, 5, 1, 5, 1, 5])
    }

    @Test func floodFillChecksItsSeedAndItsNeighbors() {
        let image = Image<UInt8>(width: 2, height: 2, repeating: 0)
        var value: UInt8 = 5
        #expect(Transform.floodFill(image.plane, seedX: 2, seedY: 0, value: &value, bytes: 1, connectivity: 4, flags: 0) == Failure.invalidOffsetX)
        #expect(Transform.floodFill(image.plane, seedX: 0, seedY: 2, value: &value, bytes: 1, connectivity: 4, flags: 0) == Failure.invalidOffsetY)
        #expect(Transform.floodFill(image.plane, seedX: 0, seedY: 0, value: &value, bytes: 1, connectivity: 6, flags: 0) == Failure.invalidParameter)
        #expect(Transform.floodFill(image.plane, seedX: 0, seedY: 0, value: &value, bytes: 1, connectivity: 4, flags: 0) == Failure.none)
        #expect(image.values == [5, 5, 5, 5])
    }
}
