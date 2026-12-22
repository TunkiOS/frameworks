import Foundation
import Testing
@testable import VideoToolboxPrivate

/// Renders a picture whose planes repeat a few bytes along each row.
private func render(
    _ type: UInt32, _ patterns: [[UInt8]], matrix: UInt8 = 2, isFullRange: Bool = false, width: Int = 16, height: Int = 8
) throws -> RenderedImage {
    let bytesPerRow = width * 16
    let memory = patterns.map { pattern in
        let base = UnsafeMutableRawBufferPointer.allocate(byteCount: bytesPerRow * height, alignment: 16)
        for offset in 0..<base.count { base[offset] = pattern[offset % bytesPerRow % pattern.count] }
        return base
    }
    defer { memory.forEach { $0.deallocate() } }
    return try RenderedImage(of: PictureMemory(
        pixelFormatType: type, width: width, height: height, isFullRange: isFullRange,
        planes: memory.map { .init(base: $0.baseAddress!, bytesPerRow: bytesPerRow) }
    ), matrix: matrix)
}

private func isNear(_ image: RenderedImage, _ expected: [Int]) -> Bool {
    zip(image.bytes, expected).allSatisfy { abs(Int($0) - $1) <= 1 }
}

private func halves(_ image: RenderedImage) -> [UInt16] {
    (0..<4).map { UInt16(image.bytes[$0 * 2]) | UInt16(image.bytes[$0 * 2 + 1]) << 8 }
}

@Test func rgbRowsStayAsTheyAre() throws {
    for (type, info) in [(code("BGRA"), 8194), (32, 16386)] as [(UInt32, UInt32)] {
        let image = try render(type, [[10, 20, 30, 40, 50, 60, 70, 80]])
        #expect(Array(image.bytes.prefix(8)) == [10, 20, 30, 40, 50, 60, 70, 80])
        #expect(image.bytesPerRow == 256 && image.bitsPerComponent == 8 && image.bitmapInfo == info)
    }
}

// The expected pixels are what Apple's function gave for the same bytes.
@Test func lumaAndChromaAreMadeRGB() throws {
    let hd = [60, 85, 155, 255], sd = [61, 79, 149, 255]
    #expect(isNear(try render(code("420v"), [[100], [110, 160]]), hd))
    #expect(isNear(try render(code("420v"), [[100], [110, 160]], matrix: 1), hd))
    #expect(isNear(try render(code("420v"), [[100], [110, 160]], matrix: 6), sd))
    #expect(isNear(try render(code("y420"), [[100], [110], [160]]), hd))
    #expect(isNear(try render(code("422v"), [[100], [110, 160]]), hd))
    #expect(isNear(try render(code("444v"), [[100], [110, 160]]), hd))
    #expect(isNear(try render(code("2vuy"), [[110, 100, 160, 100]]), hd))
    #expect(isNear(try render(code("yuvs"), [[100, 110, 100, 160]]), hd))
    let gray = try render(code("L008"), [[100]], isFullRange: true)
    #expect(Array(gray.bytes.prefix(4)) == [100, 100, 100, 255] && gray.bitmapInfo == 8198)
    #expect(isNear(try render(code("420f"), [[255], [128]], isFullRange: true), [255, 255, 255, 255]))
    #expect(isNear(try render(code("420v"), [[235], [128]]), [255, 255, 255, 255]))
    #expect(isNear(try render(code("420v"), [[0], [128]]), [0, 0, 0, 255]))
}

@Test func chromaFollowsItsPixels() throws {
    // Pixels 0 and 1 share the first chroma, blue; 2 and 3 the second, red.
    let image = try render(code("420v"), [[81], [240, 110, 90, 240]], matrix: 6, width: 3, height: 3)
    #expect(image.bytes[0] > 200 && image.bytes[4] > 200 && image.bytes[8] < 20 && image.bytes[10] > 200)
}

@Test func deepPicturesAreMadeHalves() throws {
    // 10 bits' 400, 440 and 640, at the top of 16: 0.609, 0.334 and 0.235.
    let deep = try render(code("x420"), [[0x00, 0x64], [0x00, 0x6E, 0x00, 0xA0]])
    #expect(deep.bitsPerComponent == 16 && deep.bitmapInfo == 4357)
    for (bits, expected) in zip(halves(deep), [0.609, 0.334, 0.235, 1] as [Float]) {
        #expect(abs(Int(bits) - Int(halfBits(expected))) <= 24)
    }
    let rgba = try render(code("b64a"), [[0xFF, 0xFF, 0x80, 0, 0x40, 0, 0x20, 0]])
    #expect(halves(rgba) == [0x3800, 0x3400, 0x3000, 0x3C00] && rgba.bitmapInfo == 4353)
    #expect(halves(try render(code("RGhA"), [[0, 0x38, 0, 0x34, 0, 0x30, 0, 0x3C]])) == [0x3800, 0x3400, 0x3000, 0x3C00])
}

@Test func formatsWithoutAnImageAreRefused() {
    for type in [24, code("b48r"), code("2C08")] { #expect(throws: Status.parameter) { try render(type, [[0]]) } }
    #expect(throws: Status.pixelTransferNotSupported) { try render(code("abcd"), [[0]]) }
}

@Test func halvesRoundToTheNearest() {
    // IEEE 754-2008's binary16.
    let cases: [(Float, UInt16)] = [
        (0, 0), (-0.0, 0x8000), (1, 0x3C00), (-2, 0xC000), (65504, 0x7BFF), (65519, 0x7BFF), (65520, 0x7C00), (.infinity, 0x7C00),
        (0x1p-14, 0x0400), (0x1p-24, 1), (0x1p-25, 0), (0x1.8p-24, 2), (1 + 0x1p-11, 0x3C00), (1 + 0x1.8p-10, 0x3C02), (0x1.ffep0, 0x4000),
    ]
    for (value, bits) in cases { #expect(halfBits(value) == bits, "\(value)") }
    #expect(halfBits(.nan) & 0x7C00 == 0x7C00 && halfBits(.nan) & 0x3FF != 0)
}

@Test func blackIsEachFormatsOwn() throws {
    func black(_ type: UInt32, planes: Int, isFullRange: Bool) throws -> [[UInt8]] {
        let memory = (0..<planes).map { _ in UnsafeMutableRawBufferPointer.allocate(byteCount: 64, alignment: 16) }
        defer { memory.forEach { $0.deallocate() } }
        try PictureMemory(
            pixelFormatType: type, width: 4, height: 2, isFullRange: isFullRange, planes: memory.map { .init(base: $0.baseAddress!, bytesPerRow: 32) }
        ).fillWithBlack()
        return memory.map { Array($0.prefix(4)) }
    }
    #expect(try black(code("420v"), planes: 2, isFullRange: false) == [[16, 16, 16, 16], [128, 128, 128, 128]])
    #expect(try black(code("420f"), planes: 2, isFullRange: true) == [[0, 0, 0, 0], [128, 128, 128, 128]])
    #expect(try black(code("x420"), planes: 2, isFullRange: false) == [[0, 16, 0, 16], [0, 128, 0, 128]])
    #expect(try black(code("BGRA"), planes: 1, isFullRange: true) == [[0, 0, 0, 255]])
    #expect(try black(32, planes: 1, isFullRange: true) == [[255, 0, 0, 0]])
}
