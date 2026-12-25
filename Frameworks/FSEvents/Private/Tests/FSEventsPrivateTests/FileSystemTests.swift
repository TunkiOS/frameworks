import FSEventsPrivate
import Testing

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// The real file system, in a folder made for the test.
@Suite struct FileSystemTests {
    func withFolder(_ body: (String) throws -> Void) throws {
        var template = Array("/tmp/fsevents-private-XXXXXX".utf8CString)
        let made = try #require(mkdtemp(&template))
        let folder = try #require(PosixFileSystem().resolved(String(cString: made)))
        defer {
            for name in ["sub/b", "a", "link", "sub"] { remove(folder + "/" + name) }
            rmdir(folder)
        }
        try body(folder)
    }

    func write(_ text: String, to path: String) {
        guard let file = fopen(path, "w") else { return }
        fputs(text, file)
        fclose(file)
    }

    @Test func readsKindsAndSizes() throws {
        try withFolder { folder in
            let files = PosixFileSystem()
            write("abc", to: folder + "/a")
            mkdir(folder + "/sub", 0o755)
            symlink("a", folder + "/link")
            #expect(files.item(at: folder + "/a")?.kind == .file)
            #expect(files.item(at: folder + "/a")?.size == 3)
            #expect(files.item(at: folder + "/sub")?.kind == .directory)
            #expect(files.item(at: folder + "/link")?.kind == .symbolicLink)
            #expect(files.item(at: folder + "/none") == nil)
            #expect(files.names(in: folder).sorted() == ["a", "link", "sub"])
            #expect(files.names(in: folder + "/none").isEmpty)
        }
    }

    @Test func resolvesDotsAndSlashes() throws {
        try withFolder { folder in
            let files = PosixFileSystem()
            mkdir(folder + "/sub", 0o755)
            #expect(files.resolved(folder + "/sub/../sub/") == folder + "/sub")
            #expect(files.resolved(folder + "/none") == nil)
            #expect(files.device(of: folder) != nil)
            #expect(files.device(of: folder + "/none") == nil)
        }
    }

    @Test func watchesARealFolder() throws {
        try withFolder { folder in
            mkdir(folder + "/sub", 0o755)
            var watcher = Watcher(paths: [folder], options: .fileEvents, files: PosixFileSystem())
            watcher.begin()
            write("abc", to: folder + "/a")
            var events = watcher.poll()
            #expect(events.map(\.path) == [folder + "/a"])
            #expect(events.first?.flags == [.created, .modified, .isFile])
            #expect(events.first?.fileID != 0)
            rename(folder + "/a", folder + "/sub/b")
            events = watcher.poll()
            #expect(events.map(\.path) == [folder + "/a", folder + "/sub/b"])
            chmod(folder + "/sub/b", 0o600)
            let told1 = watcher.poll()
            #expect(told1.first?.flags == [.ownerChanged, .isFile])
            unlink(folder + "/sub/b")
            let told2 = watcher.poll()
            #expect(told2.first?.flags == [.removed, .isFile])
        }
    }

    @Test func snapshotLeavesOutExcludedPlaces() throws {
        try withFolder { folder in
            mkdir(folder + "/sub", 0o755)
            write("x", to: folder + "/sub/b")
            write("x", to: folder + "/a")
            let files = PosixFileSystem()
            #expect(files.snapshot(of: folder).items.keys.sorted() == [folder + "/a", folder + "/sub", folder + "/sub/b"])
            #expect(files.snapshot(of: folder, excluding: [folder + "/sub"]).items.keys.sorted() == [folder + "/a"])
        }
    }
}
