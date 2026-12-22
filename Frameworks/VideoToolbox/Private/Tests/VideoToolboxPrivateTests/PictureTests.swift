import Foundation
import Testing
@testable import VideoToolboxPrivate

@Test func planesOfOddSizesKeepTheirLastRowAndColumn() {
    #expect(PictureFormat.biplanar420.planeSize(1, width: 5, height: 3) == (3, 2))
    #expect(PictureFormat.bgra8.planeSize(0, width: 5, height: 3) == (5, 3))
}

#if os(macOS) || os(Linux)
@Test func converterMakesWhiteLumaOfWhitePixels() throws {
    let white = UnsafeMutableRawPointer.allocate(byteCount: 16 * 16 * 4, alignment: 16)
    let yuv = UnsafeMutableRawPointer.allocate(byteCount: 16 * 24, alignment: 16)
    defer { white.deallocate(); yuv.deallocate() }
    memset(white, 0xFF, 16 * 16 * 4)
    let source = Picture(width: 16, height: 16, format: .bgra8, color: PictureColor(matrix: 1, isFullRange: true),
                         planes: [.init(base: white, bytesPerRow: 64)])
    let destination = Picture(width: 16, height: 16, format: .biplanar420, color: PictureColor(matrix: 1),
                              planes: [.init(base: yuv, bytesPerRow: 16), .init(base: yuv + 256, bytesPerRow: 16)])
    try PictureConverter().convert(source, into: destination)
    #expect(abs(Int(yuv.load(as: UInt8.self)) - 235) <= 1)
    #expect(abs(Int((yuv + 256).load(as: UInt8.self)) - 128) <= 1)
}
#endif
