import Foundation
import CoreGraphics
import ObjectiveC

// NSTextAttachment and its view provider: what an attachment holds, the
// size it takes on a line, and the provider classes registered by file type.

@objc @implementation
extension NSTextAttachment {
    @nonobjc final var data: Data?
    @nonobjc final var type: String?
    @nonobjc final var picture: UIImage?
    @nonobjc final var rect = CGRect.zero
    @nonobjc final var wrapper: FileWrapper?
    @nonobjc final var padding: CGFloat = 0
    @nonobjc final var allowsView = true

    @objc(initWithData:ofType:) init(data contentData: Data?, ofType uti: String?) {
        data = contentData
        type = uti
        super.init()
    }

    @objc override convenience init() { self.init(data: nil, ofType: nil) }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        data = coder.decodeObject(of: NSData.self, forKey: "UIAttachmentContents") as Data?
        type = coder.decodeObject(of: NSString.self, forKey: "UIAttachmentFileType") as String?
        picture = coder.decodeObject(of: UIImage.self, forKey: "UIAttachmentImage")
        if let parts = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "UIAttachmentBounds") as? [Double], parts.count == 4 {
            rect = CGRect(x: parts[0], y: parts[1], width: parts[2], height: parts[3])
        }
        padding = CGFloat(coder.decodeDouble(forKey: "UIAttachmentLineLayoutPadding"))
        allowsView = coder.containsValue(forKey: "UIAttachmentAllowsView") ? coder.decodeBool(forKey: "UIAttachmentAllowsView") : true
        super.init()
    }

    @objc var contents: Data? {
        get { data }
        set { data = newValue }
    }

    @objc var fileType: String? {
        get { type }
        set { type = newValue }
    }

    @objc var image: UIImage? {
        get { picture }
        set { picture = newValue }
    }

    @objc var bounds: CGRect {
        get { rect }
        set { rect = newValue }
    }

    @objc var fileWrapper: FileWrapper? {
        get { wrapper }
        set { wrapper = newValue }
    }

    @objc var lineLayoutPadding: CGFloat {
        get { padding }
        set { padding = newValue }
    }

    @objc var allowsTextAttachmentView: Bool {
        get { allowsView }
        set { allowsView = newValue }
    }

    /// QUIRK: an attachment that allows a view reports using one, with or without a provider for its type; observed
    /// on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var usesTextAttachmentView: Bool { allowsView }

    @objc(textAttachmentViewProviderClassForFileType:) class func textAttachmentViewProviderClass(forFileType fileType: String) -> AnyClass? {
        AttachmentProviders.shared.withLock { $0[fileType] }
    }

    @objc(registerTextAttachmentViewProviderClass:forFileType:) class func registerViewProviderClass(_ textAttachmentViewProviderClass: AnyClass, forFileType fileType: String) {
        AttachmentProviders.shared.withLock { $0[fileType] = textAttachmentViewProviderClass }
    }

    // MARK: Layout

    @objc(imageForBounds:attributes:location:textContainer:) func image(forBounds bounds: CGRect, attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?) -> UIImage? {
        picture
    }

    @objc(attachmentBoundsForAttributes:location:textContainer:proposedLineFragment:position:) func attachmentBounds(forAttributes attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        lineBounds
    }

    /// A provider of the class registered for the file type, when the attachment allows a view.
    @objc(viewProviderForParentView:location:textContainer:) func viewProvider(forParentView parentView: UIView?, location: any NSTextLocation, textContainer: NSTextContainer?) -> NSTextAttachmentViewProvider? {
        guard allowsView, let type, let providerClass = NSTextAttachment.textAttachmentViewProviderClass(forFileType: type),
              providerClass is NSTextAttachmentViewProvider.Type else { return nil }
        return AttachmentProviders.make(providerClass, attachment: self, parentView: parentView,
                                        layoutManager: textContainer?.textLayoutManager, location: location)
    }

    @objc(imageForBounds:textContainer:characterIndex:) func image(forBounds imageBounds: CGRect, textContainer: NSTextContainer?, characterIndex charIndex: UInt) -> UIImage? {
        picture
    }

    @objc(attachmentBoundsForTextContainer:proposedLineFragment:glyphPosition:characterIndex:) func attachmentBounds(for textContainer: NSTextContainer?, proposedLineFragment lineFrag: CGRect, glyphPosition position: CGPoint, characterIndex charIndex: UInt) -> CGRect {
        lineBounds
    }

    /// The bounds set, or the picture's size at the baseline when none were.
    @nonobjc final var lineBounds: CGRect {
        if rect != .zero { return rect }
        return CGRect(origin: .zero, size: picture?.size ?? .zero)
    }

    // MARK: Coding

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let data { coder.encode(data as NSData, forKey: "UIAttachmentContents") }
        if let type { coder.encode(type as NSString, forKey: "UIAttachmentFileType") }
        if let picture { coder.encode(picture, forKey: "UIAttachmentImage") }
        coder.encode([rect.origin.x, rect.origin.y, rect.width, rect.height].map(Double.init) as NSArray, forKey: "UIAttachmentBounds")
        coder.encode(Double(padding), forKey: "UIAttachmentLineLayoutPadding")
        coder.encode(allowsView, forKey: "UIAttachmentAllowsView")
    }
}

/// The view provider classes, by file type.
enum AttachmentProviders {
    static let shared = Locked<[String: AnyClass]>([:])

    private typealias Initializer = @convention(c) (AnyObject, Selector, NSTextAttachment, UIView?, NSTextLayoutManager?, AnyObject) -> Unmanaged<NSTextAttachmentViewProvider>?

    /// A provider of a registered class, made through its designated initializer, which a subclass may override.
    static func make(_ providerClass: AnyClass, attachment: NSTextAttachment, parentView: UIView?, layoutManager: NSTextLayoutManager?,
                     location: any NSTextLocation) -> NSTextAttachmentViewProvider? {
        let initializer = #selector(NSTextAttachmentViewProvider.init(textAttachment:parentView:textLayoutManager:location:))
        guard let made = (providerClass as AnyObject).perform(NSSelectorFromString("alloc")),
              let implementation = class_getMethodImplementation(providerClass, initializer) else { return nil }
        // alloc hands over one reference, which the initializer takes and gives back.
        let call = unsafeBitCast(implementation, to: Initializer.self)
        return call(made.takeUnretainedValue(), initializer, attachment, parentView, layoutManager, location)?.takeRetainedValue()
    }
}

@objc(NSAttributedStringAttachmentQueries) @implementation
extension NSAttributedString {
    @objc(containsAttachmentsInRange:) func containsAttachments(in range: NSRange) -> Bool {
        var found = false
        enumerateAttribute(TextKeys.attachment, in: range, options: []) { value, _, stop in
            if value != nil { found = true; stop.pointee = true }
        }
        return found
    }
}

@objc @implementation
extension NSTextAttachmentViewProvider {
    @nonobjc final let textLocation: any NSTextLocation
    @nonobjc final var providedView: UIView?
    @nonobjc final var tracksBounds = false

    @objc(initWithTextAttachment:parentView:textLayoutManager:location:) init(textAttachment: NSTextAttachment, parentView: UIView?, textLayoutManager: NSTextLayoutManager?, location: any NSTextLocation) {
        self.textAttachment = textAttachment
        self.textLayoutManager = textLayoutManager
        textLocation = location
        super.init()
    }

    @objc private(set) weak var textAttachment: NSTextAttachment?
    @objc private(set) weak var textLayoutManager: NSTextLayoutManager?
    @objc var location: any NSTextLocation { textLocation }

    /// QUIRK: the view is nil until a subclass makes one, and asking for it does not load it; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc var view: UIView? {
        get { providedView }
        set { providedView = newValue }
    }

    @objc func loadView() {}

    @objc var tracksTextAttachmentViewBounds: Bool {
        get { tracksBounds }
        set { tracksBounds = newValue }
    }

    @objc(attachmentBoundsForAttributes:location:textContainer:proposedLineFragment:position:) func attachmentBounds(forAttributes attributes: [NSAttributedString.Key: Any], location: any NSTextLocation, textContainer: NSTextContainer?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        if tracksBounds, let providedView { return CGRect(origin: .zero, size: providedView.bounds.size) }
        return textAttachment?.lineBounds ?? .zero
    }
}
