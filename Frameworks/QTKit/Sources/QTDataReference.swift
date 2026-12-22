import Foundation
import QTKitPrivate

/// A Memory Manager handle, whose name Swift does not import.
typealias DataHandle = UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>

@_silgen_name("QTKitAliasForPath") private func aliasForPath(_ path: NSString) -> Unmanaged<NSData>?
@_silgen_name("QTKitPathForAlias") private func pathForAlias(_ alias: NSData) -> Unmanaged<NSString>?
@_silgen_name("QTKitHandleForData") private func handleForData(_ data: NSData) -> DataHandle?
@_silgen_name("QTKitDataForHandle") private func dataForHandle(_ handle: DataHandle?) -> Unmanaged<NSData>?
@_silgen_name("QTKitDisposeHandle") private func disposeHandle(_ handle: DataHandle?)

/// Where a movie's data is: a file, a URL or memory.
@objc @implementation
extension QTDataReference {
    @nonobjc fileprivate final var reference = DataReference(type: "", data: Data())
    /// The path a file reference was made with. One made from an alias record finds its own.
    @nonobjc fileprivate final var path: String?
    /// The copy `dataRef` last gave out, which this object owns.
    @nonobjc fileprivate final var handle: DataHandle?

    deinit { disposeHandle(handle) }

    @objc(dataReferenceWithDataRef:type:)
    class func dataReference(withDataRef dataRef: DataHandle?, type: String) -> Any? { QTDataReference(dataRef: dataRef, type: type) }

    @objc(dataReferenceWithDataRefData:type:)
    class func dataReference(withDataRefData dataRefData: Data, type: String) -> Any? { QTDataReference(dataRefData: dataRefData, type: type) }

    @objc(dataReferenceWithReferenceToFile:)
    class func dataReferenceWithReference(toFile fileName: String) -> Any? { QTDataReference(referenceToFile: fileName) }

    @objc(dataReferenceWithReferenceToURL:)
    class func dataReferenceWithReference(to url: URL) -> Any? { QTDataReference(referenceTo: url) }

    @objc(dataReferenceWithReferenceToData:)
    class func dataReferenceWithReference(to data: Data) -> Any? { QTDataReference(referenceTo: data) }

    @objc(dataReferenceWithReferenceToData:name:MIMEType:)
    class func dataReferenceWithReference(to data: Data, name: String?, mimeType: String?) -> Any? {
        QTDataReference(referenceTo: data, name: name, mimeType: mimeType)
    }

    /// A reference of a kind, from a copy of what a handle holds.
    @objc(initWithDataRef:type:)
    init?(dataRef: DataHandle?, type: String) {
        guard let data = dataForHandle(dataRef)?.takeUnretainedValue() else { return nil }
        super.init()
        reference = DataReference(type: type, data: data as Data)
    }

    /// A reference of a kind, from what that kind stores.
    @objc(initWithDataRefData:type:)
    init?(dataRefData: Data, type: String) {
        super.init()
        reference = DataReference(type: type, data: dataRefData)
    }

    /// A reference to the file at a full path. Alias records exist only for files that do, so
    /// a file still to be written is referred to by its URL.
    @objc(initWithReferenceToFile:)
    init?(referenceToFile fileName: String) {
        guard !fileName.isEmpty else { return nil }
        super.init()
        path = fileName
        if let alias = aliasForPath(fileName as NSString)?.takeUnretainedValue() {
            reference = DataReference(type: DataReference.file, data: alias as Data)
        } else {
            reference = DataReference(url: URL(fileURLWithPath: fileName))
        }
    }

    @objc(initWithReferenceToURL:)
    init?(referenceTo url: URL) {
        super.init()
        reference = DataReference(url: url)
    }

    @objc(initWithReferenceToData:)
    init?(referenceTo data: Data) {
        super.init()
        reference = DataReference(contents: data, name: nil, mimeType: nil)
    }

    /// A reference to bytes in memory, with the name and type a file of them would have.
    @objc(initWithReferenceToData:name:MIMEType:)
    init?(referenceTo data: Data, name: String?, mimeType: String?) {
        super.init()
        reference = DataReference(contents: data, name: name, mimeType: mimeType)
    }

    /// The reference's data in a handle that is valid until the reference changes or goes away.
    func dataRef() -> DataHandle? {
        if handle == nil { handle = handleForData(reference.data as NSData) }
        return handle
    }

    func dataRefData() -> Data? { reference.data }

    func dataRefType() -> String? { reference.type }

    /// The path of the file referred to, if it is one.
    func referenceFile() -> String? {
        if let path { return path }
        if reference.type == DataReference.file {
            return pathForAlias(reference.data as NSData)?.takeUnretainedValue() as String?
        }
        guard let url = reference.url, url.isFileURL else { return nil }
        return url.path
    }

    /// The URL referred to. A file's is made from its path.
    func referenceURL() -> URL? { reference.url ?? referenceFile().map { URL(fileURLWithPath: $0) } }

    /// The bytes of a reference to memory.
    func referenceData() -> Data? { reference.contents }

    func name() -> String? { reference.name }

    @objc(MIMEType)
    func mimeType() -> String? { reference.mimeType }

    /// Replaces the reference's data with a copy of what a handle holds.
    func setDataRef(_ dataRef: DataHandle?) {
        let data = dataForHandle(dataRef)?.takeUnretainedValue() as Data?
        change { $0.data = data ?? Data() }
    }

    func setDataRefType(_ type: String) { change { $0.type = type } }

    @nonobjc private final func change(_ body: (inout DataReference) -> Void) {
        body(&reference)
        path = nil
        disposeHandle(handle)
        handle = nil
    }

    /// QUIRK: references can be archived securely, which the documentation does not say.
    /// Observed through the runtime on macOS 27, where the class adopts NSSecureCoding;
    /// pinned by `checkObserved` in `Tests/Values.m`.
    public class var supportsSecureCoding: Bool { true }

    /// Archives the kind, the data, the name and the type.
    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(reference.type as NSString, forKey: "type")
        coder.encode(reference.data as NSData, forKey: "data")
        coder.encode(reference.name as NSString?, forKey: "name")
        coder.encode(reference.mimeType as NSString?, forKey: "MIMEType")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard let type = coder.decodeObject(of: NSString.self, forKey: "type"),
              let data = coder.decodeObject(of: NSData.self, forKey: "data") else { return nil }
        super.init()
        reference = DataReference(type: type as String, data: data as Data,
                                  name: coder.decodeObject(of: NSString.self, forKey: "name") as String?,
                                  mimeType: coder.decodeObject(of: NSString.self, forKey: "MIMEType") as String?)
    }
}
