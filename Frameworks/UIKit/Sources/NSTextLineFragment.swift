import Foundation
import CoreText

// A line of TextKit 2: a range of a paragraph's text, and where the line
// sits in its layout fragment. Positions along the line come from a Core
// Text line of its characters. A line made by a program has no place yet,
// so its bounds and glyph origin are zero; a layout fragment gives its
// lines their place. Black-box facts below were checked on Mac Catalyst
// 27.0 and are pinned by TextKitTests.

@objc @implementation
extension NSTextLineFragment {
    private var text = NSAttributedString()
    private var range = NSRange()
    private var bounds = CGRect.zero
    private var origin = CGPoint.zero
    @nonobjc private var typeset: CTLine?
    /// How far from its start the line's tab stops are measured.
    @nonobjc private var tabOffset: CGFloat = 0
    /// How the characters stand in the container's lines.
    @nonobjc private var turned = TurnedText(in: [], isTextKit2: true)

    /// A line of no text.
    @objc override init() { super.init() }

    /// A line of the range of the text.
    @objc(initWithAttributedString:range:) init(attributedString: NSAttributedString, range: NSRange) {
        text = attributedString
        let start = min(max(range.location, 0), attributedString.length)
        self.range = NSRange(location: start, length: min(max(range.length, 0), attributedString.length - start))
        super.init()
    }

    /// A line of the range of a string with the attributes.
    @objc(initWithString:attributes:range:) convenience init(string: String, attributes: [NSAttributedString.Key: Any], range: NSRange) {
        self.init(attributedString: NSAttributedString(string: string, attributes: attributes), range: range)
    }

    /// Reads the text and range.
    @objc(initWithCoder:) public required init?(coder aDecoder: NSCoder) {
        text = aDecoder.decodeObject(of: NSAttributedString.self, forKey: "NSAttributedString") ?? NSAttributedString()
        range = NSIntersectionRange(aDecoder.decodeObject(of: NSValue.self, forKey: "NSCharacterRange")?.rangeValue ?? NSRange(), NSRange(location: 0, length: text.length))
        super.init()
    }

    /// Writes the text and range.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(text, forKey: "NSAttributedString")
        coder.encode(NSValue(range: range), forKey: "NSCharacterRange")
    }

    /// Line fragments archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    @objc var attributedString: NSAttributedString { text }
    @objc var characterRange: NSRange { range }
    @objc var typographicBounds: CGRect { bounds }
    @objc var glyphOrigin: CGPoint { origin }

    /// Places the line in its layout fragment.
    @nonobjc final func place(bounds: CGRect, glyphOrigin: CGPoint, tabOffset: CGFloat = 0, in container: NSTextContainer? = nil) {
        if let container { (turned, typeset) = (TurnedText(in: [container], isTextKit2: true), nil) }
        self.bounds = bounds
        origin = glyphOrigin
        if tabOffset != self.tabOffset { (self.tabOffset, typeset) = (tabOffset, nil) }
    }

    /// Moves the line along its layout fragment.
    @nonobjc final func moveBounds(by distance: CGFloat) { bounds.origin.x += distance }

    /// The Core Text line of the characters.
    @nonobjc final var line: CTLine {
        if let typeset { return typeset }
        let own = text.attributedSubstring(from: range)
        let typesetter = CTTypesetterCreateWithAttributedString(turned.marked(coreTextPrepared(own), from: own) as CFAttributedString)
        let made = CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: 0, length: range.length), Double(tabOffset))
        typeset = made
        return made
    }

    /// The width of the characters, less the white space at the end.
    @nonobjc final var textWidth: CGFloat {
        CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(line))
    }

    /// The distance from the line's start to the character's leading edge, for an index of the text.
    @nonobjc final func offset(ofCharacter index: Int) -> CGFloat {
        let local = min(max(index - range.location, 0), range.length)
        return CTLineGetOffsetForStringIndex(line, local, nil)
    }

    /// Draws the characters with their baseline at the glyph origin from the point; the context is taken as flipped, as a view's is.
    @objc(drawAtPoint:inContext:) func draw(at point: CGPoint, in context: CGContext) {
        context.saveGState()
        context.translateBy(x: point.x + bounds.minX + origin.x, y: point.y + bounds.minY + origin.y)
        context.scaleBy(x: 1, y: -1)
        context.textMatrix = .identity
        context.textPosition = .zero
        TextShadows.draw(line, in: context)
        context.restoreGState()
    }

    /// The character's leading edge on the baseline, in the line's own coordinates.
    @objc(locationForCharacterAtIndex:) func locationForCharacter(at index: Int) -> CGPoint {
        CGPoint(x: offset(ofCharacter: index), y: origin.y)
    }

    /// QUIRK: the index of the character whose glyph covers the point, not the nearest edge between characters; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(characterIndexForPoint:) func characterIndex(for point: CGPoint) -> Int {
        glyphPosition(at: point.x).index
    }

    /// How far through the glyph under the point the point is, from 0 to 1.
    @objc(fractionOfDistanceThroughGlyphForPoint:) func fractionOfDistanceThroughGlyph(for point: CGPoint) -> CGFloat {
        glyphPosition(at: point.x).fraction
    }

    /// The character whose glyph covers the distance along the line, and how far through it the distance is.
    @nonobjc final func glyphPosition(at x: CGFloat) -> (index: Int, fraction: CGFloat) {
        guard range.length > 0 else { return (range.location, 0) }
        let string = text.string as NSString
        var index = range.location
        while index < NSMaxRange(range) {
            let unit = string.rangeOfComposedCharacterSequence(at: index)
            let left = offset(ofCharacter: index), right = offset(ofCharacter: NSMaxRange(unit))
            if x < right || NSMaxRange(unit) >= NSMaxRange(range) {
                guard x > left else { return (index, 0) }
                return (index, right > left ? min((x - left) / (right - left), 1) : 0)
            }
            index = NSMaxRange(unit)
        }
        return (NSMaxRange(range) - 1, 1)
    }
}
