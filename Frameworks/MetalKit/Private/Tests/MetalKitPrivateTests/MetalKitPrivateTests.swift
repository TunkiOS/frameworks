import Testing
@testable import MetalKitPrivate

// What Apple's MetalKit does was recorded on macOS 27.0 through its public interface.

@Suite struct VertexFormatTests {
    @Test func eachMetalFormatHasOneOfModelIO() {
        let without: Set<UInt> = [0, 42, 43, 44, 54, 55]
        for format: UInt in 0...55 {
            let modelIO = VertexFormats.modelIO(metal: format)
            #expect((modelIO == 0) == without.contains(format), "\(format)")
            if modelIO != 0 { #expect(VertexFormats.metal(modelIO: modelIO) == format) }
        }
    }

    @Test(arguments: [(0xC0003, 30), (0x30004, 9), (0x10001, 45), (0x90001, 36), (0xA0004, 35), (0xB0002, 25), (0xA1004, 40), (0x91004, 41)] as [(UInt, UInt)])
    func pairs(modelIO: UInt, metal: UInt) {
        #expect(VertexFormats.metal(modelIO: modelIO) == metal)
        #expect(VertexFormats.modelIO(metal: metal) == modelIO)
    }

    @Test(arguments: [0, 0xC0000, 0xC0005, 0x31004, 0xD0001, 0x81004] as [UInt])
    func otherModelIOFormatsHaveNone(format: UInt) { #expect(VertexFormats.metal(modelIO: format) == 0) }
}

@Suite struct ZoneLayoutTests {
    @Test func takesTheFirstGapThatIsLargeEnough() {
        var zone = ZoneLayout(capacity: 100)
        #expect(zone.take(10, isVertices: true) == 0)
        #expect(zone.take(20, isVertices: true) == 12)
        #expect(zone.take(5, isVertices: false) == 32)
        #expect(zone.take(30, isVertices: true) == 40)
        zone.giveBack(12)
        #expect(zone.take(8, isVertices: true) == 12)
        #expect(zone.take(12, isVertices: true) == 20)
        #expect(zone.take(13, isVertices: true) == 72)
        zone.giveBack(40)
        #expect(zone.take(40, isVertices: true) == nil)
        #expect(zone.take(35, isVertices: true) == nil)
        #expect(zone.take(1, isVertices: true) == 40)
        #expect(zone.take(5, isVertices: true) == 44)
    }

    @Test func indicesNeedNoAlignment() {
        var zone = ZoneLayout(capacity: 13)
        #expect(zone.take(10, isVertices: true) == 0)
        #expect(zone.take(3, isVertices: false) == 10)
        #expect(zone.take(0, isVertices: false) == nil)
        #expect(zone.take(1, isVertices: false) == nil)
    }

    @Test func capacityLeavesRoomForAlignment() {
        #expect(ZoneLayout.capacity(for: [(10, true)]) == 13)
        #expect(ZoneLayout.capacity(for: [(10, false)]) == 10)
        #expect(ZoneLayout.capacity(for: [(10, true), (20, false), (30, true)]) == 66)
        #expect(ZoneLayout.capacity(for: [(256, true), (256, false)]) == 515)
        #expect(ZoneLayout.capacity(for: []) == 0)
        #expect(ZoneLayout(capacity: -1).capacity == 0)
    }
}

@Suite struct DrawableSizeTests {
    @Test func followsTheBackingScale() throws {
        let size = DrawableSize()
        #expect(try #require(size.size(viewWidth: 20, viewHeight: 10, backingScale: 2)) == (40, 20))
        #expect(size.size(viewWidth: 0, viewHeight: 10, backingScale: 2) == nil)
    }

    @Test func keepsTheProportionOfAChosenSize() throws {
        let size = DrawableSize()
        size.choose(width: 7, height: 9, viewWidth: 30, viewHeight: 10)
        #expect(try #require(size.size(viewWidth: 41, viewHeight: 20, backingScale: 2)) == (10, 18))
        size.resizesWithView = false
        #expect(size.size(viewWidth: 41, viewHeight: 20, backingScale: 2) == nil)
        size.resizesWithView = true
        size.choose(width: 7, height: 9, viewWidth: 0, viewHeight: 0)
        #expect(try #require(size.size(viewWidth: 4, viewHeight: 4, backingScale: 1)) == (4, 4))
    }
}

@Suite struct TextureFormatTests {
    @Test(arguments: [(70, 71), (80, 81), (10, 11), (30, 31), (110, 110), (20, 20), (166, 167), (130, 131), (180, 181), (204, 186), (218, 200), (140, 140)] as [(UInt, UInt)])
    func sRGB(format: UInt, expected: UInt) { #expect(TextureFormat.sRGB(format) == expected) }

    @Test func texels() {
        #expect([1, 2, 4].map { TextureFormat.texels(channels: $0, bits: 8, isFloat: false) } == [10, 30, 70])
        #expect([1, 2, 4].map { TextureFormat.texels(channels: $0, bits: 16, isFloat: false) } == [20, 60, 110])
        #expect([1, 2, 4].map { TextureFormat.texels(channels: $0, bits: 16, isFloat: true) } == [25, 65, 115])
        #expect([1, 2, 4].map { TextureFormat.texels(channels: $0, bits: 32, isFloat: true) } == [55, 105, 125])
        #expect(TextureFormat.texels(channels: 3, bits: 8, isFloat: false) == nil)
        #expect(TextureFormat.texels(channels: 4, bits: 32, isFloat: false) == nil)
    }

    @Test func levels() {
        #expect(TextureSize.levels(width: 1, height: 1) == 1)
        #expect(TextureSize.levels(width: 2, height: 2) == 2)
        #expect(TextureSize.levels(width: 3, height: 5) == 3)
        #expect(TextureSize.levels(width: 20, height: 7) == 5)
        #expect(TextureSize.side(5, level: 1) == 2 && TextureSize.side(5, level: 9) == 1)
    }

    @Test func depthAndStencil() {
        #expect(DepthStencil.hasDepth(252) && !DepthStencil.hasStencil(252))
        #expect(!DepthStencil.hasDepth(253) && DepthStencil.hasStencil(253))
        #expect(DepthStencil.hasDepth(260) && DepthStencil.hasStencil(260))
        #expect(!DepthStencil.hasDepth(80) && !DepthStencil.hasStencil(80))
    }
}

private func layout(_ width: Int, _ height: Int, bits: Int = 8, pixel: Int, colors: Int = 3, alpha: PictureLayout.Alpha = .none,
                    premultiplied: Bool = false, order: PictureLayout.Order = .big, row: Int? = nil) -> PictureLayout {
    PictureLayout(width: width, height: height, bitsPerChannel: bits, bitsPerPixel: pixel, bytesPerRow: row ?? width * pixel / 8,
                  colors: colors, alpha: alpha, isPremultiplied: premultiplied, order: order)
}

@Suite struct PictureTests {
    @Test func colorsOfAFileAreBlueFirst() {
        let texels = layout(2, 1, pixel: 24).texels([1, 2, 3, 4, 5, 6])
        #expect(texels == Texels(format: 80, width: 2, height: 1, bytesPerRow: 8, bytes: [3, 2, 1, 255, 6, 5, 4, 255]))
        #expect(layout(1, 1, pixel: 32, alpha: .ignoredLast).texels([1, 2, 3, 4])?.bytes == [3, 2, 1, 255])
        #expect(layout(1, 1, pixel: 32, alpha: .first, order: .little32).texels([3, 2, 1, 9])?.bytes == [3, 2, 1, 9])
    }

    @Test func colorsAreNotMultiplied() {
        let texels = layout(2, 1, pixel: 32, alpha: .last, premultiplied: true).texels([50, 40, 30, 128, 9, 9, 9, 0])
        #expect(texels?.bytes == [60, 80, 100, 128, 0, 0, 0, 0])
        #expect(layout(1, 1, pixel: 32, alpha: .last).texels([100, 100, 100, 128])?.bytes == [100, 100, 100, 128])
    }

    @Test func gray() {
        let alone = layout(3, 1, pixel: 8, colors: 1).texels([10, 20, 30])
        #expect(alone?.format == 10 && alone?.bytes == [10, 20, 30])
        let withAlpha = layout(2, 1, pixel: 16, colors: 1, alpha: .last).texels([10, 128, 30, 0])
        #expect(withAlpha?.format == 30 && withAlpha?.bytes == [10, 128, 30, 0])
    }

    @Test func sixteenBitsAreRedFirstWithTheLowByteFirst() {
        let color = layout(1, 1, bits: 16, pixel: 48).texels([1, 2, 3, 4, 5, 6])
        #expect(color?.format == 110 && color?.bytes == [2, 1, 4, 3, 6, 5, 255, 255])
        #expect(layout(1, 1, bits: 16, pixel: 48, order: .little16).texels([2, 1, 4, 3, 6, 5])?.bytes == [2, 1, 4, 3, 6, 5, 255, 255])
        let gray = layout(1, 1, bits: 16, pixel: 16, colors: 1).texels([1, 2])
        #expect(gray?.format == 20 && gray?.bytes == [2, 1])
    }

    @Test func otherPicturesHaveNoTexels() {
        #expect(layout(1, 1, pixel: 32, colors: 4).texels([1, 2, 3, 4]) == nil)
        #expect(layout(1, 1, bits: 32, pixel: 96).texels([UInt8](repeating: 0, count: 12)) == nil)
        #expect(layout(2, 2, pixel: 24).texels([1, 2, 3]) == nil)
    }

    @Test func inMemoryNothingChanges() {
        let bytes: [UInt8] = [1, 2, 3, 4, 0, 5, 6, 7, 8]
        let red = layout(1, 2, pixel: 32, alpha: .last, premultiplied: true, row: 5).texelsAsTheyAre(bytes)
        #expect(red == Texels(format: 70, width: 1, height: 2, bytesPerRow: 4, bytes: [1, 2, 3, 4, 5, 6, 7, 8]))
        #expect(layout(1, 1, pixel: 32, alpha: .first).texelsAsTheyAre(bytes)?.format == 80)
        #expect(layout(1, 1, pixel: 8, colors: 1).texelsAsTheyAre(bytes)?.format == 10)
        #expect(layout(1, 1, pixel: 24).texelsAsTheyAre(bytes) == nil)
        #expect(layout(1, 1, pixel: 16, colors: 1, alpha: .last).texelsAsTheyAre(bytes) == nil)
        #expect(layout(1, 1, bits: 16, pixel: 64, alpha: .last).texelsAsTheyAre(bytes) == nil)
    }

    @Test func flipAndCube() {
        var texels = Texels(format: 10, width: 1, height: 2, bytesPerRow: 1, bytes: [1, 2, 3, 4])
        texels.flip()
        #expect(texels.bytes == [2, 1, 4, 3])
        let column = Texels(format: 10, width: 1, height: 6, bytesPerRow: 1, bytes: [1, 2, 3, 4, 5, 6])
        #expect(column.cube()?.height == 1 && column.cube()?.bytes == column.bytes)
        #expect(texels.cube() == nil)
    }
}

@Suite struct PVRTests {
    private func file(_ format: UInt64, sRGB: Bool = false, _ texels: [UInt8], width: UInt32 = 2, height: UInt32 = 2, layers: UInt32 = 1,
                      faces: UInt32 = 1, levels: UInt32 = 1, extra: [UInt8] = []) -> [UInt8] {
        let numbers: [UInt32] = [0x0352_5650, 0, UInt32(truncatingIfNeeded: format), UInt32(format >> 32), sRGB ? 1 : 0, 0,
                                 height, width, 1, layers, faces, levels, UInt32(extra.count)]
        return numbers.flatMap { number in (0..<4).map { UInt8(truncatingIfNeeded: number >> ($0 * 8)) } } + extra + texels
    }
    private let rgba: UInt64 = 0x0808_0808_6162_6772

    @Test func levelsAndColorSpace() throws {
        let texels = [UInt8](0..<20)
        let read = try PVRFile(file(rgba, sRGB: true, texels, levels: 2, extra: [7, 7, 7]))
        #expect(read.levels == [Texels(format: 71, width: 2, height: 2, bytesPerRow: 8, bytes: Array(texels[..<16])),
                                Texels(format: 71, width: 1, height: 1, bytesPerRow: 4, bytes: Array(texels[16...]))])
        #expect(!read.isCube && read.layers == 1)
        #expect(try PVRFile(file(rgba, texels)).levels[0].format == 70)
    }

    @Test(arguments: [(3, 166, 8, 32), (7, 130, 4, 8), (11, 134, 4, 16), (22, 180, 4, 8), (27, 204, 4, 16), (31, 208, 6, 16), (32, 210, 5, 16), (40, 218, 12, 16)] as [(UInt64, UInt, UInt32, Int)])
    func compressed(format: UInt64, metal: UInt, side: UInt32, size: Int) throws {
        let read = try PVRFile(file(format, [UInt8](repeating: 7, count: size), width: side, height: side))
        #expect(read.levels[0].format == metal && read.levels[0].bytes.count == size)
        #expect(PVRFile.isCompressed(metal))
    }

    @Test func cubes() throws {
        let read = try PVRFile(file(rgba, [UInt8](repeating: 1, count: 96), faces: 6))
        #expect(read.isCube && read.levels[0].bytesPerFace == 16)
    }

    @Test func whatIsNotRead() {
        #expect(throws: PVRFile.Failure.format) { try PVRFile(file(0x0005_0605_0062_6772, [UInt8](repeating: 0, count: 8))) }
        #expect(throws: PVRFile.Failure.short) { try PVRFile(file(rgba, [1, 2, 3])) }
        #expect(throws: PVRFile.Failure.header) { try PVRFile(Array(file(rgba, []).prefix(20))) }
        #expect(throws: PVRFile.Failure.header) { try PVRFile(file(rgba, [UInt8](repeating: 0, count: 64), levels: 9)) }
        #expect(!PVRFile.matches([1, 2, 3, 4]))
    }
}
