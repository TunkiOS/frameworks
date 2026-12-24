import CoreGraphics
import CoreText
import Foundation

private let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)

/// Red ruby for a place.
private func ruby(_ text: String, _ alignment: UInt8 = 0, over overhang: UInt8 = 0, at position: CTRubyPosition = .before, _ more: [CFString: Any] = [:]) -> CTRubyAnnotation {
    let attributes = [kCTForegroundColorAttributeName: red as Any].merging(more) { $1 }
    return CTRubyAnnotationCreateWithAttributes(CTRubyAlignment(rawValue: alignment)!, CTRubyOverhang(rawValue: overhang)!, position, text as CFString, attributes as CFDictionary)
}

/// A text of 20 points with ruby for some of it.
private func annotated(_ text: String, _ ruby: CTRubyAnnotation, _ range: NSRange, _ more: [CFString: Any] = [:]) -> NSAttributedString {
    let string = NSMutableAttributedString(attributedString: string(text, [kCTFontAttributeName: font("HiraginoSans-W3", 20)].merging(more) { $1 }))
    string.addAttribute(NSAttributedString.Key(kCTRubyAnnotationAttributeName as String), value: ruby, range: range)
    return string
}
private func annotatedLine(_ text: String, _ ruby: CTRubyAnnotation, _ range: NSRange, _ more: [CFString: Any] = [:]) -> CTLine { CTLineCreateWithAttributedString(annotated(text, ruby, range, more)) }

/// Where the glyphs of a line's runs are.
private func places(_ line: CTLine) -> [CGFloat] {
    runs(line).flatMap { run in
        var positions = [CGPoint](repeating: .zero, count: CTRunGetGlyphCount(run))
        CTRunGetPositions(run, CFRange(), &positions)
        return positions.map(\.x)
    }
}

/// What is red once a line is drawn at 20, 30: no place of its glyphs may have been asked for before that, since Apple's then draws ruby elsewhere.
private func redBox(_ line: CTLine) -> (x: ClosedRange<Int>, y: ClosedRange<Int>)? {
    let bitmap = Bitmap()
    bitmap.context.textPosition = CGPoint(x: 20, y: 30)
    CTLineDraw(line, bitmap.context)
    return bitmap.box { red, green, _ in red > 60 && green < 60 }
}

private func isBox(_ box: (x: ClosedRange<Int>, y: ClosedRange<Int>)?, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>) -> Bool {
    guard let box else { return false }
    return abs(box.x.lowerBound - x.lowerBound) <= 2 && abs(box.x.upperBound - x.upperBound) <= 2 && abs(box.y.lowerBound - y.lowerBound) <= 2 && abs(box.y.upperBound - y.upperBound) <= 2
}

/// Ruby makes room for itself.
func checkRubyLayout() {
    let two = NSRange(location: 1, length: 2)
    func metrics(_ line: CTLine) -> [CGFloat] {
        var ascent = CGFloat(0), descent = CGFloat(0)
        let width = CTLineGetTypographicBounds(line, &ascent, &descent, nil)
        return [width, ascent, descent]
    }
    // Above and below it is as high as its font, and beside the text as wide as that or its own text.
    for (position, expected) in [(CTRubyPosition.before, [80, 27.6, 2.4]), (.after, [80, 17.6, 12.4]), (.interCharacter, [90, 17.6, 2.4]), (.inline, [100, 17.6, 2.4])] as [(CTRubyPosition, [CGFloat])] {
        let line = annotatedLine("は漢字は", ruby("かん", at: position), two)
        check(isNear(metrics(line), expected) && runs(line).count == 3, "\(position.rawValue): \(metrics(line))")
    }
    for (position, expected) in [(CTRubyPosition.before, 40.0), (.after, 30)] {
        let bounds = CTLineGetBoundsWithOptions(annotatedLine("は漢字は", ruby("かん", at: position), two), [])
        check(isNear(bounds, CGRect(x: 0, y: -12.4, width: 80, height: expected)), "\(position.rawValue): \(bounds)")
    }
    let sized = annotatedLine("は漢字は", ruby("かん", at: .before, [kCTFontAttributeName: font("HiraMinProN-W6", 14), kCTRubyAnnotationSizeFactorAttributeName: 0.5]), two)
    check(isNear(metrics(sized), [80, 31.6, 2.4]), "\(metrics(sized))")
    let usual = annotatedLine("は漢字は", ruby("かん", at: .before, [kCTRubyAnnotationSizeFactorAttributeName: 0]), two)
    check(isNear(metrics(usual), [80, 29.6, 2.4]), "\(metrics(usual))")

    // Seven letters are wider than two characters, by 30 points: they go over the text beside them by 5.
    let long = "かんじよみかた"
    for (alignment, overhang, expected) in [
        (0, 0, [0, 25, 55, 80]), (0, 1, [0, 32.5, 65, 85]), (0, 2, [0, 20, 52.5, 85]), (0, 3, [0, 20, 55, 90]),
        (1, 0, [0, 20, 40, 85]), (1, 1, [0, 20, 40, 90]), (2, 0, [0, 30, 50, 80]), (2, 1, [0, 30, 50, 85]), (2, 2, [0, 35, 55, 85]),
        (3, 0, [0, 45, 65, 85]), (3, 2, [0, 50, 70, 90]), (4, 0, [0, 20, 60, 80]), (4, 3, [0, 20, 70, 90]), (5, 0, [0, 25, 55, 80]),
    ] as [(UInt8, UInt8, [CGFloat])] {
        let found = places(annotatedLine("は漢字は", ruby(long, alignment, over: overhang), two))
        check(isNear(found, expected), "\(alignment) \(overhang): \(found)")
    }
    // Not over a line's end, or other ruby.
    check(isNear(places(annotatedLine("漢字は", ruby(long), NSRange(location: 0, length: 2))), [0, 32.5, 65]))
    check(isNear(places(annotatedLine("は漢字", ruby(long), two)), [0, 32.5, 65]))
    check(isNear(metrics(annotatedLine("漢字", ruby(long), NSRange(location: 0, length: 2)))[0], 70))
    for (factor, width) in [(0.35, 93.0), (0.8, 174)] {
        let line = annotatedLine("は漢は", ruby("かんじよみかたかな", 2, at: .before, [kCTRubyAnnotationSizeFactorAttributeName: factor]), NSRange(location: 1, length: 1))
        check(isNear(metrics(line)[0], width), "\(factor): \(metrics(line))")
    }

    // A line may only be broken around it, but for one narrower than that.
    let typesetter = CTTypesetterCreateWithAttributedString(annotated("はは漢字はは", ruby(long), NSRange(location: 2, length: 2)))
    for (width, expected) in [(40, [2, 1, 2, 1]), (60, [2, 1, 3]), (70, [2, 2, 2]), (90, [2, 3, 1]), (100, [4, 2]), (140, [6])] as [(Double, [Int])] {
        var start = 0, found: [Int] = []
        while start < 6, found.count < 9 {
            found.append(CTTypesetterSuggestLineBreak(typesetter, start, width))
            start += found.last!
        }
        check(found == expected, "\(width): \(found)")
    }
    check(isNear(places(CTTypesetterCreateLine(typesetter, CFRange(location: 3, length: 3))), [0, 20, 40]))

    // What is above counts as part of what is drawn.
    let bounds = CTLineGetBoundsWithOptions(annotatedLine("は漢字は", ruby("かん"), two), .useGlyphPathBounds)
    check(isNear(bounds, CGRect(x: 2.54, y: -1.42, width: 75.94, height: 28.26), within: 0.25), "\(bounds)")
}

/// Ruby is where it says, in its own color.
func checkRubyDrawing() {
    let two = NSRange(location: 1, length: 2)
    for (alignment, x) in [(0, 46 ... 73), (1, 41 ... 58), (2, 51 ... 68), (3, 61 ... 78), (4, 41 ... 78)] as [(UInt8, ClosedRange<Int>)] {
        let box = redBox(annotatedLine("は漢字は", ruby("かん", alignment), two))
        check(isBox(box, x, 48 ... 55), "\(alignment): \(String(describing: box))")
    }
    for (position, x, y) in [(CTRubyPosition.after, 46 ... 74, 18 ... 26), (.interCharacter, 81 ... 89, 28 ... 45), (.inline, 81 ... 98, 30 ... 37)] {
        let box = redBox(annotatedLine("は漢字は", ruby("かん", at: position), two))
        check(isBox(box, x, y), "\(position.rawValue): \(String(describing: box))")
    }
    let long = redBox(annotatedLine("は漢字は", ruby("かんじよみかた"), two))
    check(isBox(long, 36 ... 103, 48 ... 56), "\(String(describing: long))")
}
