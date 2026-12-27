// File URLs' resource values: of files, directories, and symbolic links, which
// have their own; and values that are set.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}
func code(_ body: () throws -> Void) -> Int? {
    do { try body() } catch { return (error as NSError).code }
    return nil
}

let manager = FileManager.default
let folder = manager.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent("ResourceValues-\(getpid())", isDirectory: true)
try manager.createDirectory(at: folder, withIntermediateDirectories: true)
/// A new URL each time: one keeps the values that were read through it for a while.
func item(_ name: String) -> URL { URL(fileURLWithPath: folder.path + "/" + name) }
func values(_ name: String, _ keys: Set<URLResourceKey>) throws -> URLResourceValues { try item(name).resourceValues(forKeys: keys) }

try Data(count: 40000).write(to: item("file.txt"))
try manager.createDirectory(at: item("folder/inner"), withIntermediateDirectories: true)
try manager.createDirectory(at: item("Thing.app"), withIntermediateDirectories: false)
for (name, target) in [("link", "file.txt"), ("folderlink", "folder"), ("nowhere", "missing"), ("again", "link"), ("loop", "loop")] {
    try manager.createSymbolicLink(atPath: item(name).path, withDestinationPath: target)
}
try manager.linkItem(at: item("file.txt"), to: item("second.txt"))
try URL.writeBookmarkData((item("file.txt") as NSURL).bookmarkData(options: .suitableForBookmarkFile, includingResourceValuesForKeys: nil, relativeTo: nil), to: item("alias"))

struct Kind: Equatable, CustomStringConvertible {
    var regular = false, directory = false, link = false, alias = false, package = false, application = false
    var links = 1
    var size: Int?
    var type: String
    var description: String { "regular \(regular) directory \(directory) link \(link) alias \(alias) package \(package) application \(application) links \(links) size \(size as Any) type \(type)" }
}
func kind(_ name: String) throws -> Kind {
    let found = try values(name, [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .isAliasFileKey, .isPackageKey, .isApplicationKey, .linkCountKey, .fileSizeKey, .typeIdentifierKey])
    return Kind(regular: found.isRegularFile!, directory: found.isDirectory!, link: found.isSymbolicLink!, alias: found.isAliasFile!, package: found.isPackage!,
                application: found.isApplication!, links: found.linkCount!, size: found.fileSize, type: found.typeIdentifier!)
}
expect(try kind("file.txt"), Kind(regular: true, links: 2, size: 40000, type: "public.plain-text"), "a file")
expect(try kind("folder"), Kind(directory: true, type: "public.folder"), "a directory")
expect(try kind("Thing.app"), Kind(directory: true, package: true, application: true, type: "com.apple.application-bundle"), "an application")
// A link's size is its target's name's.
for (name, size) in [("link", 8), ("folderlink", 6), ("nowhere", 7), ("again", 4), ("loop", 4)] {
    expect(try kind(name), Kind(link: true, alias: true, size: size, type: "public.symlink"), "the link \(name)")
}
var alias = try kind("alias")
expect((alias.size ?? 0) > 0, true, "an alias's size")
alias.size = nil
expect(alias, Kind(regular: true, alias: true, type: "com.apple.alias-file"), "an alias")

let allocated: Set<URLResourceKey> = [.fileAllocatedSizeKey, .totalFileSizeKey, .totalFileAllocatedSizeKey]
let file = try values("file.txt", allocated), link = try values("link", allocated), directory = try values("folder", allocated)
expect((file.fileAllocatedSize ?? 0) >= 40000 && (file.totalFileAllocatedSize ?? 0) >= 40000, true, "a file's room")
expect(file.totalFileSize, 40000, "a file's whole size")
expect(link.totalFileSize, 8, "a link's whole size")
expect(directory.allValues.count, 0, "a directory's sizes")
expect([directory.fileAllocatedSize, directory.totalFileSize, directory.totalFileAllocatedSize], [nil, nil, nil], "a directory's sizes, by name")

let access: Set<URLResourceKey> = [.isReadableKey, .isWritableKey, .nameKey, .isHiddenKey]
for name in ["file.txt", "folder", "link", "nowhere", "loop"] {
    let found = try values(name, access)
    expect([found.isReadable, found.isWritable, found.isHidden], [true, true, false], "access to \(name)")
    expect(found.name, name, "name of \(name)")
}
let path = try manager.destinationOfSymbolicLink(atPath: item("link").path)
expect(path, "file.txt", "the link is still one")
expect(try values("link", [.canonicalPathKey]).canonicalPath?.hasSuffix("/link"), true, "a link's canonical path")
var times = [timeval(tv_sec: 1000, tv_usec: 0), timeval(tv_sec: 2000, tv_usec: 0)]
expect(lutimes(item("link").path, &times), 0, "setting a link's times")
expect(try values("link", [.contentModificationDateKey]).contentModificationDate, Date(timeIntervalSince1970: 2000), "a link's date")
expect(try values("file.txt", [.contentModificationDateKey]).contentModificationDate! > Date(timeIntervalSince1970: 1_000_000), true, "its target's date")
let root = try URL(fileURLWithPath: "/").resourceValues(forKeys: [.isVolumeKey, .isDirectoryKey])
expect([root.isVolume, root.isDirectory], [true, true], "the root directory")

// Files that aren't there, and what isn't a file.
expect(code { _ = try values("missing", [.fileSizeKey]) }, 260, "a missing file")
expect(try values("missing", []).allValues.count, 0, "nothing of a missing file")
let page = URL(string: "http://x/y")!
expect(try page.resourceValues(forKeys: [.fileSizeKey]).allValues.count, 0, "a page's values")
for name in ["link", "nowhere", "loop", "folder"] { expect(try item(name).checkResourceIsReachable(), true, "reaching \(name)") }
expect(code { _ = try item("missing").checkResourceIsReachable() }, 260, "reaching a missing file")
expect(code { _ = try page.checkResourceIsReachable() }, 262, "reaching a page")

// Values that are set.
func set(_ name: String, _ change: (inout URLResourceValues) -> Void) throws -> URL {
    var url = item(name), new = URLResourceValues()
    change(&new)
    try url.setResourceValues(new)
    return url
}
for isOn in [true, false] {
    _ = try set("file.txt") { ($0.isHidden, $0.isExcludedFromBackup) = (isOn, isOn) }
    let found = try values("file.txt", [.isHiddenKey, .isExcludedFromBackupKey])
    expect([found.isHidden, found.isExcludedFromBackup], [isOn, isOn], "flags that are set to \(isOn)")
}
// Nothing else of a file that can't be changed is set.
_ = try set("file.txt") { $0.isUserImmutable = true }
expect(try values("file.txt", [.isUserImmutableKey]).isUserImmutable, true, "a file that can't be changed")
expect(code { _ = try set("file.txt") { $0.name = "other" } }, 513, "renaming it")
_ = try set("file.txt") { $0.isUserImmutable = false }
expect(try values("file.txt", [.isUserImmutableKey]).isUserImmutable, false, "a file that can be again")
_ = try set("link") { $0.isHidden = true }
expect(try values("link", [.isHiddenKey]).isHidden, true, "a hidden link")
expect(try values("file.txt", [.isHiddenKey]).isHidden, false, "its target")
let renamed = try set("second.txt") { $0.name = "third.txt" }
expect(renamed.lastPathComponent, "second.txt", "the URL of a renamed file")
expect([manager.fileExists(atPath: item("second.txt").path), manager.fileExists(atPath: item("third.txt").path)], [false, true], "a renamed file")
_ = try set("link") { $0.name = "newlink" }
expect(try manager.destinationOfSymbolicLink(atPath: item("newlink").path), "file.txt", "a renamed link")
_ = try set("file.txt") { _ in }
expect(code { _ = try set("missing") { $0.isHidden = true } }, 4, "setting a missing file's")

try? manager.removeItem(at: folder)
print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
