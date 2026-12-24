import SwiftText

/// A text's lines set in a shape, by the name the framework has for them.
public typealias TextFrame = SwiftText.TextFrame

extension TextFrame {
    /// The way its lines follow one another, an outline that text goes in or around, and a part of that and a place in it.
    public typealias Progression = Framesetter.Progression
    public typealias Outline = FrameShape.Outline
    public typealias Element = PathElement
    public typealias Place = Point
}

extension FrameShape.Outline {
    /// An outline, with whether all that is wound around is inside it, not only what is an odd number of times.
    public init(_ elements: [PathElement], isWinding: Bool, width: Double = 0) { self.init(elements, fillRule: isWinding ? .winding : .evenOdd, width: width) }
}

extension AttributedText {
    /// Sets some of the text in a shape, around others.
    public func frame(_ range: Range<Int>, in outline: TextFrame.Outline, around exclusions: [TextFrame.Outline] = [], progression: TextFrame.Progression = .topToBottom) -> TextFrame {
        frame(range, in: FrameShape(outline, excluding: exclusions), progression: progression)
    }

    /// The room some of the text takes, and how much of it that has, in a width and height that are limits where they are positive.
    public func suggestedSize(_ range: Range<Int>, width: Double, height: Double, progression: TextFrame.Progression = .topToBottom) -> (width: Double, height: Double, range: Range<Int>) {
        size(range, width: width > 0 ? width : .infinity, height: height > 0 ? height : .infinity, progression: progression)
    }
}
