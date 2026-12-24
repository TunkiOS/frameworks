import Testing
@testable import vImagePrivate

@Suite struct MorphologyTests {
    @Test func theGreatestOfANeighborhoodSpreadsAPeak() {
        let source = Image<UInt8>(width: 3, height: 3, [0, 0, 0, 0, 9, 0, 0, 0, 0]), result = Image<UInt8>(width: 3, height: 3, repeating: 1)
        #expect(Morphology.extreme8(source.plane, result.plane, x: 0, y: 0, height: 3, width: 3, flags: 0, channels: 1, largest: true) == Failure.none)
        #expect(result.values == .init(repeating: 9, count: 9))
        #expect(Morphology.extreme8(source.plane, result.plane, x: 0, y: 0, height: 3, width: 3, flags: 0, channels: 1, largest: false) == Failure.none)
        #expect(result.values == .init(repeating: 0, count: 9))
    }

    @Test func dilatingWithAFlatKernelIsTheGreatest() {
        let source = Image<UInt8>(width: 3, height: 3, [0, 0, 0, 0, 9, 0, 0, 0, 0]), result = Image<UInt8>(width: 3, height: 3, repeating: 1)
        let kernel = [UInt8](repeating: 0, count: 9)
        #expect(Morphology.shape8(source.plane, result.plane, x: 0, y: 0, kernel: kernel, height: 3, width: 3, flags: 0, channels: 1,
                                  largest: true) == Failure.none)
        #expect(result.values == .init(repeating: 9, count: 9))
        #expect(Morphology.shape8(source.plane, result.plane, x: 0, y: 0, kernel: nil, height: 3, width: 3, flags: 0, channels: 1,
                                  largest: true) == Failure.nullPointerArgument)
    }
}

@Suite struct ConvolutionTests {
    @Test func aKernelOfOneInTheMiddleChangesNothing() {
        let source = Image<UInt8>(width: 3, height: 2, [1, 2, 3, 4, 5, 6]), result = Image<UInt8>(width: 3, height: 2, repeating: 0)
        let kernel: [Int16] = [0, 0, 0, 0, 1, 0, 0, 0, 0]
        #expect(Convolution.integer(source.plane, result.plane, x: 0, y: 0, kernel: kernel, height: 3, width: 3, divisor: 1, bias: nil,
                                    background: Convolution.background(0), channels: 1, flags: Flag.edgeExtend) == Failure.none)
        #expect(result.values == source.values)
    }

    @Test func aBoxOverOneValueGivesThatValue() {
        let source = Image<UInt8>(width: 4, height: 4, repeating: 77), result = Image<UInt8>(width: 4, height: 4, repeating: 0)
        #expect(Convolution.blur(source.plane, result.plane, x: 0, y: 0, height: 3, width: 3, background: Convolution.background(0),
                                 channels: 1, tent: false, flags: Flag.edgeExtend) == Failure.none)
        #expect(result.values == source.values)
        #expect(Convolution.blur(source.plane, result.plane, x: 0, y: 0, height: 3, width: 3, background: Convolution.background(0),
                                 channels: 1, tent: true, flags: Flag.edgeExtend) == Failure.none)
        #expect(result.values == source.values)
    }

    @Test func aKernelOfEvenSizeIsRefused() {
        let image = Image<UInt8>(width: 4, height: 4, repeating: 0)
        #expect(Convolution.blur(image.plane, image.plane, x: 0, y: 0, height: 2, width: 3, background: Convolution.background(0),
                                 channels: 1, tent: false, flags: Flag.edgeExtend) == Failure.invalidKernelSize)
    }
}

@Suite struct HistogramTests {
    @Test func countingPutsEachByteInItsBin() {
        let source = Image<UInt8>(width: 4, height: 1, [0, 7, 7, 255])
        var histogram = [UInt](repeating: 99, count: 256)
        #expect(Histogram.calculate8(source.plane, into: &histogram) == Failure.none)
        #expect(histogram[0] == 1 && histogram[7] == 2 && histogram[255] == 1)
        #expect(histogram.reduce(0, +) == 4)
    }

    @Test func floatsAreCountedInBinsAcrossTheirRange() {
        let source = Image<Float>(width: 5, height: 1, [-1, 0, 0.49, 0.5, 2])
        var histogram = [UInt](repeating: 99, count: 2)
        #expect(Histogram.calculateF(source.plane, into: &histogram, entries: 2, least: 0, greatest: 1) == Failure.none)
        #expect(histogram == [3, 2])
        #expect(Histogram.calculateF(source.plane, into: &histogram, entries: 2, least: 1, greatest: 1) == Failure.invalidParameter)
    }

    @Test func equalizingSendsEachLevelToItsShareOfThePixels() {
        let source = Image<UInt8>(width: 4, height: 1, [0, 0, 255, 255]), result = Image<UInt8>(width: 4, height: 1, repeating: 9)
        #expect(Histogram.adjust8(.equalize, source.plane, result.plane, channels: 1, flags: 0) == Failure.none)
        #expect(result.values == [128, 128, 255, 255])
    }

    @Test func stretchingSpreadsTheLevelsInUse() {
        let source = Image<UInt8>(width: 3, height: 1, [10, 20, 30]), result = Image<UInt8>(width: 3, height: 1, repeating: 9)
        #expect(Histogram.adjust8(.stretch, source.plane, result.plane, channels: 1, flags: 0) == Failure.none)
        #expect(result.values == [0, 127, 255])
        #expect(Histogram.adjust8(.stretch, source.plane, result.plane, channels: 1, flags: Flag.leaveAlphaUnchanged) == Failure.unknownFlagsBit)
    }

    @Test func alphaIsLeftWhenAsked() {
        let source = Image<UInt8>(width: 2, height: 1, channels: 4, [5, 10, 10, 10, 6, 30, 30, 30])
        let result = Image<UInt8>(width: 2, height: 1, channels: 4, repeating: 9)
        #expect(Histogram.adjust8(.stretch, source.plane, result.plane, channels: 4, flags: Flag.leaveAlphaUnchanged) == Failure.none)
        #expect(result.values == [5, 0, 0, 0, 6, 255, 255, 255])
    }

    @Test func matchingAPicturesOwnHistogramChangesNothing() {
        let source = Image<UInt8>(width: 4, height: 1, [0, 0, 255, 255]), result = Image<UInt8>(width: 4, height: 1, repeating: 9)
        var wanted = [UInt](repeating: 0, count: 256)
        (wanted[0], wanted[255]) = (2, 2)
        #expect(Histogram.specify8(source.plane, result.plane, wanted: wanted, flags: 0) == Failure.none)
        #expect(result.values == source.values)
        #expect(Histogram.specify8(source.plane, result.plane, wanted: UnsafePointer<UInt>?.none, flags: 0) == Failure.nullPointerArgument)
    }

    @Test func aTableIsLookedUpForEachChannelThatHasOne() {
        let source = Image<UInt8>(width: 1, height: 1, channels: 4, [1, 2, 3, 4]), result = Image<UInt8>(width: 1, height: 1, channels: 4, repeating: 9)
        let inverse = (0..<256).map { UInt8(255 - $0) }
        inverse.withUnsafeBufferPointer { table in
            #expect(Histogram.lookup8(source.plane, result.plane, tables: [nil, table.baseAddress, nil, table.baseAddress], required: false,
                                      flags: 0) == Failure.none)
            #expect(Histogram.lookup8(source.plane, result.plane, tables: [nil], required: true, flags: 0) == Failure.nullPointerArgument)
        }
        #expect(result.values == [1, 253, 3, 251])
    }

    @Test func aFloatTableIsReadBetweenItsEntries() {
        let source = Image<Float>(width: 3, height: 1, [0, 0.5, 5]), result = Image<Float>(width: 3, height: 1, repeating: 9)
        let table: [Float] = [0, 10, 20]
        #expect(Histogram.interpolatedLookup(source.plane, result.plane, table: table, entries: 2, greatest: 1, least: 0, flags: 0) == Failure.none)
        #expect(close(result.values, [0, 5, 10]))
    }
}
