import Testing
import MetadataPrivate

private func file(_ path: String, size: Int64 = 6) -> FileFacts {
    FileFacts(path: path, isDirectory: false, size: size, created: 100, modified: 200, owner: 501, group: 20)
}

@Suite struct FileFactsTests {
    @Test func names() {
        #expect(file("/a/b/sample.txt").name == "sample.txt")
        #expect(file("/a/folder/").name == "folder")
        #expect(file("/").name == "/")
        #expect(file("/a/sample.txt").nameExtension == "txt")
        #expect(file("/a/archive.tar.gz").nameExtension == "gz")
        #expect(file("/a/.hidden").nameExtension == nil)
        #expect(file("/a/plain").nameExtension == nil)
        #expect(file("/a/dot.").nameExtension == nil)
    }

    // Observed on macOS 27.0: a file no index knows lists these fifteen names.
    @Test func listedNames() {
        #expect(file("/a/sample.txt").listedAttributes.map(\.name) == [
            "kMDItemFSContentChangeDate", "kMDItemFSCreationDate", "kMDItemFSCreatorCode", "kMDItemFSFinderFlags",
            "kMDItemFSHasCustomIcon", "kMDItemFSInvisible", "kMDItemFSIsExtensionHidden", "kMDItemFSIsStationery",
            "kMDItemFSLabel", "kMDItemFSName", "kMDItemFSNodeCount", "kMDItemFSOwnerGroupID", "kMDItemFSOwnerUserID",
            "kMDItemFSSize", "kMDItemFSTypeCode",
        ])
    }

    // Observed: a file of 6 bytes has 6 for its size, node count and logical size.
    @Test func aFile() {
        let facts = file("/a/sample.txt")
        #expect(facts.value(of: "kMDItemFSName") == .string("sample.txt"))
        #expect(facts.value(of: "kMDItemFSSize") == .number(6))
        #expect(facts.value(of: "kMDItemFSNodeCount") == .number(6))
        #expect(facts.value(of: "kMDItemLogicalSize") == .number(6))
        #expect(facts.value(of: "kMDItemFSCreationDate") == .date(100))
        #expect(facts.value(of: "kMDItemFSContentChangeDate") == .date(200))
        #expect(facts.value(of: "kMDItemContentCreationDate") == .date(100))
        #expect(facts.value(of: "kMDItemContentModificationDate") == .date(200))
        #expect(facts.value(of: "kMDItemFSOwnerUserID") == .number(501))
        #expect(facts.value(of: "kMDItemFSOwnerGroupID") == .number(20))
        #expect(facts.value(of: "kMDItemFSInvisible") == .flag(false))
        #expect(facts.value(of: "kMDItemFSLabel") == .number(0))
        #expect(facts.value(of: "kMDItemPath") == .string("/a/sample.txt"))
        #expect(facts.value(of: "kMDItemDisplayName") == .string("sample.txt"))
        #expect(facts.value(of: "kMDItemTitle") == .string("sample.txt"))
    }

    // Observed: an empty folder has 0 for its size, node count and logical size.
    @Test func aDirectory() {
        var facts = FileFacts(path: "/a/folder", isDirectory: true, size: 64, entryCount: 0, created: 1, modified: 2, owner: 0, group: 0)
        #expect(facts.value(of: "kMDItemFSSize") == .number(0))
        #expect(facts.value(of: "kMDItemFSNodeCount") == .number(0))
        #expect(facts.value(of: "kMDItemLogicalSize") == .number(0))
        facts.entryCount = 3
        #expect(facts.value(of: "kMDItemFSNodeCount") == .number(3))
    }

    @Test func types() {
        var facts = file("/a/sample.txt")
        #expect(facts.value(of: "kMDItemContentType") == nil)
        #expect(facts.value(of: "kMDItemContentTypeTree") == nil)
        #expect(facts.value(of: "kMDItemKind") == nil)
        facts.contentType = "public.plain-text"
        facts.contentTypeTree = ["public.item", "public.plain-text"]
        facts.kind = "text"
        #expect(facts.value(of: "kMDItemContentType") == .string("public.plain-text"))
        #expect(facts.value(of: "kMDItemContentTypeTree") == .strings(["public.item", "public.plain-text"]))
        #expect(facts.value(of: "kMDItemKind") == .string("text"))
    }

    // Observed: names the file system has nothing for answer nothing.
    @Test func otherNames() {
        let facts = file("/a/sample.txt")
        #expect(facts.value(of: "org.example.bogus") == nil)
        #expect(facts.value(of: "kMDItemPhysicalSize") == nil)
        #expect(facts.value(of: "kMDItemDateAdded") == nil)
        #expect(facts.value(of: "") == nil)
    }

    // Observed: a file whose name starts with a dot is invisible.
    @Test func hiddenByName() {
        #expect(file("/a/.hidden").value(of: "kMDItemFSInvisible") == .flag(true))
    }
}
