import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// A text field keeps its text as attributed text, edited through the
// editing model of TextInputSupport.swift, and draws it on one line in its
// text rectangle. Editing begins when it becomes first responder and ends
// when it resigns; while editing, typed changes go through the delegate and
// send the editing control events and notifications. The defaults and the
// rectangles were read from the system's text field on Mac Catalyst 27.0
// and are pinned by TextFieldTests.

/// A text field's values, in an object of their own.
final class TextFieldValues {
    var content = NSMutableAttributedString()
    /// Whether the text was last given with attributes, not as a plain string; an archive then keeps them.
    var givenAttributed = false
    var font: UIFont = .systemFont(ofSize: 17)
    var textColor: UIColor? = LabelValues.defaultColor
    /// Whether the program gave the text a color; a field read from an archive takes the archive's flag.
    var keepsTextColor = false
    var alignment = NSTextAlignment.natural
    var borderStyle = UITextField.BorderStyle.none
    var placeholder: NSAttributedString?
    var clearsOnBeginEditing = false
    var adjustsFontSize = false
    var minimumFontSize: CGFloat = 14
    /// The text as it was given, while `content` holds it in a font shrunk to fit the field.
    var unshrunk: NSAttributedString?
    /// The font the text was shrunk to, which the field then reports as its own.
    var shrunkFont: UIFont?
    weak var delegate: (any UITextFieldDelegate)?
    /// The search bar the field is a part of, if any.
    weak var owner: (any TextFieldOwner)?
    var background: UIImage?
    var disabledBackground: UIImage?
    var editing = false
    /// Whether the next thing typed replaces all of a secure text.
    var clearsSecureText = false
    /// The button that empties the field, while it shows.
    var clearButton: FieldClearButton?
    /// The clear button's image, when a search bar gives one.
    var clearImage: UIImage?
    var allowsEditingTextAttributes = false
    var typingAttributes: [NSAttributedString.Key: Any]?
    var clearButtonMode = UITextField.ViewMode.never
    var leftView: UIView?
    var leftViewMode = UITextField.ViewMode.never
    var rightView: UIView?
    var rightViewMode = UITextField.ViewMode.never
    var inputView: UIView?
    var inputAccessoryView: UIView?
    var clearsOnInsertion = false
    /// The intrinsic size the constraints were last solved with, until it is invalidated (`layoutContentSize`).
    var layoutSize: CGSize?

    /// The space a border style leaves inside the bounds around the text.
    static func insets(_ style: UITextField.BorderStyle) -> UIEdgeInsets {
        switch style {
        case .line: return UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)
        case .bezel: return UIEdgeInsets(top: 4, left: 7, bottom: 1, right: 7)
        case .roundedRect: return UIEdgeInsets(top: 2, left: 7, bottom: 2, right: 7)
        default: return .zero
        }
    }

    /// Whether a view with a mode shows, given whether the field is editing.
    static func shows(_ mode: UITextField.ViewMode, editing: Bool) -> Bool {
        switch mode {
        case .always: return true
        case .whileEditing: return editing
        case .unlessEditing: return !editing
        default: return false
        }
    }
}

@objc @implementation
extension UITextField {
    @nonobjc final let field = TextFieldValues()
    @nonobjc final let input = TextInputValues()
    @nonobjc final let extras = TextEditingExtras()

    /// A field read from an archive: its text, look, border, side views and input traits, on top of a
    /// control's own values (see TextArchiving.swift).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        controlRecord.symbolAnimation = true
        decodeTextField(from: coder)
    }

    /// Writes the text, look, border, side views and input traits after a control's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTextField(to: coder)
    }

    /// Makes an empty field at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        // QUIRK: a new field draws over what is behind it, puts its content on the left and animates symbols;
        // observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
        isOpaque = false
        controlRecord.horizontalAlignment = .left
        controlRecord.symbolAnimation = true
    }

    // MARK: Text

    /// The text; setting nil empties it.
    /// QUIRK: the text is never nil, and setting text keeps the selection's place, cut to the new text; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var text: String? {
        get { field.content.string }
        set {
            replaceContent(onOneLine(NSAttributedString(string: newValue ?? "", attributes: plainAttributes())), plain: true)
            field.givenAttributed = false
        }
    }

    /// The text with its attributes; the field's font, color and alignment fill in what the attributes leave out.
    /// QUIRK: the paragraph style of the first character, or the field's own where that one has none, becomes the style of the whole text, whatever the characters after it carry; observed by reading the text back through the public API on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
    @objc var attributedText: NSAttributedString? {
        get { NSAttributedString(attributedString: field.content) }
        set {
            let filled = NSMutableAttributedString(attributedString: newValue ?? NSAttributedString())
            let defaults = defaultTextAttributes
            filled.enumerateAttributes(in: NSRange(location: 0, length: filled.length)) { attributes, range, _ in
                for (key, value) in defaults where attributes[key] == nil { filled.addAttribute(key, value: value, range: range) }
            }
            if filled.length > 0, let style = filled.attribute(.paragraphStyle, at: 0, effectiveRange: nil) {
                filled.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: filled.length))
            }
            replaceContent(onOneLine(filled))
            field.givenAttributed = true
        }
    }

    /// The text's color.
    /// QUIRK: that of the first character while the field has text given with attributes; observed as for `font`.
    @objc var textColor: UIColor? {
        get { givenAttribute(.foregroundColor) ?? field.textColor }
        set {
            field.textColor = newValue
            field.keepsTextColor = newValue != nil
            applyToAll(.foregroundColor, newValue)
        }
    }

    /// The text's font; setting nil goes back to the system font at 17 points.
    /// QUIRK: while the font is shrunk to fit the field, this is the shrunk font; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
    /// QUIRK: while the field has text given with attributes, this is the font of its first character; the default attributes keep the field's own, and so does text set after it. Observed through the public API on Mac Catalyst 27.0, pinned by TextFieldLineTests.
    @objc var font: UIFont? {
        get { field.shrunkFont ?? givenAttribute(.font) ?? field.font }
        set {
            let given = newValue ?? .systemFont(ofSize: 17)
            var changes = font != given
            field.content.enumerateAttribute(.font, in: NSRange(location: 0, length: field.content.length), options: []) { value, _, _ in
                if (value as? UIFont) != given { changes = true }
            }
            field.font = given
            field.unshrunk = nil
            field.shrunkFont = nil
            applyToAll(.font, field.font)
            if changes { invalidateIntrinsicContentSize() }
            setNeedsLayout()
        }
    }

    /// How the text lines up across the field.
    /// QUIRK: text that carries a paragraph style is aligned as that style says, and the field's own alignment is read again once the text carries none; a new alignment goes into the text's style and leaves the rest of it, its line break mode too, as it was. Observed through the public API and by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
    @objc var textAlignment: NSTextAlignment {
        get { textStyle?.alignment ?? field.alignment }
        set {
            field.alignment = newValue
            if let style = textStyle?.mutableCopy() as? NSMutableParagraphStyle {
                style.alignment = newValue
                applyToAll(.paragraphStyle, style)
            }
            setNeedsDisplay()
        }
    }

    /// An attribute of the first character of text that was given with attributes.
    @nonobjc final func givenAttribute<Value>(_ key: NSAttributedString.Key) -> Value? {
        field.givenAttributed && field.content.length > 0 ? field.content.attribute(key, at: 0, effectiveRange: nil) as? Value : nil
    }

    /// The paragraph style the text carries, if it has one.
    @nonobjc final var textStyle: NSParagraphStyle? {
        field.content.length > 0 ? field.content.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle : nil
    }

    /// The frame drawn around the field.
    @objc var borderStyle: UITextField.BorderStyle {
        get { field.borderStyle }
        set {
            guard field.borderStyle != newValue else { return }
            field.borderStyle = newValue
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The font, color and paragraph style the whole text takes.
    /// QUIRK: the paragraph style breaks lines by truncating the tail, and tightens before truncating; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var defaultTextAttributes: [NSAttributedString.Key: Any] {
        get {
            var attributes: [NSAttributedString.Key: Any] = [.font: field.shrunkFont ?? field.font, .paragraphStyle: paragraphStyle()]
            if let color = field.textColor { attributes[.foregroundColor] = color }
            return attributes
        }
        set {
            if let font = newValue[.font] as? UIFont { self.font = font }
            if let color = newValue[.foregroundColor] as? UIColor {
                // A color given this way does not count as one the program set (see keepsTextColor).
                let kept = field.keepsTextColor
                textColor = color
                field.keepsTextColor = kept
            }
            if let style = newValue[.paragraphStyle] as? NSParagraphStyle { textAlignment = style.alignment }
        }
    }

    /// The text shown while the field is empty.
    @objc var placeholder: String? {
        get { field.placeholder?.string }
        set {
            field.placeholder = newValue.map { NSAttributedString(string: $0, attributes: placeholderAttributes()) }
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The placeholder with its attributes; the field's font and the placeholder's color and paragraph style fill in what they leave out.
    /// QUIRK: the attributes include a color, the paragraph style and the font; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var attributedPlaceholder: NSAttributedString? {
        get { field.placeholder }
        set {
            guard let newValue else { field.placeholder = nil; invalidateIntrinsicContentSize(); setNeedsDisplay(); return }
            let filled = NSMutableAttributedString(attributedString: newValue)
            let defaults = placeholderAttributes()
            filled.enumerateAttributes(in: NSRange(location: 0, length: filled.length)) { attributes, range, _ in
                for (key, value) in defaults where attributes[key] == nil { filled.addAttribute(key, value: value, range: range) }
            }
            field.placeholder = filled
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// Whether the text is emptied when editing begins.
    @objc var clearsOnBeginEditing: Bool {
        get { field.clearsOnBeginEditing }
        set { field.clearsOnBeginEditing = newValue }
    }

    /// Whether the font shrinks so the text fits the width.
    @objc var adjustsFontSizeToFitWidth: Bool {
        get { field.adjustsFontSize }
        set { field.adjustsFontSize = newValue; setNeedsLayout(); setNeedsDisplay() }
    }

    /// The smallest font size the text shrinks to.
    @objc var minimumFontSize: CGFloat {
        get { field.minimumFontSize }
        set { field.minimumFontSize = newValue }
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UITextFieldDelegate)? {
        get { field.delegate }
        set { field.delegate = newValue }
    }

    /// An image drawn over the bounds in place of the border.
    @objc var background: UIImage? {
        get { field.background }
        set {
            if field.background !== newValue { invalidateIntrinsicContentSize() }
            field.background = newValue
            setNeedsDisplay()
        }
    }

    /// The image drawn in place of the background while the field is disabled.
    @objc var disabledBackground: UIImage? {
        get { field.disabledBackground }
        set { field.disabledBackground = newValue; setNeedsDisplay() }
    }

    /// Whether the field is being edited: from becoming first responder until it resigns.
    @objc(editing) var isEditing: Bool { @objc(isEditing) get { field.editing } }

    /// Whether styling the text while editing is allowed.
    @objc var allowsEditingTextAttributes: Bool {
        get { field.allowsEditingTextAttributes }
        set { field.allowsEditingTextAttributes = newValue }
    }

    /// The attributes typed text takes, the default ones unless set.
    @objc var typingAttributes: [NSAttributedString.Key: Any]? {
        get { field.typingAttributes ?? defaultTextAttributes }
        set { field.typingAttributes = newValue }
    }

    /// When the clear button shows.
    @objc var clearButtonMode: UITextField.ViewMode {
        get { field.clearButtonMode }
        set { field.clearButtonMode = newValue; setNeedsLayout() }
    }

    /// A view at the leading end.
    @objc var leftView: UIView? {
        get { field.leftView }
        set {
            if field.leftView !== newValue { field.leftView?.removeFromSuperview() }
            field.leftView = newValue
            setNeedsLayout()
        }
    }

    /// When the leading view shows.
    @objc var leftViewMode: UITextField.ViewMode {
        get { field.leftViewMode }
        set { field.leftViewMode = newValue; setNeedsLayout() }
    }

    /// A view at the trailing end.
    @objc var rightView: UIView? {
        get { field.rightView }
        set {
            if field.rightView !== newValue { field.rightView?.removeFromSuperview() }
            field.rightView = newValue
            setNeedsLayout()
        }
    }

    /// When the trailing view shows.
    @objc var rightViewMode: UITextField.ViewMode {
        get { field.rightViewMode }
        set { field.rightViewMode = newValue; setNeedsLayout() }
    }

    // MARK: Rectangles

    /// The bounds.
    @objc(borderRectForBounds:) func borderRect(forBounds bounds: CGRect) -> CGRect { bounds }

    /// The bounds less the border's insets and the views and clear button that show, its edges moved out to whole pixels
    /// of the screen (`TextFieldLayout.textRect`).
    /// QUIRK: a view that shows takes its own width, with the border's inset added after a leading one and none before a trailing one; a clear button that shows ends the text three points before it, and the border's inset further before; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests and TextLayoutMetricsTests.
    /// QUIRK: a borderless field 100.25 points wide has a text rectangle 100.5 wide at two pixels to a point, and a font
    /// that shrinks to fit is fitted to that; observed with `textRect(forBounds:)` and the sizes a shrinking font takes
    /// in fields a sixteenth of a point apart on Mac Catalyst 27.0 (two pixels to a point), pinned by FontMetricsTests
    /// and LineTruncationTests.
    @objc(textRectForBounds:) func textRect(forBounds bounds: CGRect) -> CGRect {
        let insets = TextFieldValues.insets(field.borderStyle)
        if runsRightToLeft {
            return TextFieldLayout.mirroredTextRect(
                bounds: bounds, insets: .init(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right)),
                leadingWidth: showsLeftView ? field.leftView.map { Double($0.bounds.width) } : nil,
                trailingWidth: showsRightView ? field.rightView.map { Double($0.bounds.width) } : nil, showsClearButton: showsClearButton, scale: pixelScale)
        }
        let trailing: TextFieldLayout.Trailing
        if showsRightView, field.rightView != nil {
            trailing = .view(minX: Double(rightViewRect(forBounds: bounds).minX))
        } else {
            trailing = showsClearButton ? .clearButton : .nothing
        }
        return TextFieldLayout.textRect(
            bounds: bounds, insets: .init(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right)),
            leadingWidth: showsLeftView ? field.leftView.map { Double($0.bounds.width) } : nil, trailing: trailing, scale: pixelScale)
    }

    /// The pixels to a point of the field's screen, one where that is not known.
    @nonobjc final var pixelScale: Double { traitCollection.displayScale > 0 ? Double(traitCollection.displayScale) : 1 }

    /// The place of the placeholder's line: as high as the line, and no higher than the bounds, centered from top to
    /// bottom on the text rectangle. Without a placeholder, the text rectangle flattened to its middle line.
    /// QUIRK: the rectangle without a placeholder has no height and sits at the text rectangle's middle, moved down to
    /// a whole pixel of the screen: at 15.5 for bounds 30.2 points high, whose text rectangle is 30.5 high, and at 6
    /// for bounds from 0.75 to 10.75. With one it is as high as the placeholder's line is in drawn text (20 points for the 17-point system font, 17 for Helvetica at 14
    /// points, 36 for an attributed placeholder with Helvetica at 30 points in it, whatever the field's font) and its top
    /// is moved down to a whole pixel of the screen: at 5.5 in a field 30.2 points high. The line may reach past the
    /// text rectangle, and past the bounds: 20 points from 2.5 in a bezeled field 21.7 points high, whose text
    /// rectangle is 17 high from 4. A line taller than the bounds is as high as they are, taken out to whole pixels:
    /// Zapfino at 20 points, 68 high, has 30.5 points from 0 in a field 30.2 high. A line that is no whole number of
    /// pixels high, as a text style's font may have, is taken up to one before it is centered: the body style's 20.02
    /// points are 20.5 from 20 in a field 60 high. Observed through the public API on
    /// Mac Catalyst 27.0 (two pixels to a point), pinned by TextFieldTests and FontMetricsTests.
    @objc(placeholderRectForBounds:) func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        let text = textRect(forBounds: bounds)
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
        guard let line = placeholderLineHeight else {
            return CGRect(x: text.minX, y: (text.midY * scale).rounded(.up) / scale, width: text.width, height: 0)
        }
        let room = (bounds.maxY * scale).rounded(.up) / scale - (bounds.minY * scale).rounded(.down) / scale
        let height = min(line, max(room, 0))
        return CGRect(x: text.minX, y: ((text.midY - height / 2) * scale).rounded(.up) / scale, width: text.width, height: height)
    }

    /// The height of the placeholder's line in drawn text: its fonts' tallest rise and deepest fall, the field's font
    /// standing in where the placeholder names none, taken up to a whole pixel of the screen. Nil without a placeholder.
    @nonobjc final var placeholderLineHeight: CGFloat? {
        guard let placeholder = field.placeholder, placeholder.length > 0 else { return nil }
        return CGFloat((tallestLine(of: placeholder).height * pixelScale).rounded(.up) / pixelScale)
    }

    /// The text rectangle.
    @objc(editingRectForBounds:) func editingRect(forBounds bounds: CGRect) -> CGRect { textRect(forBounds: bounds) }

    /// A 19-point square 24 points in from the trailing edge, centered from top to bottom, on whole points
    /// (`TextFieldLayout.clearButtonRect`).
    /// QUIRK: the square's size and place do not depend on the border style; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(clearButtonRectForBounds:) func clearButtonRect(forBounds bounds: CGRect) -> CGRect { TextFieldLayout.clearButtonRect(bounds: bounds, rightToLeft: runsRightToLeft) }

    /// The leading view's size, centered from top to bottom, from a whole pixel.
    /// QUIRK: the rectangle starts at 0, whatever the bounds' origin, and without a view it has no size and sits at the middle; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    /// QUIRK: from right to left the left view is at the right, and this is the rectangle of the right view, which is at the
    /// left; observed on Mac Catalyst 27.0, pinned by runMirroredControlTests.
    @objc(leftViewRectForBounds:) func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        TextFieldLayout.sideRect(size: (runsRightToLeft ? field.rightView : field.leftView)?.bounds.size ?? .zero, minX: 0, bounds: bounds, scale: pixelScale)
    }

    /// The trailing view's size against the trailing edge, centered from top to bottom, from a whole pixel.
    @objc(rightViewRectForBounds:) func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        let size = (runsRightToLeft ? field.leftView : field.rightView)?.bounds.size ?? .zero
        return TextFieldLayout.sideRect(size: size, minX: Double(bounds.maxX - size.width), bounds: bounds, scale: pixelScale)
    }

    /// Draws the text on one line, cut as its paragraph style says and centered from top to bottom, where the
    /// rectangle touches it.
    /// QUIRK: the rectangle says only whether the line is drawn. The line is set for the field's own text rectangle, moved to the origin: it starts at the origin whatever the border style, is cut for the text rectangle's width and centered in its height. It is drawn when the rectangle given is not empty and touches the line's place, taken with its top at the origin: three letters at the left are not drawn for a rectangle that starts 30 points across or 20 points down. Observed by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
    @objc(drawTextInRect:) func drawText(in rect: CGRect) {
        let own = field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds)
        drawLine(field.content, in: CGRect(origin: .zero, size: own.size), truncates: !field.editing, only: rect)
    }

    /// Draws the placeholder on one line, centered from top to bottom on the rectangle's middle.
    /// QUIRK: the placeholder is centered as a line of the height it has in drawn text, not of its font's line height
    /// as the field's text is, with its top moved down to a whole pixel: `Hx` in Helvetica at 14 points in a field 60
    /// points high has ink on rows 25...35 as a placeholder and on 26...36 as text. Observed by drawing fields into a
    /// bitmap on Mac Catalyst 27.0, pinned by FontMetricsTests.
    @objc(drawPlaceholderInRect:) func drawPlaceholder(in rect: CGRect) {
        guard let placeholder = field.placeholder else { return }
        drawLine(placeholder, in: rect, truncates: true, lineHeight: placeholderLineHeight, hides: false)
    }

    /// Draws the background or border, then the text, or the placeholder while the field is empty.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let bounds = self.bounds
        if let image = (isEnabled ? nil : field.disabledBackground) ?? field.background {
            image.draw(in: borderRect(forBounds: bounds))
        } else {
            drawBorder(in: borderRect(forBounds: bounds))
        }
        if field.content.length > 0 {
            drawLine(field.content, in: field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds), truncates: !field.editing)
        } else if field.placeholder != nil {
            drawPlaceholder(in: textRect(forBounds: bounds))
        }
    }

    /// Places the views that show and takes away those that do not.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        fitFont()
        let (atLeft, atRight) = (leftViewRect(forBounds: bounds), rightViewRect(forBounds: bounds))
        for (view, shows, rect) in [(field.leftView, showsLeftView, runsRightToLeft ? atRight : atLeft),
                                    (field.rightView, showsRightView, runsRightToLeft ? atLeft : atRight)] {
            guard let view else { continue }
            if shows {
                if view.superview !== self { addSubview(view) }
                view.frame = rect
            } else if view.superview === self {
                view.removeFromSuperview()
            }
        }
        layoutClearButton()
        extras.pointing?.updateDisplay()
    }

    /// The text's width and the line's height, with the border's room and that of the views that show at the sides
    /// (`TextFieldLayout.size(of:border:scale:)`).
    /// QUIRK: a line border adds 8 points each way, a bezel 28 across and 10 down, a rounded rectangle 28 across and 8
    /// down, to at least 34 points; the line is the one drawn text has (25.5 with its point and a half for Helvetica at
    /// 20 points, whose line height is 20), and the tallest of the fonts of attributed text; observed through the
    /// public API on Mac Catalyst 27.0, pinned by TextFieldTests, FontMetricsTests and TextLayoutMetricsTests.
    @objc public override var intrinsicContentSize: CGSize { fittingSize }

    /// The size of the text or the placeholder with the border and the views at the sides.
    @nonobjc final var fittingSize: CGSize {
        let border: TextFieldLayout.Border
        switch field.borderStyle {
        case .roundedRect: border = .rounded
        case .line: border = .line
        case .bezel: border = .bezel
        default: border = .none
        }
        var size = TextFieldLayout.size(of: measuredContent(), border: border, scale: pixelScale)
        size.width += CGFloat(TextFieldLayout.sideWidth(
            leading: showsLeftView ? field.leftView.map { Double($0.bounds.width) } : nil,
            trailing: showsRightView ? field.rightView.map { Double($0.bounds.width) } : nil,
            showsClearButton: showsClearButton, trailingInset: Double(TextFieldValues.insets(field.borderStyle).right), scale: pixelScale,
            rightToLeft: runsRightToLeft))
        return size
    }

    /// The text and the placeholder, measured. Plain text whose font is shrunk to fit counts in the font it was given,
    /// text given with attributes in the shrunk one.
    @nonobjc final func measuredContent() -> TextFieldLayout.Content {
        let plain = !field.givenAttributed
        let shrunk = plain ? field.unshrunk : nil
        let text: NSAttributedString = shrunk ?? makingTokenRoom(in: field.content)
        let secure = input.traits.secure
        var line = field.font.drawnLine
        let uniform = plain ? nil : uniformMeasure(of: text)
        if text.length > 0 {
            if secure, uniform != nil {
                line = FontLine(ascent: Double((text.attribute(.font, at: 0, effectiveRange: nil) as? UIFont ?? field.font).lineHeight), descent: 0)
            } else if secure {
                line = (text.attribute(.font, at: 0, effectiveRange: nil) as? UIFont ?? field.font).drawnLine
            } else {
                line = tallestLine(of: text)
            }
        }
        let placeholder = field.placeholder.flatMap { $0.length > 0 ? (width: Double(SingleLineText($0).width), line: tallestLine(of: $0).height) : nil }
        return TextFieldLayout.Content(
            textWidth: text.length > 0 ? widestLine(of: text) : nil, isPlain: plain, line: line.height, uniform: uniform, placeholder: placeholder,
            space: Double(SingleLineText(NSAttributedString(string: " ", attributes: [.font: field.font])).width), isSecure: secure, isShrunk: shrunk != nil, lines: lines(of: text).count)
    }

    /// The text of each line the field sets (`TextFieldLayout.lines(of:)`).
    @nonobjc final func lines(of text: NSAttributedString) -> [NSAttributedString] {
        TextFieldLayout.lines(of: Array(text.string.utf16)).map { text.attributedSubstring(from: NSRange(location: $0.lowerBound, length: $0.count)) }
    }

    @nonobjc final func widestLine(of text: NSAttributedString) -> Double { lines(of: text).map { Double(SingleLineText($0).width) }.max() ?? 0 }

    /// The width and the line of text of several fonts, set in the first of them at the size `TextFieldLayout.uniformSize`
    /// gives; nil for text of one font.
    @nonobjc final func uniformMeasure(of text: NSAttributedString) -> (width: Double, line: Double)? {
        var fonts: [UIFont] = [], runs: [(length: Int, size: Double)] = []
        text.enumerateAttribute(.font, in: NSRange(location: 0, length: text.length), options: []) { value, range, _ in
            let font = value as? UIFont ?? field.font
            fonts.append(font)
            runs.append((length: range.length, size: Double(font.pointSize)))
        }
        guard let first = fonts.first, fonts.contains(where: { $0 != first }) else { return nil }
        let size = TextFieldLayout.uniformSize(runs: runs, fieldSize: Double(field.font.pointSize), isDefaultFont: field.font == .systemFont(ofSize: 17))
        let font = first.withSize(CGFloat(size))
        return (widestLine(of: NSAttributedString(string: text.string, attributes: [.font: font])), font.drawnLine.height)
    }

    /// The tallest rise and the deepest fall of the fonts text names, the field's font standing in where it names none.
    @nonobjc final func tallestLine(of text: NSAttributedString) -> FontLine {
        var room = FontLine(ascent: 0, descent: 0)
        text.enumerateAttribute(.font, in: NSRange(location: 0, length: text.length), options: []) { value, _, _ in
            room = room.joined(with: (value as? UIFont ?? field.font).drawnLine)
        }
        return room
    }

    /// The intrinsic size, whatever size is offered.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { fittingSize }

    // MARK: Editing

    /// A view shown in place of the keyboard while the field is edited.
    @objc public override var inputView: UIView? {
        get { field.inputView }
        set { field.inputView = newValue }
    }

    /// A view shown above the keyboard while the field is edited.
    @objc public override var inputAccessoryView: UIView? {
        get { field.inputAccessoryView }
        set { field.inputAccessoryView = newValue }
    }

    /// Whether typing replaces the whole text.
    @objc var clearsOnInsertion: Bool {
        get { field.clearsOnInsertion }
        set { field.clearsOnInsertion = newValue }
    }

    /// The undo manager of the field's own changes while it is edited, and the one of the responders after it otherwise.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runTextUndoTests.
    @objc public override var undoManager: UndoManager? { field.editing ? textUndo.manager : super.undoManager }

    /// An enabled field takes first responder, to be edited.
    @objc public override var canBecomeFirstResponder: Bool { isEnabled }

    /// Begins editing, if the delegate agrees: the field empties when it clears on beginning and the delegate lets it, and
    /// the delegate, the observers of the notification and the targets of the editing-did-begin event hear of it in
    /// that order. From then on the field has the gestures that place the insertion point and select.
    /// QUIRK: a field that clears on beginning asks its delegate whether it should clear, as its clear button does.
    /// Observed on Mac Catalyst 27.0, pinned by TextPointingTests.
    @objc public override func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard canBecomeFirstResponder, field.delegate?.textFieldShouldBeginEditing?(self) ?? true, field.owner?.fieldShouldBegin() ?? true,
              super.becomeFirstResponder() else { return false }
        field.editing = true
        if field.clearsOnBeginEditing, field.content.length > 0, field.delegate?.textFieldShouldClear?(self) ?? true { text = "" }
        field.clearsSecureText = input.traits.secure && field.content.length > 0
        textPointing.install()
        textPointing.beginDisplay()
        field.delegate?.textFieldDidBeginEditing?(self)
        field.owner?.fieldDidBegin()
        NotificationCenter.default.post(name: UITextField.textDidBeginEditingNotification, object: self)
        sendActions(for: .editingDidBegin)
        setNeedsLayout()
        setNeedsDisplay()
        return true
    }

    /// Ends editing, if the delegate agrees; the delegate, the observers and the targets of the editing-did-end event hear of it.
    @objc public override func resignFirstResponder() -> Bool {
        guard field.editing else { return super.resignFirstResponder() }
        guard field.delegate?.textFieldShouldEndEditing?(self) ?? true, field.owner?.fieldShouldEnd() ?? true, super.resignFirstResponder() else { return false }
        field.editing = false
        field.clearsSecureText = false
        input.editing.unmarkText()
        extras.pointing?.uninstall()
        if let delegate = field.delegate {
            if delegate.responds(to: #selector(UITextFieldDelegate.textFieldDidEndEditing(_:reason:))) {
                delegate.textFieldDidEndEditing?(self, reason: .committed)
            } else {
                delegate.textFieldDidEndEditing?(self)
            }
        }
        field.owner?.fieldDidEnd()
        NotificationCenter.default.post(name: UITextField.textDidEndEditingNotification, object: self)
        sendActions(for: .editingDidEnd)
        setNeedsLayout()
        setNeedsDisplay()
        return true
    }

    /// A field in a window has the interactions that drag its selection and take dropped text.
    @objc public override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { textDragging.install() }
    }

    // MARK: Touches

    /// A secondary click in a field that is not being edited begins editing and shows the menu of the word it is on; while
    /// the field is edited its gestures see to that.
    @objc(touchesBegan:withEvent:) public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !field.editing, isEnabled, let touch = touches.first, touch.type == .indirectPointer, event?.buttonMask.contains(.secondary) ?? false else {
            super.touchesBegan(touches, with: event)
            return
        }
        textPointing.secondaryClick(at: touch.location(in: self))
    }

    /// A touch that lifts inside a field that is not being edited begins editing, with the insertion point where it was.
    /// QUIRK: the touch is then cancelled for the field, whose targets get the touch-cancel event and no touch-up; and a
    /// field whose delegate refuses to begin still has its insertion point moved. Observed with mouse clicks on Mac
    /// Catalyst 27.0, pinned by TextPointingTests.
    @objc(touchesEnded:withEvent:) public override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !field.editing, isTracking, let touch = touches.first, self.point(inside: touch.location(in: self), with: event) else {
            super.touchesEnded(touches, with: event)
            return
        }
        super.touchesCancelled(touches, with: event)
        let point = touch.location(in: self)
        let pointing = textPointing
        pointing.tap(at: point, count: pointing.land(touch, at: point), byPointer: touch.type == .indirectPointer)
    }

    // MARK: UIKeyInput

    /// Whether there is any text.
    @objc var hasText: Bool { field.content.length > 0 }

    /// Types text in place of the marked text or the selection. A line break is the Return key: the delegate is asked about one
    /// that was typed while editing, and the editing-did-end-on-exit event is sent.
    ///
    /// QUIRK: the delegate is not asked about text the program inserts or deletes, also while editing; a line feed of the program's
    /// sends the event and ends editing, and line breaks in other text become spaces. Observed on Mac Catalyst 27.0, pinned by
    /// runInsertedTextTests.
    @objc(insertText:) func insertText(_ text: String) {
        let typed = KeyTextInput.takeTyping()
        if text == "\n" || typed && text.allSatisfy(\.isNewline) && !text.isEmpty {
            if typed, !field.editing || !(field.delegate?.textFieldShouldReturn?(self) ?? true) { return }
            sendActions(for: [.editingDidEndOnExit, .primaryActionTriggered])
            // The field of a search bar goes on.
            if !typed, field.owner == nil { resignFirstResponder() }
            return
        }
        let text = Self.withoutAttachments(Self.onOneLine(text))
        let target = secureSpanToClear ?? input.editing.marked ?? input.editing.selection
        guard !typed || mayChange(target, to: text) else { return }
        startSecureText()
        apply(input.editing.insert(text))
    }

    /// Deletes the selection, or the character before the insertion point.
    @objc func deleteBackward() {
        let typed = KeyTextInput.takeTyping()
        let target: TextSpan?
        if let secureSpanToClear {
            target = secureSpanToClear
        } else if let mark = input.editing.marked {
            target = mark.isEmpty ? input.editing.characterSpan(extending: mark.location, forward: false) : mark
        } else {
            let selection = input.editing.selection
            target = selection.isEmpty ? input.editing.characterSpan(extending: selection.location, forward: false) : selection
        }
        guard let target, !target.isEmpty, !typed || mayChange(target, to: "") else { return }
        startSecureText()
        if let change = input.editing.deleteBackward() { apply(change) }
    }

    // MARK: Editing actions

    /// The state the standard editing actions are judged by.
    @nonobjc final var editState: TextEditState {
        TextEditState(selection: input.editing.selection, length: input.editing.length, editable: isEnabled, active: field.editing,
                      secure: input.traits.secure, pasteboardHasText: UIPasteboard.general.hasStrings)
    }

    /// QUIRK: a field that is not being edited offers only copy, and that only with a selection and when the text is
    /// not secure; observed on Mac Catalyst 27.0, pinned by TextInputTests. The standard actions follow the
    /// selection; anything else goes to UIResponder.
    @objc(canPerformAction:withSender:) public override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if let edit = TextEditAction(selectorName: NSStringFromSelector(action)) { return editState.allows(edit) }
        return super.canPerformAction(action, withSender: sender)
    }

    /// Puts the selected text on the general pasteboard.
    @objc(copy:) public override func copy(_ sender: Any?) {
        guard editState.allows(.copy) else { return }
        UIPasteboard.general.string = input.editing.text(in: input.editing.selection)
    }

    /// Copies the selection, then deletes it.
    @objc(cut:) public override func cut(_ sender: Any?) {
        guard editState.allows(.cut) else { return }
        UIPasteboard.general.string = input.editing.text(in: input.editing.selection)
        replaceSelection(with: "")
    }

    /// Puts the pasteboard's text, on one line, in place of the selection.
    @objc(paste:) public override func paste(_ sender: Any?) {
        guard editState.allows(.paste), let text = UIPasteboard.general.string else { return }
        replaceSelection(with: singleLinePaste(text))
    }

    /// Deletes the selection.
    @objc(delete:) public override func delete(_ sender: Any?) {
        guard editState.allows(.delete) else { return }
        replaceSelection(with: "")
    }

    /// Selects the word at the insertion point, while the field is edited.
    @objc(select:) public override func select(_ sender: Any?) {
        guard field.editing, let span = TextBoundaries(units: input.editing.units).selectionSpan(at: input.editing.selection.location) else { return }
        selectSpan(span)
    }

    /// Selects the whole text, while the field is edited.
    /// QUIRK: a field that is not being edited keeps its selection; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        guard field.editing else { return }
        selectSpan(TextSpan(location: 0, length: input.editing.length))
    }

    /// Replaces the selection, asking the delegate first.
    @nonobjc final func replaceSelection(with text: String) {
        let target = input.editing.selection
        guard mayChange(target, to: text) else { return }
        apply(input.editing.replace(target, with: text))
    }

    /// Selects a span and tells the delegate.
    @nonobjc final func selectSpan(_ span: TextSpan) {
        input.editing.select(span)
        extras.pointing?.changed()
        field.delegate?.textFieldDidChangeSelection?(self)
        setNeedsDisplay()
    }

    // MARK: UITextInput

    /// The text of a range.
    @objc(textInRange:) func text(in range: UITextRange) -> String? {
        input.span(range).map { input.editing.text(in: $0) }
    }

    /// Replaces the text of a range; the insertion point goes after the new text.
    @objc(replaceRange:withText:) func replace(_ range: UITextRange, withText text: String) {
        guard let span = input.span(range) else { return }
        apply(input.editing.replaceRange(span, with: Self.withoutAttachments(Self.onOneLine(text))), as: .replacing)
    }

    /// The selection; setting it tells the delegate.
    @objc var selectedTextRange: UITextRange? {
        get { TextSpanRange(input.editing.selection) }
        set {
            guard let newValue, let span = input.span(newValue) else { return }
            selectSpan(span)
        }
    }

    /// The marked text's range, or nil when nothing is marked.
    @objc var markedTextRange: UITextRange? { input.editing.marked.map(TextSpanRange.init) }

    /// The attributes marked text is drawn with.
    @objc var markedTextStyle: [NSAttributedString.Key: Any]? {
        get { input.markedTextStyle }
        set { input.markedTextStyle = newValue }
    }

    /// Puts marked text in place of the marked text or the selection.
    @objc(setMarkedText:selectedRange:) func setMarkedText(_ markedText: String?, selectedRange: NSRange) {
        let span = TextSpan(location: selectedRange.location, length: selectedRange.length)
        startSecureText()
        apply(input.editing.setMarkedText(Self.withoutAttachments(Self.onOneLine(markedText ?? "")), selectedRange: span))
    }

    /// Keeps the marked text as ordinary text.
    /// QUIRK: the delegate hears of the selection twice and the targets of a change, though the text is the same; observed on Mac
    /// Catalyst 27.0, pinned by runInsertedTextTests.
    @objc func unmarkText() {
        guard input.editing.marked != nil else { return }
        input.editing.unmarkText()
        setNeedsDisplay()
        field.delegate?.textFieldDidChangeSelection?(self)
        toldOfChange()
    }

    /// The start of the text.
    @objc var beginningOfDocument: UITextPosition { TextOffsetPosition(0) }

    /// The end of the text.
    @objc var endOfDocument: UITextPosition { TextOffsetPosition(input.editing.length) }

    /// The range between two positions.
    @objc(textRangeFromPosition:toPosition:) func textRange(from fromPosition: UITextPosition, to toPosition: UITextPosition) -> UITextRange? {
        input.range(from: fromPosition, to: toPosition)
    }

    /// The position a number of UTF-16 units away.
    @objc(positionFromPosition:offset:) func position(from position: UITextPosition, offset: Int) -> UITextPosition? {
        input.position(position, offsetBy: offset)
    }

    /// The position a number of units away in a direction.
    @objc(positionFromPosition:inDirection:offset:) func position(from position: UITextPosition, in direction: UITextLayoutDirection, offset: Int) -> UITextPosition? {
        input.position(position, in: direction, offset: offset)
    }

    /// The order of two positions.
    @objc(comparePosition:toPosition:) func compare(_ position: UITextPosition, to other: UITextPosition) -> ComparisonResult {
        input.compare(position, other)
    }

    /// The number of UTF-16 units between two positions.
    @objc(offsetFromPosition:toPosition:) func offset(from: UITextPosition, to toPosition: UITextPosition) -> Int {
        (input.offset(toPosition) ?? 0) - (input.offset(from) ?? 0)
    }

    /// The object told before and after the text or selection changes, not retained.
    @objc weak var inputDelegate: (any UITextInputDelegate)? {
        get { input.inputDelegate }
        set { input.inputDelegate = newValue }
    }

    /// A string tokenizer over the field's text.
    @objc var tokenizer: any UITextInputTokenizer { input.tokenizer(for: self) }

    /// The end of a range in a direction.
    @objc(positionWithinRange:farthestInDirection:) func position(within range: UITextRange, farthestIn direction: UITextLayoutDirection) -> UITextPosition? {
        input.farthest(in: range, direction: direction)
    }

    /// The character next to a position in a direction.
    @objc(characterRangeByExtendingPosition:inDirection:) func characterRange(byExtending position: UITextPosition, in direction: UITextLayoutDirection) -> UITextRange? {
        input.characterRange(extending: position, direction: direction)
    }

    /// Text runs left to right.
    @objc(baseWritingDirectionForPosition:inDirection:) func baseWritingDirection(for position: UITextPosition, in direction: UITextStorageDirection) -> NSWritingDirection {
        .leftToRight
    }

    /// The writing direction is not kept; text runs left to right.
    @objc(setBaseWritingDirection:forRange:) func setBaseWritingDirection(_ writingDirection: NSWritingDirection, for range: UITextRange) {}

    /// A span's parts on each line, from left to right: several where characters next to each other in the text are apart
    /// on it. A line it goes on after reaches to the end of the field.
    /// QUIRK: the edges are on whole pixels, and the first line's part starts a point higher than the line and the last
    /// one's ends half a point lower. Observed with `selectionRects(for:)` on Mac Catalyst 27.0, pinned by TextFieldLineTests.
    @nonobjc final func rects(of span: TextSpan) -> [CGRect] {
        let lines = lineGeometry().filter { $0.range.upperBound >= span.location && $0.range.lowerBound < max(span.end, span.location + 1) }
        let edge = (field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds)).maxX
        let scale = pixelScale
        func onPixels(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        return lines.enumerated().flatMap { number, line -> [CGRect] in
            guard !span.isEmpty else { return [CGRect(x: line.x(at: span.location), y: line.origin.y, width: 0, height: line.height)] }
            var parts = line.parts(from: span.location, to: min(span.end, line.range.upperBound))
            if span.end > line.range.upperBound {
                let start = parts.last?.right ?? line.x(at: span.location)
                parts = TextFragment.joined(parts + [(start, max(edge, start))])
            }
            let top = onPixels(line.origin.y) - (number == 0 ? 1 : 0), bottom = onPixels(line.origin.y + line.height) + (number == lines.count - 1 ? 0.5 : 0)
            return parts.map { CGRect(x: onPixels($0.left), y: top, width: onPixels($0.right) - onPixels($0.left), height: bottom - top) }
        }
    }

    /// The rectangle of a range on the first of the field's lines it is on.
    @objc(firstRectForRange:) func firstRect(for range: UITextRange) -> CGRect {
        guard let span = input.span(range) else { return .null }
        return rects(of: span).first ?? .null
    }

    /// A bar a point wide at a position, a little higher than the line of drawn text (`CaretGeometry`).
    /// QUIRK: the bar starts where a line of the font's line height would, and is as high as the drawn line needs: 15.5
    /// from 23 down for Helvetica at 12 points in a field 60 high, whose line height is 12 and whose drawn line is 14.
    /// Without text it is 21.5 high whatever the font. Observed with `caretRect(for:)` for 133 fonts and sizes on Mac
    /// Catalyst 27.0, pinned by TextLayoutMetricsTests.
    @objc(caretRectForPosition:) func caretRect(for position: UITextPosition) -> CGRect {
        let offset = input.offset(position) ?? 0
        guard let line = line(at: offset) else { return .null }
        let height = field.content.length > 0 ? tallestLine(of: field.content).height : TextFieldLayout.emptyHeight - 1.5
        return CaretGeometry.rect(x: Double(line.x(at: offset)), lineTop: Double(line.origin.y), lineHeight: height, scale: pixelScale)
    }

    /// The rectangles of a range, one for each line.
    @objc(selectionRectsForRange:) func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        guard let span = input.span(range) else { return [] }
        let rects = rects(of: span)
        return rects.enumerated().map { TextSelectionBox($1, holdsStart: $0 == 0, holdsEnd: $0 == rects.count - 1) }
    }

    /// The edge between characters nearest a point.
    /// QUIRK: in a field with several lines this is one on the first line at any height; observed on Mac Catalyst 27.0,
    /// pinned by TextFieldLineTests.
    @objc(closestPositionToPoint:) func closestPosition(to point: CGPoint) -> UITextPosition? {
        TextOffsetPosition(min(lineGeometry().first?.offset(at: point.x) ?? 0, input.editing.length))
    }

    /// The edge nearest a point, kept within a range.
    @objc(closestPositionToPoint:withinRange:) func closestPosition(to point: CGPoint, within range: UITextRange) -> UITextPosition? {
        guard let span = input.span(range), let at = (closestPosition(to: point) as? TextOffsetPosition)?.offset else { return nil }
        return TextOffsetPosition(min(max(at, span.location), span.end))
    }

    /// The character at a point.
    @objc(characterRangeAtPoint:) func characterRange(at point: CGPoint) -> UITextRange? {
        guard let position = closestPosition(to: point) else { return nil }
        return input.characterRange(extending: position, direction: .right)
    }

    // MARK: UITextInputTraits

    /// How typed words are capitalized.
    @objc private var autocapitalizationType: UITextAutocapitalizationType {
        get { input.traits.autocapitalization }
        set { input.traits.autocapitalization = newValue }
    }

    /// Whether typed words are corrected.
    @objc private var autocorrectionType: UITextAutocorrectionType {
        get { input.traits.autocorrection }
        set { input.traits.autocorrection = newValue }
    }

    /// Whether spelling is checked.
    @objc private var spellCheckingType: UITextSpellCheckingType {
        get { input.traits.spellChecking }
        set { input.traits.spellChecking = newValue }
    }

    /// Whether quotes are turned into typographic ones.
    @objc private var smartQuotesType: UITextSmartQuotesType {
        get { input.traits.smartQuotes }
        set { input.traits.smartQuotes = newValue }
    }

    /// Whether double hyphens are turned into dashes.
    @objc private var smartDashesType: UITextSmartDashesType {
        get { input.traits.smartDashes }
        set { input.traits.smartDashes = newValue }
    }

    /// Whether spaces are added and removed around pasted words.
    @objc private var smartInsertDeleteType: UITextSmartInsertDeleteType {
        get { input.traits.smartInsertDelete }
        set { input.traits.smartInsertDelete = newValue }
    }

    /// The keyboard offered.
    @objc private var keyboardType: UIKeyboardType {
        get { input.traits.keyboard }
        set { input.traits.keyboard = newValue }
    }

    /// The keyboard's look.
    @objc private var keyboardAppearance: UIKeyboardAppearance {
        get { input.traits.appearance }
        set { input.traits.appearance = newValue }
    }

    /// The Return key's title.
    @objc private var returnKeyType: UIReturnKeyType {
        get { input.traits.returnKey }
        set { input.traits.returnKey = newValue }
    }

    /// Whether the Return key is off while there is no text.
    @objc private var enablesReturnKeyAutomatically: Bool {
        get { input.traits.enablesReturnKeyAutomatically }
        set { input.traits.enablesReturnKeyAutomatically = newValue }
    }

    /// Whether the text is hidden as it is typed.
    @objc(isSecureTextEntry) private func secureTextEntryGetter() -> Bool { input.traits.secure }
    @objc(setSecureTextEntry:) private func setSecureTextEntry(_ secure: Bool) {
        input.traits.setSecure(secure)
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// The kind of content expected.
    @objc private var textContentType: UITextContentType? {
        get { input.traits.contentType }
        set { input.traits.contentType = newValue }
    }
}

extension UITextField {
    /// The font and color a plain text takes.
    @nonobjc final func plainAttributes() -> [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [.font: field.shrunkFont ?? field.font]
        if let color = field.textColor { attributes[.foregroundColor] = color }
        return attributes
    }

    /// The paragraph style of the default attributes.
    @nonobjc final func paragraphStyle() -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = field.alignment
        style.lineBreakMode = .byTruncatingTail
        style.allowsDefaultTighteningForTruncation = true
        return style
    }

    /// The attributes the placeholder takes where it has none.
    @nonobjc final func placeholderAttributes() -> [NSAttributedString.Key: Any] {
        [.foregroundColor: UIColor(white: 0, alpha: 0.3), .paragraphStyle: paragraphStyle(), .font: givenAttribute(.font) ?? field.font]
    }

    /// Sets an attribute over the whole text.
    @nonobjc final func applyToAll(_ key: NSAttributedString.Key, _ value: Any?) {
        let all = NSRange(location: 0, length: field.content.length)
        if let value { field.content.addAttribute(key, value: value, range: all) } else { field.content.removeAttribute(key, range: all) }
        if let unshrunk = field.unshrunk {
            let kept = NSMutableAttributedString(attributedString: unshrunk)
            if let value { kept.addAttribute(key, value: value, range: all) } else { kept.removeAttribute(key, range: all) }
            field.unshrunk = kept
        }
        setNeedsDisplay()
    }

    /// Puts in new content; the editing model keeps its selection's place, cut to the new text.
    /// QUIRK: in a field being edited the insertion point goes to the end, but not when `text` is set to the text there is;
    /// observed on Mac Catalyst 27.0, pinned by TextPointingTests and runTextUndoTests.
    /// - Parameter plain: whether it was set without attributes: then a text with the same letters is no other one to undo.
    /// QUIRK: the delegate hears of the selection where that moves it, which only setting the text of an edited field does; observed on
    /// Mac Catalyst 27.0, pinned by runInsertedTextTests.
    @nonobjc final func replaceContent(_ content: NSAttributedString, plain: Bool = false, telling: Bool = true) {
        let isSame = plain && content.string == field.content.string, moves = field.editing && !isSame
        let before = input.editing.selection, selection = moves ? TextSpan(location: content.length, length: 0) : before
        if !isSame { extras.undo?.textWasSet() }
        extras.placeholders = []
        field.content = NSMutableAttributedString(attributedString: content)
        field.unshrunk = nil
        input.editing.setText(content.string)
        input.editing.select(selection)
        invalidateIntrinsicContentSize()
        setNeedsLayout()
        setNeedsDisplay()
        if telling, moves, selection != before { field.delegate?.textFieldDidChangeSelection?(self) }
    }

    /// The text without object replacement characters, the ones attachments stand on.
    /// QUIRK: a field keeps none of them, whether the text is set, typed, put in a range or marked, and loses their
    /// attachments with them; the placeholder keeps them, and so does a text view. Observed by reading the text back
    /// through the public API on Mac Catalyst 27.0, pinned by runReplacementCharacterTests.
    @nonobjc static func withoutAttachments(_ text: NSAttributedString) -> NSAttributedString {
        guard text.string.unicodeScalars.contains("\u{FFFC}") else { return text }
        let result = NSMutableAttributedString(attributedString: text)
        result.mutableString.replaceOccurrences(of: "\u{FFFC}", with: "", options: [.literal], range: NSRange(location: 0, length: result.length))
        return result
    }

    /// Plain text with a space for each line break, as `onOneLine(_:)` has.
    @nonobjc static func onOneLine(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { $0 == "\n" || $0 == "\r" }) else { return text }
        return ["\r\n", "\n", "\r"].reduce(text) { $0.replacingOccurrences(of: $1, with: " ", options: .literal) }
    }

    /// Plain text without object replacement characters, as `withoutAttachments(_:)` does.
    @nonobjc static func withoutAttachments(_ text: String) -> String {
        text.unicodeScalars.contains("\u{FFFC}") ? text.replacingOccurrences(of: "\u{FFFC}", with: "", options: .literal) : text
    }

    /// The text with a space for each line break in it, and no object replacement characters.
    /// QUIRK: a field keeps no line feed or carriage return: each becomes a space when text is set, a carriage return with its line feed one space, so `abc\ndef` reads back as `abc def` and is drawn on one line. The line and paragraph separators U+2028 and U+2029 stay. Observed through the public API and by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
    @nonobjc final func onOneLine(_ given: NSAttributedString) -> NSAttributedString {
        let text = Self.withoutAttachments(given)
        guard text.string.unicodeScalars.contains(where: { $0 == "\n" || $0 == "\r" }) else { return text }
        let result = NSMutableAttributedString(attributedString: text)
        for lineBreak in ["\r\n", "\n", "\r"] {
            result.mutableString.replaceOccurrences(of: lineBreak, with: " ", options: [.literal], range: NSRange(location: 0, length: result.length))
        }
        return result
    }

    /// Fits the text's font to the text rectangle where the field asks for it: shrinks it, lets it grow again, and
    /// gives the text back its own fonts once it is at the field's font's size.
    /// QUIRK: a field that adjusts its font size sets its whole text in its font at another size when it is laid out, and its font and attributed text report that size. It goes on from the size it is at: a line too wide with 13 points beside it goes down by whole points to the first size that fits, or to the minimum; a line narrower than that under a shrunk font grows by whole points while it fits, up to the given font's size, where the text gets the fonts it carried back, and comes out no smaller than the minimum (`LineTruncation.refittedFontSize`). So eighteen letters of Menlo 14 with a minimum of 7, at 8 points in a field 100 wide, stay at 8 with the minimum raised to 10 in a field 100 or 90 wide or with a nineteenth letter, become 10 in a field 101 wide and 20 with a minimum of 20, and stay at 8 with a minimum of zero in a field 20 wide. The width of text given without attributes is taken up to a whole point first, and a secure field measures the discs it draws, not the letters: the same eighteen letters are at 7 points in 100. A field that stops adjusting keeps the shrunk font as its own, for text set later too, until it is given a font or adjusts again. Observed through the public API on Mac Catalyst 27.0 in Menlo, Helvetica, Times New Roman and the system font, pinned by TextFieldTruncationTests and LineTruncationTests.
    @nonobjc final func fitFont() {
        guard field.adjustsFontSize else { return }
        let base = field.font
        let before = font
        defer { if font != before { invalidateIntrinsicContentSize() } }
        let source: NSAttributedString
        if let unshrunk = field.unshrunk {
            source = unshrunk
        } else if let shrunk = field.shrunkFont {
            // Text set since the font was shrunk carries the shrunk font where it brought none of its own.
            let given = NSMutableAttributedString(attributedString: field.content)
            given.enumerateAttribute(.font, in: NSRange(location: 0, length: given.length), options: []) { value, range, _ in
                if (value as? UIFont) == shrunk { given.addAttribute(.font, value: base, range: range) }
            }
            source = given
        } else {
            source = NSAttributedString(attributedString: field.content)
        }
        func restore() {
            guard field.unshrunk != nil || field.shrunkFont != nil else { return }
            field.content = NSMutableAttributedString(attributedString: source)
            field.unshrunk = nil
            field.shrunkFont = nil
        }
        guard source.length > 0 else { return restore() }
        let room = Double(textRect(forBounds: bounds).width)
        let plain = !field.givenAttributed
        let secure = input.traits.secure
        func measured(_ text: NSAttributedString) -> Double { secure ? Double(SingleLineText(discs(for: text)).width) : widestLine(of: text) }
        func sized(_ size: Double) -> NSAttributedString {
            let copy = NSMutableAttributedString(attributedString: source)
            copy.addAttribute(.font, value: base.withSize(CGFloat(size)), range: NSRange(location: 0, length: copy.length))
            return copy
        }
        func fits(_ width: Double) -> Bool {
            (plain ? (width - LineTruncation.shrinkSlack).rounded(.up) : width) + LineTruncation.shrinkMargin <= room + LineTruncation.shrinkSlack
        }
        let given = Double(base.pointSize)
        let current = Double((field.shrunkFont ?? base).pointSize)
        let isShrunk = field.shrunkFont != nil
        // The text keeps the fonts it carries while it fits in them, and has them back at the given size.
        let keepsFonts = fits(measured(source))
        if !isShrunk, keepsFonts { return }
        let size = LineTruncation.refittedFontSize(current: current, given: given, minimum: Double(field.minimumFontSize), room: room, wholePoints: plain) {
            measured(sized($0))
        }
        if size == given, keepsFonts { return restore() }
        if size == current {
            // Nothing to change, unless the text carries other fonts than the field's and fits in that one.
            guard !isShrunk, fits(measured(sized(size))) else { return }
        }
        field.unshrunk = source
        field.shrunkFont = base.withSize(CGFloat(size))
        field.content = NSMutableAttributedString(attributedString: sized(size))
    }

    /// The discs drawn in place of secure text.
    /// QUIRK: a secure field draws a disc for each UTF-16 unit of its text, the two halves of an emoji and a combining mark included, running left to right whatever the text. Each disc keeps the attributes of the character it hides, its color and kerning among them, and is the system font's U+2981 at the size of that character's font, whatever that font is (where the line of discs lies from top to bottom does follow the font: see `drawLine`): after text in Menlo, Helvetica, Times New Roman or Courier the discs are 8.94 points apart at 14 points and 17.31 at 28 (`LineTruncation.secureDiscPitch`), so three red letters at 14 points before three blue ones at 28 give small red discs and large blue ones. In place of text in the system font itself stand that font's own U+F79A, in its weight: 7.24 points across at 17 where U+2981 is 4.7, and 8.35 in bold. Observed by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests and LineTruncationTests.
    @nonobjc final func discs(for text: NSAttributedString) -> NSAttributedString {
        let result = NSMutableAttributedString()
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length), options: []) { attributes, range, _ in
            var attributes = attributes
            let hidden = attributes[.font] as? UIFont ?? field.font, size = hidden.pointSize
            let kern = (attributes[.kern] as? NSNumber)?.doubleValue ?? 0
            let plain = UIFont.systemFont(ofSize: size)
            var disc = "\u{2981}", unit: unichar = 0xF79A, glyph: CGGlyph = 0
            if hidden.fontName.hasPrefix("."), CTFontGetGlyphsForCharacters(coreTextFont(hidden), &unit, &glyph, 1) { disc = "\u{F79A}" }
            attributes[.font] = disc == "\u{2981}" ? plain : hidden
            attributes[.kern] = nil
            // The recorded distance is kept whatever width the font here gives the disc.
            let natural = SingleLineText(NSAttributedString(string: disc, attributes: attributes)).width
            // Bold discs are as much further apart as they are wider.
            let regular = disc == "\u{2981}" ? natural : SingleLineText(NSAttributedString(string: disc, attributes: [.font: plain])).width
            attributes[.kern] = NSNumber(value: kern + LineTruncation.secureDiscPitch(fontSize: Double(size)) - Double(regular))
            result.append(NSAttributedString(string: String(repeating: disc, count: range.length), attributes: attributes))
        }
        return result
    }

    /// Whether the delegate lets a span be replaced; it is asked only while the field is edited.
    @nonobjc final func mayChange(_ span: TextSpan, to text: String) -> Bool {
        guard field.editing else { return true }
        let range = NSRange(location: span.location, length: span.length)
        return field.delegate?.textField?(self, shouldChangeCharactersIn: range, replacementString: text) ?? true
            && field.owner?.fieldShouldChange(range, to: text) ?? true
    }

    /// Applies a change of the editing model to the attributed text, then tells whoever listens.
    @nonobjc final func apply(_ change: TextChange, attributed: NSAttributedString? = nil, as kind: TextUndo.Step.Kind = .typing,
                              placeholder: TextPlaceholderChange? = nil) {
        let text = attributed ?? NSAttributedString(string: change.inserted, attributes: typingAttributes ?? plainAttributes())
        textUndo.record(change, of: undoContent(of: change.replaced), insertedLength: text.length, as: kind, placeholder: placeholder)
        put(text, in: change.replaced)
        if case .putting(let placeholder) = placeholder { extras.placeholders.append(FieldPlaceholder(placeholder: placeholder, location: change.replaced.location)) }
        toldOfChange(selectionMoved: change.movesSelection)
    }

    /// The part of a span that is in the field's text, and what stands there in the fonts it was given.
    @nonobjc final func undoContent(of span: TextSpan) -> (span: TextSpan, text: NSAttributedString) {
        let text = field.unshrunk ?? field.content
        let start = min(max(span.location, 0), text.length), end = min(max(span.end, start), text.length)
        return (TextSpan(from: start, to: end), text.attributedSubstring(from: NSRange(location: start, length: end - start)))
    }

    /// Puts text in place of a span of the field's, which has the fonts it was given back.
    @nonobjc private func put(_ text: NSAttributedString, in span: TextSpan) {
        if let unshrunk = field.unshrunk {
            field.content = NSMutableAttributedString(attributedString: unshrunk)
            field.unshrunk = nil
            field.shrunkFont = nil
        }
        field.content.replaceCharacters(in: NSRange(location: span.location, length: span.length), with: text)
        extras.placeholders = extras.placeholders.compactMap { $0.after(replacing: span, with: text.length) }
        invalidateIntrinsicContentSize()
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// Tells the delegate of a selection that moved, then the targets, the observers, the selection views and the search bar
    /// that the text changed.
    /// QUIRK: in this order, and also while the field is not edited; observed on Mac Catalyst 27.0, pinned by runInsertedTextTests.
    @nonobjc private func toldOfChange(selectionMoved: Bool = true) {
        if selectionMoved { field.delegate?.textFieldDidChangeSelection?(self) }
        sendActions(for: .editingChanged)
        NotificationCenter.default.post(name: UITextField.textDidChangeNotification, object: self)
        extras.pointing?.changed()
        field.owner?.fieldDidChange()
    }

    /// Makes a change that takes another back, and tells of it.
    @nonobjc final func remake(_ span: TextSpan, with text: NSAttributedString, selecting selection: TextSpan) {
        input.editing.unmarkText()
        put(text, in: input.editing.replace(span, with: text.string).replaced)
        input.editing.select(selection)
        toldOfChange()
    }

    /// What takes the field's changes back, made the first time it is needed.
    @nonobjc final var textUndo: TextUndo {
        if let made = extras.undo { return made }
        let made = TextUndo(self)
        extras.undo = made
        return made
    }

    /// All of a secure text, while the next change is to take its place.
    /// QUIRK: the first thing typed or deleted after a secure field begins editing takes the place of its whole text,
    /// wherever the insertion point is; a range that is replaced does not. Observed on Mac Catalyst 27.0, pinned by
    /// runSecureEntryTraitTests.
    @nonobjc final var secureSpanToClear: TextSpan? {
        field.clearsSecureText && input.traits.secure ? TextSpan(location: 0, length: input.editing.length) : nil
    }

    /// Selects the secure text that the next change replaces, once.
    @nonobjc final func startSecureText() {
        if let all = secureSpanToClear {
            input.editing.unmarkText()
            input.editing.select(all)
        }
        field.clearsSecureText = false
    }

    /// The field's gestures, edit menu and selection views.
    @nonobjc final var textPointing: TextPointing {
        if let made = extras.pointing { return made }
        let made = TextPointing(input: self, host: self)
        made.takesHold = { [weak self] in self?.textDragging.isOnDraggableText($0) ?? false }
        made.startsDrag = { [weak self] in self?.textDragging.isOnDraggableText($0) ?? false }
        made.menuForRanges = { [weak self] ranges, suggested in
            guard let self, let delegate = self.field.delegate else { return nil }
            if #available(iOS 26.0, macCatalyst 26.0, *),
               let menu = delegate.textField?(self, editMenuForCharactersInRanges: ranges.map { NSValue(range: $0) }, suggestedActions: suggested) { return menu }
            return ranges.first.flatMap { delegate.textField?(self, editMenuForCharactersIn: $0, suggestedActions: suggested) ?? nil }
        }
        made.menuWillShow = { [weak self] animator in
            guard let self else { return }
            self.field.delegate?.textField?(self, willPresentEditMenuWith: animator)
        }
        made.menuWillHide = { [weak self] animator in
            guard let self else { return }
            self.field.delegate?.textField?(self, willDismissEditMenuWith: animator)
        }
        extras.pointing = made
        return made
    }

    /// Puts the clear button in its place while it shows, and takes it away otherwise.
    @nonobjc final func layoutClearButton() {
        guard showsClearButton else {
            field.clearButton?.removeFromSuperview()
            field.clearButton = nil
            return
        }
        let button = field.clearButton ?? FieldClearButton(frame: .zero)
        if field.clearButton == nil {
            field.clearButton = button
            button.pressed = { [weak self] in self?.clearByButton() }
        }
        if button.image !== field.clearImage { button.image = field.clearImage }
        if button.superview !== self { addSubview(button) }
        button.frame = clearButtonRect(forBounds: bounds)
    }

    /// The clear button was pressed: the field empties if its delegate lets it, and begins editing.
    /// QUIRK: the targets of the editing-changed event and the observers of the change hear of it even in a field that is
    /// not being edited, which then begins editing; the delegate is not asked about the characters. Observed with mouse
    /// clicks on Mac Catalyst 27.0, pinned by TextPointingTests.
    @nonobjc final func clearByButton() {
        guard field.delegate?.textFieldShouldClear?(self) ?? true else { return }
        input.editing.unmarkText()
        replaceContent(NSAttributedString(), telling: false)
        sendActions(for: .editingChanged)
        NotificationCenter.default.post(name: UITextField.textDidChangeNotification, object: self)
        extras.pointing?.changed()
        field.owner?.fieldDidChange()
        field.delegate?.textFieldDidChangeSelection?(self)
        if !field.editing { _ = becomeFirstResponder() }
    }

    /// Whether the clear button shows: when its mode says so and there is text.
    @nonobjc final var showsClearButton: Bool {
        field.content.length > 0 && TextFieldValues.shows(field.clearButtonMode, editing: field.editing)
    }

    @nonobjc final var showsLeftView: Bool { field.leftView != nil && TextFieldValues.shows(field.leftViewMode, editing: field.editing) }
    @nonobjc final var showsRightView: Bool { field.rightView != nil && TextFieldValues.shows(field.rightViewMode, editing: field.editing) }

    /// Where a line of a width starts across for the alignment. A natural alignment follows the way the line's
    /// paragraph runs: one that starts with a Hebrew or an Arabic letter is set against the right edge.
    @nonobjc final func alignedX(width: CGFloat, in rect: CGRect, rightToLeft: Bool) -> CGFloat {
        switch textAlignment {
        case .center: return rect.minX + (rect.width - width) / 2
        case .right: return rect.maxX - width
        case .natural where rightToLeft: return rect.maxX - width
        default: return rect.minX
        }
    }

    /// One line of the field: the part of the text on it, where it starts and how tall it is.
    struct Line {
        var range: Range<Int>
        var line: SingleLineText
        var origin: CGPoint
        var height: CGFloat
        /// How far after a secure field's last disc its end is, which the line itself leaves out.
        var after: CGFloat = 0

        func x(at offset: Int) -> CGFloat {
            origin.x + line.x(at: min(max(offset, range.lowerBound), range.upperBound) - range.lowerBound) + (offset >= range.upperBound ? after : 0)
        }
        /// The parts of the line that characters of the text cover, from left to right.
        func parts(from start: Int, to end: Int) -> [(left: CGFloat, right: CGFloat)] {
            guard start < end else { return [] }
            let first = max(start, range.lowerBound) - range.lowerBound, last = end - range.lowerBound
            guard first < last else { return [] }
            guard let places = TextFragment.characterEnds(of: line.line, rightToLeft: false) else { return [(x(at: start), x(at: end))] }
            return TextFragment.joined((first..<last).compactMap { places[$0] }.map { (origin.x + $0.left, origin.x + $0.right) })
        }

        func offset(at x: CGFloat) -> Int { min(range.lowerBound + line.offset(at: x - origin.x), range.upperBound) }
    }

    /// The field's lines. The first is centered in the field, as the only one is, and the others go down from it.
    @nonobjc final func lineGeometry() -> [Line] {
        let rect = field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds)
        // The insertion point and the edges a touch finds lie between the discs of a secure field.
        let secure = input.traits.secure
        let text = secure ? discs(for: field.content) : makingTokenRoom(in: field.content)
        let ranges = secure ? [0..<text.length] : TextFieldLayout.lines(of: Array(text.string.utf16))
        var top = rect.midY - field.font.lineHeight / 2
        return ranges.map { range in
            let part = text.attributedSubstring(from: NSRange(location: range.lowerBound, length: range.count)), line = SingleLineText(part)
            // A secure field's discs run left to right, and are set where the text they hide would be.
            let rightToLeft = ParagraphDirection.isRightToLeft((secure ? field.content.string : part.string).unicodeScalars)
            let advance = lineAdvance(of: part)
            defer { top += advance }
            return Line(range: range, line: line, origin: CGPoint(x: alignedX(width: line.width, in: rect, rightToLeft: rightToLeft), y: top), height: advance,
                        after: secure && part.length > 0 ? (part.attribute(.kern, at: part.length - 1, effectiveRange: nil) as? CGFloat ?? 0) : 0)
        }
    }

    /// The line an offset is on; between two lines, the first one's end.
    @nonobjc final func line(at offset: Int) -> Line? {
        let lines = lineGeometry()
        return lines.first { offset <= $0.range.upperBound } ?? lines.last
    }

    /// How far a line of a field with several is from the next.
    @nonobjc final func lineAdvance(of line: NSAttributedString) -> CGFloat {
        CGFloat(line.length > 0 ? tallestLine(of: line).height : (field.shrunkFont ?? field.font).drawnLine.height)
    }

    /// Draws attributed text on one line, centered from top to bottom on a rectangle. A line wider than the rectangle
    /// is cut or broken as its paragraph style says where `truncates` asks for it: the text of a field that is not
    /// being edited, and a placeholder.
    /// Where `dirty` is given, nothing is drawn unless that rectangle touches the line's place, taken with its top at
    /// the rectangle's (see `drawText(in:)`).
    /// A `lineHeight` centers the line as one of that height, with its top moved down to a whole pixel of the screen.
    /// A secure field hides the text behind discs where `hides` says so: its own text, and not its placeholder.
    /// QUIRK: the placeholder of a secure field is drawn as that of any field, in its letters and on the placeholder's
    /// line: `Hx` in the 9-point system font has its ink on rows 27...33 of a field 60 points high, where discs would
    /// lie on rows 30...32; observed by drawing `drawPlaceholder(in:)` into a bitmap for 123 fonts and sizes on Mac
    /// Catalyst 27.0, pinned by FontMetricsTests.
    @nonobjc final func drawLine(_ text: NSAttributedString, in rect: CGRect, truncates: Bool, only dirty: CGRect? = nil, lineHeight: CGFloat? = nil,
                                 hides: Bool = true) {
        if let dirty, dirty.isEmpty { return }
        let secure = hides && input.traits.secure
        let shown = secure ? discs(for: text) : makingTokenRoom(in: text)
        // QUIRK: the line is centered as one of the height of its first character's font, whatever the field's font
        // and the fonts after it, and its baseline lies below that place's top by the ascent of the whole line: 28-point
        // letters after a 14-point one sit 8.5 points lower than 28-point letters alone. Observed by drawing fields
        // into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
        var height = (shown.length > 0 ? shown.attribute(.font, at: 0, effectiveRange: nil) as? UIFont : nil)?.lineHeight ?? field.font.lineHeight
        var top = rect.midY - height / 2
        if let lineHeight, !secure {
            let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
            height = lineHeight
            top = ((rect.midY - lineHeight / 2) * scale).rounded(.up) / scale
        }
        if secure {
            // QUIRK: the discs are placed by the font of the first character they hide, not by the font they are
            // drawn in: the line is centered as one as high as that font's ascent and descent, each taken to a
            // whole point, its top is moved down to a whole pixel of the context, and the discs' baseline lies
            // below it by their own ascent. In a field 60 points high drawn at one pixel to a point, 14-point
            // discs are on rows 29...33 after Menlo, 30...34 after Helvetica or Times New Roman and 14...18 after
            // Zapfino; 28-point ones on 28...36 after Menlo, 30...38 after Helvetica and 29...37 after Times New
            // Roman. Observed by drawing fields into bitmaps of one and two pixels to a point on Mac Catalyst 27.0,
            // pinned by TextFieldTruncationTests and LineTruncationTests.
            let hidden = (text.length > 0 ? text.attribute(.font, at: 0, effectiveRange: nil) as? UIFont : nil) ?? field.font
            let scale = GraphicsContexts.current.map { abs($0.ctm.d) } ?? 1
            height = CGFloat(LineTruncation.secureLineHeight(ascender: Double(hidden.ascender), descender: Double(hidden.descender)))
            top = CGFloat(LineTruncation.secureLineTop(middle: Double(rect.midY), height: Double(height), scale: Double(scale)))
        }
        // QUIRK: text with a line break the field keeps in it stands on several lines (`TextFieldLayout.lines(of:)`): the
        // first where the only one would, and each of the others the height of drawn text further down, cut and aligned
        // by itself. Observed by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldLineTests.
        let parts = secure ? [shown] : lines(of: shown)
        let first = top
        for part in parts {
            drawLinePart(part, in: rect.offsetBy(dx: 0, dy: top - first), top: top, height: height, truncates: truncates, only: dirty)
            if parts.count > 1 { top += lineAdvance(of: part) }
        }
    }

    /// Draws one of the lines at a height, cut to the rectangle's width where `truncates` asks for it.
    @nonobjc private final func drawLinePart(_ part: NSAttributedString, in rect: CGRect, top: CGFloat, height: CGFloat, truncates: Bool, only dirty: CGRect?) {
        var shown = part
        let rightToLeft = ParagraphDirection.isRightToLeft(shown.string.unicodeScalars)
        if truncates, shown.length > 0 {
            // QUIRK: the line's paragraph style says what happens to a line too wide for the text rectangle, and a
            // line without one is cut at its tail. A style that clips leaves the line whole, to run past the rectangle. One that wraps breaks the line, and the
            // lines that fit the rectangle's height are drawn down from where the one line would be, none of them
            // cut. Observed by drawing fields into a bitmap on Mac Catalyst 27.0, pinned by TextFieldTruncationTests.
            let style = shown.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle
            switch style?.lineBreakMode ?? .byTruncatingTail {
            case .byClipping:
                break
            case .byWordWrapping, .byCharWrapping:
                let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
                if Double(SingleLineText(shown).width) > LineTruncation.available(width: Double(rect.width), scale: Double(scale)) + LineTruncation.slack {
                    drawLaidOut(aligned(shown, rightToLeft: rightToLeft), in: CGRect(x: rect.minX, y: top, width: rect.width, height: rect.height), lines: 0)
                    return
                }
            case let mode:
                if let cut = cut(shown, mode: mode, width: rect.width) { shown = cut }
            }
        }
        let width = min(SingleLineText(shown).width, rect.width)
        let x = alignedX(width: width, in: rect, rightToLeft: rightToLeft)
        if let dirty, !dirty.intersects(CGRect(x: x, y: rect.minY, width: width, height: height)) { return }
        // The field's alignment has placed the line already, so it is drawn from a point: drawing in a
        // rectangle would align it again by the paragraph style the text carries.
        drawOneLine(shown, at: CGPoint(x: x, y: top))
        drawTokens(of: shown, at: CGPoint(x: x, y: top))
    }

    /// The text with the field's alignment in each of its paragraph styles, for lines that are set in a rectangle.
    @nonobjc final func aligned(_ text: NSAttributedString, rightToLeft: Bool) -> NSAttributedString {
        let result = NSMutableAttributedString(attributedString: text)
        let alignment: NSTextAlignment = textAlignment == .natural && rightToLeft ? .right : textAlignment
        text.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: text.length), options: []) { value, range, _ in
            guard let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle else { return }
            style.alignment = alignment
            result.addAttribute(.paragraphStyle, value: style, range: range)
        }
        return result
    }

    /// The characters of a line in the order they are read: where each starts in the text, how far along the line it
    /// ends when the widths before it are added up, whether it is white space, whether it runs right to left, and
    /// the font it is drawn in, which is another than the text's where that one lacks the character.
    /// A character is what a cut never splits: a letter with its marks, an emoji sequence.
    @nonobjc final func characters(of text: NSAttributedString, line: SingleLineText)
        -> (starts: [Int], ends: [Double], spaces: [Bool], rightToLeft: [Bool], fonts: [CTFont?]) {
        let string = text.string as NSString
        var starts: [Int] = [], spaces: [Bool] = []
        var owner = [Int](repeating: 0, count: string.length)
        var offset = 0
        while offset < string.length {
            let range = string.rangeOfComposedCharacterSequence(at: offset)
            for index in range.location..<range.location + range.length { owner[index] = starts.count }
            starts.append(range.location)
            spaces.append(Unicode.Scalar(string.character(at: range.location)).map(CharacterSet.whitespacesAndNewlines.contains) ?? false)
            offset = range.location + range.length
        }
        // The widths come from the glyphs, each counted for the character it was made from: the place of a
        // character across the line says nothing about its width where the line changes direction.
        var widths = [Double](repeating: 0, count: starts.count)
        var rightToLeft = [Bool](repeating: false, count: starts.count)
        var fonts = [CTFont?](repeating: nil, count: starts.count)
        for run in (CTLineGetGlyphRuns(line.line) as? [CTRun]) ?? [] {
            let count = CTRunGetGlyphCount(run)
            guard count > 0 else { continue }
            var indices = [CFIndex](repeating: 0, count: count)
            var advances = [CGSize](repeating: .zero, count: count)
            CTRunGetStringIndices(run, CFRange(location: 0, length: count), &indices)
            CTRunGetAdvances(run, CFRange(location: 0, length: count), &advances)
            let reversed = CTRunGetStatus(run).contains(.rightToLeft)
            let drawn = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName as String].map { $0 as! CTFont }
            for glyph in 0..<count where indices[glyph] >= 0 && indices[glyph] < owner.count {
                widths[owner[indices[glyph]]] += Double(advances[glyph].width)
                rightToLeft[owner[indices[glyph]]] = reversed
                fonts[owner[indices[glyph]]] = drawn
            }
        }
        var ends: [Double] = []
        ends.reserveCapacity(widths.count)
        var sum = 0.0
        for width in widths {
            sum += width
            ends.append(sum)
        }
        return (starts, ends, spaces, rightToLeft, fonts)
    }

    /// The line with an ellipsis in place of its tail, its head or its middle so that it fits a width, or nil when
    /// the whole line fits.
    /// QUIRK: a field that is not being edited draws a line too wide for its text rectangle as far as it fits beside an ellipsis, never splitting a letter from its marks or an emoji sequence, without the white space next to the ellipsis, and with the rectangle's width taken up to a whole pixel; the cut line is then placed by the alignment. The characters are left out in the order they are read, and the ellipsis is written as the first one left out is, in the font that one is drawn in when the text's font lacks it, standing where that one began and running the way it ran, so in a line of Latin and Hebrew letters it can sit between the two. At the tail the room for the ellipsis is that of one written as the first character past the rectangle's edge is. In the middle the side that is narrower so far takes the next character while it fits (`LineTruncation.middleCut`). An ellipsis at the tail or in the middle runs the way the deeper of the first and the last character it stands for does, so the one for digits in a paragraph that runs right to left stays in their run, at the right of the digits kept. Observed by drawing fields into a bitmap on Mac Catalyst 27.0, each character in a color of its own (the documentation says only where the text is drawn), pinned by TextFieldTruncationTests and LineTruncationTests.
    @nonobjc final func cut(_ whole: NSAttributedString, mode: NSLineBreakMode, width: CGFloat) -> NSAttributedString? {
        guard whole.length > 0 else { return nil }
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
        let available = LineTruncation.available(width: Double(width), scale: Double(scale))
        // Of a very long line cut at its tail only the start can stay, and only that is measured when it is
        // too wide already: measured whole, a line of ten thousand letters with a mark each kept five of them
        // where the system keeps ten, as a short line does.
        var text = whole
        let longest = 4096
        if mode != .byTruncatingHead, mode != .byTruncatingMiddle, whole.length > longest {
            let last = (whole.string as NSString).rangeOfComposedCharacterSequence(at: longest)
            let start = whole.attributedSubstring(from: NSRange(location: 0, length: last.location + last.length))
            if Double(SingleLineText(start).width) > available + LineTruncation.slack { text = start }
        }
        let line = SingleLineText(text)
        guard Double(line.width) > available + LineTruncation.slack else { return nil }
        let (starts, ends, spaces, rightToLeft, fonts) = characters(of: text, line: line)
        guard !starts.isEmpty else { return nil }
        let mixed = rightToLeft.contains(true)
        let length = text.length
        let paragraphRightToLeft = ParagraphDirection.isRightToLeft(text.string.unicodeScalars)
        // The ellipsis that stands for the characters from one on. Where the line has letters that run right to
        // left, a mark after the ellipsis at the head gives it the direction of the character it stands for. One at
        // the tail or in the middle stands for the characters through `last` and has a mark on either side, which
        // holds it in the direction that `LineTruncation.ellipsisRunsRightToLeft` gives: after digits in a
        // paragraph that runs right to left it then stays to the right of the digits, as part of their run.
        func ellipsis(at character: Int, through last: Int? = nil) -> NSAttributedString {
            let index = min(max(character, 0), starts.count - 1)
            var string = "\u{2026}"
            if mixed, let last {
                let reversed = LineTruncation.ellipsisRunsRightToLeft(paragraph: paragraphRightToLeft, first: rightToLeft[index],
                                                                      last: rightToLeft[min(max(last, index), starts.count - 1)])
                let mark = reversed ? "\u{200F}" : "\u{200E}"
                string = mark + string + mark
            } else if mixed {
                string += rightToLeft[index] ? "\u{200F}" : "\u{200E}"
            }
            var attributes = text.attributes(at: starts[index], effectiveRange: nil)
            if let drawn = fonts[index], CTFontCopyPostScriptName(drawn) != CTFontCopyPostScriptName(coreTextFont(attributes[.font] as? UIFont)) {
                attributes[.font] = UIFont.bridged(drawn)
            }
            return NSAttributedString(string: string, attributes: attributes)
        }
        func room(at character: Int) -> Double { Double(SingleLineText(ellipsis(at: character)).width) }
        func offset(_ character: Int) -> Int { character < starts.count ? starts[character] : length }
        let cut = NSMutableAttributedString()
        switch mode {
        case .byTruncatingHead:
            guard let kept = LineTruncation.headCut(ends: ends, isSpace: spaces, ellipsis: room(at: 0), available: available) else { return nil }
            cut.append(ellipsis(at: 0))
            let from = offset(starts.count - kept)
            cut.append(text.attributedSubstring(from: NSRange(location: from, length: length - from)))
        case .byTruncatingMiddle:
            guard let kept = LineTruncation.middleCut(ends: ends, isSpace: spaces, ellipsis: room(at:), available: available) else { return nil }
            cut.append(text.attributedSubstring(from: NSRange(location: 0, length: offset(kept.head))))
            cut.append(ellipsis(at: kept.head, through: starts.count - kept.tail - 1))
            let from = offset(starts.count - kept.tail)
            cut.append(text.attributedSubstring(from: NSRange(location: from, length: length - from)))
        default:
            guard let outside = LineTruncation.firstOutside(ends: ends, available: available),
                  let kept = LineTruncation.tailCut(ends: ends, isSpace: spaces, ellipsis: room(at: outside), available: available) else { return nil }
            cut.append(text.attributedSubstring(from: NSRange(location: 0, length: offset(kept))))
            cut.append(ellipsis(at: kept, through: starts.count - 1))
        }
        // The paragraph keeps its direction when the letter that gave it is left out.
        if mixed, ParagraphDirection.isRightToLeft(cut.string.unicodeScalars) != paragraphRightToLeft {
            cut.insert(NSAttributedString(string: paragraphRightToLeft ? "\u{200F}" : "\u{200E}", attributes: text.attributes(at: 0, effectiveRange: nil)), at: 0)
        }
        return cut
    }

    /// Draws the frame of the border style.
    @nonobjc final func drawBorder(in rect: CGRect) {
        switch field.borderStyle {
        case .line:
            UIColor.black.setStroke()
            let path = UIBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
            path.lineWidth = 1
            path.stroke()
        case .bezel:
            UIColor(white: 0.5, alpha: 1).setStroke()
            let path = UIBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
            path.lineWidth = 1
            path.stroke()
        case .roundedRect:
            let path = UIBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 5)
            UIColor.white.setFill()
            path.fill()
            UIColor(white: 0.8, alpha: 1).setStroke()
            path.lineWidth = 1
            path.stroke()
        default:
            break
        }
    }
}

/// The button that empties a text field: a gray disc with a cross, drawn here as the system's image is not included.
final class FieldClearButton: UIControl, MadeBySuperview {
    /// What a press does.
    var pressed: (() -> Void)?
    /// An image in place of the drawing, as a search bar may give.
    var image: UIImage? { didSet { setNeedsDisplay() } }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        addTarget(self, action: #selector(press), for: .touchUpInside)
        accessibilityLabel = "Clear text"
    }

    required init?(coder: NSCoder) { nil }

    @objc private func press() { pressed?() }

    override func draw(_ rect: CGRect) {
        if let image { return image.draw(in: bounds) }
        let side = min(bounds.width, bounds.height) * 0.8
        let disc = CGRect(x: bounds.midX - side / 2, y: bounds.midY - side / 2, width: side, height: side)
        UIColor(white: 0.5, alpha: isHighlighted ? 0.9 : 0.6).setFill()
        UIBezierPath(ovalIn: disc).fill()
        let arm = side * 0.2
        let cross = UIBezierPath()
        for sign in [CGFloat(1), -1] {
            cross.move(to: CGPoint(x: disc.midX - arm, y: disc.midY - arm * sign))
            cross.addLine(to: CGPoint(x: disc.midX + arm, y: disc.midY + arm * sign))
        }
        cross.lineWidth = side * 0.1
        UIColor.white.setStroke()
        cross.stroke()
    }
}
