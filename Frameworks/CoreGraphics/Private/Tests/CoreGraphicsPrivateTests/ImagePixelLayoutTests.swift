#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
@testable import CoreGraphicsPrivate

@Test func imageLayoutsAndCrops() throws {
    let source = try #require(ImagePixelLayout(width: 3, height: 2, bitsPerComponent: 8, bitsPerPixel: 32,
                                              bytesPerRow: 16, colorComponents: 3, bitmapInfo: 1))
    let data = Data((0..<32).map(UInt8.init))
    let crop = try #require(source.cropped(x: 1, y: 0, width: 1, height: 2))
    #expect(crop.layout.width == 1)
    #expect(crop.layout.bytesPerRow == 16)
    #expect(source.cropData(data, layout: crop.layout, x: crop.x, y: crop.y) == Data(4..<24))
    #expect(source.cropped(x: 10, y: 0, width: 1, height: 1) == nil)
    #expect(source.cropped(x: 0.5, y: 0, width: 0, height: 1) == nil)
    #expect(ImagePixelLayout(width: 3, height: 2, bitsPerComponent: 8, bitsPerPixel: 32,
                             bytesPerRow: 8, colorComponents: 3, bitmapInfo: 1) == nil)
    #expect(ImagePixelLayout(width: Int.max, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                             bytesPerRow: Int.max, colorComponents: 3, bitmapInfo: 1) == nil)
}

@Test func imagePremultiplicationAndByteOrder() throws {
    let space = try #require(ColorSpaceDescriptor.device(model: 1))
    let straight = try #require(ImagePixelLayout(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                                                bytesPerRow: 4, colorComponents: 3, bitmapInfo: 3))
    let rgba = try #require(straight.renderedImage(Data([255, 0, 128, 128]), space: space))
    #expect(Array(rgba.data) == [128, 0, 64, 128])
    let argb = try #require(ImagePixelLayout(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                                            bytesPerRow: 4, colorComponents: 3, bitmapInfo: 0x2002))
    let decoded = try #require(argb.renderedImage(Data([64, 0, 128, 128]), space: space))
    #expect(Array(decoded.data) == [128, 0, 64, 128])
    #expect(straight.renderedImage(Data([1, 2, 3]), space: space) == nil)
}

@Test func imagePackedMasksAndCrop() throws {
    let mask = try #require(ImagePixelLayout(width: 4, height: 1, bitsPerComponent: 1, bitsPerPixel: 1,
                                            bytesPerRow: 1, colorComponents: 1, bitmapInfo: 0, isMask: true))
    let data = Data([0b10100000])
    let pixels = try #require(mask.renderedImage(data, space: nil))
    #expect(Array(pixels.data) == [0, 0, 0, 0, 0, 0, 0, 255, 0, 0, 0, 0, 0, 0, 0, 255])
    let crop = try #require(mask.cropped(x: 1, y: 0, width: 2, height: 1))
    #expect(mask.cropData(data, layout: crop.layout, x: crop.x, y: crop.y) == Data([0b01000000]))
}

@Test func image16BitSamples() throws {
    let gray = try #require(ColorSpaceDescriptor.device(model: 0))
    let integer = try #require(ImagePixelLayout(width: 1, height: 1, bitsPerComponent: 16, bitsPerPixel: 16,
                                               bytesPerRow: 2, colorComponents: 1, bitmapInfo: 0x1000))
    let image = try #require(integer.renderedImage(Data([0, 128]), space: gray))
    #expect(Array(image.data) == [128, 128, 128, 255])
    let floating = try #require(ImagePixelLayout(width: 1, height: 1, bitsPerComponent: 16, bitsPerPixel: 16,
                                                bytesPerRow: 2, colorComponents: 1, bitmapInfo: 0x1100))
    let half = try #require(floating.renderedImage(Data([0, 0x38]), space: gray))
    #expect(Array(half.data) == [128, 128, 128, 255])
}

@Test func imageHDRMetadata() throws {
    let srgb = try #require(ColorSpaceDescriptor.device(model: 1))
    let extended = try #require(ColorSpaceDescriptor(named: "kCGColorSpaceExtendedSRGB"))
    #expect(ImageMetadata(space: srgb, isMask: false)?.headroom == 1)
    #expect(ImageMetadata(space: extended, isMask: false)?.headroom == 0)
    #expect(ImageMetadata(space: extended, isMask: false, headroom: 2)?.shouldToneMap == true)
    #expect(ImageMetadata(space: srgb, isMask: false, headroom: 2) == nil)
    #expect(ImageMetadata(space: nil, isMask: true)?.headroom == 0)
    #expect(abs((ImageMetadata(space: srgb, isMask: false, averageLightLevel: 0.4)?.averageLightLevel ?? 0) - 81.0 / 203.0) < 0.00001)
}
