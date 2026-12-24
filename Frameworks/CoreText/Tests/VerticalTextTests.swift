import CoreGraphics
import CoreText
import Foundation

private func vertical(_ text: String, _ name: String = "HiraginoSans-W3", _ more: [CFString: Any] = [:], size: CGFloat = 20) -> CTLine {
    line(text, [kCTFontAttributeName: font(name, size), kCTVerticalFormsAttributeName: true].merging(more) { $1 })
}

private func bounds(_ line: CTLine) -> [CGFloat] {
    var ascent = CGFloat(0), descent = CGFloat(0), leading = CGFloat(0)
    let width = CTLineGetTypographicBounds(line, &ascent, &descent, &leading)
    return [width, ascent, descent, leading]
}

private func positions(_ run: CTRun) -> [CGPoint] {
    var positions = [CGPoint](repeating: .zero, count: CTRunGetGlyphCount(run))
    CTRunGetPositions(run, CFRange(), &positions)
    return positions
}

private func isBox(_ bitmap: Bitmap, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>, within: Int = 2) -> Bool {
    guard let box = bitmap.box() else { return false }
    return abs(box.x.lowerBound - x.lowerBound) <= within && abs(box.x.upperBound - x.upperBound) <= within
        && abs(box.y.lowerBound - y.lowerBound) <= within && abs(box.y.upperBound - y.upperBound) <= within
}

/// Text whose glyphs are to be one below the other once its line is turned.
func checkVerticalForms() {
    let two = vertical("漢字"), run = runs(two)[0]
    // It is centered on the baseline, and each glyph goes down by its height.
    check(isNear(bounds(two), [40, 10, 10, 10]), "\(bounds(two))")
    check(CTRunGetStatus(run).rawValue == 4)
    let matrix = CTRunGetTextMatrix(run)
    check(isNear([matrix.a, matrix.b, matrix.c, matrix.d], [0, 1, -1, 0]), "\(matrix)")
    let places = positions(run)
    check(isNear(places.map(\.x), [-10, -10]) && isNear(places.map(\.y), [-17.6, -37.6]), "\(places)")
    let glyphs = CTLineGetBoundsWithOptions(two, .useGlyphPathBounds)
    check(isNear(glyphs, CGRect(x: 0.9, y: -9.14, width: 37.88, height: 18.04), within: 0.05), "\(glyphs)")
    check(isNear(bounds(vertical("Ab漢"))[0], 47.92) && isNear(bounds(vertical("ab 12"))[0], 57.36))

    // What is added after a character is added below it, and a baseline goes to the side.
    let kerned = vertical("漢A", "HiraginoSans-W3", [kCTKernAttributeName: 3])
    check(isNear(bounds(kerned)[0], 41) && isNear((0 ..< 2).map { CTLineGetOffsetForStringIndex(kerned, $0, nil) }, [0, 21.5]), "\(bounds(kerned))")
    check(isNear(Array(bounds(vertical("漢A", "HiraginoSans-W3", [kCTBaselineOffsetAttributeName: 4]))[1 ... 2]), [14, 6]))

    // It is drawn along the line, which a program turns, and doesn't move the text position.
    let bitmap = Bitmap()
    bitmap.context.textPosition = CGPoint(x: 10, y: 30)
    CTLineDraw(two, bitmap.context)
    check(isBox(bitmap, 10 ... 48, 20 ... 39), "\(String(describing: bitmap.box()))")
    check(bitmap.context.textPosition == CGPoint(x: 10, y: 30), "\(bitmap.context.textPosition)")
}

/// Vertical text under text matrices, by the line and by the run, and the lines beside it.
func checkVerticalDrawing() {
    let text = vertical("漢AB")
    func checkBox(_ matrix: CGAffineTransform, _ place: CGPoint, isRun: Bool, _ x: ClosedRange<Int>, _ y: ClosedRange<Int>, line: UInt = #line) {
        let bitmap = Bitmap()
        bitmap.context.textMatrix = matrix
        bitmap.context.textPosition = place
        if isRun { CTRunDraw(runs(text)[0], bitmap.context, CFRange()) } else { CTLineDraw(text, bitmap.context) }
        check(isBox(bitmap, x, y), "\(String(describing: bitmap.box()))", line: line)
    }
    let turned = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0), flipped = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 0)
    checkBox(.identity, CGPoint(x: 10, y: 30), isRun: false, 10 ... 57, 20 ... 39)
    checkBox(turned, CGPoint(x: 30, y: 5), isRun: false, 21 ... 39, 5 ... 52)
    checkBox(flipped, CGPoint(x: 60, y: 30), isRun: false, 11 ... 58, 20 ... 39)
    // A run by itself is upright.
    checkBox(.identity, CGPoint(x: 30, y: 55), isRun: true, 20 ... 38, 6 ... 53)
    checkBox(turned, CGPoint(x: 10, y: 30), isRun: true, 10 ... 57, 20 ... 39)
    checkBox(flipped, CGPoint(x: 30, y: 5), isRun: true, 20 ... 38, 5 ... 52)

    // Lines are at the text's edge and through its middle; a thick one is no thicker, and two are at both sides of where one is.
    let clear = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 0), red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    func rows(_ attributes: [CFString: Any]) -> ClosedRange<Int>? {
        let bitmap = Bitmap(), colors: [CFString: Any] = [kCTForegroundColorAttributeName: clear, kCTUnderlineColorAttributeName: red, "NSStrikethroughColor" as CFString: red]
        bitmap.context.textPosition = CGPoint(x: 4, y: 30)
        CTLineDraw(vertical("II", "HiraginoSans-W3", colors.merging(attributes) { $1 }, size: 40), bitmap.context)
        return bitmap.box()?.y
    }
    for (style, expected) in [(1, 9 ... 10), (2, 9 ... 10), (9, 7 ... 12)] {
        check(rows([kCTUnderlineStyleAttributeName: style]) == expected, "\(style): \(String(describing: rows([kCTUnderlineStyleAttributeName: style])))")
    }
    check(rows(["NSStrikethrough" as CFString: 1]) == 29 ... 30, "\(String(describing: rows(["NSStrikethrough" as CFString: 1])))")
}
