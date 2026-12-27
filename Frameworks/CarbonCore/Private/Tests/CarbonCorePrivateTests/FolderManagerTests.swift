import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// The Folder Manager's folders, descriptors and routings, from the Folder
// Manager Reference.

@Suite struct FolderManagerTests {

    private final class Home {
        let path: String
        let folders: FolderManager

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("folders-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = made.resolvingSymlinksInPath().path
            let files = FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false)
            files.folderLocations = .macHome(path)
            folders = FolderManager(files: files)
        }

        deinit { try? FileManager.default.removeItem(atPath: path) }
    }

    private static func code(_ text: StaticString) -> UInt32 { text.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } } }
    private static let user: Int16 = -32763, appropriate: Int16 = -32767
    private static let preferences = code("pref"), library = code("dlib"), own = code("mine")

    @Test func findingAndMaking() throws {
        let home = try Home(), folders = home.folders
        #expect(try folders.place(of: Self.preferences, in: Self.user) == home.path + "/Library/Preferences")
        #expect(throws: MacError.fileNotFound) { try folders.folder(Self.preferences, in: Self.appropriate) }
        #expect(try folders.folder(Self.preferences, in: Self.appropriate, creating: true) == home.path + "/Library/Preferences")
        let found = try folders.folderID(Self.preferences, in: Self.appropriate, creating: false)
        #expect(found.volume == -100)
        #expect(folders.files.path(ofDirectory: DirectoryID(UInt32(bitPattern: found.folder))) == home.path + "/Library/Preferences")
        #expect(try folders.type(ofFolder: found.folder, in: Self.user) == Self.preferences)
        #expect(try folders.name(of: Self.preferences, in: Self.user) == "Preferences")
    }

    @Test func places() throws {
        let home = try Home(), folders = home.folders
        // One that only the table knows is in the user's library too.
        #expect(try folders.place(of: Self.code("scrn"), in: Self.user) == home.path + "/Library/Screen Savers")
        #expect(try folders.place(of: Self.preferences, in: -32765) == "/Library/Preferences")
        #expect(try folders.place(of: Self.preferences, in: -32766) == "/System/Library/Preferences")
        #expect(try folders.place(of: Self.code("root"), in: -100) == "/")
        #expect(try folders.name(of: Self.code("root"), in: -100) == "Macintosh HD")
        #expect(throws: MacError.fileNotFound) { try folders.place(of: Self.own, in: 0) }
        #expect(throws: MacError.noSuchVolume) { try folders.place(of: Self.preferences, in: 7) }
    }

    @Test func descriptors() throws {
        let home = try Home(), folders = home.folders
        let mine = FolderDescriptor(kind: Self.code("relf"), location: Self.preferences, name: "My Settings")
        try folders.add(Self.own, mine, replacing: false)
        #expect(throws: MacError.duplicateFolderDescriptor) { try folders.add(Self.own, mine, replacing: false) }
        #expect(throws: MacError.duplicateFolderDescriptor) { try folders.add(Self.preferences, mine, replacing: false) }
        #expect(try folders.folder(Self.own, in: Self.user, creating: true) == home.path + "/Library/Preferences/My Settings")
        #expect(folders.types.first == Self.own)
        #expect(try folders.descriptor(of: Self.own) == mine)

        let known = try folders.descriptor(of: Self.preferences)
        #expect(known.location == Self.library && known.name == "Preferences")
        let record = known.record(of: Self.preferences)
        #expect(record.count == FolderDescriptor.recordSize)
        #expect(record.withUnsafeBytes { $0.load(fromByteOffset: 4, as: UInt32.self) } == Self.preferences)
        #expect(record[32] == 11 && record[33] == UInt8(ascii: "P"))

        folders.remove(Self.own)
        #expect(throws: MacError.fileNotFound) { try folders.place(of: Self.own, in: Self.user) }
        #expect(throws: MacError.badFolderDescriptor) { try folders.descriptor(of: Self.own) }
        #expect(!folders.types.contains(Self.own))
    }

    @Test func foldersInEachOtherAreNowhere() throws {
        let folders = try Home().folders
        try folders.add(Self.own, FolderDescriptor(kind: Self.code("relf"), location: Self.code("yous"), name: "Mine"), replacing: false)
        try folders.add(Self.code("yous"), FolderDescriptor(kind: Self.code("relf"), location: Self.own, name: "Yours"), replacing: false)
        #expect(throws: MacError.badFolderDescriptor) { try folders.place(of: Self.own, in: Self.user) }
    }

    @Test func whatIsInAFolder() throws {
        let home = try Home(), folders = home.folders
        let place = try folders.folder(Self.preferences, in: Self.user, creating: true), file = place + "/Settings"
        #expect(FileManager.default.createFile(atPath: file, contents: nil))
        #expect(try folders.isEnclosed(file, in: Self.preferences, Self.user))
        #expect(try folders.isEnclosed(file, in: Self.library, 0))
        #expect(try !folders.isEnclosed(place, in: Self.preferences, Self.user))
        #expect(try !folders.isEnclosed(home.path, in: Self.preferences, Self.user))
        #expect(throws: MacError.fileNotFound) { try folders.isEnclosed(file + " 2", in: Self.preferences, Self.user) }
    }

    @Test func routings() throws {
        let folders = try Home().folders
        let routing = FolderRouting(fileType: Self.code("TEXT"), from: Self.preferences, to: Self.own, flags: 5)
        try folders.add(routing, replacing: false)
        #expect(throws: MacError.duplicateRouting) { try folders.add(routing, replacing: false) }
        var other = routing
        other.to = Self.library
        try folders.add(other, replacing: true)
        #expect(try folders.routing(of: routing.fileType, from: routing.from) == other)
        #expect(folders.routings == [other] && other.record.count == FolderRouting.recordSize)
        try folders.removeRouting(of: routing.fileType, from: routing.from)
        #expect(throws: MacError.routingNotFound) { try folders.removeRouting(of: routing.fileType, from: routing.from) }
    }
}
