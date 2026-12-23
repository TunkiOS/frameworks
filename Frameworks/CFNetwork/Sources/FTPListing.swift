import CFNetworkPrivate
import Foundation

/// The constants that name the parts of a file have the value of their own names.
private func resource(_ listing: FileListing) -> NSDictionary {
    let parts: [String: Any] = ["Mode": listing.mode, "Name": listing.name, "Owner": listing.owner, "Group": listing.group, "Link": listing.link,
                                "Size": listing.size, "Type": listing.type, "ModDate": listing.date]
    return Dictionary(uniqueKeysWithValues: parts.map { ("kCFFTPResource" + $0.key, $0.value) }) as NSDictionary
}

@_cdecl("CFFTPCreateParsedResourceListing")
public func parseListing(_ allocator: UnsafeRawPointer?, _ bytes: UnsafePointer<UInt8>?, _ count: Int, _ parsed: UnsafeMutablePointer<Unmanaged<AnyObject>?>?) -> Int {
    let (line, length) = FileListing.first(in: UnsafeBufferPointer(start: bytes, count: bytes == nil ? 0 : count))
    switch line {
    case .file(let listing): parsed?.pointee = owned(resource(listing))
    case .text(let text): parsed?.pointee = owned(["kCFFTPResourceName": text] as NSDictionary)
    case .nothing: parsed?.pointee = nil
    }
    return length
}
