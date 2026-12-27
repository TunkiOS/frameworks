// File URLs' bookmark data. A bookmark is a marker and the file's
// path, so resolving one finds the file again as long as it has not been
// moved: there is no volume or inode tracking to follow a move. Bookmarks
// that the system made are left to NSURL.

#if canImport(Darwin)
import Darwin
#endif

private let bookmarkMarker = Array("bookmark-data:".utf8)

extension URL {
    /// Returns bookmark data for the file the URL points to.
    public func bookmarkData(
        options: BookmarkCreationOptions = [],
        includingResourceValuesForKeys keys: Set<URLResourceKey>? = nil,
        relativeTo relativeURL: URL? = nil
    ) throws -> Data {
        guard isFileURL else { throw CocoaError(.fileReadUnsupportedScheme, userInfo: [NSURLErrorKey: self]) }
        var info = stat()
        guard stat(path, &info) == 0 else {
            throw CocoaError(.fileReadNoSuchFile, userInfo: [NSURLErrorKey: self, NSFilePathErrorKey: path])
        }
        return Data(bookmarkMarker + Array(standardizedFileURL.path.utf8))
    }

    /// Creates a URL from bookmark data, finding the file again.
    public init(
        resolvingBookmarkData data: __shared Data,
        options: BookmarkResolutionOptions = [],
        relativeTo relativeURL: __shared URL? = nil,
        bookmarkDataIsStale isStale: inout Bool
    ) throws {
        let bytes = Array(data)
        guard bytes.count > bookmarkMarker.count, bytes.starts(with: bookmarkMarker) else {
            // The system's own bookmarks, as an alias file has, are NSURL's to read.
            var isOld = ObjCBool(false)
            let found = try NSURL(resolvingBookmarkData: data, options: options, relativeTo: relativeURL, bookmarkDataIsStale: &isOld)
            isStale = isOld.boolValue
            self = found as URL
            return
        }
        let path = String(decoding: bytes.dropFirst(bookmarkMarker.count), as: UTF8.self)
        var info = stat()
        guard stat(path, &info) == 0 else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: path])
        }
        isStale = false
        self.init(fileURLWithPath: path)
    }

    /// The bookmark data that a file holds: one written by `writeBookmarkData(_:to:)`, or an alias.
    public static func bookmarkData(withContentsOf url: URL) throws -> Data {
        if let data = try? Data(contentsOf: url), data.starts(with: bookmarkMarker) { return data }
        return try NSURL.bookmarkData(withContentsOf: url)
    }

    /// Writes bookmark data to a file.
    public static func writeBookmarkData(_ data: Data, to url: URL) throws {
        guard data.starts(with: bookmarkMarker) else { return try NSURL.writeBookmarkData(data, to: url, options: 0) }
        try data.write(to: url, options: .atomic)
    }
}
