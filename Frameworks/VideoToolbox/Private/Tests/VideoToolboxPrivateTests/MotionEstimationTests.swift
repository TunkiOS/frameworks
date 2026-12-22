import Testing
@testable import VideoToolboxPrivate

/// Squares of three pixels, each of its own gray, moved by so much.
private func squares(_ format: PictureFormat = .gray8, width: Int = 256, height: Int = 128, movedBy dx: Int, _ dy: Int) -> ScratchPicture {
    let memory = ScratchPicture(width: width, height: height, format: format, color: .init(isFullRange: true))
    let bytes = format.bytesPerElement[0]
    memory.withPicture { picture in
        for y in 0..<height {
            for x in 0..<width {
                var hash = UInt32(truncatingIfNeeded: (x - dx + 300) / 3 &* 374_761_393 &+ (y - dy + 300) / 3 &* 668_265_263)
                hash = (hash ^ (hash >> 13)) &* 1_274_126_177
                for byte in 0..<bytes {
                    picture.planes[0].base.storeBytes(of: UInt8(truncatingIfNeeded: hash >> 16), toByteOffset: y * picture.planes[0].bytesPerRow + x * bytes + byte, as: UInt8.self)
                }
            }
        }
    }
    return memory
}

@Test(arguments: PictureFormat.allCases, [4, 16]) func blocksAreFoundWhereTheyWere(format: PictureFormat, blockSize: Int) throws {
    let estimator = try MotionEstimator(width: 256, height: 128, blockSize: blockSize, isExhaustive: blockSize == 16)
    let vectors = estimator.vectors(of: squares(format, movedBy: -8, 4).withPicture(estimator.luma),
                                    from: squares(format, movedBy: 0, 0).withPicture(estimator.luma))
    #expect(vectors.count == 256 * 128 / blockSize / blockSize)
    #expect(vectors[estimator.rows / 2 * estimator.columns + estimator.columns / 2] == MotionVector(x: 8, y: -4))
}

@Test func whatStaysHasNoMotion() throws {
    let estimator = try MotionEstimator(width: 256, height: 128)
    let luma = squares(movedBy: 0, 0).withPicture(estimator.luma)
    #expect(estimator.vectors(of: luma, from: luma).allSatisfy { $0 == MotionVector() })
}

@Test func picturesOfAnotherSizeAreScaled() throws {
    let estimator = try MotionEstimator(width: 256, height: 128)
    let vectors = estimator.vectors(of: squares(width: 128, height: 64, movedBy: -8, 4).withPicture(estimator.luma),
                                    from: squares(width: 128, height: 64, movedBy: 0, 0).withPicture(estimator.luma))
    #expect(vectors[4 * 16 + 8] == MotionVector(x: 16, y: -8))
}

@Test func partsOfBlocksHaveVectorsToo() throws {
    for (width, height, count) in [(100, 50, 28), (2, 2, 1), (17, 3, 2)] {
        let estimator = try MotionEstimator(width: width, height: height)
        let luma = squares(width: width, height: height, movedBy: 0, 0).withPicture(estimator.luma)
        #expect(estimator.vectors(of: luma, from: luma).count == count)
    }
}

@Test func sizesOutOfRangeAreRefused() {
    for (width, height) in [(0, 0), (1, 64), (64, 1), (16385, 64), (64, 20000)] {
        #expect(throws: Status.parameter) { try MotionEstimator(width: width, height: height) }
    }
    #expect(throws: Never.self) { try MotionEstimator(width: 16384, height: 2) }
}

@Test func numbersAreWrittenInHalfPrecision() {
    let expected: [(Int, UInt16)] = [
        (0, 0), (1, 0x3C00), (-1, 0xBC00), (2, 0x4000), (3, 0x4200), (8, 0x4800), (-4, 0xC400), (1023, 0x63FE), (2048, 0x6800),
        (2049, 0x6800), (2051, 0x6802), (4095, 0x6C00), (16384, 0x7400), (65504, 0x7BFF), (65519, 0x7BFF), (65520, 0x7C00), (-100_000, 0xFC00),
    ]
    for (value, bits) in expected { #expect(MotionVector.half(value) == bits, "\(value)") }
    #expect(MotionVector(x: 8, y: -4).halfPrecisionBits == 0xC400_4800)
}
