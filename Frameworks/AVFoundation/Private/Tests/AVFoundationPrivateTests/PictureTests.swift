import Testing
@testable import AVFoundationPrivate

@Suite struct PictureTests {
    /// A picture of two rows whose left half is one color and the other half another.
    private func sample() throws -> Picture {
        let pixels: [UInt8] = [200, 100, 50, 255, 200, 100, 50, 255, 20, 40, 60, 255, 20, 40, 60, 255]
        return try pixels.withUnsafeBytes { row in
            try (Array(row) + Array(row)).withUnsafeBytes { bytes in
                try #require(Picture(width: 4, height: 2, kind: .bgra, planes: [(bytes.baseAddress!, 16)]))
            }
        }
    }
    private func bytes(_ picture: Picture, _ plane: Int, row: Int, rows: Int) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: row * rows)
        bytes.withUnsafeMutableBytes { picture.copyPlane(plane, to: $0.baseAddress!, row: row, rows: rows) }
        return bytes
    }
    @Test func colorsAreReordered() throws {
        let picture = try sample()
        #expect(bytes(try picture.converted(to: PictureKind(32)!), 0, row: 16, rows: 2).prefix(4) == [255, 50, 100, 200])
        #expect(bytes(try picture.converted(to: PictureKind(24)!), 0, row: 12, rows: 2).prefix(3) == [50, 100, 200])
    }
    @Test func aMatrixTurnsAPicture() throws {
        // A quarter turn clockwise: the left half comes to be the upper one.
        let turned = try sample().turned(a: 0, b: 1, c: -1, d: 0)
        #expect(turned.width == 2 && turned.height == 4)
        let pixels = bytes(turned, 0, row: 8, rows: 4)
        #expect(pixels[0] == 200 && pixels[12] == 200 && pixels[16] == 20 && pixels[28] == 20)
        let mirrored = bytes(try sample().turned(a: -1, b: 0, c: 0, d: 1), 0, row: 16, rows: 2)
        #expect(mirrored[0] == 20 && mirrored[12] == 200)
    }
    @Test func everyKindComesBack() throws {
        let codes: [UInt32] = [0x42475241, 0x52474241, 0x34323076, 0x34323066, 0x79343230, 0x32767579, 0x79757673, 32, 24, 0x78343230]
        for code in codes {
            let kind = try #require(PictureKind(code)), made = try sample().converted(to: kind)
            let rows = (0..<kind.planeCount).map { kind.rowLength($0, width: 4) }
            let planes = rows.indices.map { bytes(made, $0, row: rows[$0], rows: 2) }
            var pointers: [(UnsafeRawPointer, Int)] = []
            func nest(_ index: Int, _ body: ([(UnsafeRawPointer, Int)]) throws -> Void) rethrows {
                guard index < planes.count else { return try body(pointers) }
                try planes[index].withUnsafeBytes {
                    pointers.append(($0.baseAddress!, rows[index]))
                    try nest(index + 1, body)
                }
            }
            try nest(0) { pointers in
                let read = try #require(Picture(width: 4, height: 2, kind: kind, planes: pointers.map { (bytes: $0.0, row: $0.1) }))
                let back = bytes(try read.converted(to: .bgra), 0, row: 16, rows: 2)
                for (index, value) in [200, 100, 50, 255].enumerated() { #expect(abs(Int(back[index]) - value) <= 24, "\(code) \(back.prefix(4))") }
            }
        }
        #expect(PictureKind(1) == nil)
    }
}

@Suite struct SoundCookieTests {
    @Test func settingsGoIntoADescriptorAndBack() {
        let settings: [UInt8] = [0x12, 0x10, 0x56, 0xE5, 0x00], cookie = SoundCookie.descriptor(for: settings)
        #expect(cookie.count == 42 && cookie.starts(with: [3, 0x80, 0x80, 0x80, 0x25, 0, 0, 0, 4]))
        #expect(SoundCookie.settings(of: cookie) == settings)
        #expect(SoundCookie.settings(of: settings) == settings)
        #expect(SoundCookie.settings(of: []) == [] && SoundCookie.settings(of: [3, 0x80]) == [3, 0x80])
    }
}
