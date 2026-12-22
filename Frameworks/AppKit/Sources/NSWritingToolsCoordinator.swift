#if os(macOS)
import AppKitPrivate
import CoreGraphics
import Foundation

// The coordinator keeps the view's requests and the contexts it hands over;
// sessions belong to the Writing Tools service (AppKitPrivate's
// TextServices.writingTools), and without one it stays inactive.

@objc @implementation
extension NSWritingToolsCoordinator.AnimationParameters {
    private var length: CGFloat = 0
    private var wait: CGFloat = 0

    /// The length.
    @objc var duration: CGFloat { length }
    /// The wait before it starts.
    @objc var delay: CGFloat { wait }
    /// The progress callback.
    @objc var progressHandler: ((Float) -> Void)?
    /// The completion callback.
    @objc var completionHandler: (() -> Void)?
}

@objc @implementation
extension NSWritingToolsCoordinator.Context {
    private var text = NSAttributedString()
    private var part = NSRange(location: 0, length: 0)
    private var resolved = NSRange(location: 0, length: 0)
    private var uuid = NSUUID()

    /// Keeps the text and the range; a new identifier is made.
    @objc(initWithAttributedString:range:) init(attributedString: NSAttributedString, range: NSRange) {
        text = attributedString.copy() as! NSAttributedString
        part = range
        resolved = range
        super.init()
    }

    /// The text.
    @objc var attributedString: NSAttributedString { text }
    /// The range to work on.
    @objc var range: NSRange { part }
    /// The identifier.
    @objc var identifier: UUID { uuid as UUID }
    /// The range worked on.
    @objc var resolvedRange: NSRange { resolved }

    /// The view replaced characters of the text: the text changes and the ranges move with it.
    @nonobjc final func replace(_ range: NSRange, with replacement: NSAttributedString) {
        guard NSMaxRange(range) <= text.length else { return }
        let edited = NSMutableAttributedString(attributedString: text)
        edited.replaceCharacters(in: range, with: replacement)
        text = edited
        let delta = replacement.length - range.length
        func moved(_ r: NSRange) -> NSRange {
            if NSMaxRange(range) <= r.location { return NSRange(location: r.location + delta, length: r.length) }
            if range.location >= NSMaxRange(r) { return r }
            return NSRange(location: r.location, length: max(r.length + delta, 0))
        }
        part = moved(part)
        resolved = moved(resolved)
    }
}

@objc @implementation
extension NSWritingToolsCoordinator {
    private var preferred = NSWritingToolsBehavior.default
    private var preferredOptions = NSWritingToolsResultOptions(rawValue: 0)
    private var markers = false
    private var current = NSWritingToolsCoordinator.State.inactive
    private var animations: Set<UUID> = []
    @nonobjc private var contexts: [NSWritingToolsCoordinator.Context] = []

    /// Whether the Writing Tools service is present.
    @objc class var isWritingToolsAvailable: Bool { TextServices.writingTools.isAvailable }

    /// A coordinator for the delegate.
    @objc(initWithDelegate:) init(delegate: (any NSWritingToolsCoordinatorDelegate)?) {
        self.delegate = delegate
        super.init()
    }

    /// The delegate.
    @objc private(set) weak var delegate: (any NSWritingToolsCoordinatorDelegate)?
    /// The view the coordinator was given to; read through `view` (TextUnretainedReferences.m).
    @objc(_compatWritingToolsView) private weak var attachedView: NSView?
    /// The view effects go in.
    @objc weak var effectContainerView: NSView?
    /// The view decorations go in.
    @objc weak var decorationContainerView: NSView?

    /// Records the view the coordinator was given to.
    @nonobjc final func attach(to view: NSView?) { attachedView = view }

    /// The session's state.
    @objc var state: NSWritingToolsCoordinator.State { current }

    /// Ends the session: the delegate hears of the change, and the contexts are let go.
    @objc func stopWritingTools() {
        guard current != .inactive else { return }
        delegate?.writingToolsCoordinator?(self, willChangeTo: .inactive) {}
        current = .inactive
        contexts.removeAll()
        animations.removeAll()
    }

    /// The experience asked for.
    @objc var preferredBehavior: NSWritingToolsBehavior {
        get { preferred }
        set { preferred = newValue }
    }

    /// None without the service; the complete experience for the default.
    @objc var behavior: NSWritingToolsBehavior {
        guard NSWritingToolsCoordinator.isWritingToolsAvailable else { return .none }
        return preferred == .default ? .complete : preferred
    }

    /// The result kinds asked for.
    @objc var preferredResultOptions: NSWritingToolsResultOptions {
        get { preferredOptions }
        set { preferredOptions = newValue }
    }

    /// Every kind for the default, otherwise those asked for.
    @objc var resultOptions: NSWritingToolsResultOptions {
        preferredOptions.rawValue == 0 ? [.plainText, .richText, .list, .table] : preferredOptions
    }

    /// Whether list markers are handed over.
    @objc var includesTextListMarkers: Bool {
        get { markers }
        set { markers = newValue }
    }

    /// Changes the text of the context with the identifier, when the coordinator holds it.
    @objc(updateRange:withText:reason:forContextWithIdentifier:)
    func updateRange(_ range: NSRange, with replacementText: NSAttributedString, reason: NSWritingToolsCoordinator.TextUpdateReason, forContextWithIdentifier contextID: UUID) {
        contexts.first { $0.identifier == contextID }?.replace(range, with: replacementText)
    }

    /// Nothing is drawn here to follow the text.
    @objc(updateForReflowedTextInContextWithIdentifier:) func updateForReflowedTextInContextWithIdentifier(_ contextID: UUID) {}

    /// A new animation identifier, kept until cancelled; nil without the service.
    @objc(startTextAnimation:forRange:inContext:writingDirection:)
    func startTextAnimation(_ textAnimation: NSWritingToolsCoordinator.TextAnimation, for range: NSRange, in context: NSWritingToolsCoordinator.Context, writingDirection: NSWritingDirection) -> UUID? {
        guard NSWritingToolsCoordinator.isWritingToolsAvailable else { return nil }
        if !contexts.contains(where: { $0 === context }) { contexts.append(context) }
        let id = UUID()
        animations.insert(id)
        return id
    }

    /// Forgets the animations.
    @objc(cancelTextAnimationsWithIdentifiers:) func cancelTextAnimations(identifiers: [UUID]) {
        animations.subtract(identifiers)
    }

    /// Whether the presentation could be shown: only with the service, for a range inside the context.
    @objc(showGrammarPresentationForRange:inContext:) func showGrammarPresentation(for range: NSRange, in context: NSWritingToolsCoordinator.Context) -> Bool {
        NSWritingToolsCoordinator.isWritingToolsAvailable && NSMaxRange(range) <= context.attributedString.length
    }
}

@objc @implementation
extension NSTextPreview {
    private var image: CGImage
    private var frame: NSRect
    private var rects: [NSValue]

    /// Keeps the picture, the frame and the rectangles.
    @objc(initWithSnapshotImage:presentationFrame:candidateRects:) init(snapshotImage: CGImage, presentationFrame: NSRect, candidateRects: [NSValue]) {
        image = snapshotImage
        frame = presentationFrame
        rects = candidateRects
        super.init()
    }

    /// Keeps the picture and the frame, with no rectangles.
    @objc(initWithSnapshotImage:presentationFrame:) convenience init(snapshotImage: CGImage, presentationFrame: NSRect) {
        self.init(snapshotImage: snapshotImage, presentationFrame: presentationFrame, candidateRects: [])
    }

    /// The picture.
    @objc var previewImage: CGImage { image }
    /// The frame.
    @objc var presentationFrame: NSRect { frame }
    /// The rectangles.
    @objc var candidateRects: [NSValue] { rects }
}
#endif
