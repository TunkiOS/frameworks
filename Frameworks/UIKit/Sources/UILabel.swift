import Foundation
import CoreGraphics
import UIKitPrivate

// A label keeps its text as an attributed string and its own font, color
// and alignment beside it. What the text's attributes leave out, the label's
// values fill in, both for `attributedText` and for drawing. Sizes come
// from UIKitPrivate's LabelLayout, which measures through the string
// drawing code, so a label measures and draws its text the same way.

/// A label's values, in an object of their own.
final class LabelValues {
    /// The text with the attributes it was given; nil for no text.
    var content: NSAttributedString?
    var font = UIFont.systemFont(ofSize: 17)
    var textColor = LabelValues.defaultColor
    var alignment = NSTextAlignment.natural
    var lineBreakMode = NSLineBreakMode.byTruncatingTail
    var shadowColor: UIColor?
    var shadowOffset = CGSize(width: 0, height: -1)
    var highlightedTextColor: UIColor?
    var highlighted = false
    var enabled = true
    var numberOfLines = 1
    var adjustsFontSize = false
    var baselineAdjustment = UIBaselineAdjustment.alignBaselines
    var minimumScaleFactor: CGFloat = 0
    var tightening = true
    var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy = .standard
    var preferredMaxLayoutWidth: CGFloat = 0
    var showsExpansionText = false
    var adjustsForContentSizeCategory = false
    var vibrancy = UILabelVibrancy.none

    /// The label color, black where the system colors have no value.
    static var defaultColor: UIColor {
        let named = UIColor.perform(NSSelectorFromString("labelColor"))?.takeUnretainedValue() as? UIColor
        return named ?? UIColor.black
    }
}

@objc @implementation
extension UILabel {
    @nonobjc private let label = LabelValues()

    /// Whether the label takes touches; the view keeps the value.
    @objc public override var isUserInteractionEnabled: Bool {
        get { super.isUserInteractionEnabled }
        set { super.isUserInteractionEnabled = newValue }
    }

    /// Makes an empty label at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpLabel()
    }

    /// Reads the Label's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeLabel(from: coder)
    }

    /// Writes the Label's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeLabel(to: coder)
    }

    /// Whether the font follows the content size category; kept.
    @objc var adjustsFontForContentSizeCategory: Bool {
        get { label.adjustsForContentSizeCategory }
        set { label.adjustsForContentSizeCategory = newValue }
    }

    // MARK: Text

    @objc var text: String? {
        get { label.content?.string }
        set {
            changeText { label.content = newValue.map { NSAttributedString(string: $0) } }
        }
    }

    /// QUIRK: the attributed text of a label with plain text carries the label's font, color and a paragraph style with
    /// its alignment; setting attributed text takes the font, color and alignment of its first character as the
    /// label's. Observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc var attributedText: NSAttributedString? {
        get { label.content.map { filled($0, forDrawing: false) } }
        set {
            changeText {
                label.content = newValue?.copy() as? NSAttributedString
                guard let newValue, newValue.length > 0 else { return }
                let first = newValue.attributes(at: 0, effectiveRange: nil)
                if let font = first[.font] as? UIFont { label.font = font }
                if let color = first[.foregroundColor] as? UIColor { label.textColor = color }
                if let style = first[.paragraphStyle] as? NSParagraphStyle {
                    label.alignment = style.alignment
                    label.lineBreakMode = style.lineBreakMode
                }
            }
        }
    }

    /// Setting a font gives the whole text that font.
    @objc var font: UIFont! {
        get { label.font }
        set {
            changeText {
                label.font = newValue ?? UIFont.systemFont(ofSize: 17)
                removeAttribute(.font)
            }
        }
    }

    /// Setting a color gives the whole text that color.
    @objc var textColor: UIColor! {
        get { label.textColor }
        set {
            label.textColor = newValue ?? LabelValues.defaultColor
            removeAttribute(.foregroundColor)
            setNeedsDisplay()
        }
    }

    @objc var preferredVibrancy: UILabelVibrancy {
        get { label.vibrancy }
        set { label.vibrancy = newValue }
    }

    @objc var shadowColor: UIColor? {
        get { label.shadowColor }
        set { label.shadowColor = newValue; setNeedsDisplay() }
    }

    @objc var shadowOffset: CGSize {
        get { label.shadowOffset }
        set { label.shadowOffset = newValue; setNeedsDisplay() }
    }

    /// Setting an alignment gives every paragraph of the text that alignment.
    @objc var textAlignment: NSTextAlignment {
        get { label.alignment }
        set {
            label.alignment = newValue
            if let content = label.content, content.length > 0 {
                let changed = NSMutableAttributedString(attributedString: content)
                changed.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: changed.length)) { value, range, _ in
                    guard let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle else { return }
                    style.alignment = newValue
                    changed.addAttribute(.paragraphStyle, value: style, range: range)
                }
                label.content = changed
            }
            setNeedsDisplay()
        }
    }

    @objc var lineBreakMode: NSLineBreakMode {
        get { label.lineBreakMode }
        set { changeText { label.lineBreakMode = newValue } }
    }

    @objc var highlightedTextColor: UIColor? {
        get { label.highlightedTextColor }
        set { label.highlightedTextColor = newValue; setNeedsDisplay() }
    }

    @objc(highlighted) var isHighlighted: Bool {
        @objc(isHighlighted) get { label.highlighted }
        set { label.highlighted = newValue; setNeedsDisplay() }
    }

    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { label.enabled }
        set { label.enabled = newValue; setNeedsDisplay() }
    }

    @objc var numberOfLines: Int {
        get { label.numberOfLines }
        set { changeText { label.numberOfLines = newValue } }
    }

    @objc var adjustsFontSizeToFitWidth: Bool {
        get { label.adjustsFontSize }
        set { label.adjustsFontSize = newValue; setNeedsDisplay() }
    }

    @objc var baselineAdjustment: UIBaselineAdjustment {
        get { label.baselineAdjustment }
        set { label.baselineAdjustment = newValue; setNeedsDisplay() }
    }

    @objc var minimumScaleFactor: CGFloat {
        get { label.minimumScaleFactor }
        set { label.minimumScaleFactor = newValue; setNeedsDisplay() }
    }

    @objc var allowsDefaultTighteningForTruncation: Bool {
        get { label.tightening }
        set { label.tightening = newValue }
    }

    @objc var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { label.lineBreakStrategy }
        set { label.lineBreakStrategy = newValue }
    }

    /// The width the text of a label of several lines wraps at under constraints.
    ///
    /// QUIRK: of a label that was given none it is the width the last layout had for it, and an archive keeps that one;
    /// observed on Mac Catalyst 27.0, pinned by runWrappedTextLayoutTests.
    @objc var preferredMaxLayoutWidth: CGFloat {
        get { hasPreferredWidth ? label.preferredMaxLayoutWidth : wrapWidth ?? 0 }
        set {
            guard label.preferredMaxLayoutWidth != newValue || wrapWidth != nil else { return }
            label.preferredMaxLayoutWidth = newValue
            wrapWidth = nil
            invalidateIntrinsicContentSize()
        }
    }

    /// Whether the program gave the label a width to wrap at.
    @nonobjc final var hasPreferredWidth: Bool { label.preferredMaxLayoutWidth > 0 }

    @objc var showsExpansionTextWhenTruncated: Bool {
        get { label.showsExpansionText }
        set { label.showsExpansionText = newValue }
    }


    // MARK: Size

    /// QUIRK: a label's size ignores the width offered when it has one line, and is its text's size rounded up to the
    /// pixel; observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard hasText else { return .zero }
        let fitted = LabelLayout.fittingSize(lines: label.numberOfLines, offered: TextSize(width: Double(size.width), height: Double(size.height)),
                                             preferredWidth: Double(label.preferredMaxLayoutWidth), scale: screenScale, measure: measure)
        return CGSize(width: fitted.width, height: fitted.height)
    }

    /// The size of the text: in one line, or wrapped at the preferred width when the label has several.
    @objc public override var intrinsicContentSize: CGSize {
        guard hasText else { return .zero }
        let fitted = LabelLayout.fittingSize(lines: label.numberOfLines, offered: .zero, preferredWidth: Double(preferredMaxLayoutWidth),
                                             scale: screenScale, measure: measure)
        return CGSize(width: fitted.width, height: fitted.height)
    }

    @objc(textRectForBounds:limitedToNumberOfLines:)
    func textRect(forBounds bounds: CGRect, limitedToNumberOfLines numberOfLines: Int) -> CGRect {
        guard hasText else { return CGRect(origin: bounds.origin, size: .zero) }
        let rect = LabelLayout.textRect(bounds: (Double(bounds.minX), Double(bounds.minY), Double(bounds.width), Double(bounds.height)),
                                        lines: numberOfLines, scale: screenScale, measure: measure)
        return CGRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
    }

    // MARK: Drawing

    /// Draws the text in its bounds.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        drawText(in: bounds)
    }

    /// Draws the text centered top to bottom in a rectangle, shrunk first if the label adjusts its font size to fit.
    @objc(drawTextInRect:) func drawText(in rect: CGRect) {
        guard hasText, rect.width > 0 else { return }
        let lines = label.numberOfLines
        var scale = 1.0
        if label.adjustsFontSize {
            var minimum = Double(label.minimumScaleFactor)
            // The smallest font size, where the platform has it (see UIKitTextFactories.m).
            let older = NSSelectorFromString("_compatMinimumFontSize")
            let smallest = responds(to: older) ? (perform(older)?.takeUnretainedValue() as? NSNumber)?.doubleValue ?? 0 : 0
            if minimum == 0, smallest > 0, label.font.pointSize > 0 {
                minimum = smallest / Double(label.font.pointSize)
            }
            scale = LabelLayout.shrinkScale(fitting: TextSize(width: Double(rect.width), height: Double(rect.height)), lines: lines,
                                            minimumScale: minimum, pointSize: Double(label.font.pointSize), measure: measure)
        }
        let text = drawingText(scale: scale)
        // The lines that fit the height are centered in it: lines left out, an empty one after a last line break too, take no room.
        let size = laidOutSize(of: text, width: rect.width, height: rect.height, lines: lines)
        let baseline = laidOutLastBaseline(of: text, width: rect.width, height: rect.height, lines: lines).map(Double.init)
        let top = LabelLayout.top(of: Double(size.height), lastBaseline: baseline, from: Double(rect.minY), in: Double(rect.height), scale: screenScale)
        drawLaidOut(text, in: CGRect(x: rect.minX, y: CGFloat(top), width: rect.width, height: rect.height), lines: lines)
    }
}

extension UILabel {
    @nonobjc private func setUpLabel() {
        isUserInteractionEnabled = false
        // The label draws its text over what is behind it.
        isOpaque = false
        contentMode = .left
    }

    @nonobjc private var hasText: Bool { (label.content?.length ?? 0) > 0 }

    @nonobjc private var screenScale: Double {
        let scale = Double(window?.screen.scale ?? UIScreen.main.scale)
        return scale > 0 ? scale : 1
    }

    /// Makes a change to what the label shows. Constraints go by the size of the text, and hear of it only when something
    /// the size goes by is not as it was: a view may give its label the same text, or that in another color, at each layout.
    @nonobjc private func changeText(_ change: () -> Void) {
        let (content, font, lines, mode) = (label.content, label.font, label.numberOfLines, label.lineBreakMode)
        change()
        setNeedsDisplay()
        guard label.font != font || label.numberOfLines != lines || label.lineBreakMode != mode
                || label.content != content && uncolored(label.content) != uncolored(content) else { return }
        invalidateIntrinsicContentSize()
    }

    /// A text without its colors.
    @nonobjc private func uncolored(_ text: NSAttributedString?) -> NSAttributedString? {
        guard let text else { return nil }
        let made = NSMutableAttributedString(attributedString: text)
        made.removeAttribute(.foregroundColor, range: NSRange(location: 0, length: made.length))
        return made
    }

    /// Takes an attribute off the whole text, so the label's own value applies.
    @nonobjc private func removeAttribute(_ key: NSAttributedString.Key) {
        guard let content = label.content, content.length > 0 else { return }
        let changed = NSMutableAttributedString(attributedString: content)
        changed.removeAttribute(key, range: NSRange(location: 0, length: changed.length))
        label.content = changed
    }

    /// The text with the label's font, color and paragraph style where its own attributes have none. For drawing, the
    /// paragraph style also takes the label's line break mode, the color is the highlighted or dimmed one, and fonts are
    /// scaled.
    @nonobjc private func filled(_ content: NSAttributedString, forDrawing drawing: Bool, scale: Double = 1) -> NSAttributedString {
        let made = NSMutableAttributedString(attributedString: content)
        let all = NSRange(location: 0, length: made.length)
        let style = NSMutableParagraphStyle()
        style.alignment = label.alignment
        if drawing {
            style.lineBreakMode = label.lineBreakMode
            // QUIRK: a natural alignment is at the right in a label whose layout runs right to left, for text without a paragraph
            // style of its own only, and a justified one never is; observed with UILabel on Mac Catalyst 27.0, pinned by
            // runWritingDirectionTests.
            if label.alignment == .natural, effectiveUserInterfaceLayoutDirection == .rightToLeft { style.alignment = .right }
        }
        var color: UIColor = label.textColor
        if drawing {
            if label.highlighted, let highlighted = label.highlightedTextColor { color = highlighted }
            if !label.enabled { color = color.withAlphaComponent(0.5) }
        }
        made.enumerateAttributes(in: all, options: []) { attributes, range, _ in
            var added: [NSAttributedString.Key: Any] = [:]
            let font = attributes[.font] as? UIFont ?? label.font
            if attributes[.font] == nil || scale != 1 {
                added[.font] = scale == 1 ? font : font.withSize(font.pointSize * CGFloat(scale))
            }
            if attributes[.foregroundColor] == nil || (drawing && (label.highlighted || !label.enabled)) { added[.foregroundColor] = color }
            if let own = attributes[.paragraphStyle] as? NSParagraphStyle {
                if drawing, let copy = own.mutableCopy() as? NSMutableParagraphStyle {
                    copy.lineBreakMode = label.lineBreakMode
                    added[.paragraphStyle] = copy
                }
            } else {
                added[.paragraphStyle] = style
            }
            if !added.isEmpty { made.addAttributes(added, range: range) }
        }
        return made
    }

    @nonobjc private func drawingText(scale: Double) -> NSAttributedString {
        filled(label.content ?? NSAttributedString(), forDrawing: true, scale: scale)
    }

    /// How far the first line's baseline is below the top of the text, and the last one's above its bottom, wrapped at a
    /// width; those of a line of the label's font without text.
    @nonobjc func lineBaselines(width: CGFloat) -> ViewBaselines {
        let preferred = label.preferredMaxLayoutWidth
        let room = width > 0 ? width : preferred > 0 ? preferred : nil
        if hasText, let lines = laidOutBaselines(of: drawingText(scale: 1), width: label.numberOfLines == 1 ? nil : room, lines: label.numberOfLines) { return lines }
        let line = label.font.drawnLine
        return ViewBaselines(first: CGFloat(line.ascent), last: CGFloat(line.descent))
    }

    /// Measures the text as it is drawn.
    @nonobjc private func measure(_ width: Double?, _ lines: Int, _ scale: Double) -> TextSize {
        let size = laidOutSize(of: drawingText(scale: scale), width: width.map { CGFloat($0) }, lines: lines)
        return TextSize(width: Double(size.width), height: Double(size.height))
    }
}
