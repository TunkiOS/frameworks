import CoreGraphics
import CoreText
import Foundation

/// A paragraph style of numbers, and of a few settings that are bytes.
private func style(_ numbers: [(CTParagraphStyleSpecifier, CGFloat)], alignment: CTTextAlignment = .natural, breaking: CTLineBreakMode = .byWordWrapping) -> CTParagraphStyle {
    let values = UnsafeMutablePointer<CGFloat>.allocate(capacity: numbers.count + 1)
    defer { values.deallocate() }
    for (index, number) in numbers.enumerated() { values[index] = number.1 }
    return withUnsafePointer(to: alignment.rawValue) { alignment in
        withUnsafePointer(to: breaking.rawValue) { breaking in
            let settings = numbers.indices.map { CTParagraphStyleSetting(spec: numbers[$0].0, valueSize: MemoryLayout<CGFloat>.size, value: values + $0) }
                + [CTParagraphStyleSetting(spec: .alignment, valueSize: 1, value: alignment), CTParagraphStyleSetting(spec: .lineBreakMode, valueSize: 1, value: breaking)]
            return CTParagraphStyleCreate(settings, settings.count)
        }
    }
}
private func number(_ style: CTParagraphStyle, _ specifier: CTParagraphStyleSpecifier) -> CGFloat {
    var value = CGFloat(-99)
    return CTParagraphStyleGetValueForSpecifier(style, specifier, MemoryLayout<CGFloat>.size, &value) ? value : -99
}
private func tabs(_ style: CTParagraphStyle) -> [CTTextTab]? {
    var tabs: Unmanaged<CFArray>?
    return CTParagraphStyleGetValueForSpecifier(style, .tabStops, MemoryLayout<Unmanaged<CFArray>?>.size, &tabs) ? tabs?.takeUnretainedValue() as? [CTTextTab] : nil
}

func checkParagraphStyles() {
    let plain = CTParagraphStyleCreate(nil, 0)
    check(CFGetTypeID(plain) == CTParagraphStyleGetTypeID() && number(plain, .headIndent) == 0 && number(plain, .lineHeightMultiple) == 0)
    check(tabs(plain).map { $0.count == 12 && isNear($0.map { CGFloat(CTTextTabGetLocation($0)) }, (1 ... 12).map { CGFloat($0) * 28 }) } ?? false)
    var alignment = UInt8(0)
    check(CTParagraphStyleGetValueForSpecifier(plain, .alignment, 1, &alignment) && alignment == CTTextAlignment.natural.rawValue)

    let set = style([(.headIndent, 12.5), (.lineSpacingAdjustment, 3)], alignment: .center)
    check(number(set, .headIndent) == 12.5 && number(set, .lineSpacingAdjustment) == 3)
    check(CTParagraphStyleGetValueForSpecifier(set, .alignment, 1, &alignment) && alignment == CTTextAlignment.center.rawValue)
    check(CFEqual(set, CTParagraphStyleCreateCopy(set)) && !CFEqual(set, plain))
    // A number may be a Float.
    var small = Float(7.5)
    withUnsafePointer(to: &small) { small in
        var setting = CTParagraphStyleSetting(spec: .tailIndent, valueSize: 4, value: small)
        check(number(CTParagraphStyleCreate(&setting, 1), .tailIndent) == 7.5)
    }

    let tab = CTTextTabCreate(.right, 100, nil)
    check(CTTextTabGetAlignment(tab) == .right && CTTextTabGetLocation(tab) == 100 && CFGetTypeID(tab) == CTTextTabGetTypeID())
    var array = [tab] as CFArray
    withUnsafePointer(to: &array) { array in
        var setting = CTParagraphStyleSetting(spec: .tabStops, valueSize: MemoryLayout<CFArray>.size, value: array)
        let tabbed = CTParagraphStyleCreate(&setting, 1)
        check(tabs(tabbed)?.count == 1)
        // What is after the tab ends at a right one.
        check(isNear(CTLineGetTypographicBounds(line("a\tb", [kCTParagraphStyleAttributeName: tabbed]), nil, nil, nil), 100))
    }
}

/// A line in Menlo at 10 points, with tab stops and a direction for its paragraph.
private func tabbedLine(_ text: String, _ stops: [(CGFloat, CTTextAlignment)], isRightToLeft: Bool = false) -> CTLine {
    var array = stops.map { CTTextTabCreate($0.1, Double($0.0), nil) } as CFArray
    var direction = (isRightToLeft ? CTWritingDirection.rightToLeft : .leftToRight).rawValue, interval = CGFloat(28)
    let paragraph = withUnsafePointer(to: &array) { array in
        withUnsafePointer(to: &direction) { direction in
            withUnsafePointer(to: &interval) { interval in
                CTParagraphStyleCreate([
                    CTParagraphStyleSetting(spec: .tabStops, valueSize: MemoryLayout<CFArray>.size, value: array),
                    CTParagraphStyleSetting(spec: .baseWritingDirection, valueSize: 1, value: direction),
                    CTParagraphStyleSetting(spec: .defaultTabInterval, valueSize: MemoryLayout<CGFloat>.size, value: interval),
                ], 3)
            }
        }
    }
    return line(text, [kCTFontAttributeName: font("Menlo-Regular", 10), kCTParagraphStyleAttributeName: paragraph])
}

/// Where the glyph of a character is in a line.
private func glyphPlace(_ line: CTLine, _ index: Int) -> CGFloat? {
    for run in CTLineGetGlyphRuns(line) as? [CTRun] ?? [] {
        let count = CTRunGetGlyphCount(run)
        var indices = [CFIndex](repeating: 0, count: count), places = [CGPoint](repeating: .zero, count: count)
        CTRunGetStringIndices(run, CFRange(), &indices)
        CTRunGetPositions(run, CFRange(), &places)
        if let place = indices.firstIndex(of: index) { return places[place].x }
    }
    return nil
}

/// Tab stops out of order, at a side of the line, and at the end of a line that runs right to left. The numbers are Core Text's on macOS 27.0.1.
func checkTabSides() {
    func isAt(_ line: CTLine, _ index: Int, _ place: CGFloat) -> Bool { glyphPlace(line, index).map { isNear($0, place, within: 0.05) } ?? false }
    let letter = CGFloat(6.0205)

    // A tab goes to the first stop after it in the order given, and those further apart are counted from the last one given.
    let unordered = tabbedLine("aa\tbb\tcc", [(60, .left), (40, .left)])
    check(isAt(unordered, 3, 60) && isAt(unordered, 6, 96))
    let passed = tabbedLine("aaaaaa\tbb\tcc", [(80, .left), (20, .left), (50, .left)])
    check(isAt(passed, 7, 80) && isAt(passed, 10, 106))

    // Left and right are sides of the line; natural and justified stops are where the text starts.
    let text = "aa\tbbb\tcc"
    for (alignment, place, turned) in [(CTTextAlignment.left, 50, 40.04), (.right, 50 - 3 * letter, 21.98), (.center, 50 - 1.5 * letter, 31.01),
                                       (.justified, 50, 21.98), (.natural, 50, 21.98)] as [(CTTextAlignment, CGFloat, CGFloat)] {
        check(isAt(tabbedLine(text, [(50, alignment)]), 3, place), "\(alignment.rawValue)")
        check(isAt(tabbedLine(text, [(50, alignment)], isRightToLeft: true), 3, turned), "\(alignment.rawValue) right to left")
    }

    // Of what ends a line that runs right to left, only the spaces after the last tab are left of where it is drawn from.
    let tab = tabbedLine("aa\t", [(50, .right)], isRightToLeft: true)
    check(isAt(tab, 2, 0) && isAt(tab, 0, 50 - 2 * letter) && isNear(CTLineGetTrailingWhitespaceWidth(tab), 50 - 2 * letter, within: 0.05))
    let spaced = tabbedLine("aa\t ", [(50, .left)], isRightToLeft: true)
    check(isAt(spaced, 3, -letter) && isAt(spaced, 2, 0) && isAt(spaced, 0, 50 - 3 * letter))
    let before = tabbedLine("aa \t", [(50, .left)], isRightToLeft: true)
    check(isAt(before, 3, 0) && isAt(before, 2, 50 - 3 * letter) && isAt(before, 0, 50 - 2 * letter))

    // Text too long to end at a left stop starts there if the paragraph runs right to left, and where the tab is at a right stop if it doesn't.
    check(isNear(CTLineGetTypographicBounds(tabbedLine("aa bb\tccccc", [(55, .left)], isRightToLeft: true), nil, nil, nil), 55 + 5 * letter, within: 0.05))
    check(isNear(CTLineGetTypographicBounds(tabbedLine("aa bb\tccccc", [(55, .right)]), nil, nil, nil), 10 * letter, within: 0.05))
}

func checkRubyAnnotations() {
    let ruby = CTRubyAnnotationCreateWithAttributes(.center, .auto, .before, "a" as CFString, [:] as CFDictionary)
    check(CFGetTypeID(ruby) == CTRubyAnnotationGetTypeID() && CTRubyAnnotationGetAlignment(ruby) == .center && CTRubyAnnotationGetOverhang(ruby) == .auto)
    check(CTRubyAnnotationGetSizeFactor(ruby) == 0.5 && CTRubyAnnotationGetTextForPosition(ruby, .before) as String? == "a" && CTRubyAnnotationGetTextForPosition(ruby, .after) == nil)
    check(CTRubyAnnotationGetSizeFactor(CTRubyAnnotationCreateWithAttributes(.start, .none, .after, "b" as CFString, [kCTRubyAnnotationSizeFactorAttributeName: 0.25] as CFDictionary)) == 0.25)
    let copy = CTRubyAnnotationCreateCopy(ruby)
    check(CTRubyAnnotationGetAlignment(copy) == .center && CTRubyAnnotationGetTextForPosition(copy, .before) as String? == "a")
}

// MARK: Frames

private let text = "The quick brown fox jumps over the lazy dog.\nPack my box with five dozen liquor jugs, and then some more of them.\n\nEnd"
private let column = CGPath(rect: CGRect(x: 10, y: 20, width: 200, height: 300), transform: nil)

private func frame(_ string: NSAttributedString, _ path: CGPath = column, _ range: CFRange = CFRange(), _ attributes: [CFString: Any]? = nil) -> CTFrame {
    CTFramesetterCreateFrame(CTFramesetterCreateWithAttributedString(string), range, path, attributes as CFDictionary?)
}
private func lines(_ frame: CTFrame) -> [CTLine] { CTFrameGetLines(frame) as! [CTLine] }
private func starts(_ frame: CTFrame) -> [Int] { lines(frame).map { CTLineGetStringRange($0).location } }
private func origins(_ frame: CTFrame) -> [CGPoint] {
    var origins = [CGPoint](repeating: .zero, count: lines(frame).count)
    CTFrameGetLineOrigins(frame, CFRange(), &origins)
    return origins
}

func checkFrames() {
    let plain = frame(string(text))
    check(CFGetTypeID(plain) == CTFrameGetTypeID() && CTFrameGetPath(plain) == column && CTFrameGetFrameAttributes(plain) == nil)
    check(same(CTFrameGetStringRange(plain), 0, 118) && same(CTFrameGetVisibleStringRange(plain), 0, 118))
    check(starts(plain) == [0, 20, 40, 45, 67, 90, 108, 114, 115], "\(starts(plain))")
    check(isNear(origins(plain).map(\.y), (0 ..< 9).map { 281 - CGFloat($0) * 24 }) && origins(plain).allSatisfy { $0.x == 0 }, "\(origins(plain))")
    var some = [CGPoint](repeating: .zero, count: 3)
    CTFrameGetLineOrigins(plain, CFRange(location: 1, length: 2), &some)
    check(isNear(some.map(\.y), [257, 233, 0]))

    // Newer fonts' lines are as tall as they say, in whole points.
    check(isNear(origins(frame(string(text, [kCTFontAttributeName: font("Times New Roman", 14)]))).map(\.y), (0 ..< 7).map { 288 - CGFloat($0) * 16 }))
    // What doesn't fit isn't there.
    let short = frame(string(text), CGPath(rect: CGRect(x: 0, y: 0, width: 200, height: 50), transform: nil))
    check(starts(short) == [0, 20] && same(CTFrameGetVisibleStringRange(short), 0, 40))
    check(starts(frame(string(text), column, CFRange(location: 10, length: 40))) == [10, 31, 45] && lines(frame(string(""))).isEmpty)

    // Text goes around a hole, whether it is of the path or of its own, and between a shape's sides.
    let hole = CGRect(x: 60, y: 200, width: 60, height: 60), holed = CGMutablePath()
    holed.addRect(CGRect(x: 0, y: 0, width: 200, height: 300))
    holed.addRect(hole)
    let around = frame(string(text), holed)
    check(starts(around) == [0, 20, 26, 35, 40, 45, 50, 57, 62, 67, 90, 108, 114, 115] && isNear(origins(around).prefix(4).map(\.x), [0, 0, 120, 0]))
    let clipped = frame(string(text), CGPath(rect: CGRect(x: 0, y: 0, width: 200, height: 300), transform: nil), CFRange(),
                        [kCTFrameClippingPathsAttributeName: [[kCTFramePathClippingPathAttributeName: CGPath(rect: hole, transform: nil)]]])
    check(starts(clipped) == starts(around))
    check(isNear(origins(frame(string(text), column, CFRange(), [kCTFramePathWidthAttributeName: 10]))[0].y, 276))
    let round = frame(string(text), CGPath(ellipseIn: CGRect(x: 0, y: 0, width: 220, height: 220), transform: nil))
    check(starts(round) == [0, 10, 26, 45, 67, 90, 108, 114] && isNear(origins(round)[0].x, 41.526), "\(origins(round)[0])")

    checkFramedParagraphs()
    checkVerticalFrames()
    checkSuggestedSizes()
}

private func checkFramedParagraphs() {
    func framed(_ numbers: [(CTParagraphStyleSpecifier, CGFloat)], alignment: CTTextAlignment = .natural, breaking: CTLineBreakMode = .byWordWrapping) -> CTFrame {
        frame(string(text, [kCTParagraphStyleAttributeName: style(numbers, alignment: alignment, breaking: breaking)]))
    }
    check(isNear(origins(framed([], alignment: .right)).prefix(3).map(\.x), [21.025, 27.705, 161.074]))
    check(isNear(origins(framed([], alignment: .center)).prefix(3).map(\.x), [10.513, 13.853, 80.537]))
    check(starts(framed([], breaking: .byCharWrapping)).prefix(3) == [0, 21, 42] && starts(framed([], breaking: .byTruncatingTail)) == [0, 45, 114, 115])
    let indented = framed([(.firstLineHeadIndent, 20), (.headIndent, 10), (.tailIndent, -15)])
    check(starts(indented) == [0, 16, 35, 45, 62, 80, 95, 108, 114, 115] && isNear(origins(indented).prefix(4).map(\.x), [20, 10, 10, 20]))
    check(isNear(origins(framed([(.lineSpacingAdjustment, 5), (.paragraphSpacing, 7), (.paragraphSpacingBefore, 3)])).map(\.y), [281, 252, 223, 184, 155, 126, 97, 58, 19]))
    check(isNear(origins(framed([(.lineHeightMultiple, 1.5)])).prefix(2).map(\.y), [269, 233]))
    // Its own height is a line's, too.
    let tall = framed([(.minimumLineHeight, 40)])
    var ascent = CGFloat(0), descent = CGFloat(0)
    CTLineGetTypographicBounds(lines(tall)[0], &ascent, &descent, nil)
    check(isNear(origins(tall).prefix(2).map(\.y), [273, 233]) && isNear(ascent, 27) && isNear(descent, 13), "\(ascent) \(descent)")
}

private func checkVerticalFrames() {
    let left = frame(string(text), column, CFRange(), [kCTFrameProgressionAttributeName: CTFrameProgression.rightToLeft.rawValue])
    check(starts(left) == [0, 31, 45, 73, 105, 114, 115] && isNear(origins(left).prefix(2).map(\.x), [181, 157]) && origins(left)[0].y == 300)
    let right = frame(string(text), column, CFRange(), [kCTFrameProgressionAttributeName: CTFrameProgression.leftToRight.rawValue])
    check(isNear(origins(right).prefix(2).map(\.x), [5, 29]))
    // Its lines run down.
    let bitmap = Bitmap()
    CTFrameDraw(frame(string("HHH"), CGPath(rect: CGRect(x: 0, y: 0, width: 60, height: 60), transform: nil), CFRange(), [kCTFrameProgressionAttributeName: 1]), bitmap.context)
    check(bitmap.box().map { $0.y.upperBound - $0.y.lowerBound > 35 && $0.x.upperBound - $0.x.lowerBound < 20 } ?? false, "\(String(describing: bitmap.box()))")
    // Text of vertical forms leaves the text position as it is in the turned line.
    for (progression, x, end) in [(CTFrameProgression.rightToLeft, 90.0, 60.0), (.leftToRight, 10, 40)] {
        let text = string("漢字漢字漢字漢字漢字", [kCTFontAttributeName: font("HiraginoSans-W3", 20), kCTVerticalFormsAttributeName: true]), after = Bitmap()
        let vertical = frame(text, CGPath(rect: CGRect(x: 0, y: 0, width: 100, height: 125), transform: nil), CFRange(), [kCTFrameProgressionAttributeName: progression.rawValue])
        check(isNear(origins(vertical)[0].x, x) && origins(vertical)[0].y == 125, "\(origins(vertical))")
        CTFrameDraw(vertical, after.context)
        check(isNear([after.context.textPosition.x, after.context.textPosition.y], [-125, end]), "\(progression.rawValue) \(after.context.textPosition)")
    }
}

private func checkSuggestedSizes() {
    let framesetter = CTFramesetterCreateWithAttributedString(string(text)), none = CGFloat.greatestFiniteMagnitude
    var fit = CFRange()
    func size(_ width: CGFloat, _ height: CGFloat) -> [CGFloat] {
        let size = CTFramesetterSuggestFrameSizeWithConstraints(framesetter, CFRange(), nil, CGSize(width: width, height: height), &fit)
        return [size.width, size.height]
    }
    check(isNear(size(200, none), [195.693, 216]) && same(fit, 0, 118))
    check(isNear(size(none, none), [621.416, 96]) && isNear(size(0, 0), [621.416, 96]))
    check(isNear(size(200, 50), [178.975, 48]) && same(fit, 0, 40))
    let typesetter = CTFramesetterGetTypesetter(framesetter)
    check(CFGetTypeID(framesetter) == CTFramesetterGetTypeID() && CFGetTypeID(typesetter) == CTTypesetterGetTypeID())
    check(starts(CTFramesetterCreateFrame(CTFramesetterCreateWithTypesetter(typesetter), CFRange(), column, nil)).count == 9)
}

/// Text whose paragraph is given no stops has twelve at the left: in a paragraph that runs right to left the text after a tab ends at
/// one. So it is with no paragraph style, with an empty one, and with one that has a direction or an interval only.
func checkStandardTabs() {
    func width(_ text: String, _ style: CTParagraphStyle?) -> CGFloat {
        var attributes: [CFString: Any] = [kCTFontAttributeName: font("Menlo-Regular", 10)]
        attributes[kCTParagraphStyleAttributeName] = style
        return CTLineGetTypographicBounds(line(text, attributes), nil, nil, nil)
    }
    func style(_ direction: CTWritingDirection, interval: CGFloat? = nil) -> CTParagraphStyle {
        var direction = direction.rawValue, interval = interval
        return withUnsafePointer(to: &direction) { direction in
            var settings = [CTParagraphStyleSetting(spec: .baseWritingDirection, valueSize: 1, value: direction)]
            guard interval != nil else { return CTParagraphStyleCreate(settings, 1) }
            return withUnsafePointer(to: &interval) { interval in
                settings.append(CTParagraphStyleSetting(spec: .defaultTabInterval, valueSize: MemoryLayout<CGFloat>.size, value: interval))
                return CTParagraphStyleCreate(settings, 2)
            }
        }
    }
    let hebrew = "\u{5D0}\u{5D1}\t\u{5D2}\u{5D3}\t\u{5D4}\u{5D5}", mixed = "\u{5D0}\u{5D1}\taa\tb"
    let turned = style(.rightToLeft), natural = style(.natural), across = style(.leftToRight)
    for (text, widths) in [("a\tb\tc\td", [90.02, 90.02, 84, 90.02, 90.02]), ("aa\tbb", [40.04, 40.04, 28, 40.04, 40.04]), ("ab \t", [28, 28, 28, 28, 28]),
                           (hebrew, [56, 56, 56, 68, 56]), ("aa\t\u{5D0}\u{5D1}", [40, 40, 28, 40, 40]), (mixed, [56, 56, 56, 62.02, 56])] as [(String, [CGFloat])] {
        let found = [width(text, nil), width(text, natural), width(text, turned), width(text, across), width(text, style(.natural, interval: 28))]
        check(isNear(found, widths), "\(text.unicodeScalars.map(\.value)) \(found)")
    }
}
