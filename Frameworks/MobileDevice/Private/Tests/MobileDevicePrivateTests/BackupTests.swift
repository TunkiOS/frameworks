import Foundation
import Testing
@testable import MobileDevicePrivate

/// A stream that gives what a test put in it and keeps what was sent.
private final class ScriptedChannel: DeviceLinkChannel {
    var incoming: [UInt8] = []
    var sent: [UInt8] = []

    func send(_ bytes: [UInt8]) -> Bool {
        sent += bytes
        return true
    }

    func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int? {
        guard !incoming.isEmpty else { return nil }
        let taken = min(count, incoming.count)
        incoming.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: taken) }
        incoming.removeFirst(taken)
        return taken
    }

    func message(_ value: Any) {
        let body = Array(try! PropertyListSerialization.data(fromPropertyList: value, format: .binary, options: 0))
        incoming += DeviceLink.number(body.count) + body
    }

    func raw(_ bytes: [UInt8]) { incoming += bytes }

    func text(_ text: String) { incoming += DeviceLink.number(text.utf8.count) + Array(text.utf8) }
}

/// Reads back what was sent.
private struct SentReader {
    var bytes: [UInt8]
    var at = 0

    mutating func number() -> Int? {
        guard at + 4 <= bytes.count else { return nil }
        defer { at += 4 }
        return bytes[at..<(at + 4)].reduce(0) { ($0 << 8) | Int($1) }
    }

    mutating func take(_ count: Int) -> [UInt8] {
        defer { at += count }
        return Array(bytes[at..<(at + count)])
    }

    mutating func message() -> [Any]? {
        guard let length = number() else { return nil }
        return try? PropertyListSerialization.propertyList(from: Data(take(length)), options: [], format: nil) as? [Any]
    }

    mutating func statusCode() -> Int? {
        guard let message = message(), message.first as? String == "DLMessageStatusResponse" else { return nil }
        return message[1] as? Int
    }
}

private func temporaryFolder() -> String {
    let path = NSTemporaryDirectory() + "/MobileBackupTests-" + UUID().uuidString
    try! FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

@Test func deviceLinkFramesMessagesBehindBigEndianLengths() throws {
    #expect(DeviceLink.number(0x0102_0304) == [1, 2, 3, 4])
    let channel = ScriptedChannel()
    let link = DeviceLink(channel)
    #expect(link.status(-13, "Multi status", ["a": 1]))
    var reader = SentReader(bytes: channel.sent)
    let read = reader.message()
    let status = try #require(read)
    #expect(status.first as? String == "DLMessageStatusResponse")
    #expect(status[1] as? Int == -13)
    #expect(status[2] as? String == "Multi status")
    #expect(Array(channel.sent[4..<12]) == Array("bplist00".utf8))

    channel.sent = []
    link.status(0)
    reader = SentReader(bytes: channel.sent)
    #expect(reader.message()?[2] as? String == DeviceLink.emptyParameter)

    channel.message(["DLMessageDeviceReady"])
    #expect((link.receive() as? [Any])?.first as? String == "DLMessageDeviceReady")
    // A length that cannot be right, and a stream that ends, read as nothing.
    channel.raw([0xFF, 0xFF, 0xFF, 0xFF])
    #expect(link.receive() == nil)
    channel.incoming = []
    #expect(link.read(1) == nil)
}

@Test func aBackupStoresWhatTheDeviceSends() throws {
    let root = temporaryFolder()
    defer { try? FileManager.default.removeItem(atPath: root) }
    let udid = "MOCKUDID0001"
    let channel = ScriptedChannel()
    channel.message(["DLMessageVersionExchange", 300, 0] as [Any])
    channel.message(["DLMessageDeviceReady"])
    channel.message(["DLMessageProcessMessage", ["ErrorCode": 0]] as [Any])
    channel.message(["DLMessageCreateDirectory", udid + "/Snapshot", 0, 10.0] as [Any])
    channel.message(["DLMessageUploadFiles", [String: Any](), 0, 50.0] as [Any])
    channel.text("name")
    channel.text(udid + "/Snapshot/a.txt")
    channel.raw(DeviceLink.number(6) + [0x0C] + Array("hello".utf8) + DeviceLink.number(1) + [0x00])
    channel.raw(DeviceLink.number(0))
    channel.message(["DLMessageDownloadFiles", [udid + "/Snapshot/a.txt", udid + "/missing"], 0, 60.0] as [Any])
    channel.message(["DLMessageGetFreeDiskSpace"])
    channel.message(["DLMessageMoveItems", [udid + "/Snapshot/a.txt": udid + "/a.txt"]] as [Any])
    channel.message(["DLMessageRemoveItems", [udid + "/Snapshot"]] as [Any])
    // A path that would leave the backup folder is refused, and its bytes read past.
    channel.message(["DLMessageUploadFiles", [String: Any]()] as [Any])
    channel.text("name")
    channel.text("../escaped.txt")
    channel.raw(DeviceLink.number(3) + [0x0C] + Array("no".utf8) + DeviceLink.number(1) + [0x00] + DeviceLink.number(0))
    channel.message(["DLMessageProcessMessage", ["ErrorCode": 0]] as [Any])

    let values = ["DeviceName": "Mock Phone", "ProductType": "iPhone1,1"]
    let backup = MobileBackup(channel: channel, root: root, udid: udid) { values[$0] }
    var reports: [Int32] = []
    #expect(backup.run { reports.append($0) })
    #expect(reports == [0, 10, 50, 60, 100])
    #expect(backup.files == 2)

    let folder = root + "/" + udid
    #expect(FileManager.default.contents(atPath: folder + "/a.txt") == Data("hello".utf8))
    #expect(!FileManager.default.fileExists(atPath: folder + "/Snapshot"))
    #expect(!FileManager.default.fileExists(atPath: root + "/../escaped.txt"))
    let info = try #require(MobileBackup.sources(in: root).first as? [String: Any])
    #expect(info["Device Name"] as? String == "Mock Phone")
    #expect(info["Product Type"] as? String == "iPhone1,1")
    #expect(info["Unique Identifier"] as? String == udid)
    #expect(info["Serial Number"] == nil)
    let status = try #require(FileManager.default.contents(atPath: folder + "/Status.plist"))
    #expect((try PropertyListSerialization.propertyList(from: status, options: [], format: nil) as? [String: Any])?["BackupState"] as? String == "finished")
    #expect(FileManager.default.fileExists(atPath: folder + "/Manifest.plist"))

    var sent = SentReader(bytes: channel.sent)
    #expect(sent.message() as? [AnyHashable] == ["DLMessageVersionExchange", "DLVersionsOk", 300])
    #expect((sent.message()?[1] as? [String: Any])?["MessageName"] as? String == "Hello")
    #expect((sent.message()?[1] as? [String: Any])?["MessageName"] as? String == "Backup")
    #expect(sent.statusCode() == 0)   // the folder was made
    #expect(sent.statusCode() == 0)   // the file was stored
    // The files asked for: the one stored, in chunks, and the missing one, with an error.
    #expect(sent.number() == (udid + "/Snapshot/a.txt").utf8.count)
    #expect(sent.take((udid + "/Snapshot/a.txt").utf8.count) == Array((udid + "/Snapshot/a.txt").utf8))
    #expect(sent.number() == 6)
    #expect(sent.take(6) == [0x0C] + Array("hello".utf8))
    #expect(sent.number() == 1)
    #expect(sent.take(1) == [0x00])
    #expect(sent.number() == (udid + "/missing").utf8.count)
    _ = sent.take((udid + "/missing").utf8.count)
    let errorLength = sent.number() ?? 0
    #expect(sent.take(errorLength).first == 0x06)
    #expect(sent.number() == 0)
    #expect(sent.statusCode() == -13)
    #expect((sent.message()?[3] as? Int ?? 0) > 0)
    #expect(sent.statusCode() == 0)   // moved
    #expect(sent.statusCode() == 0)   // removed
    #expect(sent.statusCode() != 0)   // refused
    #expect(sent.message() == nil)
}

@Test func aBackupTheDeviceRefusesFails() {
    let root = temporaryFolder()
    defer { try? FileManager.default.removeItem(atPath: root) }
    let channel = ScriptedChannel()
    channel.message(["DLMessageVersionExchange", 300, 0] as [Any])
    channel.message(["DLMessageDeviceReady"])
    channel.message(["DLMessageProcessMessage", ["ErrorCode": 1]] as [Any])
    let backup = MobileBackup(channel: channel, root: root, udid: "MOCKUDID0001") { _ in nil }
    var reports: [Int32] = []
    #expect(!backup.run { reports.append($0) })
    #expect(reports.isEmpty)

    let finished = ScriptedChannel()
    finished.message(["DLMessageVersionExchange", 300, 0] as [Any])
    finished.message(["DLMessageDeviceReady"])
    finished.message(["DLMessageProcessMessage", ["ErrorCode": 0]] as [Any])
    finished.message(["DLMessageProcessMessage", ["ErrorCode": 105, "ErrorDescription": "Not enough space"]] as [Any])
    #expect(!MobileBackup(channel: finished, root: root, udid: "MOCKUDID0001") { _ in nil }.run { _ in })
}

@Test func backupSourcesAreTheInfoOfEachBackup() throws {
    let root = temporaryFolder()
    defer { try? FileManager.default.removeItem(atPath: root) }
    #expect(MobileBackup.sources(in: root + "/none").isEmpty)
    try FileManager.default.createDirectory(atPath: root + "/empty", withIntermediateDirectories: true)
    try FileManager.default.createDirectory(atPath: root + "/one", withIntermediateDirectories: true)
    let info = try PropertyListSerialization.data(fromPropertyList: ["Device Name": "One"], format: .xml, options: 0)
    try info.write(to: URL(fileURLWithPath: root + "/one/Info.plist"))
    let sources = MobileBackup.sources(in: root)
    #expect(sources.count == 1)
    #expect((sources.first as? [String: String])?["Device Name"] == "One")
    #expect(MobileBackup.defaultRoot(home: "/home/a") == "/home/a/Library/Application Support/MobileSync/Backup")
}
