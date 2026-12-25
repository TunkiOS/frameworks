import FSEventsPrivate
import Testing

@Suite struct SnapshotTests {
    let file = Item(fileID: 10, kind: .file, size: 3, modified: 100, changed: 100)

    @Test func nothingChanged() {
        let snapshot = Snapshot(["/r/a": file])
        #expect(snapshot.changes(since: snapshot).isEmpty)
    }

    @Test func createdFileWithContentsIsAlsoModified() {
        let changes = Snapshot(["/r/a": file]).changes(since: Snapshot())
        #expect(changes == [Change(path: "/r/a", flags: [.created, .modified, .isFile], fileID: 10)])
    }

    @Test func createdEmptyFileAndDirectory() {
        let changes = Snapshot(["/r/e": Item(fileID: 1, kind: .file), "/r/d": Item(fileID: 2, kind: .directory)]).changes(since: Snapshot())
        #expect(changes == [Change(path: "/r/d", flags: [.created, .isDirectory], fileID: 2),
                            Change(path: "/r/e", flags: [.created, .isFile], fileID: 1)])
    }

    @Test func removed() {
        let changes = Snapshot().changes(since: Snapshot(["/r/a": file]))
        #expect(changes == [Change(path: "/r/a", flags: [.removed, .isFile], fileID: 10)])
    }

    @Test func renamedTellsBothNamesOldFirst() {
        let changes = Snapshot(["/r/sub/b": file]).changes(since: Snapshot(["/r/a": file]))
        #expect(changes == [Change(path: "/r/a", flags: [.renamed, .isFile], fileID: 10),
                            Change(path: "/r/sub/b", flags: [.renamed, .isFile], fileID: 10)])
    }

    @Test func sameNumberOfAnotherKindIsNoRename() {
        let changes = Snapshot(["/r/b": Item(fileID: 10, kind: .directory)]).changes(since: Snapshot(["/r/a": file]))
        #expect(changes.map(\.flags) == [[.removed, .isFile], [.created, .isDirectory]])
    }

    @Test func whatIsInsideARenamedDirectoryIsLeftOut() {
        let directory = Item(fileID: 5, kind: .directory)
        let before = Snapshot(["/r/d": directory, "/r/d/a": file])
        let after = Snapshot(["/r/e": directory, "/r/e/a": file])
        #expect(after.changes(since: before).map(\.path) == ["/r/d", "/r/e"])
    }

    @Test func modifiedContents() {
        var longer = file
        longer.size = 4
        longer.modified = 200
        longer.changed = 200
        #expect(Snapshot(["/r/a": longer]).changes(since: Snapshot(["/r/a": file])) == [Change(path: "/r/a", flags: [.modified, .isFile], fileID: 10)])
    }

    @Test func changedPermissionsOrOwner() {
        var other = file
        other.mode = 0o600
        other.changed = 200
        #expect(Snapshot(["/r/a": other]).changes(since: Snapshot(["/r/a": file])).map(\.flags) == [[.ownerChanged, .isFile]])
        other = file
        other.group = 20
        #expect(Snapshot(["/r/a": other]).changes(since: Snapshot(["/r/a": file])).map(\.flags) == [[.ownerChanged, .isFile]])
    }

    @Test func otherMetadata() {
        var other = file
        other.changed = 200
        #expect(Snapshot(["/r/a": other]).changes(since: Snapshot(["/r/a": file])).map(\.flags) == [[.inodeMetadataModified, .isFile]])
    }

    @Test func directoryWhoseContentsChangedIsNotItselfModified() {
        var directory = Item(fileID: 5, kind: .directory, modified: 1, changed: 1)
        let before = Snapshot(["/r/d": directory])
        directory.modified = 2
        directory.changed = 2
        #expect(Snapshot(["/r/d": directory]).changes(since: before).isEmpty)
    }

    @Test func replacedByAnotherItem() {
        let changes = Snapshot(["/r/a": Item(fileID: 11, kind: .file)]).changes(since: Snapshot(["/r/a": file]))
        #expect(changes.map(\.flags) == [[.removed, .isFile], [.created, .isFile]])
        #expect(changes.map(\.fileID) == [10, 11])
    }

    @Test func kindsHaveTheirBits() {
        #expect(ItemKind.file.flag.rawValue == 0x10000)
        #expect(ItemKind.directory.flag.rawValue == 0x20000)
        #expect(ItemKind.symbolicLink.flag.rawValue == 0x40000)
        #expect(ItemKind.other.flag.isEmpty)
    }

    @Test(arguments: [("/r/a", "/r/"), ("/a", "/"), ("/r/d/e.txt", "/r/d/"), ("name", "./")])
    func containingDirectories(path: String, directory: String) {
        #expect(containingDirectory(of: path) == directory)
    }
}
