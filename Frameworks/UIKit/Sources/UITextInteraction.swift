import Foundation
import CoreGraphics

// The text interactions of custom text views: selection gestures (see
// TextPointing.swift), the selection display with its insertion point
// view, the magnifier (never shown), the drop position animator, the font
// panel coordinator (no panel) and the Writing Tools coordinator (not
// available).

@objc @implementation
extension UITextInteraction {
    @nonobjc final let mode: UITextInteractionMode
    @nonobjc final weak var hostView: UIView?
    @nonobjc final weak var interactionDelegate: (any UITextInteractionDelegate)?
    @nonobjc final weak var input: (UIResponder & UITextInput)?
    @nonobjc final var pointing: TextPointing?

    @objc(initWithCompatMode:) init(_compatMode mode: UITextInteractionMode) {
        self.mode = mode
        super.init()
    }

    /// QUIRK: an interaction made without a mode has the mode -1, which is neither of the two; observed on Mac Catalyst
    /// 27.0, pinned by runMadeInteractionTests. It selects text, and does not edit it.
    @objc override init() {
        mode = UITextInteractionMode(rawValue: -1)!
        super.init()
    }

    @objc var view: UIView? { hostView }

    @objc weak var delegate: (any UITextInteractionDelegate)? {
        get { interactionDelegate }
        set { interactionDelegate = newValue }
    }

    @objc weak var textInput: (UIResponder & UITextInput)? {
        get { input }
        set {
            input = newValue
            attachGestures()
        }
    }

    @objc var textInteractionMode: UITextInteractionMode { mode }

    /// QUIRK: no gestures listed before or after the interaction is added; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc var gesturesForFailureRequirements: [UIGestureRecognizer] { [] }

    @objc(willMoveToView:) func willMove(to view: UIView?) {
        pointing?.uninstall()
        pointing = nil
    }

    @objc(didMoveToView:) func didMove(to view: UIView?) {
        hostView = view
        attachGestures()
    }

    /// Adds the gestures to the view, once there are both a view and a text input. The delegate is asked before each
    /// interaction and told as it begins and ends. The insertion point and the selection are drawn by the view itself or
    /// by a selection display interaction of its own.
    @nonobjc final func attachGestures() {
        pointing?.uninstall()
        pointing = nil
        guard let hostView, let input else { return }
        let made = TextPointing(input: input, host: hostView)
        let editable = mode == .editable
        made.isEditable = { editable }
        made.shouldBegin = { [weak self] point in
            guard let self else { return false }
            return self.interactionDelegate?.interactionShouldBegin?(self, at: point) ?? true
        }
        made.willBegin = { [weak self] in
            guard let self else { return }
            self.interactionDelegate?.interactionWillBegin?(self)
        }
        made.didEnd = { [weak self] in
            guard let self else { return }
            self.interactionDelegate?.interactionDidEnd?(self)
        }
        made.install()
        pointing = made
    }
}

@objc @implementation
extension UITextSelectionDisplayInteraction {
    @nonobjc final weak var hostView: UIView?
    @nonobjc final weak var input: (any UITextInput)?
    @nonobjc final weak var displayDelegate: (any UITextSelectionDisplayInteractionDelegate)?
    @nonobjc final var active = true
    @nonobjc final var cursor: UIView & UITextCursorView
    @nonobjc final var highlight: UIView & UITextSelectionHighlightView
    @nonobjc final var handles: [UIView & UITextSelectionHandleView]

    @objc(initWithTextInput:delegate:) init(textInput: any UITextInput, delegate: any UITextSelectionDisplayInteractionDelegate) {
        input = textInput
        displayDelegate = delegate
        let standard = UIStandardTextCursorView(frame: .zero)
        // QUIRK: the cursor of a selection display blinks, while a cursor view made alone does not; observed on Mac
        // Catalyst 27.0, pinned by TextInputTests.
        standard.isBlinking = true
        cursor = standard
        highlight = SelectionHighlightView(frame: .zero)
        handles = [SelectionHandleView(direction: .leading), SelectionHandleView(direction: .trailing)]
        super.init()
    }

    /// A display of no text input's selection.
    ///
    /// QUIRK: it is not activated, where one made with a text input is; observed on Mac Catalyst 27.0, pinned by
    /// runMadeInteractionTests.
    @objc override init() {
        active = false
        cursor = UIStandardTextCursorView(frame: .zero)
        highlight = SelectionHighlightView(frame: .zero)
        handles = [SelectionHandleView(direction: .leading), SelectionHandleView(direction: .trailing)]
        super.init()
    }

    @objc var view: UIView? { hostView }

    @objc(isActivated) final func activatedGetter() -> Bool { active }
    @objc(activated) var isActivated: Bool {
        get { active }
        set {
            active = newValue
            layoutManagedSubviews()
        }
    }

    @objc weak var textInput: (any UITextInput)? { input }
    @objc weak var delegate: (any UITextSelectionDisplayInteractionDelegate)? { displayDelegate }

    @objc var cursorView: UIView & UITextCursorView {
        get { cursor }
        set { swap(cursor, for: newValue); cursor = newValue }
    }

    @objc var highlightView: UIView & UITextSelectionHighlightView {
        get { highlight }
        set { swap(highlight, for: newValue); highlight = newValue }
    }

    /// QUIRK: any number of handles but two raises; observed on Mac Catalyst 27.0, pinned by runRefusedInitTests.
    @objc var handleViews: [UIView & UITextSelectionHandleView] {
        get { handles }
        set {
            if newValue.count != 2 {
                NSException(name: .internalInconsistencyException,
                            reason: "A selection display has a leading and a trailing handle: set two handle views, not \(newValue.count).").raise()
            }
            showHandles(newValue)
        }
    }

    /// Puts other handles in place of the ones there are. A text shows none while a pointer selects in it, which a program
    /// cannot ask for.
    @nonobjc final func showHandles(_ views: [UIView & UITextSelectionHandleView]) {
        for handle in handles { handle.removeFromSuperview() }
        handles = views
        layoutManagedSubviews()
    }

    /// Places the insertion point at the caret of an empty selection, and the highlight and handles over a
    /// selection that has length; hides them all when not activated.
    @objc func layoutManagedSubviews() {
        guard let hostView else { return }
        let container = displayDelegate?.selectionContainerViewBelowText?(for: self) ?? hostView
        for view in [cursor as UIView, highlight] + handles.map({ $0 as UIView }) where view.superview == nil {
            (view === highlight ? container : hostView).addSubview(view)
        }
        guard active, let input, let range = input.selectedTextRange else {
            cursor.isHidden = true
            highlight.isHidden = true
            for handle in handles { handle.isHidden = true }
            return
        }
        let empty = range.isEmpty
        cursor.isHidden = !empty
        highlight.isHidden = empty
        for handle in handles { handle.isHidden = empty }
        if empty {
            cursor.frame = input.caretRect(for: range.start)
            highlight.selectionRects = []
        } else {
            let rects = input.selectionRects(for: range)
            highlight.selectionRects = rects
            highlight.frame = container.bounds
            if let first = rects.first?.rect, handles.count > 0 { handles[0].frame = handles[0].preferredFrame(for: first) }
            if let last = rects.last?.rect, handles.count > 1 { handles[1].frame = handles[1].preferredFrame(for: last) }
        }
    }

    @objc func setNeedsSelectionUpdate() { layoutManagedSubviews() }

    @objc(willMoveToView:) func willMove(to view: UIView?) {
        for managed in [cursor as UIView, highlight] + handles.map({ $0 as UIView }) { managed.removeFromSuperview() }
    }

    @objc(didMoveToView:) func didMove(to view: UIView?) {
        hostView = view
        layoutManagedSubviews()
    }

    @nonobjc final func swap(_ old: UIView, for new: UIView) {
        old.removeFromSuperview()
        DispatchQueue.main.async { [weak self] in self?.layoutManagedSubviews() }
    }
}

/// The highlight a selection display makes: it shades each selection rectangle in the tint color.
final class SelectionHighlightView: UIView, UITextSelectionHighlightView, MadeBySuperview {
    var selectionRects: [UITextSelectionRect] = [] {
        didSet { setNeedsDisplay() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isOpaque = false
    }

    required init?(coder: NSCoder) { super.init(frame: .zero) }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        // The rectangles are the container's; the highlight covers what shows of it, which moves as a scroll view scrolls.
        context.translateBy(x: -frame.minX, y: -frame.minY)
        context.setFillColor((tintColor ?? UIColor.systemBlue).withAlphaComponent(0.25).cgColor)
        for selection in selectionRects { context.fill(selection.rect) }
    }
}

/// A selection handle: a bar the height of the line at one end of the selection.
final class SelectionHandleView: UIView, UITextSelectionHandleView, MadeBySuperview {
    var direction: NSDirectionalRectEdge
    var customShape: UIBezierPath?
    var isVertical: Bool { direction == .top || direction == .bottom }

    init(direction: NSDirectionalRectEdge) {
        self.direction = direction
        super.init(frame: .zero)
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        direction = .leading
        super.init(frame: .zero)
    }

    func preferredFrame(for rect: CGRect) -> CGRect {
        let x = direction == .trailing ? rect.maxX - 1 : rect.minX - 1
        return CGRect(x: x, y: rect.minY, width: 2, height: rect.height)
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setFillColor((tintColor ?? UIColor.systemBlue).cgColor)
        if let customShape { context.addPath(customShape.cgPath); context.fillPath() } else { context.fill(bounds) }
    }
}

@objc @implementation
extension UIStandardTextCursorView {
    @nonobjc final var blinks = false

    /// A cursor at a frame.
    /// QUIRK: it takes touches, as any new view does, and has a blue tint of its own; observed on Mac Catalyst 27.0,
    /// pinned by runMadeViewTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        tintColor = .systemBlue
    }

    /// Reads the view's own values; a cursor read back does not blink.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    @objc(isBlinking) final func blinkingGetter() -> Bool { blinks }
    /// QUIRK: a new cursor view does not blink; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(blinking) var isBlinking: Bool {
        get { blinks }
        set { blinks = newValue }
    }

    /// The blink is not animated here, so there is nothing to start over.
    @objc func resetBlinkAnimation() {}

    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setFillColor((tintColor ?? UIColor.systemBlue).cgColor)
        context.fill(bounds)
    }
}

@objc @implementation
extension UITextLoupeSession {
    /// No magnifier is shown here, so no session begins.
    @objc(beginLoupeSessionAtPoint:fromSelectionWidgetView:inView:) class func begin(at point: CGPoint, fromSelectionWidgetView selectionWidget: UIView?, in interactionView: UIView) -> Self? {
        nil
    }

    @objc(moveToPoint:withCaretRect:trackingCaret:) func move(to point: CGPoint, withCaretRect caretRect: CGRect, trackingCaret tracksCaret: Bool) {}

    @objc func invalidate() {}
}

@objc @implementation
extension UITextCursorDropPositionAnimator {
    @nonobjc final let cursor: (UIView & UITextCursorView)?
    @nonobjc final let input: (UIView & UITextInput)?

    @objc(initWithTextCursorView:textInput:) init(textCursorView cursorView: UIView & UITextCursorView, textInput: UIView & UITextInput) {
        cursor = cursorView
        input = textInput
        super.init()
    }

    /// An animator of no cursor, whose methods do nothing.
    ///
    /// QUIRK: its cursor view and text input are nil, though the properties are not declared so; observed on Mac Catalyst
    /// 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        cursor = nil
        input = nil
        super.init()
    }

    @objc var cursorView: (UIView & UITextCursorView)! { cursor }
    @objc var textInput: (UIView & UITextInput)! { input }

    /// QUIRK: outside a window the animator changes nothing and runs neither block; observed on Mac Catalyst 27.0,
    /// pinned by TextInputTests.
    @objc(setCursorVisible:animated:) func setCursorVisible(_ visible: Bool, animated: Bool) {
        guard let cursor, cursor.window != nil else { return }
        cursor.isHidden = !visible
    }

    /// Moves the cursor view to the position's caret, in the cursor view's superview.
    @objc(placeCursorAtPosition:animated:) func placeCursor(at position: UITextPosition, animated: Bool) {
        guard let cursor, let input, cursor.window != nil else { return }
        let caret = input.caretRect(for: position)
        cursor.frame = cursor.superview.map { input.convert(caret, to: $0) } ?? caret
    }

    @objc(animateAlongsideChanges:completion:) func animate(alongsideChanges animation: (() -> Void)?, completion: (() -> Void)?) {
        guard cursor?.window != nil else { return }
        animation?()
        completion?()
    }
}

@objc @implementation
extension UITextFormattingCoordinator {
    @nonobjc final weak var formattingDelegate: (any UITextFormattingCoordinatorDelegate)?
    @nonobjc final var selected: [NSAttributedString.Key: Any] = [:]

    @objc(initWithWindowScene:) init(windowScene: UIWindowScene) {
        super.init()
    }

    /// A coordinator for no scene.
    @objc override init() {
        super.init()
    }

    @objc weak var delegate: (any UITextFormattingCoordinatorDelegate)? {
        get { formattingDelegate }
        set { formattingDelegate = newValue }
    }

    @objc(isFontPanelVisible) final class func fontPanelVisibleGetter() -> Bool { false }
    @objc(fontPanelVisible) class var isFontPanelVisible: Bool { false }

    /// Keeps the attributes for a font panel; there is none to show them.
    @objc(setSelectedAttributes:isMultiple:) func setSelectedAttributes(_ attributes: [NSAttributedString.Key: Any], isMultiple flag: Bool) {
        selected = attributes
    }

    @objc(toggleFontPanel:) class func toggleFontPanel(_ sender: Any) {}
}

@available(iOS 18.2, macCatalyst 18.2, *)
@objc @implementation
extension UIWritingToolsCoordinator {
    @nonobjc final weak var hostView: UIView?
    @nonobjc final weak var toolsDelegate: (any UIWritingToolsCoordinator.Delegate)?
    @nonobjc final weak var effectView: UIView?
    @nonobjc final weak var decorationView: UIView?
    @nonobjc final var preferred = UIWritingToolsBehavior.default
    @nonobjc final var preferredOptions = UIWritingToolsResultOptions()
    @nonobjc final var listMarkers = false

    /// A coordinator with no delegate.
    @objc override init() {
        super.init()
    }

    @objc(initWithDelegate:) convenience init(delegate: (any UIWritingToolsCoordinator.Delegate)?) {
        self.init()
        toolsDelegate = delegate
    }

    /// The view, the delegate and the state, which is always None here.
    @objc public override var description: String {
        func address(_ object: AnyObject?) -> String { object.map { MenuLeaves.address($0) } ?? "0x0" }
        return "<\(NSStringFromClass(type(of: self))): \(address(self))> view=\(address(hostView)) delegate=\(address(toolsDelegate)) state=None"
    }

    /// Writing Tools is not available here.
    @objc class var isWritingToolsAvailable: Bool { false }

    @objc var view: UIView? { hostView }
    @objc weak var delegate: (any UIWritingToolsCoordinator.Delegate)? { toolsDelegate }

    @objc weak var effectContainerView: UIView? {
        get { effectView ?? hostView }
        set { effectView = newValue }
    }

    @objc weak var decorationContainerView: UIView? {
        get { decorationView ?? hostView }
        set { decorationView = newValue }
    }

    @objc var state: UIWritingToolsCoordinator.State { .inactive }

    @objc func stopWritingTools() {}

    @objc var preferredBehavior: UIWritingToolsBehavior {
        get { preferred }
        set { preferred = newValue }
    }

    @objc var behavior: UIWritingToolsBehavior { .none }

    @objc var preferredResultOptions: UIWritingToolsResultOptions {
        get { preferredOptions }
        set { preferredOptions = newValue }
    }

    @objc var includesTextListMarkers: Bool {
        get { listMarkers }
        set { listMarkers = newValue }
    }

    @objc var resultOptions: UIWritingToolsResultOptions { [] }

    @objc(updateRange:withText:reason:forContextWithIdentifier:) func updateRange(_ range: NSRange, with replacementText: NSAttributedString, reason: UIWritingToolsCoordinator.TextUpdateReason, forContextWithIdentifier contextID: UUID) {}

    @objc(updateForReflowedTextInContextWithIdentifier:) func updateForReflowedTextInContextWithIdentifier(_ contextID: UUID) {}

    @objc(startTextAnimation:forRange:inContext:writingDirection:) func startTextAnimation(_ textAnimation: UIWritingToolsCoordinator.TextAnimation, for range: NSRange, in context: UIWritingToolsCoordinator.Context, writingDirection: NSWritingDirection) -> UUID? { nil }

    @objc(cancelTextAnimationsWithIdentifiers:) func cancelTextAnimations(identifiers: [UUID]) {}

    @objc(showGrammarPresentationForRange:inContext:) func showGrammarPresentation(for range: NSRange, in context: UIWritingToolsCoordinator.Context) -> Bool { false }

    @objc(willMoveToView:) func willMove(to view: UIView?) {}
    @objc(didMoveToView:) func didMove(to view: UIView?) { hostView = view }
}

@available(iOS 18.2, macCatalyst 18.2, *)
@objc @implementation extension UIWritingToolsCoordinator.Context {
    @nonobjc final let text: NSAttributedString?
    @nonobjc final let span: NSRange
    @nonobjc final let uuid: NSUUID?

    @objc(initWithAttributedString:range:) init(attributedString: NSAttributedString, range: NSRange) {
        text = (attributedString.copy() as! NSAttributedString)
        span = range
        uuid = NSUUID()
        super.init()
    }

    /// A context of no text.
    ///
    /// QUIRK: its text and identifier are nil, though the properties are not declared so, and both ranges {0, 0};
    /// observed on Mac Catalyst 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        text = nil
        span = NSRange(location: 0, length: 0)
        uuid = nil
        super.init()
    }

    /// The range, that no range is resolved, and the text.
    @objc public override var description: String {
        let start = "<\(NSStringFromClass(type(of: self))): \(MenuLeaves.address(self))> range={\(span.location),\(span.length)}"
        return text.map { "\(start) no resolved range, text=\($0.string)" } ?? "\(start) text=(null)"
    }

    @objc var attributedString: NSAttributedString! { text }

    @objc var range: NSRange { span }

    @objc var identifier: UUID! { uuid as UUID? }

    /// QUIRK: with no Writing Tools session the resolved range is NSNotFound with length 0, whatever the range given;
    /// observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var resolvedRange: NSRange { NSRange(location: text == nil ? 0 : NSNotFound, length: 0) }
}

extension UIStandardTextCursorView: MadeBySuperview {}
