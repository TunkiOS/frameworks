import CoreGraphics
internal import CoreTextPrivate
import Foundation

/// What a CTRunRef is to: glyphs beside one another that are alike.
final class NativeRun: NSObject {
    let run: TextRun
    private let string: ShapedString
    /// Whether it is the leftmost and the rightmost of its line.
    private let isFirst: Bool, isLast: Bool

    // In memory of their own, that a program is given pointers to.
    let glyphs: UnsafeMutableBufferPointer<UInt16>
    let positions: UnsafeMutableBufferPointer<CGPoint>
    let advances: UnsafeMutableBufferPointer<CGSize>
    let indices: UnsafeMutableBufferPointer<Int>

    init(_ run: TextRun, of string: ShapedString, isFirst: Bool, isLast: Bool) {
        func buffer<Element>(_ value: (TextRun.Glyph) -> Element) -> UnsafeMutableBufferPointer<Element> {
            let buffer = UnsafeMutableBufferPointer<Element>.allocate(capacity: run.glyphs.count)
            _ = buffer.initialize(from: run.glyphs.lazy.map(value))
            return buffer
        }
        (self.run, self.string, self.isFirst, self.isLast) = (run, string, isFirst, isLast)
        glyphs = buffer { UInt16(truncatingIfNeeded: $0.id) }
        // What the run's matrix makes where they are drawn, for programs that draw with it.
        let places = run.matrix.inverted()
        positions = buffer { CGPoint(x: run.origin(of: $0).x, y: run.origin(of: $0).y).applying(places) }
        indices = buffer(\.stringIndex)
        advances = buffer { CGSize(width: $0.advance, height: 0) }
        // To where the next is drawn, and from the last to the run's end.
        for (index, (glyph, next)) in zip(run.glyphs, run.glyphs.dropFirst()).enumerated() {
            advances[index] = CGSize(width: next.position.x - glyph.position.x, height: next.position.y - glyph.position.y)
        }
        if let last = run.glyphs.last { advances[run.glyphs.count - 1].width = last.advance - last.offset.x }
    }

    deinit {
        glyphs.deallocate()
        positions.deallocate()
        advances.deallocate()
        indices.deallocate()
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.run }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeRun else { return false }
        return self === other || run.range == other.run.range && glyphs.elementsEqual(other.glyphs) && positions.elementsEqual(other.positions) && attributes == other.attributes
    }
    override var hash: Int { run.range.hashValue }

    /// The string's attributes, with the font it is drawn in.
    private(set) lazy var attributes = string.attributes(of: run)

    // MARK: Drawing

    private func color(_ keys: CFString...) -> CGColor? {
        for key in keys {
            guard let value = attributes[key] as AnyObject? else { continue }
            if CFGetTypeID(value) == CGColor.typeID { return (value as! CGColor) }
            // One of a framework above this, which can say what it is here.
            if value.responds(to: NSSelectorFromString("CGColor")), let color = value.value(forKey: "CGColor") as AnyObject?, CFGetTypeID(color) == CGColor.typeID { return (color as! CGColor) }
        }
        return nil
    }

    private var usesContextColor: Bool { (attributes[kCTForegroundColorFromContextAttributeName] as? NSNumber)?.boolValue ?? false }
    /// The color of its text; nil for the context's own.
    private var textColor: CGColor? {
        usesContextColor ? nil : color(kCTForegroundColorAttributeName, "NSColor" as CFString) ?? CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])
    }

    /// Draws some of its glyphs at places from a context's text position, which its text matrix may move, in its colors, which the
    /// context keeps.
    func draw(_ part: Range<Int>, in context: CGContext, movesPlaces: Bool) {
        if !part.isEmpty { drawRuby(in: context, movesPlaces: movesPlaces) }
        let color = textColor
        if let color { context.setFillColor(color) }
        var mode = CGPathDrawingMode.fill
        // Hundredths of the font's size: outlines alone, or if negative around what is filled.
        if let width = attributes.number(kCTStrokeWidthAttributeName), width != 0 {
            context.setLineWidth(abs(width) / 100 * run.font.size)
            if let color = self.color(kCTStrokeColorAttributeName) ?? color { context.setStrokeColor(color) }
            mode = width > 0 ? .stroke : .fillStroke
        }
        let font = string.font(of: run)
        // QUIRK: pictures aren't drawn in text whose color is clear, and are drawn in full in any other. Observed on macOS 27.0.1 with two emoji and colors of
        // four alphas; checkEmoji pins it.
        let part = color?.alpha == 0 ? part.filter { font.font.picture(glyphs[$0], pixelsPerEm: 0) == nil } : Array(part)
        // QUIRK: a run drawn by itself is drawn with the context's text matrix alone, which a program sets to the run's, so one in a font with a matrix is
        // drawn as if it had none, and vertical text is upright and one below the other. Observed on macOS 27.0.1 with matrices that scale, turn, slant and
        // flip; checkRunPlaces and checkVerticalDrawing pin it.
        if movesPlaces {
            let plain = font.font.matrix == .identity ? font : NativeFont(font.font.with(matrix: .identity))
            return plain.draw(part.map { (glyphs[$0], positions[$0]) }, in: context, mode, movesPlaces: true, isVertical: run.isVertical)
        }
        let places = part.map { CGPoint(x: run.origin(of: run.glyphs[$0]).x, y: run.origin(of: run.glyphs[$0]).y) }
        guard run.isVertical else { return font.draw(zip(part, places).map { (glyphs[$0], $1) }, in: context, mode) }
        // QUIRK: a line turns its vertical text after a context's text matrix does, places and all. Observed on macOS 27.0.1 as above; checkVerticalDrawing pins it.
        let matrix = context.textMatrix, turn = CGAffineTransform.quarterTurn
        var turned = matrix.concatenating(turn)
        (turned.tx, turned.ty) = (matrix.tx, matrix.ty)
        context.textMatrix = turned
        font.draw(zip(part, places).map { (glyphs[$0], $1.applying(turn.inverted())) }, in: context, mode, movesPlaces: true, isVertical: true)
        context.textMatrix = matrix
    }

    /// Draws the small text beside it, all of it for any part.
    private func drawRuby(in context: CGContext, movesPlaces: Bool) {
        for ruby in run.rubies {
            guard let line = string.line(of: ruby, beside: run) else { continue }
            let matrix = context.textMatrix, offset = CGPoint(x: ruby.origin.x, y: ruby.origin.y)
            let place = movesPlaces ? offset.applying(matrix) : CGPoint(x: matrix.tx + offset.x, y: matrix.ty + offset.y)
            if ruby.isColumn {
                context.saveGState()
                context.translateBy(x: place.x, y: place.y)
                context.rotate(by: -.pi / 2)
                context.textMatrix = .identity
                line.draw(in: context)
                context.restoreGState()
            } else {
                context.moveText(to: place)
                line.draw(in: context)
            }
            context.textMatrix = matrix
        }
    }

    /// Fills what is behind it, if it has a color for that.
    func drawBackground(in context: CGContext) {
        guard let color = color(kCTBackgroundColorAttributeName), let first = run.glyphs.first else { return }
        fill(CGRect(x: first.position.x - first.offset.x - run.leading, y: -run.metrics.descent, width: run.width, height: run.metrics.ascent + run.metrics.descent), color, in: context)
    }

    /// Fills a rectangle at a place from the text position.
    private func fill(_ rect: CGRect, _ color: CGColor?, in context: CGContext) {
        if let color { context.setFillColor(color) }
        let place = context.textPlace
        context.beginPath()
        context.addRect(rect.offsetBy(dx: place.x, dy: place.y))
        context.drawPath(using: .fill)
    }

    // QUIRK: a text matrix turns the ends of lines under and through text, but they are as thick as before from top to bottom, so
    // there is none where text goes up. Observed on macOS 27.0.1 with seven matrices; checkTextMatrix pins it.
    /// Draws a line whose middle goes from one place to another of the text's, with some thickness.
    private func stroke(from start: CGPoint, length: Double, thickness: Double, _ color: CGColor?, in context: CGContext) {
        if let color { context.setFillColor(color) }
        let matrix = context.textMatrix, start = start.applying(matrix), end = CGPoint(x: start.x + length * matrix.a, y: start.y + length * matrix.b)
        let path = CGMutablePath()
        path.__moveTo(transform: nil, x: start.x, y: start.y - thickness / 2)
        path.__addLineTo(transform: nil, x: end.x, y: end.y - thickness / 2)
        path.__addLineTo(transform: nil, x: end.x, y: end.y + thickness / 2)
        path.__addLineTo(transform: nil, x: start.x, y: start.y + thickness / 2)
        path.closeSubpath()
        context.beginPath()
        context.addPath(path)
        context.drawPath(using: .fill)
    }

    /// What is drawn under text: its style and color, and where each run would have it.
    struct Underline {
        fileprivate let style: Int, color: CGColor?, isVertical: Bool
        fileprivate var ends: ClosedRange<Double>?, parts: [Part]
        /// Those it is under.
        fileprivate var runs: [NativeRun]

        fileprivate struct Part {
            let baseline: Double, middle: Double, thickness: Double, ascent: Double, descent: Double

            // QUIRK: text raised so far that its line would be above the baseline has it at the bottom of what the text needs, its middle no higher than the
            // baseline. Observed on macOS 27.0.1 with two fonts raised by 1 point to 20; checkUnderlinePixels pins it.
            /// Where the middle of that is, for lines so tall together; nil for text that isn't raised so far.
            private func raisedMiddle(_ scale: Double, height: Double) -> Double? {
                middle > 0 ? min((-max(descent - baseline, 0) * scale).rounded(.up) + height / 2, 0) : nil
            }

            // QUIRK: a line is of whole pixels, as many as it touches, and around where the font says, but no lower than the text goes unless it would be closer to
            // the baseline than one that isn't thick can be, which is as far down as it is thick. One of a single pixel is half the font's descent down. Where a
            // pixel is a point and the text goes down by 2 to 4, it is of as many pixels as it covers whole, but of two if that is less and the text goes down by 2.5
            // or more. Observed on macOS 27.0.1 with CTLineDraw in 6,000 lines, of ten fonts from 5 points to 60 at four scales; checkUnderlinePixels pins it.
            // QUIRK: one of text less than 8 pixels tall, or less than 0.35 thick, isn't of whole pixels, but as thick as the font says, a pixel down. Any other
            // follows a baseline that is between two pixels if one of those limits says where it is. One of one pixel also does in text less than 12 pixels tall, or
            // where a pixel is a point in text that goes down by 2 points to 3. Observed on macOS 27.0.1 with 15 fonts from 3 points to 24, at three scales and eight places;
            // checkUnderlinePixels pins it.
            /// Its middle and thickness in pixels, where a unit is so many of them.
            ///
            /// - Parameter shift: How far the line's baseline is above a whole pixel.
            func pixels(_ scale: Double, isThick: Bool, shift: Double) -> (middle: Double, thickness: Double) {
                let one = clearance(scale), own = thickness * scale * (isThick ? 2 : 1), depth = descent - baseline
                // Where a pixel is a point, a descent from 2 points to 4 says what the text's height does elsewhere.
                let isShallow = scale == 1 && depth >= 2 && depth < 4
                let pixels = isShallow ? max((own - 1e-6).rounded(.down), min((own - 1e-6).rounded(.up), depth < 2.5 ? 1 : 2), 1) : max((own - 1e-6).rounded(.up), 1)
                if let middle = raisedMiddle(scale, height: pixels) { return (middle, pixels) }
                let height = (ascent + descent) * scale, base = lowestBaseline(scale)
                if height < 8 || own < 0.35 { return (base - 1 - own / 2, own) }
                let place = place(ofBottom: middle * scale - pixels / 2, scale, height: pixels), isFree = place.isWanted || !place.isLowest || depth < 2, isWhole: Bool
                if pixels == 1 {
                    isWhole = (isShallow ? depth >= 3 : height >= 12) && isFree
                } else if one == 1 {
                    isWhole = !isShallow && (place.isWanted || height >= 16 && shift <= 0.5 && isFree)
                } else {
                    isWhole = place.isWanted
                }
                var bottom = place.bottom
                if pixels == 1, one == 1 {
                    if scale == 1, !isWhole, depth < 3 { bottom = base - 2 }
                    // With its baseline on a whole pixel, that of taller text is one further down.
                    if shift == 0, isWhole, (middle - baseline) * scale < -1, !isShallow, height >= 16 { bottom = min(bottom, -3) }
                }
                return (bottom + pixels / 2 - (isWhole ? shift : 0), pixels)
            }

            /// The pixel its text's baseline is in, from the line's.
            private func lowestBaseline(_ scale: Double) -> Double { (baseline * scale + 1e-6).rounded(.down) }

            /// How many pixels are between the baseline and what is under it.
            private func clearance(_ scale: Double) -> Double { max((thickness * scale - 1e-6).rounded(.up), 1) }

            /// The whole pixel that something so tall has its bottom at, for where it would be; whether that is where, and whether the text goes no lower.
            private func place(ofBottom bottom: Double, _ scale: Double, height: Double) -> (bottom: Double, isWanted: Bool, isLowest: Bool) {
                let wanted = (bottom - 0.5).rounded(.up), highest = lowestBaseline(scale) - clearance(scale) - height, depth = descent - baseline
                // What is less than 2 points counts to the end of its last pixel.
                let lowest = -(depth * scale).rounded(depth < 2 ? .up : .down)
                return (min(max(wanted, lowest), highest), wanted > lowest && wanted <= highest, wanted <= lowest)
            }

            // QUIRK: each of two lines is three quarters as thick as one, in whole pixels, and their middles are apart by twice that in points, whatever the scale.
            // With as much between them as they are thick, they would be around where one of that thickness is, with the same limits. They follow a baseline that is
            // between two pixels if a limit says where they are. Those of text less than 16 pixels tall are a 16th of that thick, blurred, and where a pixel is a
            // point, a quarter of the descent if that is from 2 points to 4. Observed on macOS 27.0.1 with ten fonts from 5 points to 60 at four scales and four
            // places; checkUnderlinePixels pins it.
            /// The middle of its two lines, and how thick each is, in pixels.
            func twoLines(_ scale: Double, shift: Double) -> (middle: Double, thickness: Double) {
                let thin = thickness * scale * 0.75, whole = max((thin - 0.5).rounded(.up), 1)
                if let middle = raisedMiddle(scale, height: whole * 3) { return (middle, whole) }
                let height = (ascent + descent) * scale, depth = descent - baseline, isShallow = scale == 1 && depth >= 2 && depth < 4
                if isShallow || height < 16 && (scale > 1 || depth < 2) {
                    let thickness = isShallow ? depth / 4 : height / 16
                    return (lowestBaseline(scale) - clearance(scale) - thickness * 1.5, thickness)
                }
                let place = place(ofBottom: middle * scale - thin / 2 - whole * 1.5, scale, height: whole * 3)
                return (place.bottom + whole * 1.5 - (place.isWanted ? shift : 0), whole)
            }
        }

        /// Takes in the line under a run beside it, if that is of the same style and color.
        mutating func join(_ other: Underline) -> Bool {
            guard style == other.style, color == other.color, isVertical == other.isVertical else { return false }
            parts += other.parts
            runs += other.runs
            if let more = other.ends { ends = ends.map { min($0.lowerBound, more.lowerBound) ... max($0.upperBound, more.upperBound) } ?? more }
            return true
        }
    }

    // QUIRK: a line's leftmost run has none under or through the spaces it starts with, nor the rightmost under those it ends with; characters that
    // show nothing are among those, but tabs aren't. Spaces of runs between them have them. Observed on macOS 27.0.1 with 24 strings, of one run and more; checkUnderlineGaps pins it.
    /// Where lines under and through it start and end.
    private var ends: ClosedRange<Double>? {
        func isSpace(_ glyph: TextRun.Glyph) -> Bool { scalar(of: glyph).map { ($0.properties.isWhitespace || $0.properties.isDefaultIgnorableCodePoint) && $0 != "\t" } ?? false }
        guard let first = isFirst ? run.glyphs.first(where: { !isSpace($0) }) : run.glyphs.first, let last = isLast ? run.glyphs.last(where: { !isSpace($0) }) : run.glyphs.last
        else { return nil }
        let left = first.position.x - first.offset.x, right = last.position.x - last.offset.x + last.advance
        return left < right ? left ... right : nil
    }

    /// The character a glyph is for.
    private func scalar(of glyph: TextRun.Glyph) -> Unicode.Scalar? { string.scalar(at: glyph.stringIndex) }

    private var baseline: Double { run.glyphs.first.map { $0.position.y - $0.offset.y } ?? 0 }

    /// The line under it; nil for none.
    var underline: Underline? {
        let style = Int(attributes.number(kCTUnderlineStyleAttributeName) ?? 0)
        guard style != 0 else { return nil }
        let descent = run.metrics.descent, font = string.font(of: run).font
        // QUIRK: vertical text has it at the line's edge, a thick one no thicker. Observed on macOS 27.0.1 with four fonts at two sizes; checkVerticalDrawing pins it.
        let middle = baseline + (run.isVertical ? -descent : font.underlinePosition)
        return Underline(style: style, color: color(kCTUnderlineColorAttributeName) ?? textColor, isVertical: run.isVertical, ends: ends,
                         parts: [.init(baseline: baseline, middle: middle, thickness: font.underlineThickness, ascent: run.metrics.ascent + font.addedAscent, descent: descent)], runs: [self])
    }

    /// Draws the line under it, or under it and those beside it.
    func draw(_ line: Underline, in context: CGContext) {
        guard let ends = line.ends else { return }
        let isDouble = line.style & 0xF == 9, isThick = line.style & 0xF == 2 && !run.isVertical
        // Those of vertical text are where the font says.
        let scale = run.isVertical ? nil : context.pixelsUp, shift = context.shiftUp
        let places = line.parts.map { part -> (middle: Double, thickness: Double) in
            guard let scale else { return (part.middle, part.thickness * (isThick ? 2 : 1)) }
            let pixels = isDouble ? part.twoLines(scale, shift: shift) : part.pixels(scale, isThick: isThick, shift: shift)
            return (pixels.middle / scale, pixels.thickness / scale)
        }
        guard let middle = places.map(\.middle).min(), let thickness = places.map(\.thickness).max() else { return }
        let apart = isDouble ? thickness * (scale ?? 1) : 0
        // QUIRK: it has no gaps around Han characters, kana and hangul. Observed on macOS 27.0.1 with 45 characters in three fonts; checkUnderlineGaps pins it.
        draw(line.style, from: ends, at: isDouble ? [middle + apart, middle - apart] : [middle], thickness: thickness, line.color, in: context, isWhole: scale != nil,
             isThick: isThick, around: line.isVertical ? [] : line.runs)
    }

    /// Draws the line through it; false if it has none.
    func drawLineThrough(in context: CGContext) -> Bool {
        let style = Int(attributes.number("NSStrikethrough" as CFString) ?? 0)
        guard style != 0 else { return false }
        guard let ends else { return true }
        let font = string.font(of: run).font
        let color = self.color("NSStrikethroughColor" as CFString) ?? textColor, isDouble = style & 0xF == 9, isThick = style & 0xF == 2 && !run.isVertical
        // QUIRK: vertical text has it at the line's middle, a thick one no thicker. Observed on macOS 27.0.1 with four fonts at two sizes; checkVerticalDrawing
        // pins it. That of other text is of whole pixels too, observed there in 166 bitmaps; checkUnderlinePixels pins that.
        var middle = baseline + (run.isVertical ? 0 : font.xHeight / 2), thickness = font.underlineThickness * (isThick ? 2 : 1), scale: Double?
        if !run.isVertical { scale = context.pixelsUp }
        if let scale {
            // Two lines are as far apart as they are thick.
            let pixels = max((thickness * scale - 1e-6).rounded(.up), 1), half = pixels * (isDouble ? 1.5 : 0.5)
            (middle, thickness) = (((middle * scale - half + 0.5).rounded(.down) + half) / scale, pixels / scale)
        }
        draw(style, from: ends, at: isDouble ? [middle + thickness, middle - thickness] : [middle], thickness: thickness, color, in: context, isWhole: scale != nil, isThick: isThick)
        return true
    }

    private func draw(_ style: Int, from ends: ClosedRange<Double>, at middles: [Double], thickness: Double, _ color: CGColor?, in context: CGContext, isWhole: Bool, isThick: Bool,
                      around runs: [NativeRun] = []) {
        // QUIRK: it is a whole number of points long, and dashes are counted from where the context's x is 0, wherever the text starts. A thick line's are half as
        // long for its thickness. Observed on macOS 27.0.1 with 64 lines, of four sizes, places and scales; checkUnderlinePixels pins it.
        let matrix = context.textMatrix, skipped = isWhole && matrix.a == 1 ? ends.lowerBound + matrix.tx : 0
        let whole = ends.lowerBound ... ends.lowerBound + (ends.upperBound - ends.lowerBound - 1e-6).rounded(.up)
        let dashes = Self.dashes(style >> 8 & 7, unit: isThick ? thickness / 2 : thickness, from: skipped, length: whole.upperBound - whole.lowerBound)
        for middle in middles {
            // What is left between two gaps is only drawn if it is at least three quarters as long as thick.
            let parts = Self.parts(of: whole, without: runs.flatMap { $0.gaps(at: middle, thickness: thickness, matrix) }, atLeast: thickness * 0.75)
            for (start, length) in dashes {
                for part in parts {
                    let left = max(part.lowerBound, ends.lowerBound + start), right = min(part.upperBound, ends.lowerBound + start + length)
                    if left < right { stroke(from: CGPoint(x: left, y: middle), length: right - left, thickness: thickness, color, in: context) }
                }
            }
        }
    }

    // QUIRK: a line under text leaves out what is around each glyph that it meets: from as far left as the glyph is at the line's height to as far right, and as
    // much more at both sides as the line is thick. Parts of a glyph that are connected only above the line are apart for this, such as the legs of an n, but
    // others are one: those of an H, or the stem and the hook of a g. What a sign has under a glyph before it is left out only from where the line has come to.
    // Glyphs that have another line, or none, don't count. A text matrix makes the glyphs wider, but doesn't slant them or make them taller. Observed on macOS
    // 27.0.1 with 34 letters of four fonts, 24 words with marks, and patterns, offsets and matrices; checkUnderlineGaps pins it.
    /// Where a line under it isn't drawn, along the line.
    private func gaps(at middle: Double, thickness: Double, _ matrix: CGAffineTransform) -> [ClosedRange<Double>] {
        let font = string.font(of: run).font, wide = matrix.b == 0 && matrix.a > 0 ? Double(matrix.a) : 1
        return run.glyphs.flatMap { glyph -> [ClosedRange<Double>] in
            guard scalar(of: glyph)?.isEastAsian != true else { return [] }
            let bottom = middle - thickness / 2 - glyph.position.y, x = glyph.position.x - matrix.c * middle
            return font.inkExtents(UInt16(truncatingIfNeeded: glyph.id), between: bottom ... bottom + thickness).sorted { $0.lowerBound < $1.lowerBound }.map {
                (x - thickness) / wide + $0.lowerBound ... (x + thickness) / wide + $0.upperBound
            }
        }
    }

    /// What is left of a part of a line.
    private static func parts(of whole: ClosedRange<Double>, without gaps: [ClosedRange<Double>], atLeast least: Double) -> [ClosedRange<Double>] {
        var parts: [ClosedRange<Double>] = [], start = whole.lowerBound
        for gap in gaps where gap.upperBound > start {
            guard gap.lowerBound < whole.upperBound else { break }
            if gap.lowerBound - start >= least { parts.append(start ... gap.lowerBound) }
            start = gap.upperBound
        }
        if start == whole.lowerBound || whole.upperBound - start >= least { parts.append(start ... whole.upperBound) }
        return parts
    }

    /// Where a line is drawn, for CTUnderlineStyleModifiers' patterns: 1 dots, 2 dashes, 3 a dash and a dot, 4 a dash and two dots.
    private static func dashes(_ pattern: Int, unit: Double, from skipped: Double, length: Double) -> [(start: Double, length: Double)] {
        // How long each mark is, and the space after it.
        let marks: [(Double, Double)] = switch pattern {
        case 1: [(3, 3)]
        case 2: [(10, 5)]
        case 3: [(10, 3), (3, 3)]
        case 4: [(10, 3), (3, 3), (3, 3)]
        default: []
        }
        guard !marks.isEmpty, unit > 0 else { return [(0, length)] }
        let period = marks.reduce(0) { $0 + $1.0 + $1.1 } * unit
        var dashes: [(Double, Double)] = [], x = (skipped / period).rounded(.down) * period - skipped, number = 0
        while x < length {
            let (mark, space) = marks[number % marks.count], start = max(x, 0), end = min(x + mark * unit, length)
            if start < end { dashes.append((start, end - start)) }
            x += (mark + space) * unit
            number += 1
        }
        return dashes
    }
}

private func run(_ reference: OpaquePointer?) -> TextRun? { object(reference, as: NativeRun.self)?.run }

private func copy<Element>(_ reference: OpaquePointer?, _ range: CFRange, to buffer: UnsafeMutablePointer<Element>?, _ values: (NativeRun) -> UnsafeMutableBufferPointer<Element>) {
    guard let run: NativeRun = object(reference), let buffer else { return }
    let values = values(run)
    for (index, place) in run.run.part(range.location, range.length).enumerated() { buffer[index] = values[place] }
}

/// The type of runs.
@c(CTRunGetTypeID)
public func runTypeID() -> UInt { NativeTextTypeID.run }

/// How many glyphs a run has.
@c(CTRunGetGlyphCount)
public func runGlyphCount(_ reference: OpaquePointer?) -> Int { run(reference)?.glyphs.count ?? 0 }

/// The attributes of a run's characters, with the font it is drawn in.
@c(CTRunGetAttributes)
public func runAttributes(_ run: OpaquePointer?) -> OpaquePointer? { unretained(object(run, as: NativeRun.self)?.attributes) }

/// Which way a run goes, and whether its glyphs are out of order or drawn with a matrix.
@c(CTRunGetStatus)
public func runStatus(_ reference: OpaquePointer?) -> UInt32 { run(reference)?.status ?? 0 }

/// A run's glyphs, as long as it lives.
@c(CTRunGetGlyphsPtr)
public func runGlyphs(_ run: OpaquePointer?) -> UnsafePointer<UInt16>? { object(run, as: NativeRun.self).flatMap { UnsafePointer($0.glyphs.baseAddress) } }

/// Copies some of a run's glyphs.
@c(CTRunGetGlyphs)
public func copyRunGlyphs(_ run: OpaquePointer?, _ range: CFRange, _ buffer: UnsafeMutablePointer<UInt16>?) { copy(run, range, to: buffer, \.glyphs) }

/// Where a run's glyphs are drawn from the line's start once its text matrix has moved them, as long as it lives.
@c(CTRunGetPositionsPtr)
public func runPositions(_ run: OpaquePointer?) -> UnsafePointer<CGPoint>? { object(run, as: NativeRun.self).flatMap { UnsafePointer($0.positions.baseAddress) } }

/// Copies where some of a run's glyphs are drawn once its text matrix has moved them.
@c(CTRunGetPositions)
public func copyRunPositions(_ run: OpaquePointer?, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGPoint>?) { copy(run, range, to: buffer, \.positions) }

/// How far each of a run's glyphs is from the next, as long as it lives.
@c(CTRunGetAdvancesPtr)
public func runAdvances(_ run: OpaquePointer?) -> UnsafePointer<CGSize>? {
    // QUIRK: there are never any here, and programs copy them with CTRunGetAdvances. Observed on macOS 27.0.1 with runs of many fonts and scripts;
    // checkRuns pins it.
    nil
}

/// Copies how far some of a run's glyphs are from the next.
@c(CTRunGetAdvances)
public func copyRunAdvances(_ run: OpaquePointer?, _ range: CFRange, _ buffer: UnsafeMutablePointer<CGSize>?) { copy(run, range, to: buffer, \.advances) }

/// Copies how far some of a run's glyphs move the pen, and where each is drawn from there.
@c(CTRunGetBaseAdvancesAndOrigins)
public func copyRunBaseAdvances(_ reference: OpaquePointer?, _ range: CFRange, _ advances: UnsafeMutablePointer<CGSize>?, _ origins: UnsafeMutablePointer<CGPoint>?) {
    guard let run = run(reference) else { return }
    for (index, glyph) in run.glyphs[run.part(range.location, range.length)].enumerated() {
        advances?[index] = CGSize(width: glyph.advance, height: 0)
        origins?[index] = CGPoint(x: glyph.offset.x, y: glyph.offset.y)
    }
}

/// The characters a run's glyphs are for, as long as it lives.
@c(CTRunGetStringIndicesPtr)
public func runIndices(_ run: OpaquePointer?) -> UnsafePointer<Int>? { object(run, as: NativeRun.self).flatMap { UnsafePointer($0.indices.baseAddress) } }

/// Copies the characters some of a run's glyphs are for.
@c(CTRunGetStringIndices)
public func copyRunIndices(_ run: OpaquePointer?, _ range: CFRange, _ buffer: UnsafeMutablePointer<Int>?) { copy(run, range, to: buffer, \.indices) }

/// The characters a run is of.
@c(CTRunGetStringRange)
public func runRange(_ reference: OpaquePointer?) -> CFRange { CFRange(run(reference)?.range ?? 0 ..< 0) }

/// How wide some of a run's glyphs are, and how far its font goes above and below its baseline.
@c(CTRunGetTypographicBounds)
public func runBounds(_ reference: OpaquePointer?, _ range: CFRange, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double {
    let run = run(reference), metrics = run?.metrics ?? TextMetrics()
    ascent?.pointee = metrics.ascent
    descent?.pointee = metrics.descent
    leading?.pointee = metrics.leading
    return run.map { $0.width(of: $0.part(range.location, range.length)) } ?? 0
}

/// What some of a run's glyphs cover when its line is drawn at a context's text position.
@c(CTRunGetImageBounds)
public func runImageBounds(_ reference: OpaquePointer?, _ context: OpaquePointer?, _ range: CFRange) -> CGRect {
    imageBounds(run(reference).flatMap { $0.bounds(of: $0.part(range.location, range.length)) }, in: context)
}

private extension CGContext {
    /// How far above a whole pixel the text position is, in pixels; what is less than a hundredth of one doesn't count.
    var shiftUp: Double {
        let place = CGPoint(x: 0, y: textMatrix.ty).applying(ctm).y, shift = place - (place + 0.01).rounded(.down)
        return shift < 0.01 ? 0 : shift
    }

    /// How many pixels a unit up is; nil where text isn't upright, or is made taller by the text matrix.
    var pixelsUp: Double? {
        let ctm = ctm, matrix = textMatrix
        guard ctm.b == 0, ctm.c == 0, ctm.d != 0, matrix.b == 0, matrix.c == 0, abs(matrix.d) == 1, matrix.d * ctm.d > 0 else { return nil }
        return abs(ctm.d)
    }
}

extension CGAffineTransform {
    /// What turns a glyph of vertical text in its line.
    static let quarterTurn = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
}

private extension TextRun {
    /// What its glyphs are drawn with.
    var matrix: CGAffineTransform { isVertical ? font.matrix.transform.concatenating(.quarterTurn) : font.matrix.transform }
}

/// The matrix a run is drawn with: its font's, turned for vertical text.
@c(CTRunGetTextMatrix)
public func runMatrix(_ reference: OpaquePointer?) -> CGAffineTransform { run(reference)?.matrix ?? .identity }

/// Draws some of a run's glyphs with a context's text matrix, without what is behind and under them. If that is the run's matrix, they are where they are
/// when its line is drawn at the context's text position.
@c(CTRunDraw)
public func drawRun(_ run: OpaquePointer?, _ context: OpaquePointer?, _ range: CFRange) {
    guard let run: NativeRun = object(run), let context = graphicsContext(context) else { return }
    run.draw(run.run.part(range.location, range.length), in: context, movesPlaces: true)
}
