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

    // Where the baseline is between two pixels, a line goes with it or is of whole pixels, and that of small text is thinner than one.
    func shades(_ name: String, _ size: CGFloat, _ scale: CGFloat, _ shift: CGFloat, _ style: Int = 1) -> [Int: Int] {
        let bitmap = Bitmap(), context = bitmap.context
        context.scaleBy(x: scale, y: scale)
        context.textPosition = CGPoint(x: 0, y: (30 + shift) / scale)
        CTLineDraw(CTLineCreateWithAttributedString(text(name, size, [kCTUnderlineStyleAttributeName: style])), context)
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
        return Dictionary(uniqueKeysWithValues: (0 ..< 60).map { ($0 - 30, Int(bytes[(59 - $0) * 480 + 2 * 4 + 3])) }.filter { $0.1 > 0 })
    }
    let shaded: [(String, CGFloat, CGFloat, CGFloat, Int, [Int: Int])] = [
        ("Helvetica", 5, 1, 0, 1, [-2: 63]), ("Helvetica", 5, 1, 0.5, 1, [-1: 63]), ("Helvetica", 10, 1, 0.5, 1, [-1: 127, -2: 127]), ("Menlo-Regular", 13, 1, 0.5, 1, [-2: 255]),
        ("Helvetica", 5, 2, 0.5, 1, [-2: 255]), ("Menlo-Regular", 5, 2, 0.5, 1, [-1: 127, -2: 127]), ("Helvetica", 7, 2, 0, 1, [-3: 255]), ("Helvetica", 11, 2, 0.5, 1, [-2: 127, -3: 255, -4: 127]),
        ("TimesNewRomanPSMT", 12, 2, 0.5, 1, [-3: 255, -4: 255]), ("Helvetica", 6, 2, 0.5, 2, [-1: 127, -2: 255, -3: 127]), ("Helvetica", 7, 2, 0.5, 2, [-2: 255, -3: 255]),
        ("Helvetica", 5, 2, 0, 9, [-1: 191, -4: 191]), ("Helvetica", 10, 2, 0.5, 9, [0: 127, -1: 127, -4: 127, -5: 127]),
        // Two lines: with the baseline where a limit says where they are, and of whole pixels elsewhere. A quarter of a descent thick from 2 points to 4.
        ("TimesNewRomanPSMT", 8, 2, 0.5, 9, [0: 127, -1: 127, -4: 127, -5: 127]),
        ("HiraginoSans-W3", 17, 2, 0.5, 9, [-1: 127, -2: 127, -5: 127, -6: 127]), ("TimesNewRomanPSMT", 8.5, 3, 0.75, 9, [-1: 255, -7: 255]),
        ("TimesNewRomanPSMT", 17, 1, 0, 9, [-2: 235, -3: 41, -4: 194]), ("Courier", 17.5, 1, 0.25, 9, [-2: 63, -3: 191, -4: 63, -5: 191]),
        // No lower than the text, which is most of the way to where Courier's would be.
        ("Courier", 12, 1, 0, 1, [-2: 255]), ("Courier", 12.5, 1, 0.25, 1, [-2: 63, -3: 191]), ("Courier", 16.5, 1, 0.5, 1, [-3: 255]), ("Courier", 17, 1, 0.5, 1, [-3: 127, -4: 127]),
        // Thick ones are of one pixel where the text goes down by 2 points to 2.5.
        ("Verdana", 11.5, 1, 0, 2, [-2: 255]), ("Verdana", 12, 1, 0, 2, [-2: 255, -3: 255]), ("Verdana", 18, 1, 0, 2, [-3: 255, -4: 255]), ("HiraginoSans-W3", 16, 1, 0.25, 2, [-2: 255, -3: 255]),
        ("HiraginoSans-W3", 12, 1, 0.5, 1, [-2: 255]), ("HiraginoSans-W3", 17, 1, 0.5, 1, [-1: 127, -2: 127]),
    ]
    for (name, size, scale, shift, style, expected) in shaded {
        let found = shades(name, size, scale, shift, style)
        check(found.count == expected.count && expected.allSatisfy { abs((found[$0.key] ?? -9) - $0.value) < 3 }, "\(name) \(size) \(scale) \(shift) \(style): \(found)")
    }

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

/// Lines under text have gaps around the letters they would meet, and none under the spaces at a line's ends.
func checkUnderlineGaps() {
    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), clear = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0)
    func text(_ text: String, _ style: Int = 1, _ attributes: [CFString: Any] = [:]) -> NSMutableAttributedString {
        let all = [kCTForegroundColorAttributeName: clear, kCTUnderlineColorAttributeName: red, kCTUnderlineStyleAttributeName: style].merging(attributes) { $1 }
        return NSMutableAttributedString(attributedString: string(text, all))
    }
    /// The parts of the line whose middle is so far above the baseline, in points.
    func parts(_ text: NSAttributedString, at height: CGFloat, column: CGFloat = 2) -> [ClosedRange<CGFloat>] {
        let width = 1000, context = CGContext(data: nil, width: width, height: 480, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.scaleBy(x: 8, y: 8)
        context.textPosition = CGPoint(x: column, y: 30)
        CTLineDraw(CTLineCreateWithAttributedString(text), context)
        let row = context.data!.assumingMemoryBound(to: UInt8.self) + (479 - Int((30 + height) * 8)) * width * 4
        var parts: [ClosedRange<CGFloat>] = [], start: Int?
        for x in 0 ... width {
            let isDrawn = x < width && row[x * 4 + 3] > 127
            if isDrawn, start == nil { start = x }
            if !isDrawn, let first = start { parts.append(CGFloat(first) / 8 - column ... CGFloat(x) / 8 - column); start = nil }
        }
        return parts
    }
    func expect(_ text: NSAttributedString, at height: CGFloat = -1.5, _ expected: [ClosedRange<CGFloat>], line: UInt = #line) {
        let found = parts(text, at: height)
        let isSame = found.count == expected.count && zip(found, expected).allSatisfy { abs($0.lowerBound - $1.lowerBound) < 0.2 && abs($0.upperBound - $1.upperBound) < 0.2 }
        check(isSame, "\(text.string): \(found)", line: line)
    }

    // A gap is as wide as what of the letter is there, and a line's thickness more at both sides.
    let whole = [0 ... 11, 26.125 ... 35.75, 39.875 ... 55] as [ClosedRange<CGFloat>]
    expect(text("ngpyn"), whole)
    expect(text("nngpyqjnn"), [0 ... 22.125, 37.25 ... 46.875, 51 ... 61.5, 69.625 ... 93])
    expect(text("nngpyqjnn", 2), at: -2, [0 ... 21.125, 38.25 ... 43.625, 52 ... 60.5, 70.625 ... 93])
    expect(text("g g  g"), [10.625 ... 16.625, 27.25 ... 38.875, 49.5 ... 51])
    expect(text("ngpyn", 1, [kCTKernAttributeName: 4]), [0 ... 15, 25.75 ... 30.375, 34.125 ... 47.75, 51.875 ... 75])
    // Pieces shorter than three quarters of the thickness aren't drawn, so long as no dash ends there.
    expect(text("nngpyqjnn", 0x101), [0 ... 1, 4 ... 7, 10 ... 13, 16 ... 19, 22 ... 22.125, 40 ... 43, 46 ... 46.875, 52 ... 55, 58 ... 61, 70 ... 73, 76 ... 79, 82 ... 85, 88 ... 91])
    // The upper of two lines meets the letters' sides, one gap for each.
    expect(text("3,(;)", 9), at: 3.875, [11 ... 17.375, 20.75 ... 31.5, 34.875 ... 36])
    expect(text("3,(;)", 9), at: -8.125, [0 ... 36])

    // A vowel sign has its gap where it is drawn, under the letter before it, but not under what of the line is already drawn there.
    expect(text("कूक"), [0 ... 3.5, 12.9375 ... 31])
    expect(text("दूक"), [0 ... 7, 10.8125 ... 26])

    // Letters without a line, or with one of another color, have no gaps in others'.
    let without = text("agnjp"), blue = text("ngpyn"), stroked = text("ngpyn", 1, [kCTStrokeWidthAttributeName: 5])
    without.removeAttribute(kCTUnderlineStyleAttributeName as NSAttributedString.Key, range: NSRange(location: 1, length: 1))
    expect(without, [0 ... 12, 22.25 ... 33.625, 41.75 ... 49.25])
    blue.addAttribute(kCTUnderlineColorAttributeName as NSAttributedString.Key, value: CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1), range: NSRange(location: 2, length: 1))
    expect(blue, [0 ... 11, 21.75 ... 23, 26.125 ... 35.75, 39.875 ... 55.375])
    expect(stroked, whole)
    // Lines through text have none, nor do those of vertical text and those under Han characters, kana and hangul.
    let through = text("ngpyn", 0, ["NSStrikethrough" as CFString: 1, "NSStrikethroughColor" as CFString: red])
    expect(through, at: 5.25, [0 ... 55])
    for (letters, width) in [("かなカナ", 80), ("한국어", 52)] as [(String, CGFloat)] { expect(text(letters), [0 ... width]) }

    // Spaces at a line's ends have no line, but tabs do, and so do spaces that are the end of a run elsewhere.
    expect(text("  HA  "), [11 ... 38])
    expect(text("\u{2060} n"), [5.5 ... 17.5])
    expect(text("H  A"), [0 ... 38])
    expect(text(" \tH "), [5.5 ... 42.5])
    expect(text("H\t "), [0 ... 28])
    expect(text("   "), [])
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

/// Parts of a text that differ only in what they are drawn like are kerned to each other, and joined; ligatures end with them.
func checkKerningBetweenParts() {
    /// How much narrower a text is for two parts of it being beside each other.
    func kerning(_ text: String, _ font: CTFont, _ first: [CFString: Any] = [:], _ second: [CFString: Any] = [:]) -> CGFloat {
        let units = Array(text), middle = units.count / 2
        func part(_ text: String, _ attributes: [CFString: Any]) -> NSAttributedString { string(text, attributes.merging([kCTFontAttributeName: font]) { $1 }) }
        let parts = [part(String(units[..<middle]), first), part(String(units[middle...]), second)], both = NSMutableAttributedString(attributedString: parts[0])
        both.append(parts[1])
        func width(_ text: NSAttributedString) -> CGFloat { CTLineGetTypographicBounds(CTLineCreateWithAttributedString(text), nil, nil, nil) }
        return width(parts[0]) + width(parts[1]) - width(both)
    }
    let red = [kCTForegroundColorAttributeName: CGColor(red: 1, green: 0, blue: 0, alpha: 1)] as [CFString: Any], underlined = [kCTUnderlineStyleAttributeName: 1] as [CFString: Any]
    let helvetica = font("Helvetica", 20), system = CTFontCreateUIFontForLanguage(.system, 20, nil)!
    let pair = kerning("AV", helvetica, [:], red)
    check(isNear(pair, 1.475) && isNear(kerning("AV", helvetica, red, underlined), pair) && isNear(kerning("AV", helvetica, [kCTLanguageAttributeName: "ja"]), pair), "\(pair)")
    check(isNear(kerning("AV", helvetica, [kCTKernAttributeName: 0]), 0) && isNear(kerning("AV", helvetica, [:], [kCTKernAttributeName: 0]), 0))
    check(isNear(kerning("AV", helvetica, [:], [kCTLigatureAttributeName: 0]), pair) && isNear(kerning("AV", helvetica, [kCTSuperscriptAttributeName: 1]), pair))
    check(kerning("AV", font("Helvetica", 20), [:], [kCTVerticalFormsAttributeName: 1]) == 0)
    // Each run's own width is up to the next.
    let two = NSMutableAttributedString(attributedString: string("AV"))
    two.addAttributes([kCTUnderlineStyleAttributeName as NSAttributedString.Key: 1], range: NSRange(location: 1, length: 1))
    let widths = runs(CTLineCreateWithAttributedString(two)).map { CTRunGetTypographicBounds($0, CFRange(location: 0, length: 0), nil, nil, nil) }
    check(isNear(widths.map { CGFloat($0) }, [11.865, 13.34]), "\(widths)")
    // The system's font: not to other ligatures, or another superscript.
    let own = kerning("AV", system, red)
    check(own > 1 && isNear(kerning("AV", system, [kCTLigatureAttributeName: 1]), own) && isNear(kerning("AV", system, [kCTTrackingAttributeName: 0]), own), "\(own)")
    for other in [[kCTLigatureAttributeName: 0], [kCTLigatureAttributeName: 2], [kCTSuperscriptAttributeName: 0], [kCTSuperscriptAttributeName: 1], [kCTTrackingAttributeName: 1]] as [[CFString: Any]] {
        check(kerning("AV", system, other) == 0 && kerning("AV", system, [:], other) == 0 && isNear(kerning("AV", system, other, other), own), "\(other)")
    }
    // Arabic letters join, and the two that must be one glyph are, in the look of the first.
    check(kerning("\u{628}\u{64A}", font("GeezaPro", 20), red) > 5)
    let lamAlef = NSMutableAttributedString(attributedString: string("\u{644}\u{627}", [kCTFontAttributeName: font("GeezaPro", 20)]))
    lamAlef.addAttributes([kCTUnderlineStyleAttributeName as NSAttributedString.Key: 1], range: NSRange(location: 1, length: 1))
    let joined = runs(CTLineCreateWithAttributedString(lamAlef))
    check(joined.count == 1 && same(CTRunGetStringRange(joined[0]), 0, 2) && CTRunGetGlyphCount(joined[0]) == 1)
}

/// A line that can't be made narrow enough isn't made.
func checkUnjustifiable() {
    /// The width it is made to, for all of the difference, half and none of it; -1 where there is none.
    func widths(_ text: String, _ width: Double) -> [CGFloat] {
        let line = line(text, [kCTFontAttributeName: font("ArialMT", 20)])
        return [1, 0.5, 0].map { factor in CTLineCreateJustifiedLine(line, factor, width).map { CTLineGetTypographicBounds($0, nil, nil, nil) } ?? -1 }
    }
    for text in ["ab", "a b", "דה"] {
        check(widths(text, -0.5) == [-1, -1, -1], text)
        let narrow = widths(text, 5), natural = CGFloat(CTLineGetTypographicBounds(line(text, [kCTFontAttributeName: font("ArialMT", 20)]), nil, nil, nil))
        check(isNear(narrow, [5, -1, natural]), "\(text) \(narrow)")
        let wide = widths(text, 1000)
        check(isNear(wide, [1000, (1000 + natural) / 2, natural]), "\(text) \(wide)")
    }
    // One letter, joined ones and ideographs have nothing between them that goes away.
    for text in ["a", "بب", "漢字"] { check(widths(text, 5).prefix(2) == [-1, -1], text) }
}

/// Arabic letters that are kerned or justified stay joined, by glyphs between them.
func checkJoinedLetters() {
    let arial = font("ArialMT", 20), text = "\u{628}\u{628}\u{628}"
    var character = UniChar(0x640), tatweel = CGGlyph(0)
    check(CTFontGetGlyphsForCharacters(arial, &character, &tatweel, 1))
    /// How many tatweels a line has, and how wide they are together.
    func filled(_ line: CTLine) -> (count: Int, width: CGFloat) {
        var count = 0, width = CGFloat(0)
        for run in runs(line) {
            let all = CFRange(location: 0, length: 0), length = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: length), advances = [CGSize](repeating: .zero, count: length)
            CTRunGetGlyphs(run, all, &glyphs)
            CTRunGetAdvances(run, all, &advances)
            for (glyph, advance) in zip(glyphs, advances) where glyph == tatweel { count += 1; width += advance.width }
        }
        return (count, width)
    }
    let plain = line(text, [kCTFontAttributeName: arial]), natural = CTLineGetTypographicBounds(plain, nil, nil, nil)
    check(filled(plain).count == 0)
    // The first letter has them too, as the font draws it with the second one's glyph.
    let kerned = filled(line(text, [kCTFontAttributeName: arial, kCTKernAttributeName: 10]))
    check(kerned.count >= 3 && isNear(kerned.width, 30), "\(kerned)")
    guard let justified = CTLineCreateJustifiedLine(plain, 1, natural + 50) else { return check(false) }
    let room = filled(justified)
    check(room.count >= 2 && isNear(room.width, 50) && isNear(CTLineGetTypographicBounds(justified, nil, nil, nil), natural + 50), "\(room)")
}

/// A font that stood in for a text's own does so again for what it has, up to the next character of the text's own font.
func checkFontsUsedAgain() {
    /// The fonts of a line, in the order of its text.
    func names(_ text: NSAttributedString) -> [String] {
        runs(CTLineCreateWithAttributedString(text)).map { run in
            name((CTRunGetAttributes(run) as! [CFString: Any])[kCTFontAttributeName] as! CTFont) ?? ""
        }
    }
    func names(_ text: String) -> [String] { names(string(text, [kCTFontAttributeName: font("ArialMT", 20), kCTLanguageAttributeName: "zh-Hans"])) }
    let kana = names("か"), ideograph = names("漢")
    check(kana.count == 1 && ideograph.count == 1 && kana != ideograph, "\(kana) \(ideograph)")
    check(names("か漢") == kana && names("か、漢「漢」") == kana)
    check(names("漢か漢") == ideograph + kana + ideograph)
    check(names("かa漢") == kana + ["ArialMT"] + ideograph && names("か 漢") == kana + ["ArialMT"] + ideograph)
    // Nor is it past a change of attributes.
    let two = NSMutableAttributedString(attributedString: string("か漢", [kCTFontAttributeName: font("ArialMT", 20), kCTLanguageAttributeName: "zh-Hans"]))
    two.addAttributes([kCTUnderlineStyleAttributeName as NSAttributedString.Key: 1], range: NSRange(location: 1, length: 1))
    check(names(two) == kana + ideograph)
}

/// A short text that is made into a line again is as it was, and each line is of the font, the color and the text it was given.
func checkLinesMadeAgain() {
    func width(_ line: CTLine) -> Double { CTLineGetTypographicBounds(line, nil, nil, nil) }
    func attributes(_ line: CTLine) -> [CFString: Any] { runs(line).first.map { CTRunGetAttributes($0) as! [CFString: Any] } ?? [:] }
    let small = font("Helvetica", 12), large = font("Helvetica", 24)
    let first = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small]))
    let second = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small]))
    check(first !== second && width(first) == width(second) && width(first) > 20 && CTLineGetGlyphCount(second) == 5)
    // In another font of the same name, and in one that is equal but another object.
    let wide = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: large]))
    check(abs(width(wide) - 2 * width(first)) < 0.01 && CFEqual(attributes(wide)[kCTFontAttributeName] as! CTFont, large), "\(width(wide))")
    let equal = font("Helvetica", 12), third = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: equal]))
    check(width(third) == width(first) && CFEqual(attributes(third)[kCTFontAttributeName] as! CTFont, equal))
    // Each has the color it was given.
    let red = CGColor(red: 1, green: 0, blue: 0, alpha: 1), blue = CGColor(red: 0, green: 0, blue: 1, alpha: 1)
    for color in [red, blue, red] {
        let line = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small, kCTForegroundColorAttributeName: color]))
        check(width(line) == width(first) && CFEqual(attributes(line)[kCTForegroundColorAttributeName] as! CGColor, color))
    }
    check(attributes(CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small])))[kCTForegroundColorAttributeName] == nil)
    // What else a text has counts, though its characters and its font are the same.
    let kerned = CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small, kCTKernAttributeName: 2]))
    check(width(kerned) > width(first) + 7 && width(CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small]))) == width(first))
    // A string that is changed after a line was made of it gives a line of what it is then.
    let changing = NSMutableAttributedString(attributedString: string("Again", [kCTFontAttributeName: small]))
    check(width(CTLineCreateWithAttributedString(changing)) == width(first))
    changing.replaceCharacters(in: NSRange(location: 0, length: 5), with: "Another")
    let changed = CTLineCreateWithAttributedString(changing)
    check(CTLineGetGlyphCount(changed) == 7 && width(changed) > width(first) && CTLineGetStringRange(changed).length == 7)
    check(width(CTLineCreateWithAttributedString(string("Again", [kCTFontAttributeName: small]))) == width(first))
}

/// Text with tracking has only the ligatures it asks for.
func checkTrackedLigatures() {
    let baskerville = font("Baskerville", 20)
    guard CTFontCopyPostScriptName(baskerville) as String == "Baskerville" else { return }
    func count(_ attributes: [CFString: Any]) -> CFIndex { CTLineGetGlyphCount(line("office", attributes.merging([kCTFontAttributeName: baskerville]) { $1 })) }
    check(count([:]) == 5 && count([kCTTrackingAttributeName: 0]) == 5 && count([kCTKernAttributeName: 2]) == 5)
    for tracking in [0.01, 2, -1] {
        check(count([kCTTrackingAttributeName: tracking]) == 6 && count([kCTTrackingAttributeName: tracking, kCTLigatureAttributeName: 0]) == 6, "\(tracking)")
        check(count([kCTTrackingAttributeName: tracking, kCTLigatureAttributeName: 1]) == 5 && count([kCTTrackingAttributeName: tracking, kCTLigatureAttributeName: 2]) == 4, "\(tracking)")
    }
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
