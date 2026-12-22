import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Where a download is written.
public struct SavedFile {
    public let descriptor: Int32
    public let name: String
    private let path: String

    /// Makes the file, and the folder if it is missing. Unless it may take the place of another, a name that is taken
    /// gets a number before its extension: "a_1.jpg". A name with a path in it keeps only the last part.
    public init?(folder: String, name asked: String, overwrites: Bool) {
        let asked = (asked as NSString).lastPathComponent
        guard !asked.isEmpty, asked != "/", asked != "..", asked != "." else { return nil }
        try? FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
        let dot = asked.lastIndex(of: ".") ?? asked.endIndex
        for number in 0..<10_000 {
            let name = number == 0 ? asked : "\(asked[..<dot])_\(number)\(asked[dot...])"
            let path = folder + "/" + name
            let descriptor = open(path, O_WRONLY | O_CREAT | (overwrites ? O_TRUNC : O_EXCL), 0o644)
            if descriptor >= 0 {
                (self.descriptor, self.name, self.path) = (descriptor, name, path)
                return
            }
            if errno != EEXIST { return nil }
        }
        return nil
    }

    /// Ends the writing. A file that isn't whole is removed.
    public func finish(isWhole: Bool) {
        close(descriptor)
        if !isWhole { unlink(path) }
    }
}
