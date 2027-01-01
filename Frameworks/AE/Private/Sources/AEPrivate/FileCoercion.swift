// The coercions between the ways a descriptor names a file: a file reference (an FSRef's bytes), a file URL's
// text, and a path in text. What a reference is belongs to the File Manager, so the library gives this module
// the two conversions it needs.

/// How file references become paths and paths references, which the File Manager knows.
public struct FileReferences: Sendable {
    /// The path of the file a reference's bytes name, and whether it is a folder; nil for bytes that name none.
    public var path: @Sendable ([UInt8]) -> (path: String, isFolder: Bool)?
    /// The bytes of a reference to the file at a path; nil if nothing is there.
    public var reference: @Sendable (String) -> [UInt8]?

    public init(path: @escaping @Sendable ([UInt8]) -> (path: String, isFolder: Bool)?, reference: @escaping @Sendable (String) -> [UInt8]?) {
        self.path = path
        self.reference = reference
    }
}

public enum FileCoercion {
    /// typeFSRef.
    public static let fileReference = fourCharCode("fsrf")
    /// typeFileURL.
    public static let fileURL = fourCharCode("furl")

    /// The File Manager's conversions, set once by the library before it converts anything; nil where there is
    /// no File Manager, and then no file coercion succeeds.
    nonisolated(unsafe) public static var references: FileReferences?

    /// The text of the URL of a file at a path, in UTF-8: "file://", then the path with the bytes a URL can't
    /// hold written as a percent sign and two capital hexadecimal digits, and a slash after a folder's.
    // QUIRK: which characters stay as they are is the system's on macOS 27.0.1, seen by coercing a typeFSRef
    // descriptor to typeFileURL for a file whose name has every printable ASCII mark: letters, digits and
    // !$&'()*+,-.:=@_~ and the slashes stay; the space and "#%;<>?[\]^`{|} and every byte past ASCII are
    // written as hexadecimal. Pinned by FileCoercionTests.
    public static func urlText(forPath path: String, isFolder: Bool) -> [UInt8] {
        var text = Array("file://".utf8)
        let digits = Array("0123456789ABCDEF".utf8)
        for byte in path.utf8 {
            switch byte {
            case UInt8(ascii: "a") ... UInt8(ascii: "z"), UInt8(ascii: "A") ... UInt8(ascii: "Z"), UInt8(ascii: "0") ... UInt8(ascii: "9"):
                text.append(byte)
            case _ where "/!$&'()*+,-.:=@_~".utf8.contains(byte):
                text.append(byte)
            default:
                text += [UInt8(ascii: "%"), digits[Int(byte >> 4)], digits[Int(byte & 0xF)]]
            }
        }
        if isFolder, text.last != UInt8(ascii: "/") { text.append(UInt8(ascii: "/")) }
        return text
    }

    /// A file descriptor's data as another type, nil where this is no coercion between files: a file
    /// reference as a file URL, and a path in text (typeChar) as a reference to what is there.
    // QUIRK: on macOS 27.0.1 AECoerceDesc gives these two and, of a file reference, an alias and a bookmark,
    // which aren't made here. There a file URL is no reference, text or path, text is no file URL, and a
    // reference asked for as typeChar comes back as a file URL, which isn't done here: it fails as a reference
    // does for the other text types. Pinned by FileCoercionTests for what is done.
    static func coerced(type: UInt32, bytes: [UInt8], to target: UInt32) throws(Failure) -> Descriptor? {
        if type == fileReference, target == fileURL {
            guard let found = references?.path(bytes) else { throw .coercion }
            return Descriptor(type: target, bytes: urlText(forPath: found.path, isFolder: found.isFolder))
        }
        if type == Code.text, target == fileReference {
            guard let path = String(validating: bytes, as: UTF8.self), let made = references?.reference(path) else { throw .coercion }
            return Descriptor(type: target, bytes: made)
        }
        return nil
    }
}
