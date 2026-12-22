import Testing
@testable import VideoToolboxPrivate

private func bgra(_ width: Int, _ height: Int, color: PictureColor = .init(isFullRange: true), _ pixel: (Int, Int) -> UInt32) -> ScratchPicture {
    let memory = ScratchPicture(width: width, height: height, format: .bgra8, color: color)
    for y in 0..<height {
        for x in 0..<width {
            memory.withPicture { $0.planes[0].base.storeBytes(of: pixel(x, y).littleEndian, toByteOffset: y * $0.planes[0].bytesPerRow + x * 4, as: UInt32.self) }
        }
    }
    return memory
}

private func bytes(_ memory: ScratchPicture, _ x: Int = 0, _ y: Int = 0, plane: Int = 0) -> [Int] {
    memory.withPicture { picture in
        let size = picture.format.bytesPerElement[plane], from = picture.planes[plane]
        return (0..<size).map { Int(from.base.load(fromByteOffset: y * from.bytesPerRow + x * size + $0, as: UInt8.self)) }
    }
}

private func near(_ value: [Int], _ expected: [Int], within tolerance: Int = 2) -> Bool {
    value.count == expected.count && zip(value, expected).allSatisfy { abs($0 - $1) <= tolerance }
}

/// Runs a body with two pictures.
private func with(_ source: ScratchPicture, _ destination: ScratchPicture, _ body: (Picture, Picture) throws(Status) -> Void) throws {
    try source.withPicture { (from) throws(Status) in
        try destination.withPicture { (into) throws(Status) in try body(from, into) }
    }
}

@Test func picturesOfTheSameKindAreCopied() throws {
    let source = bgra(5, 3) { UInt32($0 + $1 * 16) }
    let result = ScratchPicture(width: 5, height: 3, format: .bgra8, color: .init(isFullRange: true))
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().transfer(from, into: into) }
    #expect(bytes(result, 4, 2) == [36, 0, 0, 0])
}

@Test func blackIsEachFormats() {
    func black(_ format: PictureFormat, isFullRange: Bool) -> [[Int]] {
        let memory = ScratchPicture(width: 4, height: 4, format: format, color: .init(isFullRange: isFullRange))
        memory.withPicture { $0.fillWithBlack() }
        return (0..<format.planeCount).map { bytes(memory, plane: $0) }
    }
    #expect(black(.bgra8, isFullRange: true) == [[0, 0, 0, 255]])
    #expect(black(.gray8, isFullRange: true) == [[0]])
    #expect(black(.planar420, isFullRange: false) == [[16], [128], [128]])
    #expect(black(.biplanar420, isFullRange: true) == [[0], [128, 128]])
    #expect(black(.biplanar420TenBit, isFullRange: false) == [[0, 16], [0, 128, 0, 128]])
}

// The colors are what VTPixelTransferSession gave on macOS 27.0.1.

private func converted(_ blue: Int, _ green: Int, _ red: Int, from: (UInt8, UInt8), to: (UInt8, UInt8)) throws -> [Int] {
    let source = bgra(2, 2, color: .init(primaries: from.0, transferFunction: from.1, isFullRange: true)) { _, _ in
        UInt32(blue | green << 8 | red << 16) | 200 << 24
    }
    var options = TransferOptions()
    options.color = PictureColor(primaries: to.0, transferFunction: to.1)
    let result = ScratchPicture(width: 2, height: 2, format: .bgra8, color: .init(isFullRange: true))
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().transfer(from, into: into, options: options) }
    return bytes(result, 1, 1)
}

@Test func primariesConvertThroughAPowerCurve() throws {
    #expect(near(try converted(0, 0, 255, from: (1, 1), to: (9, 1)), [31, 65, 201, 200]))
    #expect(near(try converted(100, 150, 200, from: (1, 1), to: (9, 1)), [108, 153, 181, 200]))
    #expect(near(try converted(50, 100, 200, from: (1, 1), to: (12, 1)), [60, 105, 186, 200]))
    #expect(near(try converted(255, 255, 255, from: (1, 1), to: (12, 1)), [255, 255, 255, 200]))
    #expect(near(try converted(0, 0, 255, from: (12, 1), to: (1, 1)), [0, 0, 255, 200]))
    #expect(near(try converted(20, 150, 255, from: (1, 8), to: (1, 1)), [69, 194, 255, 200]))
    #expect(near(try converted(20, 150, 255, from: (1, 1), to: (1, 1)), [20, 150, 255, 200], within: 0))
}

@Test func onlyWideGamutPrimariesMoveColors() throws {
    for primaries: UInt8 in [5, 6, 11, 2] {
        #expect(try converted(50, 100, 200, from: (1, 1), to: (primaries, 1)) == [50, 100, 200, 200])
    }
    // And a picture that doesn't say what its colors are keeps them.
    #expect(try converted(50, 100, 200, from: (2, 1), to: (9, 1)) == [50, 100, 200, 200])
    #expect(try converted(50, 100, 200, from: (1, 2), to: (9, 1)) == [50, 100, 200, 200])
}

@Test func highDynamicRangeIsNotToneMapped() {
    #expect(throws: Status.pixelTransferNotSupported) { try converted(50, 100, 200, from: (9, 16), to: (1, 1)) }
    #expect(throws: Status.pixelTransferNotSupported) { try converted(50, 100, 200, from: (1, 1), to: (9, 18)) }
}

#if os(macOS) || os(Linux)
private func transferred(_ source: ScratchPicture, to format: PictureFormat, _ color: PictureColor, width: Int = 16, height: Int = 16,
                         _ change: (inout TransferOptions) -> Void = { _ in }) throws -> ScratchPicture {
    var options = TransferOptions()
    change(&options)
    let result = ScratchPicture(width: width, height: height, format: format, color: color)
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().transfer(from, into: into, options: options) }
    return result
}

@Test func redIsMadeYUVWithTheMatrixAskedFor() throws {
    let red = bgra(16, 16) { _, _ in 0xFFFF_0000 }
    let standard = try transferred(red, to: .biplanar420, .init())
    #expect(near(bytes(standard, 4, 4) + bytes(standard, 2, 2, plane: 1), [63, 102, 241]))
    let full = try transferred(red, to: .biplanar420, .init(isFullRange: true))
    #expect(near(bytes(full, 4, 4) + bytes(full, 2, 2, plane: 1), [54, 99, 255]))
    let older = try transferred(red, to: .biplanar420, .init()) { $0.matrix = 6 }
    #expect(near(bytes(older, 4, 4) + bytes(older, 2, 2, plane: 1), [81, 90, 240]))
    let ultra = try transferred(red, to: .biplanar420, .init()) { $0.matrix = 9 }
    #expect(near(bytes(ultra, 4, 4) + bytes(ultra, 2, 2, plane: 1), [74, 97, 240]))
}

@Test func yuvChangesItsMatrix() throws {
    let red = try transferred(bgra(16, 16) { _, _ in 0xFFFF_0000 }, to: .biplanar420, .init(matrix: 6)) { $0.matrix = 6 }
    let result = try transferred(red, to: .biplanar420, .init()) { $0.matrix = 1 }
    #expect(near(bytes(result, 4, 4) + bytes(result, 2, 2, plane: 1), [62, 102, 239], within: 3))
}

@Test func bigUntaggedYUVAndSmallAreReadAlike() throws {
    for size in [16, 720] {
        let memory = ScratchPicture(width: size, height: size, format: .biplanar420, color: .init())
        memory.withPicture { picture in
            let luma = picture.planes[0], chroma = picture.planes[1]
            for y in 0..<size { (luma.base + y * luma.bytesPerRow).initializeMemory(as: UInt8.self, repeating: 81, count: size) }
            for y in 0..<(size / 2) {
                for x in 0..<(size / 2) {
                    chroma.base.storeBytes(of: UInt16(90 | 240 << 8).littleEndian, toByteOffset: y * chroma.bytesPerRow + x * 2, as: UInt16.self)
                }
            }
        }
        let result = try transferred(memory, to: .bgra8, .init(isFullRange: true), width: size, height: size)
        #expect(near(bytes(result, 4, 4), [0, 24, 255, 255]))
    }
}

@Test func letterboxHasBlackBars() throws {
    let white = bgra(16, 4) { _, _ in 0xFFFF_FFFF }
    let result = try transferred(white, to: .biplanar420, .init(), width: 8, height: 8) { $0.mode = .letterbox }
    #expect((0..<8).map { bytes(result, 6, $0)[0] > 200 } == [false, false, true, true, false, false, false, false])
    #expect(bytes(result, 0, 0) == [16])
}

@Test func rotationConvertsAndScales() throws {
    let source = bgra(64, 32) { x, _ in x < 32 ? 0xFF00_0000 : 0xFFFF_FFFF }
    var rotation = PictureRotation()
    rotation.turn = .clockwise
    let result = ScratchPicture(width: 16, height: 16, format: .biplanar420, color: .init())
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().rotate(from, by: rotation, into: into) }
    #expect(near(bytes(result, 8, 2), [16]) && near(bytes(result, 8, 13), [235]))
}
#endif

// The corners were observed with VTPixelRotationSession on macOS.
@Test(arguments: [
    (PictureRotation.Turn.none, false, false, [[0, 0], [63, 0], [0, 31], [63, 31]]),
    (.none, true, false, [[63, 0], [0, 0], [63, 31], [0, 31]]),
    (.none, false, true, [[0, 31], [63, 31], [0, 0], [63, 0]]),
    (.clockwise, false, false, [[0, 31], [0, 0], [63, 31], [63, 0]]),
    (.clockwise, true, false, [[0, 0], [0, 31], [63, 0], [63, 31]]),
    (.clockwise, false, true, [[63, 31], [63, 0], [0, 31], [0, 0]]),
    (.half, false, false, [[63, 31], [0, 31], [63, 0], [0, 0]]),
    (.half, true, false, [[0, 31], [63, 31], [0, 0], [63, 0]]),
    (.counterclockwise, false, false, [[63, 0], [63, 31], [0, 0], [0, 31]]),
    (.counterclockwise, true, false, [[63, 31], [63, 0], [0, 31], [0, 0]]),
    (.counterclockwise, false, true, [[0, 0], [0, 31], [63, 0], [63, 31]]),
])
func cornersTurn(turn: PictureRotation.Turn, horizontally: Bool, vertically: Bool, corners: [[Int]]) throws {
    var rotation = PictureRotation()
    (rotation.turn, rotation.flipsHorizontally, rotation.flipsVertically) = (turn, horizontally, vertically)
    let source = bgra(64, 32) { UInt32($0 | $1 << 8) }
    let width = rotation.swapsSides ? 32 : 64, height = rotation.swapsSides ? 64 : 32
    let result = ScratchPicture(width: width, height: height, format: .bgra8, color: .init(isFullRange: true))
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().rotate(from, by: rotation, into: into) }
    let found = [(0, 0), (width - 1, 0), (0, height - 1), (width - 1, height - 1)].map { Array(bytes(result, $0.0, $0.1)[0..<2]) }
    #expect(found == corners)
}

@Test(arguments: PictureFormat.allCases) func everyPlaneTurnsAtOddSizes(format: PictureFormat) throws {
    let source = ScratchPicture(width: 7, height: 5, format: format, color: .init())
    let result = ScratchPicture(width: 5, height: 7, format: format, color: .init())
    for plane in 0..<format.planeCount {
        let size = format.planeSize(plane, width: 7, height: 5), count = format.bytesPerElement[plane]
        for y in 0..<size.height {
            for x in 0..<(size.width * count) {
                source.withPicture { $0.planes[plane].base.storeBytes(of: UInt8(y * 32 + x), toByteOffset: y * $0.planes[plane].bytesPerRow + x, as: UInt8.self) }
            }
        }
    }
    var rotation = PictureRotation()
    rotation.turn = .clockwise
    try with(source, result) { (from, into) throws(Status) in try PictureTransfer().rotate(from, by: rotation, into: into) }
    for plane in 0..<format.planeCount {
        let size = format.planeSize(plane, width: 7, height: 5)
        #expect(bytes(result, size.height - 1, 0, plane: plane) == bytes(source, 0, 0, plane: plane))
        #expect(bytes(result, 0, size.width - 1, plane: plane) == bytes(source, size.width - 1, size.height - 1, plane: plane))
    }
}
