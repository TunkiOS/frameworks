import CoreGraphics
import CoreText
import Foundation

/// A font of another's tables and more.
private func font(_ base: CTFont, adding tables: [(tag: String, bytes: [UInt8])], size: CGFloat) -> CTFont? {
    func tag(_ name: String) -> UInt32 { name.utf8.reduce(0) { $0 << 8 | UInt32($1) } }
    func bytes<Value: FixedWidthInteger>(_ value: Value) -> [UInt8] { withUnsafeBytes(of: value.bigEndian, Array.init) }
    var all: [UInt32: [UInt8]] = [:]
    for name in ["OS/2", "cmap", "cvt ", "fpgm", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "name", "post", "prep"] {
        all[tag(name)] = CTFontCopyTable(base, tag(name), []).map { [UInt8]($0 as Data) }
    }
    for table in tables { all[tag(table.tag)] = table.bytes }
    var directory = bytes(UInt32(0x10000)) + bytes(UInt16(all.count)) + [0, 0, 0, 0, 0, 0], body: [UInt8] = []
    for (tag, table) in all.sorted(by: { $0.key < $1.key }) {
        directory += bytes(tag) + bytes(UInt32(0)) + bytes(UInt32(12 + 16 * all.count + body.count)) + bytes(UInt32(table.count))
        body += table + [UInt8](repeating: 0, count: -table.count & 3)
    }
    return CTFontManagerCreateFontDescriptorFromData(Data(directory + body) as CFData).map { CTFontCreateWithFontDescriptor($0, size, nil) }
}

/// The glyphs of a text of one font.
private func glyphs(_ text: String, _ font: CTFont) -> [CGGlyph] {
    let units = Array(text.utf16)
    var glyphs = [CGGlyph](repeating: 0, count: units.count)
    CTFontGetGlyphsForCharacters(font, units, &glyphs, units.count)
    return glyphs
}

/// Emoji are pictures, which are larger than the text beside them when that is small.
func checkEmoji() {
    let emoji = font("AppleColorEmoji", 60), traits = CTFontGetSymbolicTraits(emoji), glyph = glyphs("😀", emoji)
    check(traits.contains(.traitColorGlyphs) && traits.rawValue >> 28 == 12, "\(traits)")
    // The advance is of whole points, and the box is that of the picture.
    for (size, advance, box) in [(12.1, 16.0, CGRect(x: 0.348, y: -3.026, width: 15.129, height: 15.129)), (27.7, 28, CGRect(x: 0.069, y: -3.463, width: 27.703, height: 27.703)),
                                 (117.99, 118, CGRect(x: 0, y: -14.749, width: 117.993, height: 117.993))] {
        let sized = font("AppleColorEmoji", size)
        let found = CTFontGetBoundingRectsForGlyphs(sized, .default, glyph, nil, 1), width = CTFontGetAdvancesForGlyphs(sized, .default, glyph, nil, 1)
        check(width == advance && isNear(found, box, within: 0.03), "\(size): \(width) \(found)")
    }
    check(CTFontCreatePathForGlyph(emoji, glyph[0], nil) == nil)
    // It has its own colors, however the text is to be drawn.
    for mode in [CGTextDrawingMode.fill, .stroke, .invisible] {
        let bitmap = Bitmap(), half = font("AppleColorEmoji", 40)
        bitmap.context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        bitmap.context.setTextDrawingMode(mode)
        CTFontDrawGlyphs(half, glyph, [CGPoint(x: 20, y: 10)], 1, bitmap.context)
        check(isBox(bitmap.box(), 22 ... 57, 7 ... 42, within: 1), "\(mode.rawValue): \(String(describing: bitmap.box()))")
        check(bitmap.box { red, _, blue in blue > 200 && red < 50 } == nil)
    }
    // In clear text it isn't drawn, but it is no fainter in faint text.
    for (alpha, isDrawn) in [(0, false), (0.25, true)] as [(CGFloat, Bool)] {
        let bitmap = Bitmap(), color = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: alpha)
        CTLineDraw(line("😀", [kCTFontAttributeName: font("AppleColorEmoji", 40), kCTForegroundColorAttributeName: color]), bitmap.context)
        check((bitmap.box { _, green, _ in green > 150 } != nil) == isDrawn, "\(alpha)")
    }
}

private func isBox(_ box: (x: ClosedRange<Int>, y: ClosedRange<Int>)?, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>, within: Int) -> Bool {
    guard let box else { return false }
    return abs(box.x.lowerBound - x.lowerBound) <= within && abs(box.x.upperBound - x.upperBound) <= within
        && abs(box.y.lowerBound - y.lowerBound) <= within && abs(box.y.upperBound - y.upperBound) <= within
}

/// Glyphs of layers in the colors of a palette, or in that of the text.
func checkColorGlyphs() {
    let arial = font("ArialMT", 40)
    let shapes = glyphs("AHI", arial).map { [UInt8($0 >> 8), UInt8($0 & 0xFF)] }
    // A is an H of the palette's color, and over it an I of the text's.
    let layers = [0, 0, 0, 1, 0, 0, 0, 14, 0, 0, 0, 20, 0, 2] + shapes[0] + [0, 0, 0, 2] + shapes[1] + [0, 0] + shapes[2] + [0xFF, 0xFF]
    let palettes: [UInt8] = [0, 0, 0, 1, 0, 1, 0, 1, 0, 0, 0, 14, 0, 0, 0, 0, 0xFF, 0xFF]
    guard let layered = font(arial, adding: [("COLR", layers), ("CPAL", palettes)], size: 40) else { return check(false) }
    check(CTFontGetSymbolicTraits(layered).contains(.traitColorGlyphs) && !CTFontGetSymbolicTraits(arial).contains(.traitColorGlyphs))
    let bitmap = Bitmap()
    bitmap.context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
    CTFontDrawGlyphs(layered, [glyphs("A", layered)[0]], [CGPoint(x: 20, y: 10)], 1, bitmap.context)
    let red = bitmap.box { red, green, _ in red > 150 && green < 100 }, green = bitmap.box { red, green, _ in green > 150 && red < 100 }
    // The I covers a side of the H.
    check(isBox(red, 28 ... 45, 10 ... 38, within: 1), "\(String(describing: red))")
    check(isBox(green, 24 ... 27, 10 ... 38, within: 1), "\(String(describing: green))")
    // Others are drawn as ever.
    let plain = Bitmap()
    plain.context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
    CTFontDrawGlyphs(layered, [glyphs("H", layered)[0]], [CGPoint(x: 20, y: 10)], 1, plain.context)
    check(plain.box { red, _, _ in red > 100 } == nil && isBox(plain.box(), 23 ... 45, 10 ... 38, within: 1))
}

/// Text is filled, outlined, or cut out of what is drawn after it, as the context says.
func checkTextDrawingModes() {
    let helvetica = font("Helvetica", 60), glyph = glyphs("H", helvetica)
    let expected: [(mode: CGTextDrawingMode, drawn: Int, left: Int)] = [(.fill, 690, 14400), (.stroke, 229, 14400), (.fillStroke, 736, 14400), (.invisible, 0, 14400),
                                                                        (.fillClip, 690, 701), (.strokeClip, 229, 736), (.fillStrokeClip, 736, 742), (.clip, 0, 621)]
    for (mode, drawn, left) in expected {
        let context = CGContext(data: nil, width: 120, height: 120, bitsPerComponent: 8, bytesPerRow: 480, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        func covered() -> Int {
            let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
            return (0 ..< 120 * 120).reduce(0) { $0 + Int(bytes[$1 * 4 + 3]) } / 255
        }
        context.setTextDrawingMode(mode)
        CTFontDrawGlyphs(helvetica, glyph, [CGPoint(x: 20, y: 20)], 1, context)
        let first = covered()
        context.fill(CGRect(x: 0, y: 0, width: 120, height: 120))
        check(abs(first - drawn) <= 12 && abs(covered() - left) <= 12, "\(mode.rawValue): \(first) \(covered())")
    }
}
