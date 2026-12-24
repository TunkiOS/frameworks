import Foundation
import Testing
@testable import vImagePrivate

@Suite struct BuffersTests {
    @Test func copyKeepsEveryPixel() {
        let source = Image<UInt8>(width: 2, height: 2, channels: 4, Array(1...16)), result = Image<UInt8>(width: 2, height: 2, channels: 4, repeating: 0)
        #expect(Buffers.copy(source.plane, result.plane, pixelSize: 4) == Failure.none)
        #expect(result.values == source.values)
    }

    @Test func aMissingBufferIsRefused() {
        let image = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0)
        #expect(Buffers.copy(nil, image.plane, pixelSize: 4) == Failure.nullPointerArgument)
        #expect(Buffers.copy(image.plane, Plane(data: nil, height: 1, width: 1, rowBytes: 4), pixelSize: 4) == Failure.nullPointerArgument)
    }

    @Test func permuteTakesEachChannelFromItsMap() {
        let source = Image<UInt8>(width: 2, height: 1, channels: 4, [1, 2, 3, 4, 5, 6, 7, 8]), result = Image<UInt8>(width: 2, height: 1, channels: 4, repeating: 0)
        #expect(Buffers.permute(source.plane, result.plane, map: [3, 2, 1, 0]) == Failure.none)
        #expect(result.values == [4, 3, 2, 1, 8, 7, 6, 5])
    }

    @Test func permuteOfThreeChannelsLeavesItsNeighborsAlone() {
        let source = Image<UInt8>(width: 2, height: 1, channels: 3, [1, 2, 3, 4, 5, 6]), result = Image<UInt8>(width: 2, height: 1, channels: 3, repeating: 0)
        #expect(Buffers.permute(source.plane, result.plane, map: [2, 1, 0], channels: 3) == Failure.none)
        #expect(result.values == [3, 2, 1, 6, 5, 4])
    }

    @Test func permuteWorksInPlace() {
        let image = Image<UInt8>(width: 1, height: 1, channels: 4, [1, 2, 3, 4])
        #expect(Buffers.permute(image.plane, image.plane, map: [1, 0, 3, 2]) == Failure.none)
        #expect(image.values == [2, 1, 4, 3])
    }

    @Test func droppingAChannelKeepsTheOtherThree() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 4, [1, 2, 3, 4]), result = Image<UInt8>(width: 1, height: 1, channels: 3, repeating: 0)
        #expect(Buffers.dropChannel(source.plane, result.plane, skip: 0, reversed: false) == Failure.none)
        #expect(result.values == [2, 3, 4])
        #expect(Buffers.dropChannel(source.plane, result.plane, skip: 3, reversed: false) == Failure.none)
        #expect(result.values == [1, 2, 3])
        #expect(Buffers.dropChannel(source.plane, result.plane, skip: 3, reversed: true) == Failure.none)
        #expect(result.values == [3, 2, 1])
    }

    @Test func addingAlphaPutsItFirstOrLast() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 3, [1, 2, 3]), result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 0)
        #expect(Buffers.addAlpha(source.plane, alphaPlane: nil, alpha: 9, result.plane, position: 0, premultiply: false) == Failure.none)
        #expect(result.values == [9, 1, 2, 3])
        #expect(Buffers.addAlpha(source.plane, alphaPlane: nil, alpha: 9, result.plane, position: 3, premultiply: false) == Failure.none)
        #expect(result.values == [1, 2, 3, 9])
    }

    @Test func reflectionsTurnThePictureAbout() {
        let source = Image<UInt8>(width: 2, height: 2, channels: 4, Array(1...16)), result = Image<UInt8>(width: 2, height: 2, channels: 4, repeating: 0)
        #expect(Buffers.move(source.plane, result.plane, .horizontalReflection) == Failure.none)
        #expect(result.values == [5, 6, 7, 8, 1, 2, 3, 4, 13, 14, 15, 16, 9, 10, 11, 12])
        #expect(Buffers.move(source.plane, result.plane, .verticalReflection) == Failure.none)
        #expect(result.values == [9, 10, 11, 12, 13, 14, 15, 16, 1, 2, 3, 4, 5, 6, 7, 8])
        #expect(Buffers.move(source.plane, result.plane, .halfTurn) == Failure.none)
        #expect(result.values == [13, 14, 15, 16, 9, 10, 11, 12, 5, 6, 7, 8, 1, 2, 3, 4])
    }

    @Test func aQuarterTurnCounterclockwisePutsTheRightEdgeOnTop() {
        let source = Image<UInt8>(width: 2, height: 1, channels: 4, [1, 1, 1, 1, 2, 2, 2, 2]), result = Image<UInt8>(width: 1, height: 2, channels: 4, repeating: 0)
        #expect(Buffers.move(source.plane, result.plane, .quarterTurnCounterclockwise) == Failure.none)
        #expect(result.values == [2, 2, 2, 2, 1, 1, 1, 1])
        #expect(Buffers.move(source.plane, result.plane, .quarterTurnClockwise) == Failure.none)
        #expect(result.values == [1, 1, 1, 1, 2, 2, 2, 2])
    }

    @Test func allocatedRowsHoldTheirPixels() {
        let layout = Buffers.rowLayout(width: 5, bitsPerPixel: 32)
        #expect(layout.rowBytes >= 20)
        let memory = Buffers.allocate(height: 3, rowBytes: layout.rowBytes, alignment: layout.alignment)
        #expect(memory != nil)
        #expect(Int(bitPattern: memory) % layout.alignment == 0)
        free(memory)
    }
}
