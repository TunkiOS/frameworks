#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Testing
@testable import CoreGraphicsPrivate

// Solid three-by-two samples generated using cjpeg and the public ImageIO JPEG encoder.
private let rgbJPEG = "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgr/wAARCAACAAMDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAj/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAACAn/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCawBfU0f/Z"
private let grayJPEG = "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/wAALCAACAAMBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAAA//EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AN//Z"
private let cmykJPEG = "/9j/4AAQSkZJRgABAQAASABIAAD/4QBARXhpZgAATU0AKgAAAAgAAYdpAAQAAAABAAAAGgAAAAAAAqACAAQAAAABAAAAA6ADAAQAAAABAAAAAgAAAAD/7gAOQWRvYmUAZAAAAAAA/8AAFAgAAgADBAERAAIRAQMRAQQRAf/EAB8AAAEFAQEBAQEBAAAAAAAAAAABAgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn6Onq8fLz9PX29/j5+v/EAB8BAAMBAQEBAQEBAQEAAAAAAAABAgMEBQYHCAkKC//EALURAAIBAgQEAwQHBQQEAAECdwABAgMRBAUhMQYSQVEHYXETIjKBCBRCkaGxwQkjM1LwFWJy0QoWJDThJfEXGBkaJicoKSo1Njc4OTpDREVGR0hJSlNUVVZXWFlaY2RlZmdoaWpzdHV2d3h5eoKDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uLj5OXm5+jp6vLz9PX29/j5+v/bAEMAAgICAgICAwICAwUDAwMFBgUFBQUGCAYGBgYGCAoICAgICAgKCgoKCgoKCgwMDAwMDA4ODg4ODw8PDw8PDw8PD//bAEMBAgMDBAQEBwQEBxALCQsQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEP/dAAQAAf/aAA4EAQACEQMRBBEAPwD9rK/00P8ANs/3UP/Z"

@Test func jpegProviderLayouts() throws {
    let rgbData = try #require(Data(base64Encoded: rgbJPEG))
    let rgb = try #require(JPEGImage(data: rgbData))
    #expect(rgb.layout.width == 3 && rgb.layout.height == 2)
    #expect(rgb.layout.bitsPerPixel == 32 && rgb.layout.bytesPerRow == 12)
    #expect(rgb.layout.bitmapInfo == 5 && rgb.space.model == 1)
    #expect(abs(Int(rgb.data[0]) - 199) <= 1 && rgb.data[1] == 50 && rgb.data[2] == 20 && rgb.data[3] == 255)

    let grayData = try #require(Data(base64Encoded: grayJPEG))
    let gray = try #require(JPEGImage(data: grayData))
    #expect(gray.layout.bitsPerPixel == 8 && gray.layout.bytesPerRow == 3)
    #expect(gray.layout.bitmapInfo == 0 && gray.space.model == 0)
    #expect(gray.data == Data(repeating: 127, count: 6))

    let cmykData = try #require(Data(base64Encoded: cmykJPEG))
    let cmyk = try #require(JPEGImage(data: cmykData))
    #expect(cmyk.layout.bitmapInfo == 0 && cmyk.space.model == 2)
    #expect(cmyk.layout.bitsPerPixel == 32 && cmyk.layout.bytesPerRow == 12)
    #expect(Array(cmyk.data.prefix(4)) == [235, 205, 55, 245])
    #expect(JPEGImage(data: Data([0xff, 0xd8, 0xff])) == nil)
}
