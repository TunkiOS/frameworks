import Foundation

@objc(UTAdditions) @implementation
extension NSString {
    /// The path with a name added, and the type's extension unless the name already has one for the type.
    @objc(stringByAppendingPathComponent:conformingToType:)
    func appendingPathComponent(_ partialName: String, conformingTo contentType: UTTypeReference) -> String {
        let path = appendingPathComponent(partialName) as NSString
        return partialName.isEmpty ? path as String : path.appendingPathExtension(for: contentType)
    }

    /// The path with the type's extension, unless it already has one for the type.
    @objc(stringByAppendingPathExtensionForType:)
    func appendingPathExtension(for contentType: UTTypeReference) -> String {
        contentType.extensionToAppend(to: self as String).flatMap { appendingPathExtension($0) } ?? self as String
    }
}

@objc(UTAdditions) @implementation
extension NSURL {
    /// The URL with a name added, and the type's extension unless the name already has one for the type.
    /// It ends in a slash when the type is a directory's.
    @objc(URLByAppendingPathComponent:conformingToType:)
    func appendingPathComponent(_ partialName: String, conformingTo contentType: UTTypeReference) -> URL {
        let name = partialName.isEmpty ? partialName : (partialName as NSString).appendingPathExtension(for: contentType)
        return appendingPathComponent(name, isDirectory: contentType.isDirectory) ?? self as URL
    }

    /// The URL with the type's extension, unless it already has one for the type.
    @objc(URLByAppendingPathExtensionForType:)
    func appendingPathExtension(for contentType: UTTypeReference) -> URL {
        guard let name = lastPathComponent, !name.isEmpty, name != "/" else { return self as URL }
        let isDirectory = contentType.isDirectory
        let extended = (name as NSString).appendingPathExtension(for: contentType)
        guard extended != name || (isDirectory && !hasDirectoryPath) else { return self as URL }
        return (self as URL).deletingLastPathComponent().appendingPathComponent(extended, isDirectory: isDirectory)
    }
}

private extension UTTypeReference {
    var isDirectory: Bool { UTTypeReference(identifier: "public.directory").map { conforms(to: $0) } ?? false }
}
