#if os(macOS)
import AppKitPrivate
import Foundation

@objc @implementation
extension NSFilePromiseProvider {
    @nonobjc private var type = ""
    @nonobjc private weak var promiseDelegate: NSFilePromiseProviderDelegate?
    @nonobjc private var info: Any?

    /// No type, no delegate.
    @objc override init() { super.init() }

    /// A provider of the type for the delegate.
    @objc(initWithFileType:delegate:) convenience init(fileType: String, delegate: NSFilePromiseProviderDelegate) {
        self.init()
        type = fileType
        promiseDelegate = delegate
    }

    /// The type given; empty until one is.
    @objc var fileType: String {
        get { type }
        set { type = newValue }
    }

    /// The delegate, kept weakly.
    @objc weak var delegate: NSFilePromiseProviderDelegate? {
        get { promiseDelegate }
        set { promiseDelegate = newValue }
    }

    /// What the program keeps.
    @objc var userInfo: Any? {
        get { info }
        set { info = newValue }
    }

    /// The file promise's types.
    @objc(writableTypesForPasteboard:) func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        FilePromiseTypes.all.map(NSPasteboard.PasteboardType.init(rawValue:))
    }

    /// The names are promised; the rest are given at once.
    @objc(writingOptionsForType:pasteboard:)
    func writingOptions(forType type: NSPasteboard.PasteboardType, pasteboard: NSPasteboard) -> NSPasteboard.WritingOptions {
        FilePromiseTypes.isPromised(type.rawValue) ? .promised : []
    }

    /// The details with the content type, the name the delegate suggests, the
    /// content type, and the promise's identity (the provider's address);
    /// nothing for the file's own name, which only a drop's destination knows.
    @objc(pasteboardPropertyListForType:) func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
        switch type.rawValue {
        case FilePromiseTypes.metadata:
            latestProviders.setObject(self, forKey: fileType as NSString)
            return [FilePromiseTypes.contentType: fileType] as NSDictionary
        case FilePromiseTypes.contentType:
            return fileType
        case FilePromiseTypes.suggestedFileName:
            return promiseDelegate?.filePromiseProvider(self, fileNameForType: fileType)
        case FilePromiseTypes.promiseID:
            var address = UInt64(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()))
            return Data(bytes: &address, count: MemoryLayout<UInt64>.size)
        default:
            return nil
        }
    }
}
#endif

#if os(macOS)
/// The provider whose details were last written, by content type, kept weakly.
nonisolated(unsafe) private let latestProviders = NSMapTable<NSString, NSFilePromiseProvider>.strongToWeakObjects()

/// How a file promise receiver reaches the provider of a promise in this process.
extension NSFilePromiseProvider {
    /// The provider in this process that last wrote the details of a promise of the type.
    @nonobjc static func latestProvider(contentType: String) -> NSFilePromiseProvider? {
        latestProviders.object(forKey: contentType as NSString)
    }
}
#endif
