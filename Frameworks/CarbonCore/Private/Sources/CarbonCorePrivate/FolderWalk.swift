// Going through the items of a folder, and of the folders in it.
import Foundation
import GraphiteCore
import GraphiteFiles

/// A place in a folder's items, as they were when each folder was begun.
struct FolderWalk: Sendable {

    private struct Level: Sendable {
        var folder: String
        var names: [String]
        var next = 0
    }

    private var levels: [Level]
    private let goesDeeper: Bool

    /// The folders of a Linux system that have no files of a disk in them.
    private static let systemFolders: Set<String> = ["/dev", "/proc", "/sys"]

    init(_ folder: String, goesDeeper: Bool, in files: FileSystem) throws(MacError) {
        levels = [Level(folder: folder, names: try files.contents(ofFolder: folder))]
        self.goesDeeper = goesDeeper
    }

    /// Whether an item is a folder and no link to one.
    private static func isFolder(_ path: String) -> Bool {
        (try? FileManager.default.attributesOfItem(atPath: path))?[.type] as? FileAttributeType == .typeDirectory
    }

    /// The path of the next item that is still there. A folder comes before what is in it.
    mutating func next(in files: FileSystem) -> String? {
        while let level = levels.last {
            guard level.next < level.names.count else {
                levels.removeLast()
                continue
            }
            levels[levels.count - 1].next += 1
            let path = ReferencedFiles.join(level.folder, level.names[level.next])
            guard (try? Alias(target: path)) != nil else { continue }
            // A folder that can't be read has nothing in it to see.
            if goesDeeper, !Self.systemFolders.contains(path), Self.isFolder(path), let names = try? files.contents(ofFolder: path) {
                levels.append(Level(folder: path, names: names))
            }
            return path
        }
        return nil
    }
}
