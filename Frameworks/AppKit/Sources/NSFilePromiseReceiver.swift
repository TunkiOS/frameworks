#if os(macOS)
import AppKitPrivate
import Foundation
import UniformTypeIdentifiers

/// The older pasteboard type of a file promise, which a promise is read from as its uniform type.
private let legacyPromiseType = "Apple files promise pasteboard type"

@objc @implementation
extension NSFilePromiseReceiver {
    @nonobjc private var promisedTypes: [String] = []
    @nonobjc private var writtenNames: [String] = []
    @nonobjc private weak var provider: NSFilePromiseProvider?

    /// The details, the older promise type as a uniform type, and the content type.
    /// QUIRK: the older type is listed by its dynamic uniform type; observed on macOS 27.0.1, pinned by SharingServicesTests.
    @objc class var readableDraggedTypes: [String] {
        let legacy = UTType(tag: legacyPromiseType, tagClass: UTTagClass(rawValue: "com.apple.nspboard-type"), conformingTo: nil)?.identifier ?? legacyPromiseType
        return [FilePromiseTypes.metadata, legacy, FilePromiseTypes.contentType]
    }

    /// The types the promise is read with.
    @objc(readableTypesForPasteboard:) class func readableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        readableDraggedTypes.map(NSPasteboard.PasteboardType.init(rawValue:))
    }

    /// A receiver of the promise the value describes: the details dictionary,
    /// or the content type, either of them perhaps still as data.
    @objc(initWithPasteboardPropertyList:ofType:) public required init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) {
        var propertyList = propertyList
        if let data = propertyList as? Data {
            propertyList = (try? PropertyListSerialization.propertyList(from: data, format: nil)) ?? String(decoding: data, as: UTF8.self)
        }
        switch propertyList {
        case let details as [String: Any]:
            if let contentType = details[FilePromiseTypes.contentType] as? String { promisedTypes = [contentType] }
        case let contentType as String:
            promisedTypes = [contentType]
        case let contentTypes as [String]:
            promisedTypes = contentTypes
        default:
            return nil
        }
        provider = promisedTypes.first.flatMap(NSFilePromiseProvider.latestProvider(contentType:))
        super.init()
    }

    /// The content types read.
    @objc var fileTypes: [String] { promisedTypes }

    /// The names of the files written so far.
    @objc var fileNames: [String] { writtenNames }

    /// Asks the provider of a promise made in this process (the one that last
    /// wrote a promise of the type when the receiver was read) to name and
    /// write the file; a promise from elsewhere cannot be called in here, and
    /// the reader is told so with an error.
    @objc(receivePromisedFilesAtDestination:options:operationQueue:reader:)
    func receivePromisedFiles(atDestination destinationDir: URL, options: [AnyHashable: Any] = [:], operationQueue: OperationQueue,
                              reader: @escaping (URL, Error?) -> Void) {
        guard let provider, let delegate = provider.delegate else {
            let error = NSError(domain: NSCocoaErrorDomain, code: NSFileReadUnknownError)
            operationQueue.addOperation { reader(destinationDir, error) }
            return
        }
        let name = delegate.filePromiseProvider(provider, fileNameForType: provider.fileType)
        let fileURL = destinationDir.appendingPathComponent(name)
        writtenNames.append(name)
        let writer = delegate.operationQueue?(for: provider) ?? .main
        writer.addOperation {
            delegate.filePromiseProvider(provider, writePromiseTo: fileURL) { error in
                operationQueue.addOperation { reader(fileURL, error) }
            }
        }
    }
}
#endif
