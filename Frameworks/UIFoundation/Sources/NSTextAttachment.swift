import Foundation
import CoreGraphics
import ObjectiveC
import UniformTypeIdentifiers

// NSTextAttachment and its view provider: what an attachment holds, the size
// it takes on a line, and the provider classes registered by file type. The
// image, the view, the text container and the layout manager are objects of
// AppKit's or UIKit's classes, whichever the process has: see Kit.swift.
//
// The behaviour was read from the system's on macOS 27.0.1 and Mac Catalyst
// 27.0, which are alike except where a comment says so, and is pinned by
// TextAttachmentTests, AppKit's TextBlockTests (the cell and the picture) and
// the two frameworks' SharedClassTests (the views).

@objc @implementation
extension NSTextAttachment {
    @nonobjc private var data: Data?
    @nonobjc private var type: String?
    @nonobjc private var picture: AnyObject?
    @nonobjc private var rect = CGRect.zero
    /// The file that was set, or the one made of the data.
    @nonobjc private var wrapper: FileWrapper?
    @nonobjc private var padding: CGFloat = 0
    @nonobjc private var allowsView = true
    @nonobjc private var cell: AnyObject?

    @objc(initWithData:ofType:) init(data contentData: Data?, ofType uti: String?) {
        data = contentData
        type = uti
        super.init()
    }

    @objc override convenience init() { self.init(data: nil, ofType: nil) }

    @objc(initWithFileWrapper:) convenience init(fileWrapper: FileWrapper?) {
        self.init(data: nil, ofType: nil)
        self.fileWrapper = fileWrapper
    }

    // MARK: Coding

    /// Reads the data, its type, the picture, the file, the padding and whether a view is allowed.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        data = coder.decodeObject(of: NSData.self, forKey: "NS.contents") as Data?
        type = coder.decodeObject(of: NSString.self, forKey: "NS.fileType") as String?
        picture = coder.decodeObject(of: Kit.classes(named: ["NSImage", "UIImage"]), forKey: "NS.image") as AnyObject?
        wrapper = coder.decodeObject(of: FileWrapper.self, forKey: "NSFileWrapper")
        if type == nil { type = Self.type(of: wrapper) }
        padding = CGFloat(coder.decodeDouble(forKey: "NS.lineLayoutPadding"))
        allowsView = !coder.containsValue(forKey: "NS.allowsTextAttachmentView") || coder.decodeBool(forKey: "NS.allowsTextAttachmentView")
        super.init()
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes what is set; the file is written even when there is none, as nothing.
    /// QUIRK: the bounds are not written, and the data and the type are written only together: the type of a file is
    /// left out, and read from the file's name again. Observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by
    /// TextAttachmentTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let data, let type {
            coder.encode(data as NSData, forKey: "NS.contents")
            coder.encode(type as NSString, forKey: "NS.fileType")
        }
        if let picture { coder.encode(picture, forKey: "NS.image") }
        coder.encode(fileWrapper, forKey: "NSFileWrapper")
        if padding != 0 { coder.encode(Double(padding), forKey: "NS.lineLayoutPadding") }
        if !allowsView { coder.encode(false, forKey: "NS.allowsTextAttachmentView") }
    }

    // MARK: What it holds

    // QUIRK: an attachment holds one thing at a time, and what is set takes the
    // place of the rest. Data takes the place of the picture and the file, and
    // keeps the type. A file takes that of the picture, the data and the type,
    // and a picture that of the data, the type and the file. A type, nil or
    // not, takes that of the picture and, unless it is the one before, of the
    // file. Taking away the data or the picture takes nothing else away, and
    // taking away the file takes its type too. Observed on macOS 27.0.1 and Mac
    // Catalyst 27.0 by setting these in every order, pinned by
    // TextAttachmentTests and AppKit's TextBlockTests.

    @objc var contents: Data? {
        get { data }
        set {
            if newValue != nil { picture = nil }
            if newValue != nil || data != nil { wrapper = nil }
            data = newValue
        }
    }

    @objc var fileType: String? {
        get { type }
        set {
            guard newValue != type || picture != nil else { return }
            type = newValue
            picture = nil
            wrapper = nil
        }
    }

    /// QUIRK: an attachment with data and a type has a file made of them, named "Attachment" with the type's
    /// extension, which setting nil does not take away, and one with data alone has none. Observed on macOS 27.0.1 and
    /// Mac Catalyst 27.0, pinned by TextAttachmentTests.
    @objc var fileWrapper: FileWrapper? {
        get {
            if wrapper == nil, let data, let type {
                let made = FileWrapper(regularFileWithContents: data)
                made.preferredFilename = ["Attachment", UTType(type)?.preferredFilenameExtension].compactMap { $0 }.joined(separator: ".")
                wrapper = made
            }
            return wrapper
        }
        set {
            // Without data, the file there is was set, and its type is its own.
            guard newValue != nil || (wrapper != nil && data == nil) else { return }
            data = nil
            if newValue !== wrapper { type = Self.type(of: newValue) }
            wrapper = newValue
            if newValue != nil { picture = nil }
        }
    }

    /// The type a file's name stands for by its extension, or nil without one.
    @nonobjc private static func type(of file: FileWrapper?) -> String? {
        let suffix = (file?.preferredFilename as NSString?)?.pathExtension ?? ""
        return suffix.isEmpty ? nil : UTType(filenameExtension: suffix)?.identifier
    }

    @objc var image: Any? {
        get { picture }
        set {
            picture = newValue as AnyObject?
            guard picture != nil else { return }
            data = nil
            type = nil
            wrapper = nil
        }
    }

    @objc var bounds: CGRect {
        get { rect }
        set { rect = newValue }
    }

    /// QUIRK: an attachment makes a cell when asked for one, also after nil was set, unless it has data; one with a
    /// picture answers nil, and gives its cell again once the picture is taken away. Observed on macOS 27.0.1, pinned by
    /// AppKit's TextBlockTests.
    @objc var attachmentCell: Any? {
        get {
            guard picture == nil else { return nil }
            if cell == nil, data == nil, let type = NSClassFromString("NSTextAttachmentCell") as? NSObject.Type { attachmentCell = type.init() }
            return cell
        }
        set {
            cell = newValue as AnyObject?
            let join = NSSelectorFromString("setAttachment:")
            if let cell = cell as? NSObject, cell.responds(to: join) { cell.perform(join, with: self) }
        }
    }

    @objc var lineLayoutPadding: CGFloat {
        get { padding }
        set { padding = newValue }
    }

    // MARK: Views

    @objc var allowsTextAttachmentView: Bool {
        get { allowsView }
        set { allowsView = newValue }
    }

    /// QUIRK: an attachment that allows a view reports using one, with or without a provider for its type; observed
    /// on macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextAttachmentTests.
    @objc var usesTextAttachmentView: Bool { allowsView }

    @objc(textAttachmentViewProviderClassForFileType:) class func textAttachmentViewProviderClass(forFileType fileType: String) -> AnyClass? {
        ViewProviderClasses.shared[fileType]
    }

    @objc(registerTextAttachmentViewProviderClass:forFileType:) class func registerViewProviderClass(_ textAttachmentViewProviderClass: AnyClass, forFileType fileType: String) {
        ViewProviderClasses.shared[fileType] = textAttachmentViewProviderClass
    }

    /// A provider of the class registered for the file type, when the attachment allows a view.
    /// QUIRK: there is none for a container that is in no TextKit 2 layout manager; observed on macOS 27.0.1 and Mac
    /// Catalyst 27.0, pinned by the two frameworks' SharedClassTests.
    @objc(viewProviderForParentView:location:textContainer:) func viewProvider(forParentView parentView: Any?, location: Any, textContainer: Any?) -> NSTextAttachmentViewProvider? {
        guard allowsView, let type, let providerClass = ViewProviderClasses.shared[type], providerClass is NSTextAttachmentViewProvider.Type,
              let container = textContainer as? NSObject, container.responds(to: NSSelectorFromString("textLayoutManager")),
              let layoutManager = container.value(forKey: "textLayoutManager") as AnyObject? else { return nil }
        return ViewProviderClasses.make(providerClass, attachment: self, parentView: parentView as AnyObject?, layoutManager: layoutManager, location: location as AnyObject)
    }

    // MARK: Layout

    // The system also gives a picture of a document, 32 points square, for an
    // attachment with nothing to show. Here such an attachment takes the room
    // and draws nothing.

    @objc(imageForBounds:attributes:location:textContainer:) func image(forBounds bounds: CGRect, attributes: [NSAttributedString.Key: Any], location: Any, textContainer: Any?) -> Any? {
        shownPicture
    }

    /// QUIRK: on macOS an attachment without data takes one point by one in TextKit 2, not the 32 by 32 it takes in
    /// TextKit 1 and, in both, on Mac Catalyst; observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextAttachmentTests.
    @objc(attachmentBoundsForAttributes:location:textContainer:proposedLineFragment:position:) func attachmentBounds(forAttributes attributes: [NSAttributedString.Key: Any], location: Any, textContainer: Any?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        lineBounds(emptySize: !Kit.isUIKit && data == nil ? 1 : 32)
    }

    @objc(imageForBounds:textContainer:characterIndex:) func image(forBounds imageBounds: CGRect, textContainer: Any?, characterIndex charIndex: UInt) -> Any? {
        shownPicture
    }

    @objc(attachmentBoundsForTextContainer:proposedLineFragment:glyphPosition:characterIndex:) func attachmentBounds(forTextContainer textContainer: Any?, proposedLineFragment lineFrag: CGRect, glyphPosition position: CGPoint, characterIndex charIndex: UInt) -> CGRect {
        lineBounds(emptySize: 32)
    }

    /// The picture set, or the one the data is.
    @nonobjc private final var shownPicture: AnyObject? {
        if let picture { return picture }
        guard let data, let type, UTType(type)?.conforms(to: .image) == true else { return nil }
        return Kit.image(data: data)
    }

    /// The bounds set, or the picture's size at the baseline when none were, or a square when there is no picture either.
    /// QUIRK: the square is 32 points; observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextAttachmentTests.
    @nonobjc private final func lineBounds(emptySize: CGFloat) -> CGRect {
        guard rect == .zero else { return rect }
        return CGRect(origin: .zero, size: Kit.size(of: shownPicture) ?? CGSize(width: emptySize, height: emptySize))
    }
}

/// The view provider classes, by file type.
private final class ViewProviderClasses: @unchecked Sendable {
    static let shared = ViewProviderClasses()
    private let lock = NSLock()
    private var classes: [String: AnyClass] = [:]

    subscript(type: String) -> AnyClass? {
        get { lock.withLock { classes[type] } }
        set { lock.withLock { classes[type] = newValue } }
    }

    private typealias Initializer = @convention(c) (AnyObject, Selector, NSTextAttachment, AnyObject?, AnyObject?, AnyObject) -> Unmanaged<NSTextAttachmentViewProvider>?

    /// A provider of a registered class, made through its designated initializer, which a subclass may override.
    static func make(_ providerClass: AnyClass, attachment: NSTextAttachment, parentView: AnyObject?, layoutManager: AnyObject?, location: AnyObject) -> NSTextAttachmentViewProvider? {
        let initializer = NSSelectorFromString("initWithTextAttachment:parentView:textLayoutManager:location:")
        guard let made = (providerClass as AnyObject).perform(NSSelectorFromString("alloc")),
              let implementation = class_getMethodImplementation(providerClass, initializer) else { return nil }
        // alloc hands over one reference, which the initializer takes and gives back.
        let call = unsafeBitCast(implementation, to: Initializer.self)
        return call(made.takeUnretainedValue(), initializer, attachment, parentView, layoutManager, location)?.takeRetainedValue()
    }
}

@objc @implementation
extension NSTextAttachmentViewProvider {
    @nonobjc private let place: AnyObject
    @nonobjc private var shown: AnyObject?
    @nonobjc private var tracks = false

    @objc(initWithTextAttachment:parentView:textLayoutManager:location:) init(textAttachment: NSTextAttachment, parentView: Any?, textLayoutManager: Any?, location: Any) {
        self.textAttachment = textAttachment
        self.textLayoutManager = textLayoutManager as AnyObject?
        place = location as AnyObject
        super.init()
    }

    @objc private(set) weak var textAttachment: NSTextAttachment?
    @objc private(set) weak var textLayoutManager: AnyObject?
    @objc var location: Any { place }

    /// QUIRK: asking for the view loads it; observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by the two
    /// frameworks' SharedClassTests.
    @objc var view: Any? {
        get {
            if shown == nil { loadView() }
            return shown
        }
        set { shown = newValue as AnyObject? }
    }

    @objc func loadView() {}

    @objc var tracksTextAttachmentViewBounds: Bool {
        get { tracks }
        set { tracks = newValue }
    }

    /// The room the view asks for, at the line's start; asking loads the view.
    /// QUIRK: the size is the view's intrinsic one, -1 where it has none, and neither its frame nor the attachment's
    /// bounds, whether or not the bounds follow the view; without a view it is zero. Observed on macOS 27.0.1 and Mac
    /// Catalyst 27.0, pinned by the two frameworks' SharedClassTests.
    @objc(attachmentBoundsForAttributes:location:textContainer:proposedLineFragment:position:) func attachmentBounds(forAttributes attributes: [NSAttributedString.Key: Any], location: Any, textContainer: Any?, proposedLineFragment: CGRect, position: CGPoint) -> CGRect {
        guard let view = view as? NSObject, let size = view.value(forKey: "intrinsicContentSize") as? CGSize else { return .zero }
        return CGRect(origin: .zero, size: size)
    }
}
