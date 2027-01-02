import Foundation
import CoreGraphics
import UIKitPrivate

// A text view keeps its text in a text storage laid out in a text container,
// by TextKit 2's layout manager until something asks for TextKit 1's, which
// it then keeps (TextKit 2's layout manager here is itself built on a
// layout manager of TextKit 1, which the view goes on using). Edits go
// through the editing model of TextInputSupport.swift and are applied to the
// storage. The container sits inside the content, inset by the container
// inset, and follows the view's width. The defaults were read from the
// system's text view on Mac Catalyst 27.0 and are pinned by TextFieldTests.

/// A text view's values, in an object of their own.
final class TextViewValues {
    var storage = NSTextStorage()
    var container = NSTextContainer(size: .zero)
    var contentStorage: NSTextContentStorage?
    var textLayoutManager: NSTextLayoutManager?
    var font: UIFont?
    var textColor: UIColor? = LabelValues.defaultColor
    var alignment = NSTextAlignment.natural
    var editable = true
    var selectable = true
    var allowsEditingTextAttributes = false
    var typingAttributes: [NSAttributedString.Key: Any]?
    var inputView: UIView?
    var inputAccessoryView: UIView?
    var clearsOnInsertion = false
    var inset = UIEdgeInsets(top: 8, left: 0, bottom: 8, right: 0)
    var linkAttributes: [NSAttributedString.Key: Any]?
    var standardScaling = false
    var borderStyle = UITextView.BorderStyle.none
    var editing = false
    var selectedRanges: SelectedRanges?

    /// The link attributes a view starts with: the link color.
    static var defaultLinkAttributes: [NSAttributedString.Key: Any] { [.foregroundColor: UIColor.systemBlue] }
}

@objc @implementation
extension UITextView {
    @nonobjc final let textView = TextViewValues()
    @nonobjc final let input = TextInputValues()
    @nonobjc final let extras = TextEditingExtras()

    /// A text view read from an archive, on TextKit 2: its text, look, editing flags and input traits, on
    /// top of a scroll view's own values (see TextArchiving.swift). Its background is the archive's, or none.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpTextSystem(frame: bounds, textContainer: nil)
        decodeTextView(from: coder)
    }

    /// Writes the text, look, editing flags and input traits after a scroll view's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTextView(to: coder)
    }

    /// Makes an empty text view at a frame, on TextKit 2.
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(frame: frame, textContainer: nil)
    }

    /// Makes a text view in a container: a container with a layout manager brings its text storage and keeps
    /// TextKit 1; with none the view makes a container as wide as the frame, and TextKit 2's layout manager.
    /// QUIRK: the container made is as wide as the frame and as tall as can be, follows the view's width, and leaves 5 points of padding; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(initWithFrame:textContainer:) init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame)
        setUpTextSystem(frame: frame, textContainer: textContainer)
        backgroundColor = UIColor.perform(NSSelectorFromString("systemBackgroundColor"))?.takeUnretainedValue() as? UIColor ?? .white
    }

    /// Puts the text system in place: a container with a layout manager brings its text storage and keeps
    /// TextKit 1; with none the view makes a container as wide as the frame, and TextKit 2's layout manager.
    @nonobjc final func setUpTextSystem(frame: CGRect, textContainer: NSTextContainer?) {
        if let textContainer, let layoutManager = textContainer.layoutManager {
            textView.container = textContainer
            if let storage = layoutManager.textStorage { textView.storage = storage } else { textView.storage.addLayoutManager(layoutManager) }
        } else {
            textView.storage.leavesFonts = true
            let container = textContainer ?? NSTextContainer(size: CGSize(width: frame.width, height: .greatestFiniteMagnitude))
            container.widthTracksTextView = true
            textView.container = container
            let contentStorage = NSTextContentStorage()
            let textLayoutManager = NSTextLayoutManager()
            contentStorage.addTextLayoutManager(textLayoutManager)
            textLayoutManager.textContainer = container
            contentStorage.textStorage = textView.storage
            textView.contentStorage = contentStorage
            textView.textLayoutManager = textLayoutManager
        }
        textView.container.showingView = self
        input.editing.setText(textView.storage.string)
        input.editing.select(TextSpan(location: 0, length: 0))
    }

    // MARK: Text

    /// The text; setting it puts the insertion point at its end, and setting nil empties it.
    /// QUIRK: the new text takes the view's color, and its font only when one was set; the storage a text view makes leaves characters without a font, unlike a storage made alone; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var text: String! {
        get { textView.storage.string }
        set { setContent(NSAttributedString(string: newValue ?? "", attributes: baseAttributes()), plain: true) }
    }

    /// The text's font, or nil for TextKit's default; setting one sets it over the whole text.
    @objc var font: UIFont? {
        get { textView.font }
        set {
            textView.font = newValue
            // QUIRK: what a font stood in for before is forgotten, which setting the font of the text storage keeps; observed on Mac
            // Catalyst 27.0, pinned by runTextFieldTests.
            textView.storage.removeAttribute(.firstFont, range: NSRange(location: 0, length: textView.storage.length))
            applyToAll(.font, newValue)
        }
    }

    /// The text's color; setting it sets it over the whole text.
    @objc var textColor: UIColor? {
        get { textView.textColor }
        set {
            textView.textColor = newValue
            applyToAll(.foregroundColor, newValue)
        }
    }

    /// How the text lines up across the view; setting it sets the paragraph style over the whole text.
    @objc var textAlignment: NSTextAlignment {
        get { textView.alignment }
        set {
            textView.alignment = newValue
            let style = NSMutableParagraphStyle()
            style.alignment = newValue
            applyToAll(.paragraphStyle, style)
        }
    }

    /// The selection as a range of characters.
    @objc var selectedRange: NSRange {
        get { NSRange(location: input.editing.selection.location, length: input.editing.selection.length) }
        set {
            input.editing.select(TextSpan(location: newValue.location, length: newValue.length))
            extras.pointing?.changed()
            setNeedsDisplay()
        }
    }

    /// The selection as ranges of characters, kept as set (cut to the text) while the selection is their
    /// union; an empty list leaves an insertion point at the selection's end.
    @objc(selectedRanges) var __selectedRanges: [NSValue] {
        get {
            let selection = input.editing.selection
            let ranges = textView.selectedRanges?.ranges(for: selection) ?? [selection]
            return ranges.map { NSValue(range: NSRange(location: $0.location, length: $0.length)) }
        }
        set {
            let spans = newValue.map(\.rangeValue).map { TextSpan(location: $0.location, length: $0.length) }
            let ranges = SelectedRanges(spans, length: input.editing.length, selectionEnd: input.editing.selection.end)
            selectedRange = NSRange(location: ranges.union.location, length: ranges.union.length)
            textView.selectedRanges = ranges
        }
    }

    /// Whether the text can be changed.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { textView.editable }
        set {
            textView.editable = newValue
            if !newValue, textView.editing { _ = resignFirstResponder() }
            // Data is detected only in a text that is not edited.
            if !dataDetectorTypes.isEmpty { setNeedsDisplay() }
        }
    }

    /// Whether the text can be selected.
    @objc(selectable) var isSelectable: Bool {
        @objc(isSelectable) get { textView.selectable }
        set { textView.selectable = newValue }
    }

    /// Whether styling the text while editing is allowed.
    @objc var allowsEditingTextAttributes: Bool {
        get { textView.allowsEditingTextAttributes }
        set { textView.allowsEditingTextAttributes = newValue }
    }

    /// The text with its attributes; setting it puts the insertion point at its end, and setting nil empties it.
    @objc var attributedText: NSAttributedString! {
        get { NSAttributedString(attributedString: textView.storage) }
        set { setContent(newValue ?? NSAttributedString()) }
    }

    /// The attributes typed text takes.
    /// QUIRK: by default only the view's color, and its font when one was set; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var typingAttributes: [NSAttributedString.Key: Any] {
        get { textView.typingAttributes ?? baseAttributes() }
        set { textView.typingAttributes = newValue }
    }

    /// Scrolls so the characters of a range are on screen.
    @objc(scrollRangeToVisible:) func scrollRangeToVisible(_ range: NSRange) {
        let layoutManager = drawingLayoutManager
        let glyphs = layoutManager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
        let rect = layoutManager.lineRect(forGlyphRange: glyphs, in: textView.container)
        scrollRectToVisible(rect.offsetBy(dx: textView.inset.left, dy: textView.inset.top), animated: false)
    }

    /// A view shown in place of the keyboard while the text is edited.
    @objc public override var inputView: UIView? {
        get { textView.inputView }
        set { textView.inputView = newValue }
    }

    /// A view shown above the keyboard while the text is edited.
    @objc public override var inputAccessoryView: UIView? {
        get { textView.inputAccessoryView }
        set { textView.inputAccessoryView = newValue }
    }

    /// Whether typing replaces the whole text.
    @objc var clearsOnInsertion: Bool {
        get { textView.clearsOnInsertion }
        set { textView.clearsOnInsertion = newValue }
    }

    /// The container the text is laid out in.
    @objc var textContainer: NSTextContainer {
        trackWidth()
        return textView.container
    }

    /// Keeps the container as wide as the view less the insets, when it follows the width.
    @nonobjc final func trackWidth() {
        let container = textView.container, width = max(bounds.width - textView.inset.left - textView.inset.right, 0)
        if container.widthTracksTextView, container.size.width != width { container.size = CGSize(width: width, height: container.size.height) }
    }

    /// Space between the content's edges and the container.
    /// QUIRK: eight points above and below and none at the sides; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var textContainerInset: UIEdgeInsets {
        get { textView.inset }
        set {
            textView.inset = newValue
            setNeedsLayout()
            setNeedsDisplay()
        }
    }

    /// TextKit 2's layout manager, or nil once TextKit 1's has been asked for.
    @objc var textLayoutManager: NSTextLayoutManager? { textView.textLayoutManager }

    /// TextKit 1's layout manager; asking for it leaves TextKit 2 behind for good.
    /// QUIRK: afterwards the text view has no TextKit 2 layout manager, and the text storage has one layout manager; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var layoutManager: NSLayoutManager {
        textView.textLayoutManager = nil
        textView.contentStorage = nil
        let layoutManager = drawingLayoutManager
        textView.storage.startFixingFonts()
        return layoutManager
    }

    /// The text storage.
    @objc var textStorage: NSTextStorage { textView.storage }

    /// The attributes links are drawn with; setting nil goes back to the link color.
    @objc var linkTextAttributes: [NSAttributedString.Key: Any]! {
        get { textView.linkAttributes ?? TextViewValues.defaultLinkAttributes }
        set { textView.linkAttributes = newValue }
    }

    /// Whether text is drawn at the standard text scale.
    @objc var usesStandardTextScaling: Bool {
        get { textView.standardScaling }
        set { textView.standardScaling = newValue }
    }

    /// The frame drawn around the view; none on iOS.
    @objc var borderStyle: UITextView.BorderStyle {
        get { textView.borderStyle }
        set { textView.borderStyle = newValue }
    }

    // MARK: Layout and drawing

    /// Keeps the container as wide as the view less the insets, when it follows the width, and the content as tall as the text.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        trackWidth()
        updateContentSize()
        layoutAttachmentViews()
        extras.pointing?.updateDisplay()
    }

    /// A text view in a window has the gestures that place the insertion point and select.
    @objc public override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { textPointing.install() }
        textDragging.install()
    }

    /// The text's width and height laid out in a container as wide as the size offered, with the insets.
    /// QUIRK: an empty text is no wide, and one line high; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    /// QUIRK: the insets at the sides count all the same, and once the TextKit 1 layout manager has been asked for the
    /// line fragment padding does too: 10 points wide then, 13.5 with insets of 4.2 and 9 before and 23.5 after;
    /// observed with `sizeThatFits(_:)` on Mac Catalyst 27.0 (two pixels to a point), pinned by TextLayoutMetricsTests.
    /// QUIRK: that one line is the one a letter would have, and the height is taken up to a whole pixel as it is with
    /// text: 26.5 for 9-point Times New Roman (10 and its leading of 0.38, with the insets of 8) and 32.5 for 12-point
    /// Monaco. Once the TextKit 1 layout manager has been asked for, the font's leading counts rounded to a whole
    /// point unless the font is a text style's: 26 and 32 for those two. Observed with `sizeThatFits(_:)` for 112
    /// fonts and sizes on Mac Catalyst 27.0 (two pixels to a point), pinned by FontMetricsTests.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        let inset = textView.inset
        let (storage, layoutManager, container) = laidOut(width: size.width)
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
        if storage.length == 0 {
            let width = inset.left + inset.right + (layoutManager.measuresAsTextKit2 ? 0 : container.lineFragmentPadding * 2)
            return CGSize(width: (width * scale).rounded(.up) / scale, height: ((emptyLineHeight + inset.top + inset.bottom) * scale).rounded(.up) / scale)
        }
        let used = layoutManager.usedRect(for: container)
        // QUIRK: the height is taken up to a whole pixel of the screen, not to a whole point: two lines of 12-point
        // Times New Roman, 14.51 points each, fit in 45.5 points with the insets of 8 above and below; observed with
        // `sizeThatFits(_:)` on Mac Catalyst 27.0 (two pixels to a point), pinned by FontMetricsTests.
        // QUIRK: with the TextKit 1 layout manager a text asked about the width its view has takes all of it, and what it needs
        // at any other; observed with `sizeThatFits(_:)` and `sizeToFit()` on Mac Catalyst 27.0, pinned by
        // runScrollingTextUsedRectTests.
        let takesAll = !layoutManager.measuresAsTextKit2 && size.width == bounds.width && size.width > 0
        return CGSize(width: takesAll ? size.width : ((used.width + inset.left + inset.right) * 2).rounded(.up) / 2,
                      height: ((used.height + inset.top + inset.bottom) * scale).rounded(.up) / scale)
    }

    /// The size of the whole text of a view that does not scroll, wrapped in the width the constraints gave it; a view that
    /// scrolls has none of its own.
    @objc public override var intrinsicContentSize: CGSize {
        guard !isScrollEnabled else { return CGSize(width: UIView.noIntrinsicMetric, height: UIView.noIntrinsicMetric) }
        return sizeThatFits(CGSize(width: wrapWidth ?? 0, height: 0))
    }

    /// The text laid out by itself in a view of a width, with no limit to its height.
    @nonobjc final func laidOut(width: CGFloat) -> (storage: NSTextStorage, manager: NSLayoutManager, container: NSTextContainer) {
        let inset = textView.inset
        let storage = NSTextStorage()
        storage.leavesFonts = true
        storage.setAttributedString(textView.storage)
        let layoutManager = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: max(width - inset.left - inset.right, 0), height: .greatestFiniteMagnitude))
        container.lineFragmentPadding = textView.container.lineFragmentPadding
        layoutManager.measuresAsTextKit2 = textView.textLayoutManager != nil
        layoutManager.attachmentViewBounds = attachmentViewBounds
        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)
        return (storage, layoutManager, container)
    }

    /// The height of the one line a text without characters has: that of a space with the typing attributes, where the
    /// TextKit 1 layout manager counts the font's leading rounded to a whole point unless the font is a text style's.
    @nonobjc final var emptyLineHeight: CGFloat {
        let attributes = typingAttributes
        let storage = NSTextStorage(string: " ", attributes: attributes)
        let layoutManager = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude))
        layoutManager.measuresAsTextKit2 = textView.textLayoutManager != nil
        layoutManager.addTextContainer(container)
        storage.addLayoutManager(layoutManager)
        let height = layoutManager.usedRect(for: container).height
        guard !layoutManager.measuresAsTextKit2, let font = attributes[.font] as? UIFont, font.record.textStyle == nil else { return height }
        return height + font.leading.rounded() - font.leading
    }

    /// Draws the text's backgrounds and glyphs inside the insets.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let layoutManager = drawingLayoutManager
        let glyphs = layoutManager.glyphRange(for: textView.container)
        let origin = CGPoint(x: textView.inset.left, y: textView.inset.top)
        layoutManager.drawBackground(forGlyphRange: glyphs, at: origin)
        layoutManager.drawGlyphs(forGlyphRange: glyphs, at: origin)
    }

    // MARK: Editing

    /// The undo manager of the view's own changes, whether or not it is edited.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runTextUndoTests.
    @objc public override var undoManager: UndoManager? { textUndo.manager }

    /// A text view that can be edited or selected takes first responder.
    @objc public override var canBecomeFirstResponder: Bool { textView.editable || textView.selectable }

    /// Begins editing when the view is editable and the delegate agrees; the delegate and the observers of the
    /// notification hear of it.
    @objc public override func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard canBecomeFirstResponder else { return false }
        if textView.editable, !(delegate?.textViewShouldBeginEditing?(self) ?? true) { return false }
        guard super.becomeFirstResponder() else { return false }
        textPointing.beginDisplay()
        if textView.editable {
            textView.editing = true
            delegate?.textViewDidBeginEditing?(self)
            NotificationCenter.default.post(name: UITextView.textDidBeginEditingNotification, object: self)
        }
        return true
    }

    /// Ends editing, if the delegate agrees; the delegate and the observers of the notification hear of it.
    @objc public override func resignFirstResponder() -> Bool {
        guard textView.editing else {
            guard super.resignFirstResponder() else { return false }
            extras.pointing?.endDisplay()
            extras.pointing?.dismissMenu()
            return true
        }
        guard delegate?.textViewShouldEndEditing?(self) ?? true, super.resignFirstResponder() else { return false }
        textView.editing = false
        input.editing.unmarkText()
        extras.pointing?.endDisplay()
        extras.pointing?.dismissMenu()
        delegate?.textViewDidEndEditing?(self)
        NotificationCenter.default.post(name: UITextView.textDidEndEditingNotification, object: self)
        return true
    }

    // MARK: UIKeyInput

    /// Whether there is any text.
    @objc var hasText: Bool { textView.storage.length > 0 }

    /// Types text, line breaks included, in place of the marked text or the selection.
    ///
    /// QUIRK: the delegate is not asked about text the program inserts or deletes, also while editing; observed on Mac Catalyst
    /// 27.0, pinned by runInsertedTextTests.
    @objc(insertText:) func insertText(_ text: String) {
        let typed = KeyTextInput.takeTyping()
        let target = input.editing.marked ?? input.editing.selection
        guard !typed || mayChange(target, to: text) else { return }
        apply(input.editing.insert(text), typed: true)
    }

    /// Deletes the selection, or the character before the insertion point.
    @objc func deleteBackward() {
        let typed = KeyTextInput.takeTyping()
        let target: TextSpan?
        if let mark = input.editing.marked {
            target = mark.isEmpty ? input.editing.characterSpan(extending: mark.location, forward: false) : mark
        } else {
            let selection = input.editing.selection
            target = selection.isEmpty ? input.editing.characterSpan(extending: selection.location, forward: false) : selection
        }
        guard let target, !target.isEmpty, !typed || mayChange(target, to: "") else { return }
        if let change = input.editing.deleteBackward() { apply(change, typed: true) }
    }

    // MARK: Editing actions

    /// The state the standard editing actions are judged by.
    @nonobjc final var editState: TextEditState {
        TextEditState(selection: input.editing.selection, length: input.editing.length, editable: textView.editable, active: isFirstResponder,
                      pasteboardHasText: UIPasteboard.general.hasStrings)
    }

    /// QUIRK: a text view that is not the first responder offers only copy, and that only with a selection;
    /// observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(canPerformAction:withSender:) public override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if let edit = TextEditAction(selectorName: NSStringFromSelector(action)) { return editState.allows(edit) }
        return super.canPerformAction(action, withSender: sender)
    }

    /// Puts the selected text, with its attributes, on the general pasteboard.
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

    /// Puts the pasteboard's text in place of the selection.
    @objc(paste:) public override func paste(_ sender: Any?) {
        guard editState.allows(.paste), let text = UIPasteboard.general.string else { return }
        replaceSelection(with: text)
    }

    /// Deletes the selection.
    @objc(delete:) public override func delete(_ sender: Any?) {
        guard editState.allows(.delete) else { return }
        replaceSelection(with: "")
    }

    /// QUIRK: select picks the word at the insertion point, and select all the whole text, whether or not the view
    /// is the first responder; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(select:) public override func select(_ sender: Any?) {
        guard let span = TextBoundaries(units: input.editing.units).selectionSpan(at: input.editing.selection.location) else { return }
        selectedRange = NSRange(location: span.location, length: span.length)
    }

    /// Selects the whole text.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        selectedRange = NSRange(location: 0, length: input.editing.length)
    }

    /// Replaces the selection, asking the delegate first.
    @nonobjc final func replaceSelection(with text: String) {
        let target = input.editing.selection
        guard mayChange(target, to: text) else { return }
        apply(input.editing.replace(target, with: text))
    }

    // MARK: UITextInput

    /// The text of a range.
    @objc(textInRange:) func text(in range: UITextRange) -> String? {
        input.span(range).map { input.editing.text(in: $0) }
    }

    /// Replaces the text of a range; the insertion point goes after the new text.
    @objc(replaceRange:withText:) func replace(_ range: UITextRange, withText text: String) {
        guard let span = input.span(range) else { return }
        apply(input.editing.replaceRange(span, with: text), as: .replacing)
    }

    /// The selection.
    @objc var selectedTextRange: UITextRange? {
        get { TextSpanRange(input.editing.selection) }
        set {
            guard let newValue, let span = input.span(newValue) else { return }
            input.editing.select(span)
            extras.pointing?.changed()
            delegate?.textViewDidChangeSelection?(self)
            setNeedsDisplay()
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
        apply(input.editing.setMarkedText(markedText ?? "", selectedRange: TextSpan(location: selectedRange.location, length: selectedRange.length)))
    }

    /// Keeps the marked text as ordinary text.
    /// QUIRK: the delegate hears of the selection twice and of a change, though the text is the same; observed on Mac Catalyst 27.0,
    /// pinned by runInsertedTextTests.
    @objc func unmarkText() {
        guard input.editing.marked != nil else { return }
        input.editing.unmarkText()
        setNeedsDisplay()
        delegate?.textViewDidChangeSelection?(self)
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

    /// The position a number of characters away in a direction, or of lines for up and down.
    /// QUIRK: left goes on in a paragraph that runs right to left, whichever way the text at the position does, and a step past an
    /// end of the text stays at it. Up from the first line goes to the start of the text, but with TextKit 1 stays where it is.
    /// Observed on Mac Catalyst 27.0, pinned by runTextViewInputTests.
    @objc(positionFromPosition:inDirection:offset:) func position(from position: UITextPosition, in direction: UITextLayoutDirection, offset: Int) -> UITextPosition? {
        guard let start = input.offset(position) else { return nil }
        guard direction == .up || direction == .down else {
            let forward = (direction == .right) != runsRightToLeft(at: start), length = textView.storage.length
            var at = start
            for _ in 0..<abs(offset) {
                guard let step = input.editing.characterSpan(extending: at, forward: forward == (offset > 0)), !step.isEmpty else { break }
                at = forward == (offset > 0) ? step.end : step.location
            }
            return TextOffsetPosition(min(max(at, 0), length))
        }
        let (line, x) = insertionPoint(at: start)
        var point = CGPoint(x: x, y: line.midY + (direction == .down ? 1 : -1) * line.height * CGFloat(offset))
        if !drawingLayoutManager.measuresAsTextKit2 {
            // QUIRK: TextKit 1 looks from the insertion point as it is drawn, on a pixel; observed on Mac Catalyst 27.0, pinned by
            // runTextViewInputTests.
            point = CGPoint(x: caretRect(for: position).minX, y: max(point.y, textView.inset.top))
        }
        return closestPosition(to: point)
    }

    /// Whether the paragraph of a place in the text runs right to left, as its style says or its letters do.
    @nonobjc private final func runsRightToLeft(at offset: Int) -> Bool {
        let storage = textView.storage
        guard storage.length > 0 else { return false }
        let paragraph = (storage.string as NSString).paragraphRange(for: NSRange(location: min(offset, storage.length), length: 0))
        switch (storage.attribute(.paragraphStyle, at: min(paragraph.location, storage.length - 1), effectiveRange: nil) as? NSParagraphStyle)?.baseWritingDirection {
        case .leftToRight?: return false
        case .rightToLeft?: return true
        default: return ParagraphDirection.isRightToLeft((storage.string as NSString).substring(with: paragraph).unicodeScalars)
        }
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

    /// A string tokenizer over the view's text.
    @objc var tokenizer: any UITextInputTokenizer { input.tokenizer(for: self) }

    /// The end of a range in a direction.
    @objc(positionWithinRange:farthestInDirection:) func position(within range: UITextRange, farthestIn direction: UITextLayoutDirection) -> UITextPosition? {
        input.farthest(in: range, direction: direction)
    }

    /// The UTF-16 unit next to a position in a direction: the one before it for left and after it for the others.
    /// QUIRK: it is one unit and no more of a character that has several, an empty range where there is none, and up is as down. Observed on Mac Catalyst 27.0, pinned by
    /// runTextViewInputTests.
    @objc(characterRangeByExtendingPosition:inDirection:) func characterRange(byExtending position: UITextPosition, in direction: UITextLayoutDirection) -> UITextRange? {
        guard let offset = input.offset(position) else { return nil }
        return TextSpanRange(direction == .left ? TextSpan(from: max(offset - 1, 0), to: offset) : TextSpan(from: offset, to: min(offset + 1, textView.storage.length)))
    }

    /// The way the paragraph of a position runs, as its style has it.
    @objc(baseWritingDirectionForPosition:inDirection:) func baseWritingDirection(for position: UITextPosition, in direction: UITextStorageDirection) -> NSWritingDirection {
        let storage = textView.storage
        guard storage.length > 0, let offset = input.offset(position) else { return (typingAttributes[.paragraphStyle] as? NSParagraphStyle)?.baseWritingDirection ?? .natural }
        return (storage.attribute(.paragraphStyle, at: min(offset, storage.length - 1), effectiveRange: nil) as? NSParagraphStyle)?.baseWritingDirection ?? .natural
    }

    /// Has the paragraphs a range is in run a way, and in a view without text what is typed next.
    @objc(setBaseWritingDirection:forRange:) func setBaseWritingDirection(_ writingDirection: NSWritingDirection, for range: UITextRange) {
        let storage = textView.storage
        func turned(_ style: Any?) -> NSParagraphStyle {
            let made = (style as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle ?? NSMutableParagraphStyle()
            made.baseWritingDirection = writingDirection
            return made
        }
        guard storage.length > 0, let span = input.span(range) else {
            typingAttributes[.paragraphStyle] = turned(typingAttributes[.paragraphStyle])
            return
        }
        let paragraphs = (storage.string as NSString).paragraphRange(for: NSRange(location: span.location, length: span.length))
        storage.beginEditing()
        storage.enumerateAttribute(.paragraphStyle, in: paragraphs, options: []) { style, part, _ in
            storage.addAttribute(.paragraphStyle, value: turned(style), range: part)
        }
        storage.endEditing()
    }

    /// The rectangle of the part of a range on its first line: the first of `selectionRects(for:)`.
    @objc(firstRectForRange:) func firstRect(for range: UITextRange) -> CGRect { selectionRects(for: range).first?.rect ?? .null }

    /// A bar a point wide at a position, from a point above its line to half a point below it (`CaretGeometry`).
    /// QUIRK: an empty text's bar stands where its first letter would, at the middle of a centered text and at the
    /// trailing edge of one aligned there: at 5, 100 and 195 across in a text view 200 points wide. Observed with
    /// `caretRect(for:)` on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
    @objc(caretRectForPosition:) func caretRect(for position: UITextPosition) -> CGRect {
        let (line, x) = insertionPoint(at: input.offset(position) ?? 0)
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
        return CaretGeometry.rect(x: Double(x), lineTop: Double(line.minY), lineHeight: Double(line.height), scale: Double(scale))
    }

    /// The line an offset is on and the place across where text put in there would start, in the view's coordinates.
    @nonobjc final func insertionPoint(at: Int) -> (line: CGRect, x: CGFloat) {
        let layoutManager = drawingLayoutManager
        let length = textView.storage.length
        var line: CGRect
        var x: CGFloat
        if at < length, layoutManager.measuresAsTextKit2 {
            // QUIRK: in the middle of a picture of several characters, or of a letter and its marks, it is before them; observed on
            // Mac Catalyst 27.0, pinned by runTextViewInputTests.
            (line, x) = layoutManager.insertionLine(at: layoutManager.startOfCharacter(at: at)) ?? (.zero, 0)
        } else if at < length {
            (line, x) = layoutManager.insertionLine(at: Int(layoutManager.glyphIndexForCharacter(at: UInt(at)))) ?? (.zero, 0)
        } else if length > 0, !layoutManager.extraLineFragmentRect.isEmpty || isLineBreak(at: length - 1) {
            line = layoutManager.extraInsertionLine
            x = layoutManager.extraLineFragmentUsedRect.minX + textView.container.lineFragmentPadding
        } else if length > 0 {
            (line, x) = layoutManager.insertionLine(at: Int(layoutManager.glyphIndexForCharacter(at: UInt(length - 1))), after: true) ?? (.zero, 0)
        } else {
            let container = textView.container
            let width = container.widthTracksTextView ? bounds.width - textView.inset.left - textView.inset.right : container.size.width
            line = CGRect(x: 0, y: 0, width: max(width, 0), height: emptyLineHeight)
            let style = typingAttributes[.paragraphStyle] as? NSParagraphStyle
            let alignment: CaretGeometry.Alignment
            switch style?.alignment ?? textView.alignment {
            case .center: alignment = .center
            case .right: alignment = .trailing
            default: alignment = .leading
            }
            // The caret of a view too narrow for its insets stays in the view.
            x = max(CGFloat(CaretGeometry.emptyLineX(width: Double(width), padding: Double(container.lineFragmentPadding),
                                                     indent: Double(style?.firstLineHeadIndent ?? 0), alignment: alignment)), -textView.inset.left)
        }
        return (line.offsetBy(dx: textView.inset.left, dy: textView.inset.top), x + textView.inset.left)
    }

    /// The rectangles of a range: one for its part on each line, or several where text of both directions leaves room
    /// between them.
    /// QUIRK: the first line's start a point higher than the line and the last one's end half a point lower, as the
    /// insertion point does. With TextKit 2 they are in the order they stand on the line, have the direction of their
    /// paragraph, and those that hold the first and the last character say so. With TextKit 1 they are in the order the
    /// text is read, all run left to right and none says it holds an end: two rectangles without a width after them do,
    /// half a point from the insertion point before the range and a point from the one after it. An empty range has one
    /// rectangle without a width, as high as its line, which TextKit 1 leaves out at the end of the text. Observed with
    /// `selectionRects(for:)` on Mac Catalyst 27.0, pinned by runSelectionPartTests and runTextViewInputTests.
    @objc(selectionRectsForRange:) func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        guard let span = input.span(range) else { return [] }
        let layoutManager = drawingLayoutManager
        if span.isEmpty {
            let isNew = layoutManager.measuresAsTextKit2, scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
            let hasLine = textView.storage.length == 0 || layoutManager.extraLineFragmentRect.height > 0
            guard isNew || span.location < textView.storage.length || hasLine else { return [] }
            let (line, x) = insertionPoint(at: span.location)
            return [TextSelectionBox(CGRect(x: (x * scale).rounded() / scale, y: line.minY, width: 0, height: line.height), holdsStart: isNew, holdsEnd: isNew,
                                     direction: isNew && runsRightToLeft(at: span.location) ? .rightToLeft : .leftToRight)]
        }
        var characters = NSRange(location: span.location, length: span.length)
        if layoutManager.measuresAsTextKit2 {
            // Both ends are before the character they are in.
            let (start, end) = (layoutManager.startOfCharacter(at: span.location), layoutManager.startOfCharacter(at: span.end))
            guard end > start else { return [] }
            characters = NSRange(location: start, length: end - start)
        }
        let glyphs = layoutManager.glyphRange(forCharacterRange: characters, actualCharacterRange: nil)
        var lines = layoutManager.selectionParts(forGlyphRange: glyphs, in: textView.container)
        if !layoutManager.measuresAsTextKit2, !lines.contains(where: { $0.count > 1 || $0.first?.rightToLeft == true }) {
            // QUIRK: with TextKit 1 lines that are all selected, one under the other, are one rectangle; observed on Mac Catalyst 27.0,
            // pinned by runTextViewInputTests.
            lines = []
            layoutManager.enumerateEnclosingRects(forGlyphRange: glyphs, withinSelectedGlyphRange: glyphs, in: textView.container) { rect, _ in
                lines.append([NSLayoutManager.SelectionPart(rect: rect, holdsStart: false, holdsEnd: false, rightToLeft: false)])
            }
        }
        let scale = traitCollection.displayScale > 0 ? traitCollection.displayScale : 1
        func onPixels(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
        let usesTextKit2 = layoutManager.measuresAsTextKit2
        var boxes = lines.enumerated().flatMap { number, line -> [TextSelectionBox] in
            let boxes = line.map { part -> TextSelectionBox in
                let rect = part.rect.offsetBy(dx: textView.inset.left, dy: textView.inset.top)
                let (left, right) = (onPixels(rect.minX), onPixels(rect.maxX))
                let top = onPixels(rect.minY - (number == 0 ? 1 : 0)), bottom = onPixels(rect.maxY + (number == lines.count - 1 ? 0.5 : 0))
                return TextSelectionBox(CGRect(x: left, y: top, width: right - left, height: bottom - top), holdsStart: usesTextKit2 && part.holdsStart,
                                        holdsEnd: usesTextKit2 && part.holdsEnd, direction: usesTextKit2 && part.rightToLeft ? .rightToLeft : .leftToRight)
            }
            return !usesTextKit2 && line.first?.rightToLeft == true ? boxes.reversed() : boxes
        }
        if !usesTextKit2, !boxes.isEmpty {
            let start = caretRect(for: TextOffsetPosition(span.location)), end = caretRect(for: TextOffsetPosition(span.end))
            boxes.append(TextSelectionBox(CGRect(x: start.minX + 0.5, y: start.minY, width: 0, height: start.height), holdsStart: true, holdsEnd: false))
            boxes.append(TextSelectionBox(CGRect(x: end.minX + 1, y: end.minY, width: 0, height: end.height), holdsStart: false, holdsEnd: true))
        }
        return boxes
    }

    /// The edge between characters nearest a point.
    @objc(closestPositionToPoint:) func closestPosition(to point: CGPoint) -> UITextPosition? {
        let length = textView.storage.length
        guard length > 0 else { return TextOffsetPosition(0) }
        let layoutManager = drawingLayoutManager
        let local = CGPoint(x: point.x - textView.inset.left, y: point.y - textView.inset.top)
        return TextOffsetPosition(layoutManager.insertionIndex(nearestTo: local, in: textView.container))
    }

    /// The edge nearest a point, kept within a range.
    @objc(closestPositionToPoint:withinRange:) func closestPosition(to point: CGPoint, within range: UITextRange) -> UITextPosition? {
        guard let span = input.span(range), let at = (closestPosition(to: point) as? TextOffsetPosition)?.offset else { return nil }
        return TextOffsetPosition(min(max(at, span.location), span.end))
    }

    /// The character at a point.
    /// QUIRK: it is the one before the nearest position, with all its units, and none where that is the start of the view's text.
    /// Observed on Mac Catalyst 27.0, pinned by runTextViewInputTests.
    @objc(characterRangeAtPoint:) func characterRange(at point: CGPoint) -> UITextRange? {
        guard let position = closestPosition(to: point) else { return nil }
        // In a view that goes on with the text of another, the characters before its own are not in it.
        let own = drawingLayoutManager.glyphRange(for: textView.container)
        if (position as? TextOffsetPosition)?.offset == own.location || own.length == 0 { return nil }
        return input.characterRange(extending: position, direction: .left)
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
    @objc(setSecureTextEntry:) private func setSecureTextEntry(_ secure: Bool) { input.traits.setSecure(secure) }

    /// The kind of content expected.
    @objc private var textContentType: UITextContentType? {
        get { input.traits.contentType }
        set { input.traits.contentType = newValue }
    }
}

extension UITextView {
    /// The layout manager that lays the text out: TextKit 1's, or the one inside TextKit 2's.
    @nonobjc final var drawingLayoutManager: NSLayoutManager {
        let layoutManager: NSLayoutManager
        if let own = textView.container.layoutManager {
            layoutManager = own
        } else {
            layoutManager = NSLayoutManager()
            layoutManager.addTextContainer(textView.container)
            textView.storage.addLayoutManager(layoutManager)
        }
        layoutManager.measuresAsTextKit2 = textView.textLayoutManager != nil
        layoutManager.attachmentViewBounds = attachmentViewBounds
        layoutManager.showsAttachmentView = { [weak self] in self?.extras.attachmentViews.shows($0) ?? false }
        layoutManager.drawnAttributes = { [weak self] in self?.addDrawnAttributes(to: $0) }
        return layoutManager
    }

    /// The view's gestures, edit menu and selection views. They do nothing while the text can be neither selected nor edited.
    @nonobjc final var textPointing: TextPointing {
        if let made = extras.pointing { return made }
        let made = TextPointing(input: self, host: self)
        made.isEditable = { [weak self] in self?.textView.editable ?? false }
        made.shouldBegin = { [weak self] _ in self?.canBecomeFirstResponder ?? false }
        made.takesTap = { [weak self] in self?.textItems.tap(at: $0) ?? false }
        made.takesHold = { [weak self] in self?.textItems.hold(at: $0) ?? false || self?.textDragging.isOnDraggableText($0) ?? false }
        made.startsDrag = { [weak self] in self?.textDragging.isOnDraggableText($0) ?? false }
        made.menuForRanges = { [weak self] ranges, suggested in
            guard let self, let delegate = self.delegate else { return nil }
            if #available(iOS 26.0, macCatalyst 26.0, *),
               let menu = delegate.textView?(self, editMenuForTextInRanges: ranges.map { NSValue(range: $0) }, suggestedActions: suggested) { return menu }
            return ranges.first.flatMap { delegate.textView?(self, editMenuForTextIn: $0, suggestedActions: suggested) ?? nil }
        }
        made.menuWillShow = { [weak self] animator in
            guard let self else { return }
            self.delegate?.textView?(self, willPresentEditMenuWith: animator)
        }
        made.menuWillHide = { [weak self] animator in
            guard let self else { return }
            self.delegate?.textView?(self, willDismissEditMenuWith: animator)
        }
        extras.pointing = made
        return made
    }

    /// The view's color, and its font when one was set.
    @nonobjc final func baseAttributes() -> [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [:]
        if let color = textView.textColor { attributes[.foregroundColor] = color }
        if let font = textView.font { attributes[.font] = font }
        return attributes
    }

    /// Sets an attribute over the whole text, or takes it away for nil.
    @nonobjc final func applyToAll(_ key: NSAttributedString.Key, _ value: Any?) {
        let storage = textView.storage
        let all = NSRange(location: 0, length: storage.length)
        if let value { storage.addAttribute(key, value: value, range: all) } else { storage.removeAttribute(key, range: all) }
        textChanged()
    }

    /// Replaces the whole text; the insertion point goes to its end.
    /// QUIRK: but it stays when `text` is set to the text there is; observed on Mac Catalyst 27.0, pinned by
    /// runTextUndoTests.
    /// - Parameter plain: whether it was set without attributes: then a text with the same letters is no other one to undo.
    @nonobjc final func setContent(_ content: NSAttributedString, plain: Bool = false) {
        let isSame = plain && content.string == textView.storage.string, before = input.editing.selection
        if !isSame { extras.undo?.textWasSet() }
        textView.storage.setAttributedString(content)
        if !isSame { input.editing.setText(content.string) }
        textChanged()
        // QUIRK: the delegate hears of a selection that this moved, and not of the change; observed on Mac Catalyst 27.0, pinned by
        // runInsertedTextTests.
        if input.editing.selection != before { delegate?.textViewDidChangeSelection?(self) }
    }

    /// Whether the character at an offset breaks the line.
    @nonobjc final func isLineBreak(at offset: Int) -> Bool {
        guard offset >= 0, offset < textView.storage.length else { return false }
        let unit = (textView.storage.string as NSString).character(at: offset)
        return unit == 0x0A || unit == 0x0D || unit == 0x2028 || unit == 0x2029
    }

    /// The rectangle of a span's part on each line it runs over, in the view's coordinates.
    @nonobjc final func lineRects(_ span: TextSpan) -> [CGRect] {
        guard !span.isEmpty else { return [] }
        let layoutManager = drawingLayoutManager
        let glyphs = layoutManager.glyphRange(forCharacterRange: NSRange(location: span.location, length: span.length), actualCharacterRange: nil)
        return layoutManager.lineBounds(forGlyphRange: glyphs, in: textView.container).map { $0.offsetBy(dx: textView.inset.left, dy: textView.inset.top) }
    }

    /// Whether the delegate lets a span be replaced; it is asked only while the view is edited.
    @nonobjc final func mayChange(_ span: TextSpan, to text: String) -> Bool {
        guard textView.editing else { return true }
        return delegate?.textView?(self, shouldChangeTextIn: NSRange(location: span.location, length: span.length), replacementText: text) ?? true
    }

    /// Applies a change of the editing model to the text storage, and tells the delegate and the observers.
    @nonobjc final func apply(_ change: TextChange, attributed: NSAttributedString? = nil, as kind: TextUndo.Step.Kind = .typing,
                              placeholder: TextPlaceholderChange? = nil, typed: Bool = false) {
        let range = NSRange(location: change.replaced.location, length: change.replaced.length)
        let inserted = attributed ?? NSAttributedString(string: change.inserted, attributes: typingAttributes)
        textUndo.record(change, of: undoContent(of: change.replaced), insertedLength: inserted.length, as: kind, placeholder: placeholder)
        textView.storage.replaceCharacters(in: range, with: inserted)
        if typed { forgetAlternatives() }
        toldOfChange(selectionMoved: change.movesSelection)
    }

    /// The part of a span that is in the text, and what stands there.
    @nonobjc final func undoContent(of span: TextSpan) -> (span: TextSpan, text: NSAttributedString) {
        let text = textView.storage
        let start = min(max(span.location, 0), text.length), end = min(max(span.end, start), text.length)
        return (TextSpan(from: start, to: end), text.attributedSubstring(from: NSRange(location: start, length: end - start)))
    }

    /// Makes a change that takes another back, and tells of it.
    @nonobjc final func remake(_ span: TextSpan, with text: NSAttributedString, selecting selection: TextSpan) {
        input.editing.unmarkText()
        let made = input.editing.replace(span, with: text.string)
        textView.storage.replaceCharacters(in: NSRange(location: made.replaced.location, length: made.replaced.length), with: text)
        input.editing.select(selection)
        toldOfChange()
    }

    /// What takes the view's changes back, made the first time it is needed.
    @nonobjc final var textUndo: TextUndo {
        if let made = extras.undo { return made }
        let made = TextUndo(self)
        extras.undo = made
        return made
    }

    /// Lays out again, and tells the delegate and the observers that the text changed.
    /// QUIRK: also while the view is not edited, and of the selection only where it moved; observed on Mac Catalyst 27.0, pinned by
    /// runInsertedTextTests.
    @nonobjc private func toldOfChange(selectionMoved: Bool = true) {
        textChanged()
        extras.pointing?.changed()
        if selectionMoved { delegate?.textViewDidChangeSelection?(self) }
        delegate?.textViewDidChange?(self)
        NotificationCenter.default.post(name: UITextView.textDidChangeNotification, object: self)
    }

    /// Lays out and draws again after the text changed.
    @nonobjc final func textChanged() {
        extras.items?.forget()
        setNeedsLayout()
        updateContentSize()
        setNeedsDisplay()
        if !isScrollEnabled { invalidateIntrinsicContentSize() }
    }

    /// Makes the content as wide as the view and as tall as the laid-out text with the insets; without text, as the
    /// line the first letter would have (`emptyLineHeight`).
    @nonobjc final func updateContentSize() {
        let height = textView.storage.length == 0 ? emptyLineHeight : drawingLayoutManager.usedRect(for: textView.container).height
        let size = CGSize(width: bounds.width, height: (height + textView.inset.top + textView.inset.bottom).rounded(.up))
        if contentSize != size { contentSize = size }
    }
}
