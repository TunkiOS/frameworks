import Foundation

/// A backup of a device over its com.apple.mobilebackup2 service, into a
/// backup folder laid out as iTunes keeps it. The device drives it: it asks
/// for files the last backup left, sends the files it is backing up, and asks
/// for folders to be made, moved and removed, all by paths relative to the
/// backup folder.
public final class MobileBackup {
    /// The service a backup runs over.
    public static let serviceName = "com.apple.mobilebackup2"

    private let link: DeviceLink
    private let root: String
    private let udid: String
    private let value: (String) -> String?
    private let fileManager = FileManager.default

    /// How many files the device sent, and how many bytes.
    public private(set) var files = 0, bytes = 0

    /// A backup over the stream, of the device with the udid, into the folder
    /// at `root` (which holds a folder for each device). `value` reads a value
    /// of the device by key, for the backup's Info.plist.
    public init(channel: DeviceLinkChannel, root: String, udid: String, value: @escaping (String) -> String?) {
        (self.link, self.root, self.udid, self.value) = (DeviceLink(channel), root, udid, value)
    }

    /// The folder iTunes keeps backups in, under a home folder.
    public static func defaultRoot(home: String) -> String { home + "/Library/Application Support/MobileSync/Backup" }

    /// The Info.plist of each backup in the folder, as Foundation objects.
    public static func sources(in root: String) -> [Any] {
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: root)) ?? []).sorted()
        return names.compactMap { name in
            guard let data = FileManager.default.contents(atPath: root + "/" + name + "/Info.plist") else { return nil }
            return try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        }
    }

    // MARK: The backup folder

    /// Device file kinds of the file transfer: data follows, the file is
    /// done, or this computer or the device could not read it.
    enum Chunk {
        static let data: UInt8 = 0x0C, success: UInt8 = 0x00, localError: UInt8 = 0x06, remoteError: UInt8 = 0x0B
    }

    /// The device's own small negative number for an errno.
    static func deviceError(_ code: Int32) -> Int {
        switch code {
        case ENOENT: -6
        case EEXIST: -7
        case ENOTDIR: -8
        case EISDIR: -9
        case ELOOP: -10
        case EIO: -11
        case ENOSPC: -15
        default: -1
        }
    }

    /// The full path of a path the device gave; nil for one that leaves the backup folder.
    func path(_ relative: String) -> String? {
        relative.split(separator: "/").contains("..") ? nil : root + "/" + relative
    }

    private func makeFolders(_ path: String) {
        try? fileManager.createDirectory(atPath: path, withIntermediateDirectories: true)
    }

    private func folder(of path: String) -> String {
        guard let slash = path.lastIndex(of: "/") else { return "." }
        return String(path[..<slash])
    }

    private func write(_ path: String, _ contents: Data) {
        makeFolders(folder(of: path))
        try? contents.write(to: URL(fileURLWithPath: path))
    }

    private func writePropertyList(_ path: String, _ value: Any) {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: value, format: .binary, options: 0) else { return }
        write(path, data)
    }

    private func freeSpace() -> Int {
        let attributes = try? fileManager.attributesOfFileSystem(forPath: root)
        return (attributes?[.systemFreeSize] as? NSNumber)?.intValue ?? 0
    }

    /// The Status.plist of a backup in a state ("new", "finished").
    static func status(state: String, full: Bool) -> [String: Any] {
        ["BackupState": state, "Date": Date(), "IsFullBackup": full, "SnapshotState": "finished",
         "UUID": UUID().uuidString, "Version": "2.4"]
    }

    /// The Info.plist iTunes lists a backup by.
    func info() -> [String: Any] {
        var info: [String: Any] = [:]
        for (name, key) in [("Build Version", "BuildVersion"), ("Device Name", "DeviceName"), ("Display Name", "DeviceName"),
                            ("GUID", "UniqueDeviceID"), ("Product Type", "ProductType"), ("Product Version", "ProductVersion"),
                            ("Serial Number", "SerialNumber"), ("Phone Number", "PhoneNumber"), ("IMEI", "InternationalMobileEquipmentIdentity")] {
            if let found = value(key) { info[name] = found }
        }
        info["Target Identifier"] = udid
        info["Unique Identifier"] = udid
        info["Target Type"] = "Device"
        info["Last Backup Date"] = Date()
        info["iTunes Version"] = "12.6.5.3"
        info["iTunes Settings"] = [String: Any]()
        return info
    }

    // MARK: Running

    /// Runs the backup, reporting progress in percent; true if the device says it finished whole.
    public func run(report: (Int32) -> Void) -> Bool {
        let directory = root + "/" + udid
        makeFolders(directory)
        writePropertyList(directory + "/Info.plist", info())
        writePropertyList(directory + "/Status.plist", Self.status(state: "new", full: true))
        if !fileManager.fileExists(atPath: directory + "/Manifest.plist") { writePropertyList(directory + "/Manifest.plist", [String: Any]()) }

        // The versions both ends speak, then that the device is ready.
        guard let hello = link.receive() as? [Any], hello.first as? String == "DLMessageVersionExchange",
              link.send(["DLMessageVersionExchange", "DLVersionsOk", 300] as [Any]),
              (link.receive() as? [Any])?.first as? String == "DLMessageDeviceReady" else { return false }
        guard link.process(["MessageName": "Hello", "SupportedProtocolVersions": [2.0, 2.1]]),
              let answer = link.receive() as? [Any], answer.count > 1,
              let code = Message.int((answer[1] as? [String: Any])?["ErrorCode"]), code == 0 else { return false }
        guard link.process(["MessageName": "Backup", "TargetIdentifier": udid, "SourceIdentifier": udid]) else { return false }
        report(0)

        var succeeded = false
        while let items = link.receive() as? [Any], let kind = items.first as? String {
            if items.count > 3, let progress = Message.double(items[3]), progress > 0, progress <= 100 { report(Int32(progress)) }
            switch kind {
            case "DLMessageDownloadFiles":
                downloadFiles(items.count > 1 ? (items[1] as? [Any] ?? []).compactMap { $0 as? String } : [])
            case "DLMessageUploadFiles":
                guard uploadFiles() else { return false }
            case "DLMessageGetFreeDiskSpace":
                link.status(0, nil, freeSpace())
            case "DLContentsOfDirectory":
                link.status(0, nil, listing(items.count > 1 ? items[1] as? String : nil))
            case "DLMessageCreateDirectory":
                if items.count > 1, let relative = items[1] as? String, let path = path(relative) { makeFolders(path) }
                link.status(0, nil, [String: Any]())
            case "DLMessageMoveFiles", "DLMessageMoveItems":
                for (from, to) in items.count > 1 ? (items[1] as? [String: Any] ?? [:]) : [:] {
                    guard let to = to as? String, let source = path(from), let target = path(to) else { continue }
                    makeFolders(folder(of: target))
                    rename(source, target)
                }
                link.status(0, nil, [String: Any]())
            case "DLMessageRemoveFiles", "DLMessageRemoveItems":
                for relative in items.count > 1 ? (items[1] as? [Any] ?? []).compactMap({ $0 as? String }) : [] {
                    guard let path = path(relative) else { continue }
                    if unlink(path) != 0 { rmdir(path) }
                }
                link.status(0, nil, [String: Any]())
            case "DLMessageCopyItem":
                if items.count > 2, let from = (items[1] as? String).flatMap(path), let to = (items[2] as? String).flatMap(path),
                   let contents = fileManager.contents(atPath: from) { write(to, contents) }
                link.status(0, nil, [String: Any]())
            case "DLMessagePurgeDiskSpace":
                link.status(-1, "Not enough space", [String: Any]())
            case "DLMessageProcessMessage":
                let result = items.count > 1 ? items[1] as? [String: Any] : nil
                succeeded = (Message.int(result?["ErrorCode"]) ?? 0) == 0
                writePropertyList(directory + "/Status.plist", Self.status(state: "finished", full: true))
                writePropertyList(directory + "/Info.plist", info())
                report(100)
                return succeeded
            case "DLMessageDisconnect":
                return succeeded
            default:
                break
            }
        }
        return succeeded
    }

    /// Sends the files the device asks for from the last backup, then the status.
    private func downloadFiles(_ paths: [String]) {
        var errors: [String: Any] = [:]
        for relative in paths {
            _ = link.write(DeviceLink.number(relative.utf8.count) + Array(relative.utf8))
            if let path = path(relative), let contents = fileManager.contents(atPath: path).map(Array.init) {
                var at = 0
                while at < contents.count {
                    let end = min(at + 32768, contents.count)
                    _ = link.write(DeviceLink.number(end - at + 1) + [Chunk.data] + contents[at..<end])
                    at = end
                }
                _ = link.write(DeviceLink.number(1) + [Chunk.success])
            } else {
                let text = "No such file or directory"
                _ = link.write(DeviceLink.number(text.utf8.count + 1) + [Chunk.localError] + Array(text.utf8))
                errors[relative] = ["DLFileErrorString": text, "DLFileErrorCode": -6] as [String: Any]
            }
        }
        _ = link.write(DeviceLink.number(0))
        if errors.isEmpty { link.status(0, nil, [String: Any]()) } else { link.status(-13, "Multi status", errors) }
    }

    /// Receives the files being backed up, each as a name, a path and chunks,
    /// then sends the status; false if the stream fails.
    private func uploadFiles() -> Bool {
        var failure = 0, failureText: String?
        func fail(_ code: Int32) { (failure, failureText) = (Self.deviceError(code), String(cString: strerror(code))) }
        while true {
            guard let nameLength = link.readNumber() else { return false }
            if nameLength == 0 { break }
            guard link.read(nameLength) != nil, let pathLength = link.readNumber(), let pathBytes = link.read(pathLength) else { return false }
            var output: Int32 = -1
            if let target = path(String(decoding: pathBytes, as: UTF8.self)) {
                makeFolders(folder(of: target))
                unlink(target)
                output = open(target, O_WRONLY | O_CREAT | O_TRUNC, 0o644)
                if output < 0 { fail(errno) }
            } else {
                fail(EACCES)
            }
            defer { if output >= 0 { close(output) } }
            guard var length = link.readNumber(), var code = link.read(1)?.first else { return false }
            while code == Chunk.data {
                guard let chunk = link.read(length - 1) else { return false }
                if output >= 0 {
                    var done = 0
                    while done < chunk.count {
                        let wrote = chunk.withUnsafeBytes { Foundation.write(output, $0.baseAddress! + done, chunk.count - done) }
                        if wrote <= 0 { fail(errno); break }
                        done += wrote
                    }
                }
                bytes += chunk.count
                guard let next = link.readNumber() else { return false }
                length = next
                guard length > 0 else { break }
                guard let nextCode = link.read(1)?.first else { return false }
                code = nextCode
            }
            // The device could not read the file: its message follows.
            if code == Chunk.remoteError, length > 1 { _ = link.read(length - 1) }
            files += 1
        }
        if failure == 0 { link.status(0, nil, [String: Any]()) } else { link.status(failure, failureText, [String: Any]()) }
        return true
    }

    /// What a folder holds, for `DLContentsOfDirectory`.
    private func listing(_ relative: String?) -> [String: Any] {
        guard let relative, let folder = path(relative), let names = try? fileManager.contentsOfDirectory(atPath: folder) else { return [:] }
        var listing: [String: Any] = [:]
        for name in names {
            guard let attributes = try? fileManager.attributesOfItem(atPath: folder + "/" + name) else { continue }
            let isFolder = attributes[.type] as? FileAttributeType == .typeDirectory
            listing[name] = ["DLFileType": isFolder ? "DLFileTypeDirectory" : "DLFileTypeRegular",
                             "DLFileSize": (attributes[.size] as? NSNumber)?.intValue ?? 0,
                             "DLFileModificationDate": attributes[.modificationDate] as? Date ?? Date()] as [String: Any]
        }
        return listing
    }
}
