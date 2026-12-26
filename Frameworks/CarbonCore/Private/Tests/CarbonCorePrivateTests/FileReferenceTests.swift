import Testing
@testable import CarbonCorePrivate

// What FSRefs, alias records and the folder table hold.

@Suite struct FileReferenceTests {

    @Test func bytesAndBack() {
        let reference = FileReference(volume: -100, isDirectory: true, node: 0x1_2345_6789, parent: 2, link: 5)
        var bytes = [UInt8](repeating: 0xFF, count: FileReference.size)
        bytes.withUnsafeMutableBytes { reference.store(in: $0.baseAddress!) }
        #expect(bytes[0...3] == [0x9C, 0xFF, 0, 0xD0] && bytes[16] == 0x89)
        #expect(bytes.withUnsafeBytes { FileReference($0.baseAddress!) } == reference)
        bytes = [UInt8](repeating: 0, count: FileReference.size)
        #expect(bytes.withUnsafeBytes { FileReference($0.baseAddress!) } == nil)
    }

    @Test func finderInformation() {
        let file = Array("TEXTttxt".utf8) + [1, 2] + [UInt8](repeating: 0, count: 22)
        let swapped = FinderInformation.swapped(file, isDirectory: false)
        #expect(Array(swapped.prefix(10)) == Array("TXETtxtt".utf8) + [2, 1])
        #expect(FinderInformation.swapped(swapped, isDirectory: false) == file)
        #expect(Array(FinderInformation.swapped(file, isDirectory: true).prefix(4)) == Array("ETTX".utf8))
    }

    @Test func dates() {
        let time = UTCSeconds(seconds: 0, nanoseconds: 500_000_000)
        #expect(time.low == 2_082_844_800 && time.fraction == 32768)
        #expect(time.sinceEpoch == (0, 500_000_000))
        #expect(UTCSeconds(seconds: -3_000_000_000, nanoseconds: 0) == UTCSeconds(high: 0, low: 0, fraction: 0))
    }

    @Test func positions() {
        #expect(ForkPositioning.place(mode: 0, offset: 99, mark: 5, end: 10) == 5)
        #expect(ForkPositioning.place(mode: 1, offset: 3, mark: 5, end: 10) == 3)
        #expect(ForkPositioning.place(mode: 2, offset: -3, mark: 5, end: 10) == 7)
        #expect(ForkPositioning.place(mode: 3, offset: -6, mark: 5, end: 10) == nil)
        #expect(ForkPositioning.newLine(mode: 0x0D80) == 13 && ForkPositioning.newLine(mode: 0x0D00) == nil)
    }

    @Test func aliases() throws {
        let alias = AliasContents(isDirectory: false, volumeName: "Disk", volumeDate: 1, targetDate: 2, targetName: "file", path: "folder/file", mountPoint: "/Volumes/Disk",
                                  levels: (up: 1, down: 2))
        let read = try #require(AliasContents(alias.bytes))
        #expect(read == alias && read.fullPath == "/Volumes/Disk/folder/file" && read.volumeName == "Disk" && read.targetDate == 2)
        #expect(AliasContents(Array(alias.bytes.prefix(20))) == nil)
        #expect(read.path(from: "/other/place/from") == "/other/place/folder/file")
        #expect(AliasContents.levels(from: "/a/b/c", to: "/a/d") == (up: 2, down: 1))
    }

    @Test func folders() throws {
        let fonts: UInt32 = 0x666F_6E74, preferences: UInt32 = 0x7072_6566
        #expect(FolderPlaces.path(of: fonts, in: .system) == "/System/Library/Fonts")
        #expect(FolderPlaces.path(of: preferences, in: .user) == "~/Library/Preferences")
        #expect(FolderPlaces.path(of: 0x7A7A_7A7A, in: .user) == nil)
        #expect(FolderPlaces.types.contains(fonts) && FolderPlaces.types == FolderPlaces.types.sorted())
        #expect(FolderPlaces.type(of: "/Users/me/Library/Preferences") { $0.hasPrefix("~") ? "/Users/me" + $0.dropFirst() : $0 } == preferences)
    }
}
