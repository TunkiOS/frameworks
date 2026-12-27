import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// Operations on whole items, their progress, and notifications of folders,
// from the File Manager Reference.

@Suite struct ItemOperationsTests {

    private final class Home {
        let path: String
        let files: ReferencedFiles
        let operations: ItemOperations

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("operations-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = try #require(ReferencedFiles.realPath(made.path))
            let system = FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false)
            system.folderLocations = .macHome(path)
            files = ReferencedFiles(files: system)
            operations = ItemOperations(files: files, folders: FolderManager(files: system))
        }

        deinit { try? FileManager.default.removeItem(atPath: path) }

        func write(_ name: String, _ text: String) throws { try Data(text.utf8).write(to: URL(fileURLWithPath: path + "/" + name)) }
        func text(_ name: String) -> String? { FileManager.default.contents(atPath: path + "/" + name).map { String(decoding: $0, as: UTF8.self) } }
        func makeFolder(_ name: String) throws { try FileManager.default.createDirectory(atPath: path + "/" + name, withIntermediateDirectories: true) }
        func isThere(_ name: String) -> Bool { FileManager.default.fileExists(atPath: path + "/" + name) }
    }

    @Test func copyingAndMoving() throws {
        let home = try Home(), operations = home.operations
        try home.write("a", "one")
        try home.makeFolder("There")
        let reference = try home.files.reference(to: home.path + "/a")
        #expect(try operations.perform(.copy, home.path + "/a", into: home.path + "/There", named: Array("b/c".utf16)) == home.path + "/There/b:c")
        #expect(try home.files.path(of: reference) == home.path + "/a")
        #expect(try operations.perform(.move, home.path + "/a", into: home.path + "/There") == home.path + "/There/a")
        #expect(try home.files.path(of: reference) == home.path + "/There/a")
        #expect(throws: MacError.parameter) { try operations.perform(.copy, home.path + "/There/a") }
        #expect(throws: MacError.badName) { try operations.perform(.copy, home.path + "/There/a", into: home.path, named: Array("a:b".utf16)) }
        #expect(throws: MacError.fileNotFound) { try operations.path(home.path + "/none") }
        #expect(try operations.path(home.path + "/There/../There") == home.path + "/There")
    }

    @Test func trash() throws {
        let home = try Home()
        for _ in 0 ..< 2 {
            try home.write("a.txt", "one")
            #expect(try home.operations.perform(.trash, home.path + "/a.txt").hasPrefix(home.path + "/.Trash/a"))
        }
        #expect(!home.isThere("a.txt") && home.isThere(".Trash/a.txt") && home.isThere(".Trash/a 2.txt"))
    }

    @Test func replacing() throws {
        let home = try Home(), operations = home.operations
        func refill() throws {
            for name in ["old", "new", "kept", "renamed"] { try? FileManager.default.removeItem(atPath: home.path + "/" + name) }
            try home.write("old", "old")
            try home.write("new", "new")
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: home.path + "/old")
            try FileManager.default.setAttributes([.posixPermissions: 0o640], ofItemAtPath: home.path + "/new")
        }
        func mode(_ name: String) throws -> Int { try #require(FileManager.default.attributesOfItem(atPath: home.path + "/" + name)[.posixPermissions] as? NSNumber).intValue }
        let old = home.path + "/old", new = home.path + "/new"
        try refill()
        try home.files.files.setFinderInfo(FinderInfo(type: "TEXT", creator: "ttxt"), at: old)
        #expect(try operations.replace(old, with: new) == old)
        #expect(home.text("old") == "new" && !home.isThere("new"))
        #expect(try mode("old") == 0o600 && home.files.files.catalogInfo(at: old).finderInfo.type == "TEXT")
        try refill()
        #expect(try operations.replace(old, with: new, backup: Array("kept".utf16), options: [.keepsBackup, .keepsNewPermissions]) == old)
        #expect(try home.text("old") == "new" && home.text("kept") == "old" && mode("old") == 0o640)
        try refill()
        #expect(try operations.replace(old, with: new, named: Array("renamed".utf16)) == home.path + "/renamed")
        #expect(home.text("renamed") == "new" && !home.isThere("old") && !home.isThere("new"))
        try refill()
        #expect(throws: MacError.parameter) { try operations.replace(old, with: new, options: .keepsBackup) }
        #expect(throws: MacError.duplicateFileName) { try operations.replace(old, with: new, named: Array("new".utf16)) }
        try home.makeFolder("Folder")
        #expect(throws: MacError(-1409)) { try operations.replace(home.path + "/Folder", with: new) }
        #expect(home.text("old") == "old" && home.text("new") == "new")
    }

    @Test func progress() throws {
        let home = try Home(), operation = ItemOperation(home.operations)
        try home.makeFolder("Folder")
        try home.write("Folder/a", "12")
        try home.write("Folder/b", "345")
        #expect(operation.report.numbers.isEmpty && operation.claim() && !operation.claim())
        var reports: [ItemOperationReport] = []
        operation.run(.copy, home.path + "/Folder", into: home.path, named: Array("Copy".utf16), options: [], interval: 0) { reports.append($0) }
        #expect(reports.map(\.stage) == [.preflighting, .running, .running, .running, .complete])
        #expect(reports.map(\.done.items) == [0, 0, 1, 2, 3])
        #expect(reports.map(\.item) == [String](repeating: home.path + "/Folder", count: 4) + [home.path + "/Copy"])
        #expect(reports[0].numbers.count == 5 && reports[1].numbers.count == 10)
        let last = Dictionary(uniqueKeysWithValues: operation.report.numbers.map { ($0.key, $0.value) })
        #expect(last["kFSOperationTotalBytesKey"] == 5 && last["kFSOperationBytesDoneKey"] == 5 && last["kFSOperationBytesRemainingKey"] == 0)
        #expect(last["kFSOperationTotalObjectsKey"] == 3 && last["kFSOperationObjectsDoneKey"] == 3 && last["kFSOperationUserVisibleObjectsDoneKey"] == 1)
        // With an interval, only where that much time went by.
        var time: UInt64 = 0
        reports = []
        ItemOperation(home.operations).run(.copy, home.path + "/Folder", into: home.path, named: Array("Slow".utf16), options: [], interval: 3600, clock: { time += 1; return time }) { reports.append($0) }
        #expect(reports.map(\.stage) == [.preflighting, .running, .complete])
    }

    @Test func stopping() throws {
        let home = try Home()
        try home.makeFolder("Folder")
        try home.write("Folder/a", "12")
        let early = ItemOperation(home.operations)
        early.cancel()
        var stages: [ItemOperationReport.Stage] = []
        early.run(.move, home.path + "/Folder", into: home.path, named: Array("Copy".utf16), options: [], interval: 0) { stages.append($0.stage) }
        #expect(stages == [.preflighting, .complete] && early.report.error == -128 && home.isThere("Folder"))
        let late = ItemOperation(home.operations)
        late.run(.copy, home.path + "/Folder", into: home.path, named: Array("Copy".utf16), options: [], interval: 0) { if $0.done.items == 1 { late.cancel() } }
        #expect(late.report.stage == .complete && late.report.error == -128 && !home.isThere("Copy"))
        let missing = ItemOperation(home.operations)
        missing.run(.copy, home.path + "/none", into: home.path, named: nil, options: [], interval: 0) { _ in }
        #expect(missing.report.stage == .complete && missing.report.error == -43)
    }

    @Test func onAThread() async throws {
        let home = try Home()
        try home.write("a", "12")
        let last = await withCheckedContinuation { continuation in
            let started = ItemOperation(home.operations).start(.copy, home.path + "/a", into: home.path, named: Array("b".utf16), options: [], interval: 0) {
                if $0.stage == .complete { continuation.resume(returning: $0) }
            }
            #expect(started)
        }
        #expect(last.error == 0 && last.item == home.path + "/b" && home.text("b") == "12")
    }

    @Test func subscriptions() throws {
        let home = try Home()
        try home.makeFolder("A")
        try home.write("note", "")
        let top = try home.files.reference(to: home.path), folder = try home.files.reference(to: home.path + "/A")
        var subscriptions = FolderSubscriptions()
        let first = try subscriptions.add(top, function: 1, context: 2, options: 0)
        let second = try subscriptions.add(folder, function: 3, context: 4, options: 1)
        #expect(subscriptions[first]?.function == 1 && subscriptions[second]?.folder == folder && first != second)
        #expect(throws: MacError.notAFolder) { try subscriptions.add(home.files.reference(to: home.path + "/note"), function: 1, context: 2, options: 0) }
        #expect(try subscriptions.listeners(1, of: folder) == [second] && subscriptions.listeners(1, of: nil) == [first])
        #expect(throws: MacError.parameter) { try subscriptions.listeners(2, of: nil) }
        try subscriptions.remove(first)
        #expect(throws: MacError.parameter) { try subscriptions.remove(first) }
        #expect(subscriptions[first] == nil && !subscriptions.isEmpty)
    }
}
