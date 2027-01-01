import Foundation
import CoreGraphics
import UIKitPrivate

// The parts of a text field and a text view outside their main interface:
// paste configuration, drag and drop delegates, sizing rule, the
// interaction state, find (a text view searches itself and marks matches
// apart from its text), text highlights, the writing tools and the viewport
// callbacks. The writing tools are not available. The items in a text are in
// TextItems.swift, and what its drag and drop interactions do is in
// TextDragAndDrop.swift.

/// The values these parts keep, in an object of their own that each field and view holds.
final class TextEditingExtras {
    var adjustsFont = false
    var pasteConfiguration: UIPasteConfiguration?
    weak var pasteDelegate: (any UITextPasteDelegate)?
    var sizingRule = UILetterformAwareSizingRule.typographic
    weak var dragDelegate: (any UITextDragDelegate)?
    weak var dropDelegate: (any UITextDropDelegate)?
    var dragOptions: UITextDragOptions = []
    var writingToolsBehavior = UIWritingToolsBehavior.default
    var writingToolsResults: UIWritingToolsResultOptions = []
    var dataDetectors: UIDataDetectorTypes = []
    var findInteraction: UIFindInteraction?
    /// The gestures, edit menu and selection views, made the first time they are needed.
    var pointing: TextPointing?
    /// The drag and drop interactions, made the first time they are needed.
    var dragging: TextDragController?
    /// The links, attachments and tags a person can use, and what was detected.
    var items: TextItems?
    /// The views that stand for attachments.
    let attachmentViews = TextAttachmentViews()
    /// What takes the text's changes back, made the first time it is needed.
    var undo: TextUndo?
    /// The placeholders in a field's text.
    var placeholders: [FieldPlaceholder] = []
    var decorations: [(range: TextSpan, style: UITextSearchFoundTextStyle)] = []
    /// A text view's formatting panel configuration. Its class is unavailable on Mac Catalyst, where a
    /// stored property cannot name it.
    ///
    /// QUIRK: a view starts with one that has the class's own defaults; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    private var formattingConfiguration: NSObject?
    private var formattingConfigurationSet = false

    func formattingConfiguration(or make: () -> NSObject) -> NSObject? {
        if !formattingConfigurationSet { setFormattingConfiguration(make()) }
        return formattingConfiguration
    }

    func setFormattingConfiguration(_ value: NSObject?) {
        formattingConfiguration = value
        formattingConfigurationSet = true
    }
    /// The conversation the text replies in. Its class is unavailable on Mac Catalyst.
    var conversation: NSObject?
    var takesImageGlyphs = false
    var highlightAttributes: [NSAttributedString.Key: Any]?
    var reusePolicies: [ObjectIdentifier: UITextAttachmentViewProviderReusePolicy] = [:]
    /// A text view's writing tools coordinator, made the first time it is asked for.
    var writingToolsCoordinator: AnyObject?
}

extension DraggableText {
    /// The text's drag and drop interactions.
    var textDragging: TextDragController {
        if let made = dragExtras.dragging { return made }
        let made = TextDragController(self)
        dragExtras.dragging = made
        return made
    }
}

/// The interaction state both kinds of text keep: the selection, and for a text view the scroll offset, as a
/// binary property list.
enum TextInteractionState {
    static func encode(selection: TextSpan, offset: CGPoint) -> Data {
        let plist: [String: Any] = ["selectionLocation": selection.location, "selectionLength": selection.length,
                                    "contentOffsetX": Double(offset.x), "contentOffsetY": Double(offset.y)]
        return (try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)) ?? Data()
    }

    static func decode(_ state: Any) -> (selection: TextSpan, offset: CGPoint)? {
        guard let data = state as? Data,
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let location = plist["selectionLocation"] as? Int, let length = plist["selectionLength"] as? Int else { return nil }
        let offset = CGPoint(x: plist["contentOffsetX"] as? Double ?? 0, y: plist["contentOffsetY"] as? Double ?? 0)
        return (TextSpan(location: location, length: length), offset)
    }
}

@objc(UITextFieldEditingSupport) @implementation
extension UITextField {
    @objc var adjustsFontForContentSizeCategory: Bool {
        get { extras.adjustsFont }
        set { extras.adjustsFont = newValue }
    }

    /// QUIRK: the state is a property list in data; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var interactionState: Any {
        get { TextInteractionState.encode(selection: input.editing.selection, offset: .zero) }
        set {
            guard let state = TextInteractionState.decode(newValue) else { return }
            selectSpan(input.editing.clamp(state.selection))
        }
    }

    @objc public override var pasteConfiguration: UIPasteConfiguration? {
        get { extras.pasteConfiguration }
        set { extras.pasteConfiguration = newValue?.copy() as? UIPasteConfiguration }
    }

    @objc weak var pasteDelegate: (any UITextPasteDelegate)? {
        get { extras.pasteDelegate }
        set { extras.pasteDelegate = newValue }
    }

    @objc var sizingRule: UILetterformAwareSizingRule {
        get { extras.sizingRule }
        set { extras.sizingRule = newValue }
    }

    @objc(isTextDragActive) final func textDragActiveGetter() -> Bool { extras.dragging?.isDragging ?? false }
    @objc(textDragActive) var isTextDragActive: Bool { extras.dragging?.isDragging ?? false }

    @objc weak var textDragDelegate: (any UITextDragDelegate)? {
        get { extras.dragDelegate }
        set { extras.dragDelegate = newValue }
    }

    @objc var textDragInteraction: UIDragInteraction? { textDragging.drag }

    @objc var textDragOptions: UITextDragOptions {
        get { extras.dragOptions }
        set { extras.dragOptions = newValue }
    }

    @objc(isTextDropActive) final func textDropActiveGetter() -> Bool { extras.dragging?.isDropping ?? false }
    @objc(textDropActive) var isTextDropActive: Bool { extras.dragging?.isDropping ?? false }

    @objc weak var textDropDelegate: (any UITextDropDelegate)? {
        get { extras.dropDelegate }
        set { extras.dropDelegate = newValue }
    }

    @objc var textDropInteraction: UIDropInteraction? { textDragging.drop }
}

@objc(UITextViewEditingSupport) @implementation
extension UITextView {
    @objc var adjustsFontForContentSizeCategory: Bool {
        get { extras.adjustsFont }
        set { extras.adjustsFont = newValue }
    }

    @objc var allowedWritingToolsResultOptions: UIWritingToolsResultOptions {
        get { extras.writingToolsResults }
        set { extras.writingToolsResults = newValue }
    }

    @objc var writingToolsBehavior: UIWritingToolsBehavior {
        get { extras.writingToolsBehavior }
        set { extras.writingToolsBehavior = newValue }
    }

    @objc var dataDetectorTypes: UIDataDetectorTypes {
        get { extras.dataDetectors }
        set {
            extras.dataDetectors = newValue
            extras.items?.forget()
            setNeedsDisplay()
        }
    }

    @objc var findInteraction: UIFindInteraction? { extras.findInteraction }

    /// QUIRK: enabling find adds a find interaction whose delegate is the view, and disabling it takes the
    /// interaction away; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(isFindInteractionEnabled) final func findEnabledGetter() -> Bool { extras.findInteraction != nil }
    @objc(findInteractionEnabled) var isFindInteractionEnabled: Bool {
        get { extras.findInteraction != nil }
        set {
            guard newValue != (extras.findInteraction != nil) else { return }
            if newValue {
                let interaction = UIFindInteraction(sessionDelegate: self)
                extras.findInteraction = interaction
                addInteraction(interaction)
            } else if let interaction = extras.findInteraction {
                interaction.dismissFindNavigator()
                removeInteraction(interaction)
                extras.findInteraction = nil
            }
        }
    }

    @objc var interactionState: Any {
        get { TextInteractionState.encode(selection: input.editing.selection, offset: contentOffset) }
        set {
            guard let state = TextInteractionState.decode(newValue) else { return }
            let span = input.editing.clamp(state.selection)
            selectedRange = NSRange(location: span.location, length: span.length)
            contentOffset = state.offset
        }
    }

    @objc public override var pasteConfiguration: UIPasteConfiguration? {
        get { extras.pasteConfiguration }
        set { extras.pasteConfiguration = newValue?.copy() as? UIPasteConfiguration }
    }

    @objc weak var pasteDelegate: (any UITextPasteDelegate)? {
        get { extras.pasteDelegate }
        set { extras.pasteDelegate = newValue }
    }

    @objc var sizingRule: UILetterformAwareSizingRule {
        get { extras.sizingRule }
        set { extras.sizingRule = newValue }
    }

    @available(iOS 18.2, macCatalyst 18.2, *)
    @objc var subclassForWritingToolsCoordinator: AnyClass { UIWritingToolsCoordinator.self }

    @objc(isTextDragActive) final func textDragActiveGetter() -> Bool { extras.dragging?.isDragging ?? false }
    @objc(textDragActive) var isTextDragActive: Bool { extras.dragging?.isDragging ?? false }

    @objc weak var textDragDelegate: (any UITextDragDelegate)? {
        get { extras.dragDelegate }
        set { extras.dragDelegate = newValue }
    }

    @objc var textDragInteraction: UIDragInteraction? { textDragging.drag }

    @objc var textDragOptions: UITextDragOptions {
        get { extras.dragOptions }
        set { extras.dragOptions = newValue }
    }

    @objc(isTextDropActive) final func textDropActiveGetter() -> Bool { extras.dragging?.isDropping ?? false }
    @objc(textDropActive) var isTextDropActive: Bool { extras.dragging?.isDropping ?? false }

    @objc weak var textDropDelegate: (any UITextDropDelegate)? {
        get { extras.dropDelegate }
        set { extras.dropDelegate = newValue }
    }

    @objc var textDropInteraction: UIDropInteraction? { textDragging.drop }

    // QUIRK: a text view answers textFormattingConfiguration and its setter on Mac Catalyst, where the SDK
    // makes the property unavailable; observed with instancesRespond(to:) and key-value coding on Mac
    // Catalyst 27.0, pinned by Tests/TextFormattingAvailabilityTests.swift. The header does not declare the
    // property there, so it is implemented apart from the class's declared members.
    #if targetEnvironment(macCatalyst)
    @available(macCatalyst, unavailable)
    @objc fileprivate var textFormattingConfiguration: UITextFormattingViewController.Configuration? {
        get { extras.formattingConfiguration(or: UITextFormattingViewController.Configuration.init) as? UITextFormattingViewController.Configuration }
        set { extras.setFormattingConfiguration(newValue) }
    }
    #else
    @objc var textFormattingConfiguration: UITextFormattingViewController.Configuration? {
        get { extras.formattingConfiguration(or: UITextFormattingViewController.Configuration.init) as? UITextFormattingViewController.Configuration }
        set { extras.setFormattingConfiguration(newValue) }
    }
    #endif

    /// The tint color as the text color, until set.
    @objc var textHighlightAttributes: [NSAttributedString.Key: Any]! {
        get { extras.highlightAttributes ?? [.foregroundColor: tintColor as Any] }
        set { extras.highlightAttributes = newValue }
    }

    @objc(isWritingToolsActive) final func writingToolsActiveGetter() -> Bool { false }
    @objc(writingToolsActive) var isWritingToolsActive: Bool { false }

    /// The view's coordinator, added to its interactions the first time it is asked for.
    /// QUIRK: a text view answers the same coordinator each time, one of its interactions, with the view as
    /// its view, whatever its writing tools behavior; observed on Mac Catalyst 27.0, pinned by
    /// runTextItemAndWritingToolsTests. The system's has the text view as its delegate too; no text view here adopts the
    /// delegate protocol, so this one has none.
    @available(iOS 18.2, macCatalyst 18.2, *)
    @objc var writingToolsCoordinator: UIWritingToolsCoordinator {
        if let made = extras.writingToolsCoordinator as? UIWritingToolsCoordinator { return made }
        let made = UIWritingToolsCoordinator(delegate: nil)
        addInteraction(made)
        extras.writingToolsCoordinator = made
        return made
    }

    /// Fills the rectangles of the range with the highlight's background color, or its text color made faint.
    @objc(drawTextHighlightBackgroundForTextRange:origin:) func drawTextHighlightBackground(for textRange: NSTextRange, origin: CGPoint) {
        guard let manager = textView.contentStorage, let context = UIGraphicsGetCurrentContext() else { return }
        let start = manager.offset(from: manager.documentRange.location, to: textRange.location)
        let end = manager.offset(from: manager.documentRange.location, to: textRange.endLocation)
        guard let from = position(from: beginningOfDocument, offset: start), let to = position(from: beginningOfDocument, offset: end),
              let range = self.textRange(from: from, to: to) else { return }
        let attributes = textHighlightAttributes ?? [:]
        let color = (attributes[NSAttributedString.Key(rawValue: "NSBackgroundColor")] as? UIColor) ?? ((attributes[NSAttributedString.Key.foregroundColor] as? UIColor) ?? tintColor).withAlphaComponent(0.3)
        context.saveGState()
        context.setFillColor(color.cgColor)
        for rect in selectionRects(for: range) where !rect.rect.isNull {
            context.fill(rect.rect.offsetBy(dx: origin.x, dy: origin.y))
        }
        context.restoreGState()
    }

    @objc(registerTextAttachmentViewProviderReusePolicy:forTextAttachmentViewProviderType:) func register(_ policy: UITextAttachmentViewProviderReusePolicy, forTextAttachmentViewProviderType viewProviderType: AnyClass) {
        extras.reusePolicies[ObjectIdentifier(viewProviderType)] = policy
    }

    // MARK: Find

    /// A text searching session over the view.
    @objc(findInteraction:sessionForView:) func findInteraction(_ interaction: UIFindInteraction, sessionFor view: UIView) -> UIFindSession? {
        UITextSearchingFindSession(searchableObject: self as any __UITextSearching)
    }

    /// Matches are ordered by where they start, then by where they end.
    @objc(compareFoundRange:toRange:inDocument:) func __compareFoundRange(_ foundRange: UITextRange, toRange: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) -> ComparisonResult {
        guard let a = input.span(foundRange), let b = input.span(toRange) else { return .orderedSame }
        if a.location != b.location { return a.location < b.location ? .orderedAscending : .orderedDescending }
        if a.end != b.end { return a.end < b.end ? .orderedAscending : .orderedDescending }
        return .orderedSame
    }

    @objc(performTextSearchWithQueryString:usingOptions:resultAggregator:) func __performTextSearch(queryString string: String, usingOptions options: UITextSearchOptions, resultAggregator aggregator: any __UITextSearchAggregator) {
        let wordMatch = TextSearchWordMatch(rawValue: options.wordMatchMethod.rawValue) ?? .contains
        for span in textSearchMatches(of: string, in: textView.storage.string, wordMatch: wordMatch, options: options.stringCompareOptions) {
            aggregator.foundRange(TextSpanRange(span), forSearchString: string, inDocument: nil)
        }
        aggregator.finishedSearching()
    }

    /// QUIRK: marking a match leaves the text's attributes as they are; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc(decorateFoundTextRange:inDocument:usingStyle:) func __decorateFoundTextRange(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?, usingStyle style: UITextSearchFoundTextStyle) {
        guard let span = input.span(range) else { return }
        extras.decorations.removeAll { $0.range == span }
        if style != .normal { extras.decorations.append((span, style)) }
        setNeedsDisplay()
    }

    @objc var supportsTextReplacement: Bool { isEditable }

    @objc(replaceFoundTextInRange:inDocument:withText:) func __replaceFoundText(in range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?, withText replacementText: String) {
        guard isEditable, let span = input.span(range), mayChange(span, to: replacementText) else { return }
        apply(input.editing.replace(span, with: replacementText), as: .replacing)
    }

    @objc(scrollRangeToVisible:inDocument:) func __scrollRangeToVisible(_ range: UITextRange, inDocument document: (any NSCopying & NSObjectProtocol)?) {
        guard let span = input.span(range) else { return }
        scrollRangeToVisible(NSRange(location: span.location, length: span.length))
    }

    // MARK: Viewport

    @objc(textViewportLayoutController:configureRenderingSurfaceForTextLayoutFragment:) func textViewportLayoutController(_ textViewportLayoutController: NSTextViewportLayoutController, configureRenderingSurfaceFor textLayoutFragment: NSTextLayoutFragment) {}

    /// The visible bounds.
    @objc(viewportBoundsForTextViewportLayoutController:) func viewportBounds(for textViewportLayoutController: NSTextViewportLayoutController) -> CGRect {
        bounds
    }

    @objc(textViewportLayoutControllerWillLayout:) func textViewportLayoutControllerWillLayout(_ textViewportLayoutController: NSTextViewportLayoutController) {}
    @objc(textViewportLayoutControllerDidLayout:) func textViewportLayoutControllerDidLayout(_ textViewportLayoutController: NSTextViewportLayoutController) {}

    @objc(textViewportLayoutControllerReceivedSetNeedsLayout:) func textViewportLayoutControllerReceivedSetNeedsLayout(_ textViewportLayoutController: NSTextViewportLayoutController) {
        setNeedsLayout()
    }
}

// The Swift text searching protocol of the overlay requires the same method,
// so it is implemented in Objective-C (Sources/UITextEditingFactories.m) over
// this one.
extension UITextView {
    /// Takes away every mark of a find.
    @objc(_compatClearAllDecoratedFoundText) final func compatClearAllDecoratedFoundText() {
        extras.decorations.removeAll()
        setNeedsDisplay()
    }
}
