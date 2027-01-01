import CoreGraphics
internal import CoreTextPrivate
import Foundation

/// What a CTLineRef is to: a line of a string.
final class NativeLine: NSObject {
    let line: TextLine
    let string: ShapedString
    /// The string of what stands for what was left out.
    private let token: ShapedString?

    init(_ line: TextLine, of string: ShapedString, token: ShapedString? = nil) { (self.line, self.string, self.token) = (line, string, token) }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.line }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeLine else { return false }
        return self === other || line.range == other.line.range && !runs.isEmpty && runs.elementsEqual(other.runs) { $0.isEqual($1) }
    }
    override var hash: Int { line.range.hashValue }

    /// The runs, the same objects each time.
    private(set) lazy var runs: [NativeRun] = line.runs.enumerated().map { index, run in
        NativeRun(run, of: run.isToken ? token ?? string : string, isFirst: index == 0, isLast: index == line.runs.count - 1)
    }
    private(set) lazy var runArray = runs as NSArray

    /// The line changed, as part of the same strings.
    func with(_ line: TextLine?, token: ShapedString? = nil) -> NativeLine? {
        line.map { $0 === self.line ? self : NativeLine($0, of: string, token: token ?? self.token) }
    }

    /// Draws the line at a context's text position, with what is behind and under it.
    func draw(in context: CGContext) {
        let runs = self.runs
        for run in runs { run.drawBackground(in: context) }
        var hasLines = false, under: (line: NativeRun.Underline, run: NativeRun)?
        // QUIRK: runs side by side share a line under them if theirs are of one style and color: as far down as the lowest of them and as thick as the thickest.
        // Lines through text are apart. Observed on macOS 27.0.1 with fonts, sizes and offsets that differ; checkUnderlinePixels pins it.
        for run in runs {
            let next = run.underline
            if let next, under?.line.join(next) != true {
                if let under { under.run.draw(under.line, in: context) }
                under = (next, run)
            } else if next == nil, let last = under {
                last.run.draw(last.line, in: context)
                under = nil
            }
            run.draw(run.run.glyphs.indices, in: context, movesPlaces: false)
            if run.drawLineThrough(in: context) || next != nil { hasLines = true }
        }
        if let under { under.run.draw(under.line, in: context) }
        // QUIRK: the text position is then at the line's end, but where it was if lines were drawn under or through the text. Observed on
        // macOS 27.0.1 with 24 lines drawn in a bitmap; checkDrawing pins it. Nor does vertical text move it; checkVerticalForms pins that.
        guard !hasLines, !runs.contains(where: \.run.isVertical) else { return }
        let place = context.textPlace
        context.moveText(to: CGPoint(x: place.x + line.width, y: place.y))
    }
}

private func line(_ reference: OpaquePointer?) -> TextLine? { object(reference, as: NativeLine.self)?.line }

/// The type of lines.
@c(CTLineGetTypeID)
public func lineTypeID() -> UInt { NativeTextTypeID.line }

/// Makes one line of an attributed string, however long.
@c(CTLineCreateWithAttributedString)
public func createLine(_ string: OpaquePointer?) -> OpaquePointer? {
    guard let string: NSAttributedString = object(string), let shaped = ShapedString(string, isLine: true), let line = shaped.line else { return nil }
    return retained(NativeLine(line, of: shaped))
}

/// The line with a token in place of what doesn't fit a width; nil if not even that fits.
@c(CTLineCreateTruncatedLine)
public func truncatedLine(_ line: OpaquePointer?, _ width: Double, _ type: UInt32, _ token: OpaquePointer?) -> OpaquePointer? {
    guard let line: NativeLine = object(line) else { return nil }
    let token: NativeLine? = object(token)
    return retained(line.with(line.line.truncated(width: width, at: type, token: token?.line), token: token?.string))
}

/// The line made to fit a width, as far as a factor from 0 to 1 says.
@c(CTLineCreateJustifiedLine)
public func justifiedLine(_ line: OpaquePointer?, _ factor: CGFloat, _ width: Double) -> OpaquePointer? {
    guard let line: NativeLine = object(line), width >= 0 else { return nil }
    let justified = line.line.justified(factor: factor, width: width)
    // QUIRK: There is no line where even the narrower one doesn't fit, as one letter, joined Arabic ones, or any with a factor that makes up
    // for a part. Observed on macOS 27.0.1 with ten texts in Arial, at six widths and three factors; `checkUnjustifiable` has them.
    if factor > 0, justified.width - justified.trailingWhitespaceWidth > width + 1e-3 { return nil }
    return retained(line.with(justified))
}

/// How many glyphs a line has.
@c(CTLineGetGlyphCount)
public func lineGlyphCount(_ reference: OpaquePointer?) -> Int { line(reference)?.glyphCount ?? 0 }

/// A line's runs, from left to right.
@c(CTLineGetGlyphRuns)
public func lineRuns(_ line: OpaquePointer?) -> OpaquePointer? { unretained(object(line, as: NativeLine.self)?.runArray) }

/// The characters a line was made of.
@c(CTLineGetStringRange)
public func lineRange(_ reference: OpaquePointer?) -> CFRange { CFRange(line(reference)?.range ?? 0 ..< 0) }

/// How far to the right a line starts to be as far along a column as a factor says.
@c(CTLineGetPenOffsetForFlush)
public func linePenOffset(_ reference: OpaquePointer?, _ factor: CGFloat, _ width: Double) -> Double { line(reference)?.penOffset(factor: factor, width: width) ?? 0 }

/// Draws a line at a context's text position.
@c(CTLineDraw)
public func drawLine(_ line: OpaquePointer?, _ context: OpaquePointer?) {
    guard let line: NativeLine = object(line), let context = graphicsContext(context) else { return }
    line.draw(in: context)
}

/// How wide a line is, and how far its fonts go above and below its baseline.
@c(CTLineGetTypographicBounds)
public func lineBounds(_ reference: OpaquePointer?, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?) -> Double {
    let line = line(reference), metrics = line?.metrics ?? TextMetrics()
    ascent?.pointee = metrics.ascent
    descent?.pointee = metrics.descent
    leading?.pointee = metrics.leading
    return line?.width ?? 0
}

/// The room a line takes, or by an option what its glyphs cover.
@c(CTLineGetBoundsWithOptions)
public func lineBounds(_ reference: OpaquePointer?, options: UInt) -> CGRect { CGRect(line(reference)?.bounds(.init(rawValue: options))) }

/// How wide the spaces at a line's end are.
@c(CTLineGetTrailingWhitespaceWidth)
public func lineTrailingWidth(_ reference: OpaquePointer?) -> Double { line(reference)?.trailingWhitespaceWidth ?? 0 }

/// What a line's glyphs cover when it is drawn at a context's text position.
@c(CTLineGetImageBounds)
public func lineImageBounds(_ reference: OpaquePointer?, _ context: OpaquePointer?) -> CGRect { imageBounds(line(reference)?.glyphBounds, in: context) }

func imageBounds(_ bounds: GlyphBounds?, in context: OpaquePointer?) -> CGRect {
    guard let bounds else { return .zero }
    let place = graphicsContext(context)?.textPlace ?? .zero
    return CGRect(bounds).offsetBy(dx: place.x, dy: place.y)
}

/// The place in the string nearest to a place in the line; kCFNotFound for an empty line.
@c(CTLineGetStringIndexForPosition)
public func lineIndex(_ reference: OpaquePointer?, _ position: CGPoint) -> Int { line(reference)?.index(at: position.x) ?? kCFNotFound }

/// Where the caret before a character goes, and where it goes for text that runs the other way.
@c(CTLineGetOffsetForStringIndex)
public func lineOffset(_ reference: OpaquePointer?, _ index: Int, _ secondary: UnsafeMutablePointer<CGFloat>?) -> CGFloat {
    let caret = line(reference)?.caret(at: index)
    secondary?.pointee = caret?.secondary ?? 0
    return caret?.primary ?? 0
}

/// Calls a block with where each character starts and ends, from left to right, until it asks to stop.
@c(CTLineEnumerateCaretOffsets)
public func lineCarets(_ reference: OpaquePointer?, _ block: @convention(block) (Double, Int, Bool, UnsafeMutablePointer<Bool>) -> Void) {
    for edge in line(reference)?.caretEdges ?? [] {
        var stops = false
        block(edge.x, edge.index, edge.isLeading, &stops)
        if stops { return }
    }
}

extension CFRange {
    init(_ range: Range<Int>) { self.init(location: range.lowerBound, length: range.count) }
}
