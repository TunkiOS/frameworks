import CoreGraphics
import CoreText
import Foundation

func string(_ text: String, _ attributes: [CFString: Any] = [:], size: CGFloat = 20) -> NSAttributedString {
    let all = [kCTFontAttributeName: font("Helvetica", size)].merging(attributes) { $1 }
    return NSAttributedString(string: text, attributes: Dictionary(uniqueKeysWithValues: all.map { (NSAttributedString.Key($0.key as String), $0.value) }))
}
func line(_ text: String, _ attributes: [CFString: Any] = [:], size: CGFloat = 20) -> CTLine { CTLineCreateWithAttributedString(string(text, attributes, size: size)) }
func runs(_ line: CTLine) -> [CTRun] { CTLineGetGlyphRuns(line) as! [CTRun] }
func isNear(_ a: [CGFloat], _ b: [CGFloat]) -> Bool { a.count == b.count && zip(a, b).allSatisfy { isNear($0, $1) } }
func same(_ range: CFRange, _ location: Int, _ length: Int) -> Bool { range.location == location && range.length == length }

/// A bitmap a test draws in, and where it is drawn on.
struct Bitmap {
    let context = CGContext(data: nil, width: 120, height: 60, bitsPerComponent: 8, bytesPerRow: 480, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

    /// The rows, from the bottom, and columns that have pixels at least half covered that a test accepts.
    func box(where isWanted: (_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> Bool = { _, _, _ in true }) -> (x: ClosedRange<Int>, y: ClosedRange<Int>)? {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        var columns: [Int] = [], rows: [Int] = []
        for y in 0 ..< 60 {
            for x in 0 ..< 120 {
                let pixel = bytes + (59 - y) * 480 + x * 4
                if pixel[3] > 127, isWanted(pixel[0], pixel[1], pixel[2]) { columns.append(x); rows.append(y) }
            }
        }
        guard let left = columns.min(), let right = columns.max(), let bottom = rows.min(), let top = rows.max() else { return nil }
        return (left ... right, bottom ... top)
    }
}

func checkLines() {
    let hello = line("Hello, World  ")
    var ascent = CGFloat(0), descent = CGFloat(0), leading = CGFloat(0)
    let width = CTLineGetTypographicBounds(hello, &ascent, &descent, &leading)
    check(isNear(width, 119.678) && isNear(ascent, 15.4) && isNear(descent, 4.6) && leading == 0, "\(width) \(ascent) \(descent) \(leading)")
    check(CTLineGetGlyphCount(hello) == 14)
    check(same(CTLineGetStringRange(hello), 0, 14))
    check(isNear(CTLineGetTrailingWhitespaceWidth(hello), 11.113), "\(CTLineGetTrailingWhitespaceWidth(hello))")
    check(isNear(CTLineGetPenOffsetForFlush(hello, 1, 200), 200 - 108.564) && isNear(CTLineGetPenOffsetForFlush(hello, 0.5, 200), (200 - 108.564) / 2))
    check(CFGetTypeID(hello) == CTLineGetTypeID() && CTLineGetTypeID() != CTRunGetTypeID())

    // What a line covers.
    check(isNear(CTLineGetBoundsWithOptions(hello, []), CGRect(x: 0, y: -4.6, width: 119.678, height: 24)))
    check(isNear(CTLineGetBoundsWithOptions(hello, .useOpticalBounds), CGRect(x: 0, y: -4.6, width: 108.564, height: 24)))
    check(isNear(CTLineGetBoundsWithOptions(hello, .useGlyphPathBounds), CGRect(x: 1.572, y: -2.969, width: 105.684, height: 17.363)))
    check(isNear(CTLineGetImageBounds(hello, nil), CGRect(x: 1.572, y: -2.969, width: 105.684, height: 17.363)))

    // Carets, in the middle of kerning, and what is at a place.
    check(isNear(CTLineGetOffsetForStringIndex(hello, 7, nil), 56.689) && isNear(CTLineGetOffsetForStringIndex(hello, 8, nil), 75.391))
    check(CTLineGetOffsetForStringIndex(hello, -1, nil) == 0 && isNear(CTLineGetOffsetForStringIndex(hello, 99, nil), 119.678))
    check(CTLineGetStringIndexForPosition(hello, CGPoint(x: 15, y: 0)) == 1 && CTLineGetStringIndexForPosition(hello, CGPoint(x: 24, y: 0)) == 2)
    check(CTLineGetStringIndexForPosition(hello, CGPoint(x: -5, y: 0)) == 0 && CTLineGetStringIndexForPosition(hello, CGPoint(x: 500, y: 0)) == 14)
    var edges: [CGFloat] = []
    CTLineEnumerateCaretOffsets(line("ab")) { offset, _, _, _ in edges.append(offset) }
    check(isNear(edges, [0, 11.123, 11.123, 22.246]), "\(edges)")
    edges = []
    CTLineEnumerateCaretOffsets(line("ab")) { offset, _, _, stop in edges.append(offset); stop.pointee = true }
    check(edges.count == 1)

    // Nothing at all is still a line.
    let empty = line("")
    check(runs(empty).isEmpty && CTLineGetGlyphCount(empty) == 0 && CTLineGetTypographicBounds(empty, nil, nil, nil) == 0)

    checkCutLines(hello)
    checkRuns(hello)
}

private func checkCutLines(_ hello: CTLine) {
    let token = line("\u{2026}")
    check(CTLineCreateTruncatedLine(hello, 500, .end, token).map { CTLineGetGlyphCount($0) } == 14)
    check(CTLineCreateTruncatedLine(hello, 5, .end, token) == nil)
    for kind in [CTLineTruncationType.start, .middle, .end] {
        guard let cut = CTLineCreateTruncatedLine(line("Hello, World"), 70, kind, token) else { check(false, "\(kind)"); continue }
        let width = CTLineGetTypographicBounds(cut, nil, nil, nil)
        check(width <= 70 && same(CTLineGetStringRange(cut), 0, 12) && CTLineGetGlyphCount(cut) < 12, "\(kind.rawValue) \(width) \(CTLineGetStringRange(cut)) \(CTLineGetGlyphCount(cut))")
    }
    guard let wide = CTLineCreateJustifiedLine(hello, 1, 150), let half = CTLineCreateJustifiedLine(hello, 0.5, 150) else { return check(false) }
    check(isNear(CTLineGetTypographicBounds(wide, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(wide), 150))
    check(isNear(CTLineGetTypographicBounds(half, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(half), (150 + 108.564) / 2))
}

private func checkRuns(_ hello: CTLine) {
    let run = runs(hello)[0]
    check(runs(hello).count == 1 && CTRunGetGlyphCount(run) == 14 && CTRunGetStatus(run) == [] && same(CTRunGetStringRange(run), 0, 14))
    var glyphs = [CGGlyph](repeating: 0, count: 3), places = [CGPoint](repeating: .zero, count: 3), advances = [CGSize](repeating: .zero, count: 3), indices = [0, 0, 0]
    CTRunGetGlyphs(run, CFRange(location: 7, length: 3), &glyphs)
    CTRunGetPositions(run, CFRange(location: 7, length: 3), &places)
    CTRunGetAdvances(run, CFRange(location: 7, length: 3), &advances)
    CTRunGetStringIndices(run, CFRange(location: 7, length: 3), &indices)
    check(glyphs == [58, 82, 85] && indices == [7, 8, 9])
    check(isNear(places.map(\.x), [56.689, 75.215, 86.338]) && isNear(advances.map(\.width), [18.525, 11.123, 6.66]), "\(places) \(advances)")
    check(isNear(CTRunGetTypographicBounds(run, CFRange(location: 7, length: 3), nil, nil, nil), 18.525 + 11.123 + 6.66))
    check(CTRunGetTextMatrix(run) == .identity)
    // These may always be missing, and the system's are.
    check(CTRunGetAdvancesPtr(run) == nil && CTRunGetGlyphsPtr(run) != nil && CTRunGetPositionsPtr(run) != nil && CTRunGetStringIndicesPtr(run) != nil)
    check((CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] != nil)

    // Letters another font has are a run of it, and a run that goes the other way says so.
    let mixed = runs(line("a\u{5D0}\u{5D1}"))
    check(mixed.count == 2 && CTRunGetStatus(mixed[1]).contains(.rightToLeft))
    // Different attributes make different runs, and ligatures are used unless they are turned off.
    let two = NSMutableAttributedString(attributedString: string("ab"))
    two.append(string("cd", [kCTForegroundColorAttributeName: CGColor(red: 1, green: 0, blue: 0, alpha: 1)]))
    check(runs(CTLineCreateWithAttributedString(two)).count == 2)
    // Kerning is after each letter, and tracking too.
    check(isNear(CTLineGetTypographicBounds(line("ab", [kCTKernAttributeName: 5]), nil, nil, nil), 32.246))
    check(isNear(CTLineGetTypographicBounds(line("ab", [kCTTrackingAttributeName: 5]), nil, nil, nil), 32.246))
}

/// A run says where its glyphs are before its text matrix moves them, as a program draws them.
func checkRunPlaces() {
    func places(_ matrix: CGAffineTransform, _ attributes: [CFString: Any] = [:]) -> (run: CTRun, places: [CGPoint]) {
        var matrix = matrix
        let font = CTFontCreateWithName("Helvetica" as CFString, 20, &matrix), run = runs(line("abc", attributes.merging([kCTFontAttributeName: font]) { $1 }))[0]
        var places = [CGPoint](repeating: .zero, count: 3)
        CTRunGetPositions(run, CFRange(), &places)
        check(places.elementsEqual(UnsafeBufferPointer(start: CTRunGetPositionsPtr(run), count: 3)) && CTRunGetTextMatrix(run) == matrix)
        return (run, places)
    }
    let raised: [CFString: Any] = [kCTBaselineOffsetAttributeName: 5]
    for matrix in [CGAffineTransform.identity, CGAffineTransform(scaleX: 0.5, y: 1), CGAffineTransform(a: 1, b: 0, c: 0.5, d: 1, tx: 0, ty: 0), CGAffineTransform(a: 1, b: 0.5, c: 0, d: 1, tx: 0, ty: 0),
                   CGAffineTransform(scaleX: 2, y: -3)] {
        let moved = places(matrix, raised).places.map { $0.applying(matrix) }
        check(isNear(moved.map(\.x), [0, 11.123, 22.246].map { $0 * matrix.a }) && isNear(moved.map(\.y), [5, 5, 5]), "\(matrix): \(moved)")
    }
    let narrow = places(CGAffineTransform(scaleX: 0.5, y: 1))
    check(isNear(narrow.places.map(\.x), [0, 11.123, 22.246]), "\(narrow.places)")
    // One that can't be undone is used as it is.
    check(places(CGAffineTransform(scaleX: 0, y: 1), raised).places == [CGPoint](repeating: CGPoint(x: 0, y: 5), count: 3))

    // A run by itself is drawn with the context's matrix alone, so it is as wide as without one until a program sets the run's.
    let plain = Bitmap(), own = Bitmap(), whole = Bitmap()
    CTRunDraw(narrow.run, plain.context, CFRange())
    check(plain.box().map { abs($0.x.upperBound - 31) <= 1 } ?? false, "\(String(describing: plain.box()))")
    whole.context.textMatrix = CTRunGetTextMatrix(narrow.run)
    CTRunDraw(narrow.run, whole.context, CFRange())
    // They are at the same places when a program draws them so.
    var glyphs = [CGGlyph](repeating: 0, count: 3)
    CTRunGetGlyphs(narrow.run, CFRange(), &glyphs)
    own.context.setFont(CGFont("Helvetica" as CFString)!)
    own.context.setFontSize(20)
    own.context.textMatrix = CTRunGetTextMatrix(narrow.run)
    own.context.showGlyphs(glyphs, at: narrow.places)
    if let box = own.box(), let expected = whole.box() {
        check(abs(box.x.lowerBound - expected.x.lowerBound) <= 1 && abs(box.x.upperBound - expected.x.upperBound) <= 1 && abs(box.x.upperBound - 15) <= 1, "\(box) \(expected)")
    } else {
        check(false, "Nothing was drawn")
    }
}

func checkTypesetters() {
    let typesetter = CTTypesetterCreateWithAttributedString(string("The quick brown fox jumps"))
    check(CFGetTypeID(typesetter) == CTTypesetterGetTypeID())
    let fit = CTTypesetterSuggestLineBreak(typesetter, 0, 100)
    check(fit == 10, "\(fit)")
    check(CTTypesetterSuggestClusterBreak(typesetter, 0, 100) >= fit && CTTypesetterSuggestLineBreak(typesetter, 10, 1000) == 15)
    check(same(CTLineGetStringRange(CTTypesetterCreateLine(typesetter, CFRange(location: 4, length: 5))), 4, 5))
    check(same(CTLineGetStringRange(CTTypesetterCreateLine(typesetter, CFRange(location: 4, length: 0))), 4, 21))
    // A long string needs leave to be laid out.
    let longest = string(String(repeating: "a", count: 10240)), long = string(String(repeating: "a", count: 10241))
    check(CTTypesetterCreateWithAttributedStringAndOptions(longest, nil) != nil && CTTypesetterCreateWithAttributedStringAndOptions(long, nil) == nil)
    check(CTTypesetterCreateWithAttributedStringAndOptions(long, [kCTTypesetterOptionAllowUnboundedLayout: true] as CFDictionary) != nil)
}

func checkDrawing() {
    let plain = Bitmap(), red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), blue = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    plain.context.textPosition = CGPoint(x: 10, y: 20)
    CTLineDraw(line("HH"), plain.context)
    check(plain.box().map { $0.x.lowerBound >= 10 && $0.x.upperBound <= 40 && abs($0.y.lowerBound - 20) <= 1 && abs($0.y.upperBound - 34) <= 1 } ?? false, "\(String(describing: plain.box()))")
    // The pen is then after the line.
    check(isNear(plain.context.textPosition.x, 10 + 28.887) && isNear(plain.context.textPosition.y, 20), "\(plain.context.textPosition)")

    let coloured = Bitmap()
    coloured.context.textPosition = CGPoint(x: 10, y: 20)
    CTLineDraw(line("HH", [kCTForegroundColorAttributeName: red, kCTUnderlineStyleAttributeName: CTUnderlineStyle.single.rawValue, kCTUnderlineColorAttributeName: blue]), coloured.context)
    check(coloured.box { r, _, b in r > 200 && b < 50 }.map { $0.y.lowerBound >= 19 } ?? false)
    check(coloured.box { r, _, b in b > 200 && r < 50 }.map { $0.y.upperBound < 20 && $0.x.upperBound - $0.x.lowerBound > 25 } ?? false)
    // But where it was, if there is a line under the text.
    check(isNear(coloured.context.textPosition.x, 10), "\(coloured.context.textPosition)")

    // The context's own colour is used where the text says so.
    let own = Bitmap()
    own.context.setFillColor(blue)
    CTLineDraw(line("HH", [kCTForegroundColorFromContextAttributeName: true]), own.context)
    check(own.box { r, _, b in b > 200 && r < 50 } != nil)
    // A part of a run is drawn where it is in the line.
    let part = Bitmap()
    CTRunDraw(runs(line("HH"))[0], part.context, CFRange(location: 1, length: 1))
    check(part.box().map { $0.x.lowerBound >= 14 } ?? false)
}

/// Lines under text are of whole pixels, and one goes on under runs whose fonts or heights differ.
func checkUnderlinePixels() {
    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), clear = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0)
    func text(_ name: String, _ size: CGFloat, _ attributes: [CFString: Any] = [:]) -> NSAttributedString {
        let font = CTFontCreateWithName(name as CFString, size, nil)
        return string("H", [kCTFontAttributeName: font, kCTForegroundColorAttributeName: clear, kCTUnderlineColorAttributeName: red, kCTUnderlineStyleAttributeName: 1].merging(attributes) { $1 })
    }
    /// The rows from the baseline that are drawn in a column, all of whose pixels are covered.
    func rows(_ texts: [NSAttributedString], column: Int = 2, scale: CGFloat = 1, isFlipped: Bool = false, x: CGFloat = 0) -> [Int] {
        let whole = NSMutableAttributedString(), bitmap = Bitmap(), context = bitmap.context
        texts.forEach(whole.append)
        if isFlipped { context.translateBy(x: 0, y: 60) }
        context.scaleBy(x: scale, y: isFlipped ? -scale : scale)
        context.textMatrix = CGAffineTransform(scaleX: 1, y: isFlipped ? -1 : 1)
        context.textPosition = CGPoint(x: x, y: 30 / scale)
        CTLineDraw(CTLineCreateWithAttributedString(whole), context)
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        return (0 ..< 60).filter { bytes[(59 - $0) * 480 + column * 4 + 3] > 250 }.map { $0 - 30 }
    }
    // 14.4 points long, it covers all of the last pixel.
    check(rows([text("Helvetica", 20)], column: 14) == [-3] && rows([text("Helvetica", 20)], column: 15).isEmpty)
    // One pixel is half the descent down: 3.91 points of it at 17 points, and 4.14 at 18.
    for (name, size, expected) in [("Helvetica", 10, [-2]), ("Helvetica", 17, [-2]), ("Helvetica", 18, [-3]), ("Georgia", 18, [-2]), ("Georgia", 19, [-3]), ("Menlo-Regular", 16, [-2]),
                                   ("Menlo-Regular", 17, [-3]), ("Helvetica", 21, [-4, -3]), ("Helvetica", 40, [-4, -3]), ("Georgia", 40, [-5, -4])] as [(String, CGFloat, [Int])] {
        for isFlipped in [false, true] {
            let found = rows([text(name, size)], isFlipped: isFlipped)
            check(found == expected, "\(name) \(size) \(isFlipped): \(found)")
        }
    }
    check(rows([text("Helvetica", 20)], scale: 2) == [-4, -3] && rows([text("Helvetica", 40)], scale: 2) == [-8, -7, -6, -5])
    let thick = [kCTUnderlineStyleAttributeName: 2]
    check(rows([text("Helvetica", 20, thick)]) == [-3, -2] && rows([text("Helvetica", 40, thick)]) == [-6, -5, -4, -3])

    let double = [kCTUnderlineStyleAttributeName: 9]
    for (name, size, scale, expected) in [("Helvetica", 20, 1, [-4, -2]), ("Helvetica", 40, 1, [-5, -3]), ("Georgia", 40, 1, [-6, -4]), ("Helvetica", 48, 1, [-9, -8, -5, -4]),
                                          ("Helvetica", 20, 2, [-6, -2]), ("Helvetica", 40, 2, [-16, -15, -14, -4, -3, -2])] as [(String, CGFloat, CGFloat, [Int])] {
        let found = rows([text(name, size, double)], scale: scale)
        check(found == expected, "\(name) \(size) \(scale): \(found)")
    }
    // The larger letters' line goes on under the smaller, but not if another color or none is between them.
    let small = text("Helvetica", 20), large = text("Helvetica", 40), green = CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1)
    check(rows([small, large]) == [-4, -3] && rows([small, large], column: 30) == [-4, -3])
    check(rows([small, text("Helvetica", 40, [kCTUnderlineColorAttributeName: green])]) == [-3])
    check(rows([small, text("Helvetica", 40, [kCTUnderlineStyleAttributeName: 0]), large]) == [-3])
    // Dashes are where they would be if the text started at 0.
    for (style, expected) in [(0x101, "..###...###...###"), (0x201, ".....##########.."), (0x301, "...###...########"), (0x102, "..###...###...###")] {
        let text = text("Helvetica", 20, [kCTUnderlineStyleAttributeName: style, kCTKernAttributeName: 30])
        let found = String((10 ..< 27).map { rows([text], column: $0, x: 10).isEmpty ? "." : "#" })
        check(found == expected, "\(style): \(found)")
    }
    // Raised letters leave it where it is, and lowered ones take it with them.
    for (offset, expected) in [(3, [-4, -3]), (10, [-4, -3]), (-3, [-7, -6]), (-10, [-14, -13])] as [(CGFloat, [Int])] {
        let found = rows([large, text("Helvetica", 40, [kCTBaselineOffsetAttributeName: offset])])
        check(found == expected, "\(offset): \(found)")
    }
    // The middle of a smaller font's line of one pixel is in that pixel's, so the thicker one drawn there covers half of a pixel at both sides.
    let lowered = rows([large, text("Helvetica", 20, [kCTBaselineOffsetAttributeName: -3])])
    check(lowered == [-5], "\(lowered)")
    // Raised less, they have it where the letters go down to: 4.2 points of 9.2.
    let lower = rows([text("Helvetica", 40, [kCTBaselineOffsetAttributeName: 5])]), two = rows([text("Helvetica", 40, [kCTBaselineOffsetAttributeName: 5, kCTUnderlineStyleAttributeName: 9])])
    check(lower == [-4, -3] && two == [-4, -2], "\(lower) \(two)")
    // Lines through text are of whole pixels too, but each run has its own.
    let through: [CFString: Any] = [kCTUnderlineStyleAttributeName: 0, "NSStrikethrough" as CFString: 1, "NSStrikethroughColor" as CFString: red]
    let both = [text("Helvetica", 20, through), text("Helvetica", 40, through)]
    check(rows(both) == [5] && rows(both, column: 30) == [9, 10])
    // Alone, they have it no higher than the baseline.
    let raised = rows([text("Helvetica", 40, [kCTBaselineOffsetAttributeName: 10])])
    check(raised == [-1, 0], "\(raised)")
}

func checkTextMatrix() {
    func isBox(_ box: (x: ClosedRange<Int>, y: ClosedRange<Int>)?, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>) -> Bool {
        guard let box else { return false }
        return zip([box.x.lowerBound, box.x.upperBound, box.y.lowerBound, box.y.upperBound], [x.lowerBound, x.upperBound, y.lowerBound, y.upperBound]).allSatisfy { abs($0 - $1) <= 1 }
    }
    func drawing(_ matrix: CGAffineTransform, _ draw: (CGContext) -> Void) -> Bitmap {
        let bitmap = Bitmap()
        bitmap.context.textMatrix = matrix
        bitmap.context.textPosition = CGPoint(x: 40, y: 25)
        draw(bitmap.context)
        return bitmap
    }
    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), font = CTFontCreateWithName("Helvetica" as CFString, 20, nil)
    let twice = CGAffineTransform(scaleX: 2, y: 2), turned = CGAffineTransform(rotationAngle: .pi / 2)
    // The letters are turned where they are, and the text position moves as if they weren't.
    let letters = line("HH", [kCTFontAttributeName: font])
    let large = drawing(twice) { CTLineDraw(letters, $0) }
    check(isBox(large.box(), 43 ... 79, 25 ... 53) && isNear(large.context.textPosition.x, 68.887) && large.context.textPosition.y == 25, "\(String(describing: large.box()))")
    let sideways = drawing(turned) { CTLineDraw(letters, $0) }
    check(isBox(sideways.box(), 25 ... 53, 26 ... 37) && isNear(sideways.context.textPosition.x, 68.887), "\(String(describing: sideways.box()))")
    // Those of a run by itself are moved too.
    let second = drawing(turned) { CTRunDraw(runs(letters)[0], $0, CFRange(location: 1, length: 1)) }
    check(isBox(second.box(), 25 ... 39, 40 ... 51), "\(String(describing: second.box()))")
    // Their bounds aren't, nor is what is behind them.
    let bounds = CTLineGetImageBounds(letters, large.context)
    check(isNear(bounds.minX, 70.459) && bounds.minY == 25 && isNear(bounds.width, 25.83) && isNear(bounds.height, 14.346), "\(bounds)")
    let marked = line("  ", [kCTFontAttributeName: font, kCTBackgroundColorAttributeName: red])
    check(isBox(drawing(twice) { CTLineDraw(marked, $0) }.box(), 40 ... 50, 20 ... 40))
    // A font moves the places of its glyphs as well.
    var glyphs = [CGGlyph](repeating: 0, count: 2)
    CTFontGetGlyphsForCharacters(font, Array("HH".utf16), &glyphs, 2)
    let own = drawing(turned) { CTFontDrawGlyphs(font, glyphs, [.zero, CGPoint(x: 15, y: 5)], 2, $0) }
    check(isBox(own.box(), 20 ... 39, 26 ... 52), "\(String(describing: own.box()))")
    // The ends of a line under text are turned, but not how thick it is.
    let under = line("HH", [kCTFontAttributeName: font, kCTUnderlineStyleAttributeName: 2, kCTUnderlineColorAttributeName: red])
    func isRed(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> Bool { red > 100 }
    let plain = drawing(.identity) { CTLineDraw(under, $0) }.box(where: isRed), long = drawing(twice) { CTLineDraw(under, $0) }.box(where: isRed)
    check(isBox(plain, 40 ... 68, 22 ... 23) && isBox(long, 40 ... 97, 20 ... 21), "\(String(describing: plain)) \(String(describing: long))")
    check(drawing(turned) { CTLineDraw(under, $0) }.box(where: isRed) == nil)
}

func checkWritingDirections() {
    /// The units that a line's glyphs are for, from the left, when a part of its text has directions.
    func order(_ text: String, _ directions: [Int], _ part: Range<Int>, _ change: (NSMutableAttributedString) -> Void = { _ in }) -> [Int] {
        let string = NSMutableAttributedString(attributedString: string(text))
        string.addAttribute(kCTWritingDirectionAttributeName as NSAttributedString.Key, value: directions, range: NSRange(part))
        change(string)
        return runs(CTLineCreateWithAttributedString(string)).flatMap { run in
            var indices = [CFIndex](repeating: 0, count: CTRunGetGlyphCount(run))
            CTRunGetStringIndices(run, CFRange(location: 0, length: 0), &indices)
            return indices
        }
    }
    // Set apart, which only turns what is beside or between; and made to run a way, whatever the letters.
    check(order("a, b.", [0], 0 ..< 5) == [0, 1, 2, 3, 4] && order("a, b.", [1], 0 ..< 5) == [4, 0, 1, 2, 3])
    check(order("a, b.", [1], 1 ..< 4) == [0, 3, 2, 1, 4] && order("12 34", [1], 0 ..< 5) == [3, 4, 2, 0, 1])
    check(order("abc def!", [3], 0 ..< 8) == [7, 6, 5, 4, 3, 2, 1, 0] && order("abc def!", [3], 1 ..< 7) == [0, 6, 5, 4, 3, 2, 1, 7])
    check(order("\u{5D0}\u{5D1} cd", [2], 0 ..< 5) == [0, 1, 2, 3, 4] && order("\u{5D0}\u{5D1} cd", [0], 0 ..< 5) == [1, 0, 2, 3, 4])
    // Only the first direction counts, and other attributes don't end what it is for.
    check(order("a, b.", [1, 2], 0 ..< 5) == [4, 0, 1, 2, 3] && order("a, b.", [0, 3], 0 ..< 5) == [0, 1, 2, 3, 4] && order("a, b.", [3, 0], 0 ..< 5) == [4, 3, 2, 1, 0])
    check(order("a, b.", [1], 0 ..< 5) { $0.addAttribute(kCTUnderlineStyleAttributeName as NSAttributedString.Key, value: 1, range: NSRange(0 ..< 2)) } == [4, 0, 1, 2, 3])
    // The paragraph keeps its own, by which its lines are aligned.
    let frame = CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(string("abc", [kCTWritingDirectionAttributeName: [3]])), CFRange(location: 0, length: 0),
                                         CGPath(rect: CGRect(x: 0, y: 0, width: 200, height: 60), transform: nil), nil)
    var origin = CGPoint(x: 9, y: 9)
    CTFrameGetLineOrigins(frame, CFRange(location: 0, length: 1), &origin)
    check(origin.x == 0, "\(origin)")
}

func checkGlyphInfoAndDelegates() {
    let helvetica = font("Helvetica", 20)
    guard let info = CTGlyphInfoCreateWithGlyph(36, helvetica, "x" as CFString) else { return check(false) }
    check(CTGlyphInfoGetGlyph(info) == 36 && CTGlyphInfoGetCharacterCollection(info) == .identityMapping && CFGetTypeID(info) == CTGlyphInfoGetTypeID())
    var glyph = CGGlyph(0)
    CTRunGetGlyphs(runs(line("x", [kCTGlyphInfoAttributeName: info]))[0], CFRange(location: 0, length: 1), &glyph)
    check(glyph == 36, "\(glyph)")
    // A number counts if it is the font's own, or of the collection its glyphs are numbered by: Japan1, GB1 and Korea1 here.
    for (name, own, usual) in [("HiraMinProN-W3", 3, 34), ("HiraginoSansGB-W3", 2, 34), ("AppleSDGothicNeo-Regular", 5, 34), ("Helvetica", 0, 36)] as [(String, UInt16, CGGlyph)] {
        for collection in 0 ... 5 as ClosedRange<UInt16> {
            for number in [0, 100] as [CGGlyph] {
                let info = CTGlyphInfoCreateWithCharacterIdentifier(number, CTCharacterCollection(rawValue: collection)!, "A" as CFString)
                CTRunGetGlyphs(runs(line("A", [kCTFontAttributeName: font(name, 20), kCTGlyphInfoAttributeName: info]))[0], CFRange(location: 0, length: 1), &glyph)
                check(glyph == (collection == 0 || collection == own ? number : usual), "\(name) \(collection) \(number) \(glyph)")
            }
        }
    }

    // A delegate gives the room something else takes. What is laid out may be kept, so what it refers to is static.
    let place = UnsafeMutableRawPointer(bitPattern: 0x10)!
    var callbacks = CTRunDelegateCallbacks(version: kCTRunDelegateVersion1, dealloc: { _ in }, getAscent: { _ in 30 }, getDescent: { _ in 7 }, getWidth: { $0 == UnsafeMutableRawPointer(bitPattern: 0x10) ? 42 : 0 })
    guard let delegate = CTRunDelegateCreate(&callbacks, place) else { return check(false) }
    check(CTRunDelegateGetRefCon(delegate) == place && CFGetTypeID(delegate) == CTRunDelegateGetTypeID())
    var ascent = CGFloat(0), descent = CGFloat(0)
    let width = CTLineGetTypographicBounds(line("\u{FFFC}", [kCTRunDelegateAttributeName: delegate]), &ascent, &descent, nil)
    check(width == 42 && ascent == 30 && descent == 7, "\(width) \(ascent) \(descent)")

    // It is told when it is let go.
    let isGone = UnsafeMutablePointer<Bool>.allocate(capacity: 1)
    isGone.initialize(to: false)
    callbacks.dealloc = { $0.assumingMemoryBound(to: Bool.self).pointee = true }
    autoreleasepool { _ = CTRunDelegateCreate(&callbacks, isGone) }
    check(isGone.pointee)
}
