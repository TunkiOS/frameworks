#if os(macOS)
import Foundation

// The provider of an attachment's view in TextKit 2. It keeps what it was
// made with; subclasses make the view in loadView. Defaults were read from
// macOS 27.0.1 and are pinned by TextKit2Tests.

@objc @implementation
extension NSTextAttachmentViewProvider {
    private var place: any NSTextLocation
    private var shown: NSView?
    private var tracks = false

    @objc(initWithTextAttachment:parentView:textLayoutManager:location:)
    init(textAttachment: NSTextAttachment, parentView: NSView?, textLayoutManager: NSTextLayoutManager?, location: any NSTextLocation) {
        self.textAttachment = textAttachment
        self.textLayoutManager = textLayoutManager
        place = location
        super.init()
    }

    @objc private(set) weak var textAttachment: NSTextAttachment?
    @objc private(set) weak var textLayoutManager: NSTextLayoutManager?
    @objc var location: any NSTextLocation { place }

    @objc var view: NSView? {
        get { shown }
        set { shown = newValue }
    }

    @objc func loadView() {}

    @objc var tracksTextAttachmentViewBounds: Bool {
        get { tracks }
        set { tracks = newValue }
    }

    @objc(attachmentBoundsForAttributes:location:textContainer:proposedLineFragment:position:)
    func attachmentBounds(for attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        guard tracks, let shown else { return .zero }
        return CGRect(origin: .zero, size: shown.frame.size)
    }
}
#endif
