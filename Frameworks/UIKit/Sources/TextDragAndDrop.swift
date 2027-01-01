import Foundation
import CoreGraphics
import UIKitPrivate

// Dragging the selection out of a text field or view, and dropping text into one.
//
// What is asked of whom, and what becomes of the text, was observed on Mac Catalyst 27.0 by calling the public delegate
// methods of the interactions the system's fields and views answer, with sessions of our own; pinned by runTextDragTests
// and runTextDropTests.

/// A text that takes part in drags.
protocol DraggableText: UIView, UITextDraggable, UITextDroppable {
    var dragExtras: TextEditingExtras { get }
    /// Whether a person may change how the text looks; dropped text then keeps its attributes.
    var allowsEditingTextAttributes: Bool { get }
    /// The attributes of text that comes without any.
    var pasteAttributes: [NSAttributedString.Key: Any] { get }
    /// The text and its selection.
    var dragState: TextEditingState { get }
    /// Whether the text must not leave the view.
    var keepsTextSecret: Bool { get }
    /// Whether a word that is taken out takes a space along.
    var deletesSmartly: Bool { get }
    /// Whether text can be dropped here.
    var takesDrops: Bool { get }
    /// Whether a drop needs a precise point.
    var dropsPrecisely: Bool { get }
    /// A picture of a span of the text as it is drawn, or in black.
    func dragPicture(of span: TextSpan, plainColors: Bool) -> UIImage?
    /// Selects a span, telling the delegate.
    func selectForDrop(_ span: TextSpan)
    /// Replaces a span with dropped text, telling the delegate and, for a drop, asking it first.
    func changeForDrag(_ span: TextSpan, to text: NSAttributedString, asking: Bool)
    /// Moves a span to a position and selects it there, attributes and all.
    func moveForDrag(_ span: TextSpan, to position: Int)
}

/// What the drag delegate is asked about.
final class TextDragRequest: NSObject, UITextDragRequest {
    let dragRange: UITextRange
    let suggestedItems: [UIDragItem]
    let existingItems: [UIDragItem]
    let isSelected: Bool
    let dragSession: any UIDragSession

    init(range: UITextRange, suggested: [UIDragItem], existing: [UIDragItem], session: any UIDragSession) {
        dragRange = range
        suggestedItems = suggested
        existingItems = existing
        isSelected = true
        dragSession = session
        super.init()
    }
}

/// What the drop delegate is asked about.
final class TextDropRequest: NSObject, UITextDropRequest {
    let dropPosition: UITextPosition
    let suggestedProposal: UITextDropProposal
    let isSameView: Bool
    let dropSession: any UIDropSession

    init(position: UITextPosition, suggested: UITextDropProposal, sameView: Bool, session: any UIDropSession) {
        dropPosition = position
        suggestedProposal = suggested
        isSameView = sameView
        dropSession = session
        super.init()
    }
}

/// The drag and drop interactions of one text, and what is being dragged.
final class TextDragController: NSObject {
    private weak var text: (any DraggableText)?
    private(set) lazy var drag = UIDragInteraction(delegate: self)
    private(set) lazy var drop = UIDropInteraction(delegate: self)
    private(set) var isDragging = false
    private(set) var isDropping = false
    /// The span being dragged, until it is moved.
    private var dragged: TextSpan?
    /// The items it went into.
    private var items: [UIDragItem] = []
    /// Where the latest proposal is for, and what it was.
    private var proposed: (position: Int, request: TextDropRequest, proposal: UITextDropProposal)?
    /// Where the drops go whose text is still loading.
    private var loading: [UUID: Int] = [:]
    private var insertionBar: UIView?

    init(_ text: any DraggableText) {
        self.text = text
        super.init()
    }

    /// Adds the interactions to the text's view.
    func install() {
        guard let text, drag.view == nil else { return }
        text.addInteraction(drag)
        // A field that is not edited has no recognizers of its own to show (runTextPointingTests).
        drag.interactionRecord.recognizer?.showsInList = false
        text.addInteraction(drop)
    }

    /// The view the text input's geometry is in.
    private var space: UIView? { text?.textInputView ?? text }

    /// Whether a point of the text input's is on selected text that can be dragged.
    ///
    /// QUIRK: only text that is being edited, or selected in a view that cannot be, is dragged, and never secure text:
    /// before the text is first responder a drag of its selection has no items. Observed as the rest of this file.
    func isOnDraggableText(_ point: CGPoint) -> Bool {
        guard let text, drag.isEnabled, text.isFirstResponder, !text.keepsTextSecret, let range = text.selectedTextRange, !range.isEmpty else { return false }
        return text.selectionRects(for: range).contains { $0.rect.contains(point) }
    }

    private func offset(at point: CGPoint) -> Int {
        guard let text, let position = text.closestPosition(to: point) else { return 0 }
        return text.offset(from: text.beginningOfDocument, to: position)
    }

    private func position(_ offset: Int) -> UITextPosition? { text.flatMap { $0.position(from: $0.beginningOfDocument, offset: offset) } }

    /// The preview of the dragged span at its place.
    private func preview(of span: TextSpan) -> UITargetedDragPreview? {
        guard let text, let space, let start = position(span.location), let end = position(span.end), let range = text.textRange(from: start, to: end),
              let image = text.dragPicture(of: span, plainColors: text.textDragOptions.contains(.stripTextColorFromPreviews)) else { return nil }
        let rects = text.selectionRects(for: range).map(\.rect).filter { !$0.isNull && !$0.isEmpty }
        let whole = rects.reduce(CGRect.null) { $0.union($1) }
        guard !whole.isNull, space.window != nil else { return nil }
        let picture = UIImageView(image: image)
        picture.frame = CGRect(origin: .zero, size: image.size)
        let lines = rects.map { NSValue(cgRect: $0.offsetBy(dx: -whole.minX, dy: -whole.minY)) }
        return UITargetedDragPreview(view: picture, parameters: UIDragPreviewParameters(textLineRects: lines),
                                     target: UIDragPreviewTarget(container: space, center: CGPoint(x: whole.midX, y: whole.midY)))
    }

    private func endDrag() {
        isDragging = false
        dragged = nil
        items = []
    }

    // MARK: The insertion bar

    /// Shows where a drop would put text.
    private func showBar(at position: Int) {
        guard let text, let space, let place = self.position(position) else { return }
        let bar = insertionBar ?? {
            let made = UIView()
            made.isUserInteractionEnabled = false
            insertionBar = made
            space.addSubview(made)
            return made
        }()
        bar.backgroundColor = text.tintColor
        bar.frame = text.caretRect(for: place)
    }

    private func hideBar() {
        insertionBar?.removeFromSuperview()
        insertionBar = nil
    }
}

extension TextDragController: UIDragInteractionDelegate {
    /// The items for the selection at a point: what the delegate makes of its text.
    private func dragItems(at point: CGPoint, _ session: any UIDragSession) -> [UIDragItem] {
        guard let text, isOnDraggableText(point), let range = text.selectedTextRange else { return [] }
        let span = text.dragState.selection
        let suggested = [UIDragItem(itemProvider: NSItemProvider(object: text.dragState.text(in: span) as NSString))]
        let request = TextDragRequest(range: range, suggested: suggested, existing: session.items, session: session)
        let made = text.textDragDelegate?.textDraggableView?(text, itemsForDrag: request) ?? suggested
        guard !made.isEmpty else { return [] }
        dragged = span
        items = made
        return made
    }

    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
        guard let space else { return [] }
        return dragItems(at: session.location(in: space), session)
    }

    func dragInteraction(_ interaction: UIDragInteraction, itemsForAddingTo session: any UIDragSession, withTouchAt point: CGPoint) -> [UIDragItem] {
        // The selection is in the drag already where this text began it.
        guard !isDragging, let text, let space else { return [] }
        return dragItems(at: text.convert(point, to: space), session)
    }

    func dragInteraction(_ interaction: UIDragInteraction, previewForLifting item: UIDragItem, session: any UIDragSession) -> UITargetedDragPreview? {
        guard let text else { return nil }
        if let made = text.textDragDelegate?.textDraggableView?(text, dragPreviewForLiftingItem: item, session: session) { return made }
        // The text is one picture, whatever items it went into.
        return items.first === item ? dragged.flatMap(preview(of:)) : nil
    }

    func dragInteraction(_ interaction: UIDragInteraction, willAnimateLiftWith animator: any UIDragAnimating, session: any UIDragSession) {
        guard let text else { return }
        text.textDragDelegate?.textDraggableView?(text, willAnimateLiftWith: animator, session: session)
        animator.addCompletion { [weak self] position in
            if position == .start { self?.endDrag() }
        }
    }

    func dragInteraction(_ interaction: UIDragInteraction, sessionWillBegin session: any UIDragSession) {
        guard let text else { return }
        isDragging = true
        text.textDragDelegate?.textDraggableView?(text, dragSessionWillBegin: session)
    }

    /// QUIRK: the preview keeps its full size; observed as the rest of this file, pinned by runTextDragTests.
    func dragInteraction(_ interaction: UIDragInteraction, prefersFullSizePreviewsFor session: any UIDragSession) -> Bool { true }

    func dragInteraction(_ interaction: UIDragInteraction, previewForCancelling item: UIDragItem, withDefault defaultPreview: UITargetedDragPreview) -> UITargetedDragPreview? {
        items.first === item ? dragged.flatMap(preview(of:)) ?? defaultPreview : defaultPreview
    }

    /// Text that was moved elsewhere is deleted here.
    /// QUIRK: the delegate that may refuse changes is not asked, and the drag is active until it has been told of the
    /// end; observed as the rest of this file.
    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, didEndWith operation: UIDropOperation) {
        guard let text else { return }
        if operation == .move, let dragged, text.takesDrops, dragged.end <= text.dragState.length {
            change(text.deletesSmartly ? text.dragState.smartDeletion(of: dragged) : dragged, to: NSAttributedString(), asking: false)
        }
        text.textDragDelegate?.textDraggableView?(text, dragSessionDidEnd: session, with: operation)
        endDrag()
    }
}

extension TextDragController: UIDropInteractionDelegate {
    /// Whether an item has text, or an address to write out.
    private func hasText(_ item: UIDragItem) -> Bool {
        item.itemRecord.provider.map { $0.canLoadObject(ofClass: NSString.self) || $0.canLoadObject(ofClass: NSURL.self) } ?? false
    }

    /// Whether the session drags this text's own selection.
    private func isOwn(_ session: any UIDropSession) -> Bool { isDragging && !items.isEmpty && session.items.contains { item in items.contains { $0 === item } } }

    /// The proposal for where the drag is; the delegate is asked again once it is over another place in the text.
    @discardableResult private func propose(_ session: any UIDropSession) -> UITextDropProposal? {
        guard let text, let space else { return nil }
        let offset = offset(at: session.location(in: space))
        if let proposed, proposed.position == offset, proposed.request.dropSession === session { return proposed.proposal }
        guard let position = position(offset) else { return nil }
        // QUIRK: text is moved within its view and copied from anywhere else; observed as the rest of this file.
        let own = isOwn(session)
        let suggested = UITextDropProposal(operation: own && session.allowsMoveOperation ? .move : .copy)
        suggested.isPrecise = text.dropsPrecisely
        let request = TextDropRequest(position: position, suggested: suggested, sameView: own, session: session)
        let made = text.textDropDelegate?.textDroppableView?(text, proposalForDrop: request) ?? suggested
        proposed = (offset, request, made)
        return made
    }

    /// QUIRK: a text that cannot be edited takes no drop, without the delegate being asked to make it editable, and the
    /// interaction of a disabled field takes them when it is asked, though hit testing passes over the field. Observed
    /// as the rest of this file.
    func dropInteraction(_ interaction: UIDropInteraction, canHandle session: any UIDropSession) -> Bool {
        guard let text, text.takesDrops else { return false }
        // A paste configuration says what is taken, text or not: the paste delegate makes text of it.
        if let types = text.pasteConfiguration?.acceptableTypeIdentifiers {
            guard session.hasItemsConforming(toTypeIdentifiers: types) else { return false }
        } else if !session.items.contains(where: hasText) { return false }
        propose(session)
        return true
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnter session: any UIDropSession) {
        guard let text else { return }
        isDropping = true
        text.textDropDelegate?.textDroppableView?(text, dropSessionDidEnter: session)
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: any UIDropSession) -> UIDropProposal {
        guard let text, let proposal = propose(session) else { return UIDropProposal(operation: .cancel) }
        text.textDropDelegate?.textDroppableView?(text, dropSessionDidUpdate: session)
        if proposal.operation == .cancel || proposal.operation == .forbidden || proposal.dropAction == .replaceAll { hideBar() }
        else if let proposed { showBar(at: proposed.position) }
        return proposal
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: any UIDropSession) {
        isDropping = false
        proposed = nil
        hideBar()
        guard let text else { return }
        text.textDropDelegate?.textDroppableView?(text, dropSessionDidExit: session)
    }

    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) {
        hideBar()
        propose(session)
        guard let text, let proposed else { return }
        let told = text.textDropDelegate?.textDroppableView?(text, willPerformDrop: proposed.request) != nil
        // The delegate that said it puts the text in has been told to.
        if proposed.proposal.dropPerformer == .delegate, told { return }
        if proposed.request.isSameView, proposed.proposal.operation == .move, proposed.proposal.useFastSameViewOperations, let dragged {
            // QUIRK: the text then takes no space along and is selected in its new place, and only the selection's change
            // is told of; observed as the rest of this file.
            self.dragged = nil
            text.moveForDrag(dragged, to: proposed.position)
            return
        }
        let action = proposed.proposal.dropAction, id = UUID()
        loading[id] = proposed.position
        text.pastedTexts(of: session.items) { [weak self] in
            guard let self, let position = loading.removeValue(forKey: id) else { return }
            insert($0, action, at: position)
        }
    }

    /// Changes the text, and moves along what is still being dragged from it and where the drops go that still load.
    private func change(_ span: TextSpan, to replacement: NSAttributedString, asking: Bool) {
        follow(span) { $0.changeForDrag(span, to: replacement, asking: asking) }
    }

    /// Changes the text at a span and moves along what depends on places after it.
    private func follow(_ span: TextSpan, _ change: (any DraggableText) -> Void) {
        guard let text else { return }
        let length = text.dragState.length
        change(text)
        let growth = text.dragState.length - length
        // Nothing changed, or as much went in as came out.
        guard growth != 0 else { return }
        if let own = dragged, span.end <= own.location { dragged = TextSpan(location: own.location + growth, length: own.length) }
        loading = loading.mapValues { $0 >= span.end ? $0 + growth : min($0, span.location) }
    }

    /// Puts dropped texts in, as one, or has the paste delegate do that.
    /// QUIRK: the delegate that may refuse changes is not asked where the paste delegate puts the text in, and what that
    /// one answers is selected; observed as the rest of this file, pinned by runTextPasteTests.
    private func insert(_ texts: [NSAttributedString], _ action: UITextDropProposal.Action, at position: Int) {
        guard let text, !texts.isEmpty else { return }
        let length = text.dragState.length
        var span = TextSpan(location: min(position, length), length: 0)
        switch action {
        case .replaceAll: span = TextSpan(location: 0, length: length)
        case .replaceSelection where text.isFirstResponder && !text.dragState.selection.isEmpty: span = text.dragState.selection
        default: break
        }
        text.selectForDrop(span)
        let range = TextSpanRange(span), dropped = text.combined(texts, for: range)
        if text.dragExtras.pasteDelegate?.responds(to: #selector(UITextPasteDelegate.textPasteConfigurationSupporting(_:performPasteOf:to:))) == true {
            follow(span) { text in
                guard let selected = text.pasteByDelegate(dropped, to: range) as? TextSpanRange else { return }
                // QUIRK: the insertion point goes to the end of the range the delegate gives, and nothing is selected; observed
                // on Mac Catalyst 27.0, pinned by runTextPasteTests.
                text.selectForDrop(TextSpan(location: selected.span.end, length: 0))
            }
        } else if dropped.length > 0 { change(span, to: dropped, asking: true) }
    }

    func dropInteraction(_ interaction: UIDropInteraction, previewForDropping item: UIDragItem, withDefault defaultPreview: UITargetedDragPreview) -> UITargetedDragPreview? {
        guard let text, let space, let proposed, let place = self.position(min(proposed.position, text.dragState.length)) else { return defaultPreview }
        let bar = text.caretRect(for: place)
        let target = defaultPreview.retargetedPreview(with: UIDragPreviewTarget(container: space, center: CGPoint(x: bar.midX, y: bar.midY)))
        guard let made = text.textDropDelegate?.textDroppableView?(text, previewForDroppingAllItemsWithDefault: target) else { return target }
        return made
    }

    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnd session: any UIDropSession) {
        isDropping = false
        proposed = nil
        hideBar()
        guard let text else { return }
        text.textDropDelegate?.textDroppableView?(text, dropSessionDidEnd: session)
    }
}

// MARK: The texts

extension UITextField: DraggableText, UndoableText {
    @nonobjc final var dragExtras: TextEditingExtras { extras }
    @nonobjc final var dragState: TextEditingState { input.editing }
    @nonobjc final var keepsTextSecret: Bool { input.traits.secure }
    @nonobjc final var deletesSmartly: Bool { input.traits.smartInsertDelete != .no }
    @nonobjc final var takesDrops: Bool { true }
    @nonobjc final var dropsPrecisely: Bool { false }

    @nonobjc final func dragPicture(of span: TextSpan, plainColors: Bool) -> UIImage? {
        let part = NSMutableAttributedString(attributedString: field.content.attributedSubstring(from: NSRange(location: span.location, length: span.length)))
        return picture(ofDraggedText: part, plainColors: plainColors)
    }

    @nonobjc final func selectForDrop(_ span: TextSpan) { selectSpan(span) }

    @nonobjc final var pasteAttributes: [NSAttributedString.Key: Any] { typingAttributes ?? plainAttributes() }

    /// QUIRK: a field takes no more than the letters of dropped text, also where a person may change how they look, and
    /// also where the paste delegate gave them attributes; observed as the rest of this file, pinned by runTextPasteTests.
    @nonobjc final func changeForDrag(_ span: TextSpan, to text: NSAttributedString, asking: Bool) {
        let text = singleLinePaste(Self.withoutAttachments(text.string))
        if asking {
            let range = NSRange(location: span.location, length: span.length)
            guard field.delegate?.textField?(self, shouldChangeCharactersIn: range, replacementString: text) ?? true,
                  field.owner?.fieldShouldChange(range, to: text) ?? true else { return }
        }
        apply(input.editing.replace(span, with: text))
        if asking { selectSpan(TextSpan(location: span.location + text.utf16.count, length: 0)) }
    }

    @nonobjc final func moveForDrag(_ span: TextSpan, to position: Int) {
        guard input.editing.move(span, to: position) else { return }
        field.content = field.unshrunk.map(NSMutableAttributedString.init(attributedString:)) ?? field.content
        field.unshrunk = nil
        field.shrunkFont = nil
        field.content.move(span, to: position)
        invalidateIntrinsicContentSize()
        extras.pointing?.changed()
        setNeedsLayout()
        setNeedsDisplay()
    }
}

extension UITextView: DraggableText, UndoableText {
    @nonobjc final var dragExtras: TextEditingExtras { extras }
    @nonobjc final var dragState: TextEditingState { input.editing }
    @nonobjc final var keepsTextSecret: Bool { input.traits.secure }
    @nonobjc final var deletesSmartly: Bool { input.traits.smartInsertDelete != .no }
    @nonobjc final var takesDrops: Bool { textView.editable }
    @nonobjc final var dropsPrecisely: Bool { true }

    @nonobjc final func dragPicture(of span: TextSpan, plainColors: Bool) -> UIImage? {
        let range = NSRange(location: span.location, length: span.length)
        guard plainColors else { return UITextDragPreviewRenderer(layoutManager: drawingLayoutManager, range: range).image }
        // The same lines, laid out again without their colors.
        let storage = NSTextStorage(attributedString: textView.storage), manager = NSLayoutManager(), container = NSTextContainer(size: textView.container.size)
        storage.removeAttribute(.foregroundColor, range: NSRange(location: 0, length: storage.length))
        container.lineFragmentPadding = textView.container.lineFragmentPadding
        container.exclusionPaths = textView.container.exclusionPaths
        storage.addLayoutManager(manager)
        manager.addTextContainer(container)
        return withExtendedLifetime(storage) { UITextDragPreviewRenderer(layoutManager: manager, range: range).image }
    }

    @nonobjc final func selectForDrop(_ span: TextSpan) { selectedTextRange = TextSpanRange(span) }

    @nonobjc final var pasteAttributes: [NSAttributedString.Key: Any] { typingAttributes }

    @nonobjc final func changeForDrag(_ span: TextSpan, to attributed: NSAttributedString, asking: Bool) {
        let text = attributed.string
        if asking, !(delegate?.textView?(self, shouldChangeTextIn: NSRange(location: span.location, length: span.length), replacementText: text) ?? true) { return }
        let change = input.editing.replace(span, with: text)
        if asking { input.editing.select(TextSpan(location: span.location + text.utf16.count, length: 0)) }
        apply(change, attributed: attributed)
        // A view that is not being edited tells of dropped text all the same.
        guard !textView.editing else { return }
        delegate?.textViewDidChangeSelection?(self)
        delegate?.textViewDidChange?(self)
        NotificationCenter.default.post(name: UITextView.textDidChangeNotification, object: self)
    }

    @nonobjc final func moveForDrag(_ span: TextSpan, to position: Int) {
        guard input.editing.move(span, to: position) else { return }
        textView.storage.beginEditing()
        textView.storage.move(span, to: position)
        textView.storage.endEditing()
        textChanged()
        extras.pointing?.changed()
        delegate?.textViewDidChangeSelection?(self)
    }
}

extension NSMutableAttributedString {
    /// Moves a span to a position outside it.
    fileprivate func move(_ span: TextSpan, to position: Int) {
        let range = NSRange(location: span.location, length: span.length)
        let part = attributedSubstring(from: range)
        deleteCharacters(in: range)
        insert(part, at: position > span.end ? position - span.length : position)
    }
}

/// A picture of text on one line, the size it is drawn at.
private func picture(ofDraggedText text: NSMutableAttributedString, plainColors: Bool) -> UIImage? {
    if plainColors { text.removeAttribute(.foregroundColor, range: NSRange(location: 0, length: text.length)) }
    let size = text.size()
    guard size.width > 0, size.height > 0 else { return nil }
    return UIGraphicsImageRenderer(size: size).image { _ in text.draw(at: .zero) }
}
