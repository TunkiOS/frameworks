import Foundation
import Testing
@testable import MetalPrivate

@Test func plainFormats() throws {
    let rgba = try #require(PixelFormat(rawValue: 70))
    #expect(rgba.bytesPerBlock == 4)
    #expect(rgba.imageLength(width: 3, height: 5) == 60)
    #expect(PixelFormat(rawValue: 10)?.bytesPerBlock == 1)
    #expect(PixelFormat(rawValue: 115)?.bytesPerBlock == 8)
    #expect(PixelFormat(rawValue: 125)?.bytesPerBlock == 16)
    // Two texels share four bytes.
    #expect(PixelFormat(rawValue: 240)?.imageLength(width: 4, height: 2) == 16)
    #expect(PixelFormat(rawValue: 0) == nil)
    #expect(PixelFormat(rawValue: 9999) == nil)
}

@Test func compressedFormats() throws {
    // BC1 has eight bytes and BC7 sixteen for each block of 4 by 4 texels, and an image has whole blocks.
    #expect(PixelFormat(rawValue: 130)?.imageLength(width: 5, height: 5) == 32)
    #expect(PixelFormat(rawValue: 152)?.imageLength(width: 4, height: 4) == 16)
    // ASTC's blocks have sixteen bytes whatever their size.
    let astc = try #require(PixelFormat(rawValue: 194))
    #expect((astc.blockWidth, astc.blockHeight, astc.bytesPerBlock) == (8, 8, 16))
    #expect(PixelFormat(rawValue: 204 + 14)?.blockWidth == 12)
    #expect(PixelFormat(rawValue: 191) == nil)
    // PVRTC images take the memory of at least two blocks each way.
    let pvrtc = try #require(PixelFormat(rawValue: 162))
    #expect(pvrtc.imageLength(width: 1, height: 1) == 32)
    #expect(pvrtc.imageLength(width: 64, height: 32) == 1024)
    #expect(PixelFormat(rawValue: 160)?.imageLength(width: 16, height: 8) == 32)
}

@Test func transfers() throws {
    let rgba = try #require(PixelFormat(rawValue: 70))
    #expect(rgba.transferLength(width: 2, height: 3, depth: 1, bytesPerRow: 16, bytesPerImage: 0) == 48)
    #expect(rgba.transferLength(width: 2, height: 3, depth: 4, bytesPerRow: 16, bytesPerImage: 100) == 348)
    #expect(rgba.transferLength(width: 2, height: 3, depth: 2, bytesPerRow: 16, bytesPerImage: 0) == 96)
    #expect(rgba.transferLength(width: 0, height: 3, depth: 1, bytesPerRow: 16, bytesPerImage: 0) == 0)
    #expect(PixelFormat(rawValue: 130)?.transferLength(width: 8, height: 8, depth: 1, bytesPerRow: 16, bytesPerImage: 0) == 32)
    // PVRTC has no rows.
    #expect(PixelFormat(rawValue: 162)?.transferLength(width: 64, height: 32, depth: 1, bytesPerRow: 0, bytesPerImage: 0) == 1024)
}

@Test func textureSizes() {
    #expect(mipmapLevels(width: 1, height: 1) == 1)
    #expect(mipmapLevels(width: 300, height: 17) == 9)
    #expect(mipmapLevels(width: 2, height: 2, depth: 64) == 7)
    #expect(textureLength(format: 70, width: 4, height: 2, depth: 1, levels: 3, samples: 1, slices: 1) == 32 + 8 + 4)
    #expect(textureLength(format: 70, width: 4, height: 4, depth: 1, levels: 1, samples: 4, slices: 6) == 64 * 24)
    #expect(textureLength(format: 0, width: 4, height: 4, depth: 1, levels: 1, samples: 1, slices: 1) == 0)
}

@Test func constantSizes() {
    #expect(constantLength(dataType: 3) == 4)
    #expect(constantLength(dataType: 6) == 16)
    #expect(constantLength(dataType: 18) == 6)
    #expect(constantLength(dataType: 53) == 1)
    #expect(constantLength(dataType: 88) == 32)
    #expect(constantLength(dataType: 15) == 0)
    #expect(constantLength(dataType: 0) == 0)
}

@Test func featureSets() {
    #expect(family(ofFeatureSet: 0) == 1001)
    #expect(family(ofFeatureSet: 16) == 1005)
    #expect(family(ofFeatureSet: 10005) == 2002)
    #expect(family(ofFeatureSet: 30003) == 1003)
    #expect(family(ofFeatureSet: 77) == nil)
}

@Test func samplePositions() throws {
    for count in [1, 2, 4, 8, 16] {
        let positions = try #require(standardSamplePositions(count: count))
        #expect(positions.count == count)
        #expect(Set(positions.map { "\($0.x) \($0.y)" }).count == count)
        #expect(positions.allSatisfy { (0..<1).contains($0.x) && (0..<1).contains($0.y) })
    }
    #expect(standardSamplePositions(count: 3) == nil)
}

/// Values that blocks add to.
private final class Order: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String] = []
    func add(_ value: String) { lock.withLock { values.append(value) } }
    var all: [String] { lock.withLock { values } }
}

@Test func signals() {
    let signal = Signal(), order = Order()
    signal.notify(at: 5) { order.add("five at \($0)") }
    signal.notify(at: 3) { order.add("three at \($0)") }
    signal.notify(at: 9) { order.add("nine at \($0)") }
    signal.raise(to: 2)
    #expect(order.all.isEmpty)
    signal.raise(to: 6)
    #expect(order.all == ["three at 6", "five at 6"])
    signal.raise(to: 4)
    #expect(signal.value == 6)
    signal.notify(at: 1) { order.add("at once at \($0)") }
    #expect(order.all.last == "at once at 6")
    #expect(signal.wait(for: 6, milliseconds: 0))
    #expect(!signal.wait(for: 7, milliseconds: 5))
}

@Test func waitingForAnotherThread() {
    let signal = Signal()
    Thread.detachNewThread { signal.raise(to: 1) }
    #expect(signal.wait(for: 1, milliseconds: .max))
}
