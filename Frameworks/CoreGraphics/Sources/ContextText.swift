import CoreFoundation
import CoreGraphicsPrivate
import Foundation

/// How a context draws text.
struct TextState {
    var font: NativeGraphicsFont?
    var size = 0.0
    var spacing = 0.0
    var mode: Int32 = 0
    /// What the bytes of text are; nil when the font wasn't chosen for text.
    var encoding: Int32?
}

private extension NativeBitmapContext {
    /// Draws glyphs at places in text space.
    func show(_ glyphs: [UInt16], at positions: [CGPoint]) {
        guard let font = text.font?.font else { return }
        storage.show(glyphs, at: positions.map { ($0.x, $0.y) }, font: font, size: text.size, matrix: textMatrix.numbers, mode: text.mode)
    }

    /// Draws glyphs one after another, and moves the text position past them.
    func show(_ glyphs: [UInt16]) {
        guard let font = text.font?.font, !glyphs.isEmpty else { return }
        var x = 0.0
        let positions = glyphs.map { glyph in
            defer { x += Double(font.advance(of: glyph)) * text.size / Double(font.unitsPerEm) + text.spacing }
            return CGPoint(x: x, y: 0)
        }
        show(glyphs, at: positions)
        textMatrix.tx += x * textMatrix.a
        textMatrix.ty += x * textMatrix.b
    }

    /// Draws text whose bytes are what its font was chosen for.
    func show(_ bytes: UnsafeBufferPointer<UInt8>) {
        guard let font = text.font?.font, let encoding = text.encoding else { return }
        // QUIRK: bytes that aren't Mac Roman are the numbers of glyphs. Observed on macOS 27.0.1 with Helvetica; TextABI pins it.
        show(bytes.map { encoding == 1 ? font.glyph(forMacRoman: $0) : UInt16($0) })
    }
}

private extension CGAffineTransform {
    var numbers: [Double] { [a, b, c, d, tx, ty] }
}

private func list<Element>(_ start: UnsafePointer<Element>?, _ count: Int) -> [Element]? {
    guard let start, count > 0 else { return nil }
    return Array(UnsafeBufferPointer(start: start, count: count))
}

/// Sets the room added after each glyph.
@c(CGContextSetCharacterSpacing)
public func contextSetSpacing(_ context: OpaquePointer?, _ spacing: CGFloat) { bitmap(context)?.text.spacing = spacing }

/// Moves where the next text goes.
@c(CGContextSetTextPosition)
public func contextSetTextPosition(_ context: OpaquePointer?, _ x: CGFloat, _ y: CGFloat) {
    guard let bitmap = bitmap(context) else { return }
    (bitmap.textMatrix.tx, bitmap.textMatrix.ty) = (x, y)
}

/// Where the next text goes.
@c(CGContextGetTextPosition)
public func contextTextPosition(_ context: OpaquePointer?) -> CGPoint {
    bitmap(context).map { CGPoint(x: $0.textMatrix.tx, y: $0.textMatrix.ty) } ?? CGPoint(x: 0, y: 0)
}

/// Sets how text is placed and turned.
@c(CGContextSetTextMatrix)
public func contextSetTextMatrix(_ context: OpaquePointer?, _ matrix: CGAffineTransform) { bitmap(context)?.textMatrix = matrix }

/// How text is placed and turned.
@c(CGContextGetTextMatrix)
public func contextTextMatrix(_ context: OpaquePointer?) -> CGAffineTransform { bitmap(context)?.textMatrix ?? CGAffineTransformIdentity }

/// Sets how glyphs are painted.
@c(CGContextSetTextDrawingMode)
public func contextSetTextMode(_ context: OpaquePointer?, _ mode: Int32) { bitmap(context)?.text.mode = mode }

// QUIRK: a font set this way isn't for CGContextShowText, which then draws nothing.
// Observed on macOS 27.0.1 with Helvetica and Courier; TextABI pins it.
/// Sets the font glyphs are drawn in; none draws nothing.
@c(CGContextSetFont)
public func contextSetFont(_ context: OpaquePointer?, _ font: OpaquePointer?) {
    guard let bitmap = bitmap(context) else { return }
    bitmap.text.font = nativeFont(font)
    bitmap.text.encoding = nil
}

/// Sets the size glyphs are drawn at, which may be done before there is a font.
@c(CGContextSetFontSize)
public func contextSetFontSize(_ context: OpaquePointer?, _ size: CGFloat) { bitmap(context)?.text.size = size }

/// Draws glyphs, each at a place in text space. The text position stays.
@c(CGContextShowGlyphsAtPositions)
public func contextShowGlyphs(_ context: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, at positions: UnsafePointer<CGPoint>?, _ count: Int) {
    guard let bitmap = bitmap(context), let glyphs = list(glyphs, count), let positions = list(positions, count) else { return }
    bitmap.show(glyphs, at: positions)
}

/// Asks for smoothed fonts, which there are none of: glyphs are drawn as other shapes are.
@c(CGContextSetShouldSmoothFonts)
public func contextSetSmoothing(_ context: OpaquePointer?, _ isSmooth: Bool) {}

/// Lets fonts be smoothed, which changes nothing.
@c(CGContextSetAllowsFontSmoothing)
public func contextAllowSmoothing(_ context: OpaquePointer?, _ isAllowed: Bool) {}

/// Asks for glyphs between pixels, where they always are.
@c(CGContextSetShouldSubpixelPositionFonts)
public func contextSetSubpixelPositions(_ context: OpaquePointer?, _ isExact: Bool) {}

/// Lets glyphs be between pixels, where they always are.
@c(CGContextSetAllowsFontSubpixelPositioning)
public func contextAllowSubpixelPositions(_ context: OpaquePointer?, _ isAllowed: Bool) {}

/// Asks for glyphs at the nearest parts of pixels, which changes nothing.
@c(CGContextSetShouldSubpixelQuantizeFonts)
public func contextSetQuantizing(_ context: OpaquePointer?, _ isRounded: Bool) {}

/// Lets glyphs be at the nearest parts of pixels, which changes nothing.
@c(CGContextSetAllowsFontSubpixelQuantization)
public func contextAllowQuantizing(_ context: OpaquePointer?, _ isAllowed: Bool) {}

/// Sets the font of text by name, its size and what its bytes are.
@c(CGContextSelectFont)
public func contextSelectFont(_ context: OpaquePointer?, _ name: UnsafePointer<CChar>?, _ size: CGFloat, _ encoding: Int32) {
    guard let bitmap = bitmap(context), let name, let font = FontIndex.shared.font(named: String(cString: name)) else { return }
    (bitmap.text.font, bitmap.text.size, bitmap.text.encoding) = (NativeGraphicsFont(font), size, encoding)
}

/// Draws text at the text position, which moves past it.
@c(CGContextShowText)
public func contextShowText(_ context: OpaquePointer?, _ text: UnsafePointer<CChar>?, _ count: Int) {
    guard let bitmap = bitmap(context), let text, count > 0 else { return }
    text.withMemoryRebound(to: UInt8.self, capacity: count) { bitmap.show(UnsafeBufferPointer(start: $0, count: count)) }
}

/// Draws text at a place, and moves the text position past it.
@c(CGContextShowTextAtPoint)
public func contextShowText(_ context: OpaquePointer?, _ x: CGFloat, _ y: CGFloat, _ text: UnsafePointer<CChar>?, _ count: Int) {
    contextSetTextPosition(context, x, y)
    contextShowText(context, text, count)
}

/// Draws glyphs at the text position, which moves past them.
@c(CGContextShowGlyphs)
public func contextShowGlyphs(_ context: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, _ count: Int) {
    guard let glyphs = list(glyphs, count) else { return }
    bitmap(context)?.show(glyphs)
}

/// Draws glyphs at a place, and moves the text position past them.
@c(CGContextShowGlyphsAtPoint)
public func contextShowGlyphs(_ context: OpaquePointer?, _ x: CGFloat, _ y: CGFloat, _ glyphs: UnsafePointer<UInt16>?, _ count: Int) {
    contextSetTextPosition(context, x, y)
    contextShowGlyphs(context, glyphs, count)
}

// QUIRK: the text matrix turns the glyphs but not the advances, and no character spacing is added. Observed on macOS 27.0.1 with
// a matrix twice the size and with a spacing of 5; TextABI pins it.
/// Draws glyphs, each as far from the last as is given, and moves the text position past them.
@c(CGContextShowGlyphsWithAdvances)
public func contextShowGlyphs(_ context: OpaquePointer?, _ glyphs: UnsafePointer<UInt16>?, advances: UnsafePointer<CGSize>?, _ count: Int) {
    guard let bitmap = bitmap(context), bitmap.text.font != nil, let glyphs = list(glyphs, count), let advances = list(advances, count) else { return }
    for (glyph, advance) in zip(glyphs, advances) {
        bitmap.show([glyph], at: [CGPoint(x: 0, y: 0)])
        bitmap.textMatrix.tx += advance.width
        bitmap.textMatrix.ty += advance.height
    }
}
