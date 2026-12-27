// Bookmark data in files: written, read and resolved again, and what isn't one refused.
import Foundation

func check(_ holds: Bool, _ what: String) {
    if !holds { print("FAIL: \(what)"); exit(1) }
}

let folder = FileManager.default.temporaryDirectory.appendingPathComponent("bookmark-files-\(getpid())")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }
let target = folder.appendingPathComponent("target"), alias = folder.appendingPathComponent("alias"), text = folder.appendingPathComponent("text")
try Data("a".utf8).write(to: target)
try Data("no bookmark".utf8).write(to: text)

func resolved(_ data: Data) throws -> String {
    var isStale = true
    let url = try URL(resolvingBookmarkData: data, bookmarkDataIsStale: &isStale)
    check(!isStale, "not stale")
    return url.resolvingSymlinksInPath().path
}
let place = target.resolvingSymlinksInPath().path
try URL.writeBookmarkData(target.bookmarkData(options: .suitableForBookmarkFile), to: alias)
check(try resolved(URL.bookmarkData(withContentsOf: alias)) == place, "a bookmark's file")

// One that NSURL made, as other programs' files have.
let system = try (target as NSURL).bookmarkData(options: .suitableForBookmarkFile, includingResourceValuesForKeys: nil, relativeTo: nil)
check(try resolved(system) == place, "the system's bookmark")
try URL.writeBookmarkData(system, to: alias)
check(try resolved(URL.bookmarkData(withContentsOf: alias)) == place, "the system's bookmark's file")

check((try? URL.bookmarkData(withContentsOf: text)) == nil, "no bookmark in a file")
check((try? resolved(Data("no bookmark".utf8))) == nil, "no bookmark")
print("PASS: bookmark files")
