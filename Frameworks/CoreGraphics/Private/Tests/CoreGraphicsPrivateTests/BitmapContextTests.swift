import CoreGraphicsPrivate
import Foundation
import Silica
import Testing

@Test func onyxBitmapRendering() throws {
    let created = CoreGraphicsPrivate.BitmapContext(width: 4, height: 3)
    let bitmap = try #require(created)
    bitmap.graphics.fillColor = Color(red: 1, green: 0, blue: 0)
    bitmap.graphics.fill(Rect(x: 1, y: 0, width: 2, height: 1))
    let pixels = Array(try #require(bitmap.image?.data))
    #expect(Array(pixels[0..<4]) == [0, 0, 0, 0])
    let offset = (2 * 4 + 1) * 4
    #expect(Array(pixels[offset..<(offset + 4)]) == [255, 0, 0, 255])
}

@Test func replacePixelsPreservesDrawingState() throws {
    let created = CoreGraphicsPrivate.BitmapContext(width: 2, height: 2)
    let bitmap = try #require(created)
    bitmap.graphics.translateBy(x: 1, y: 0)
    bitmap.graphics.clip(to: Rect(x: 0, y: 0, width: 1, height: 1))
    bitmap.graphics.fillColor = Color(red: 0, green: 1, blue: 0)
    let blue = Data([0, 0, 255, 255, 0, 0, 255, 255, 0, 0, 255, 255, 0, 0, 255, 255])
    #expect(bitmap.replacePixels(blue))
    #expect(bitmap.image?.data == blue)
    bitmap.graphics.fill(Rect(x: 0, y: 0, width: 2, height: 2))
    let pixels = Array(try #require(bitmap.image?.data))
    #expect(Array(pixels[12..<16]) == [0, 255, 0, 255])
    #expect(Array(pixels[0..<4]) == [0, 0, 255, 255])
}

@Test func externalBitmapStorage() throws {
    let buffer = UnsafeMutableRawPointer.allocate(byteCount: 32, alignment: 16)
    defer { buffer.deallocate() }
    buffer.initializeMemory(as: UInt8.self, repeating: 0, count: 32)
    let storage = try #require(BitmapStorage(data: buffer, width: 2, height: 2, bytesPerRow: 16,
                                             bitmapInfo: 0x2002))
    buffer.storeBytes(of: UInt32(0xff0000ff).littleEndian, as: UInt32.self)
    storage.draw {
        $0.fillColor = .white
        $0.fill(Rect(x: 1, y: 0, width: 1, height: 1))
    }
    let pixels = buffer.assumingMemoryBound(to: UInt8.self)
    #expect(Array(UnsafeBufferPointer(start: pixels, count: 4)) == [255, 0, 0, 255])
    #expect(Array(UnsafeBufferPointer(start: pixels + 20, count: 4)) == [255, 255, 255, 255])
    #expect(Array(UnsafeBufferPointer(start: pixels + 8, count: 8)) == Array(repeating: 0, count: 8))
}
