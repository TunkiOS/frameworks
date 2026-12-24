import SwiftText
import SwiftTextFont

/// A text's lines set in a shape.
public struct TextFrame: Sendable {
    /// The way lines follow one another: down, or each running down and set from the right or from the left.
    public enum Progression: Sendable { case topToBottom, rightToLeft, leftToRight }

    /// A part of an outline, and a place in one.
    public typealias Element = PathElement
    public typealias Place = Point

    /// An outline that text goes in or around.
    public struct Outline: Sendable {
        /// What it is drawn with.
        public var elements: [PathElement]
        /// Whether all that is wound around is inside it, not only what is an odd number of times.
        public var isWinding: Bool
        /// How wide a line along it is, that text stays out of.
        public var width: Double

        /// An outline.
        public init(_ elements: [PathElement], isWinding: Bool = false, width: Double = 0) { (self.elements, self.isWinding, self.width) = (elements, isWinding, width) }

        var shape: FrameShape.Outline { FrameShape.Outline(elements, fillRule: isWinding ? .winding : .evenOdd, width: width) }

        /// The least of the coordinates of its points and curves' control points.
        var corner: (x: Double, y: Double) {
            let points = elements.flatMap { element -> [Point] in
                switch element {
                case .move(let to), .line(let to): [to]
                case .quadCurve(let to, let control): [control, to]
                case .curve(let to, let first, let second): [first, second, to]
                case .close: []
                }
            }
            return (points.map(\.x).min() ?? 0, points.map(\.y).min() ?? 0)
        }
    }

    /// The characters it was made for, and those its lines have.
    public let range: Range<Int>, visibleRange: Range<Int>
    /// Its lines, and where each starts on its baseline from the shape's corner.
    public let lines: [TextLine], origins: [(x: Double, y: Double)]
    /// The left and bottom of the box around the shape.
    public let corner: (x: Double, y: Double)
    /// Whether its lines are to be turned, to run down.
    public let isVertical: Bool
}

extension AttributedText {
    /// Sets some of the text in a shape, around others.
    public func frame(_ range: Range<Int>, in outline: TextFrame.Outline, around exclusions: [TextFrame.Outline] = [], progression: TextFrame.Progression = .topToBottom) -> TextFrame {
        let frame = framesetter.frame(range, in: FrameShape(outline.shape, excluding: exclusions.map(\.shape)), progression: Self.progression(progression))
        return TextFrame(range: range, visibleRange: frame.visibleRange, lines: frame.lines.map(line), origins: frame.lines.map { ($0.origin.x, $0.origin.y) },
                         corner: outline.corner, isVertical: progression != .topToBottom)
    }

    /// The room some of the text takes, and how much of it that has, in a width and height that are limits where they are positive.
    public func suggestedSize(_ range: Range<Int>, width: Double, height: Double, progression: TextFrame.Progression = .topToBottom) -> (width: Double, height: Double, range: Range<Int>) {
        let size = framesetter.size(range, width: width > 0 ? width : .infinity, height: height > 0 ? height : .infinity, progression: Self.progression(progression))
        return (size.width, size.height, size.range)
    }

    private static func progression(_ progression: TextFrame.Progression) -> Framesetter.Progression {
        switch progression {
        case .topToBottom: .topToBottom
        case .rightToLeft: .rightToLeft
        case .leftToRight: .leftToRight
        }
    }

    private var framesetter: Framesetter {
        Framesetter(typesetter, metrics: { LineMetrics(self.spacedMetrics(of: $0)) }, style: { self.attributes(at: $0)?.paragraph.style ?? ParagraphStyle() })
    }

    /// How tall a line is among others.
    private func spacedMetrics(of line: Line) -> TextMetrics { TextLine(text: self, range: line.range, offset: 0, line: line, token: self).spacedMetrics }

    private func line(_ placed: Frame.PlacedLine) -> TextLine {
        let start = placed.line.range.lowerBound, paragraph = attributes(at: start)?.paragraph ?? Paragraph()
        // A paragraph's line heights are its lines' own.
        let isStyled = placed.metrics != LineMetrics(spacedMetrics(of: placed.line))
        return TextLine(text: self, range: placed.line.range, offset: startsParagraph(at: start) ? paragraph.firstLineHeadIndent : paragraph.headIndent, line: placed.line, token: self,
                        metrics: isStyled ? TextMetrics(ascent: placed.metrics.ascent, descent: placed.metrics.descent, leading: placed.metrics.leading) : nil)
    }

    private func startsParagraph(at index: Int) -> Bool {
        guard index > 0 else { return true }
        let units = typesetter.text.units
        guard index < units.count, [0x0A, 0x0D, 0x2029].contains(units[index - 1]) else { return false }
        return !(units[index - 1] == 0x0D && units[index] == 0x0A)
    }
}

private extension LineMetrics {
    init(_ metrics: TextMetrics) { self.init(ascent: metrics.ascent, descent: metrics.descent, leading: metrics.leading) }
}
