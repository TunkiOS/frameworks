#if os(macOS)
import Foundation

// Text attachments: an image, or data or a file, that stands in for one
// character. The cell that draws an attachment is made when first asked for.
// The defaults were read from the system's AppKit (macOS 27.0.1) and are
// pinned by TextBlockTests.

/// The view provider classes registered by file type; none to begin with, as on the system (macOS 27.0.1).
nonisolated(unsafe) private var viewProviderClasses: [String: AnyClass] = [:]

@objc @implementation
extension NSTextAttachment {
    private var attachedImage: NSImage?
    private var attachedBounds = NSRect.zero
    private var attachedContents: Data?
    private var attachedType: String?
    private var attachedWrapper: FileWrapper?
    private var cellValue: (any NSTextAttachmentCellProtocol)?
    private var cellMade = false
    private var padding: CGFloat = 0
    private var allowsView = true

    /// Makes an attachment with no image.
    @objc override init() { super.init() }

    /// Reads an attachment from an archive: its data and type, or its file.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        attachedContents = coder.decodeObject(of: NSData.self, forKey: "NS.contents") as Data?
        attachedType = coder.decodeObject(of: NSString.self, forKey: "NS.fileType") as String?
        attachedWrapper = coder.decodeObject(of: FileWrapper.self, forKey: "NSFileWrapper")
        super.init()
    }

    /// Writes the attachment's data, type and file.
    /// QUIRK: the bounds and the image are not archived; observed on macOS 27.0, pinned by NibStateTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encodePresent(attachedContents, forKey: "NS.contents")
        coder.encodePresent(attachedType, forKey: "NS.fileType")
        coder.encode(fileWrapper, forKey: "NSFileWrapper")
    }

    /// Attachments archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// An attachment of the data and its type.
    @objc(initWithData:ofType:) init(data contentData: Data?, ofType uti: String?) {
        attachedContents = contentData
        attachedType = uti
        super.init()
    }

    /// An attachment of a file; its type is plain text until one is known.
    /// QUIRK: an attachment made from a file wrapper has the type "public.plain-text" and no contents; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc(initWithFileWrapper:) init(fileWrapper: FileWrapper?) {
        attachedWrapper = fileWrapper
        attachedType = fileWrapper == nil ? nil : "public.plain-text"
        super.init()
    }

    /// The picture shown. Setting it lets the cell go, to be made again for the new image.
    /// QUIRK: after the image is set the attachment has no cell; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc var image: NSImage? {
        get { attachedImage }
        set {
            attachedImage = newValue
            cellValue = nil
            cellMade = true
        }
    }

    /// Where the picture goes, from the baseline.
    @objc var bounds: NSRect {
        get { attachedBounds }
        set { attachedBounds = newValue }
    }

    /// The data.
    @objc var contents: Data? {
        get { attachedContents }
        set { attachedContents = newValue }
    }

    /// The type of the data.
    @objc var fileType: String? {
        get { attachedType }
        set { attachedType = newValue }
    }

    /// The file wrapper; for an attachment of data, one made of it.
    /// QUIRK: an attachment made of data has a file wrapper; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc var fileWrapper: FileWrapper? {
        get {
            if attachedWrapper == nil, let attachedContents { attachedWrapper = FileWrapper(regularFileWithContents: attachedContents) }
            return attachedWrapper
        }
        set {
            attachedWrapper = newValue
            cellValue = nil
        }
    }

    /// The cell: one made for the attachment the first time it is asked for, unless the image was set since.
    /// QUIRK: a new attachment makes a cell when asked, an attachment whose image was set has none; observed on macOS 27.0.1, pinned by TextBlockTests.
    @objc var attachmentCell: (any NSTextAttachmentCellProtocol)? {
        get {
            if cellValue == nil && !cellMade {
                let cell = NSTextAttachmentCell()
                cell.attachment = self
                cellValue = cell
                cellMade = true
            }
            return cellValue
        }
        set {
            cellValue = newValue
            cellMade = true
            newValue?.attachment = self
        }
    }

    @objc var lineLayoutPadding: CGFloat { get { padding } set { padding = newValue } }
    @objc var allowsTextAttachmentView: Bool { get { allowsView } set { allowsView = newValue } }
    /// Whether a view stands in: whenever one is allowed.
    @objc var usesTextAttachmentView: Bool { allowsView }

    /// The registered class for the file type.
    @objc(textAttachmentViewProviderClassForFileType:) class func textAttachmentViewProviderClass(forFileType fileType: String) -> AnyClass? {
        viewProviderClasses[fileType]
    }

    /// Keeps the class for the file type.
    @objc(registerTextAttachmentViewProviderClass:forFileType:) class func registerViewProviderClass(_ textAttachmentViewProviderClass: AnyClass, forFileType fileType: String) {
        viewProviderClasses[fileType] = textAttachmentViewProviderClass
    }
}

@objc(NSAttributedStringAttachmentConveniences) @implementation
extension NSAttributedString {
    /// The object replacement character with the attachment as its attribute.
    @objc(attributedStringWithAttachment:) class func attributedString(attachment: NSTextAttachment) -> NSAttributedString {
        NSAttributedString(string: "\u{FFFC}", attributes: [.attachment: attachment])
    }
}
#endif
