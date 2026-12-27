// The Alias Manager off Apple platforms: records that find an item again by
// where it was, how far it was from another, and its number; and alias
// files, which have such a record as a resource.
import Foundation
import GraphiteCore
import GraphiteFiles
import GraphiteResources

public final class AliasManager: Sendable {

    /// The program's, in the same file system as its FSSpecs.
    public static let shared = AliasManager(files: ClassicFiles.shared.files)

    public let files: FileSystem

    public init(files: FileSystem) { self.files = files }

    // MARK: Records

    /// The record of an item, or of one that isn't there in a folder that is.
    public func record(of target: String, from file: String? = nil, isMinimal: Bool = false, isDirectory: Bool? = nil) throws(MacError) -> AliasContents {
        let folder = ReferencedFiles.parent(of: target), item = try? Alias(target: target)
        guard let parent = try? Alias(target: folder), parent.isDirectory else { throw .directoryNotFound }
        let info = item == nil ? nil : try? files.catalogInfo(at: target)
        var record = AliasContents(isDirectory: item?.isDirectory ?? isDirectory ?? false, volumeName: files.volume.name, volumeDate: (try? files.catalogInfo(at: "/"))?.created.classicSeconds ?? 0,
                                   targetDate: info?.created.classicSeconds ?? 0, targetName: target == "/" ? files.volume.name : FileNames.hfs(ReferencedFiles.name(of: target)),
                                   path: String(target.dropFirst()), mountPoint: "/", levels: file.map { AliasContents.levels(from: $0, to: target) }, isMinimal: isMinimal)
        // An item with a larger number is only found by its path.
        record.targetNumber = item?.inode.flatMap(UInt32.init(exactly:))
        record.folderNumber = parent.inode.flatMap(UInt32.init(exactly:))
        return record
    }

    /// The record of a whole path with colons, there or not.
    public func record(ofColonPath text: PascalString) throws(MacError) -> AliasContents {
        let parts = text.description.split(separator: ":").map { FileNames.posix(String($0)) }
        guard let volume = parts.first else { throw .parameter }
        let names = Array(parts.dropFirst()), isStartup = volume.lowercased() == files.volume.name.lowercased()
        let path = names.joined(separator: "/")
        if isStartup, let found = files.lookUp("/" + path) { return try record(of: found, isMinimal: true) }
        return AliasContents(isDirectory: names.isEmpty || text.description.hasSuffix(":"), volumeName: volume, volumeDate: 0, targetName: FileNames.hfs(names.last ?? volume), path: path,
                             mountPoint: isStartup ? "/" : "/Volumes/" + volume, isMinimal: true)
    }

    /// A record's bytes in place of those of another, which may have a
    /// program's own number at its start and its own bytes after its end.
    public static func bytes(of record: AliasContents, replacing old: [UInt8]) -> [UInt8] {
        Array(old.prefix(4) + record.bytes.dropFirst(4) + old.dropFirst(size(of: old)))
    }

    /// The size that a record says it has.
    public static func size(of record: [UInt8]) -> Int { record.count < 6 ? record.count : Int(record[4]) << 8 | Int(record[5]) }

    // MARK: Finding targets

    /// The places a record's target may be, the likeliest first: where it was
    /// from another file, where it was, and where it went.
    public func candidates(_ record: AliasContents, from file: String?, relativeFirst: Bool = true) -> [String] {
        let whole = files.lookUp(record.fullPath) ?? record.fullPath
        let relative = file.flatMap(record.path(from:))
        let places = (relativeFirst ? [relative, whole] : [whole, relative]).compactMap { $0 }
        let there = places.compactMap { path in (try? Alias(target: path)).map { (path: path, item: $0) } }
        guard let number = record.targetNumber else { return Self.unique(there.map(\.path)) }
        func isTarget(_ item: Alias) -> Bool { item.inode == UInt64(number) && item.isDirectory == record.isDirectory }
        var found = there.filter { isTarget($0.item) }.map(\.path)
        if found.isEmpty, let device = device(near: whole),
           let moved = try? Alias(path: whole, device: device, inode: UInt64(number), isDirectory: record.isDirectory).resolve(in: files).path {
            found = [moved]
        }
        // Another item that has the target's place is taken for it: programs
        // save a document as a new file with the old one's name.
        return Self.unique(found + there.map(\.path))
    }

    private static func unique(_ paths: [String]) -> [String] {
        var seen: Set<String> = []
        return paths.filter { seen.insert($0).inserted }
    }

    /// The device of the nearest folder of a path that is there.
    private func device(near path: String) -> UInt64? {
        var folder = path
        while folder != "/" {
            folder = ReferencedFiles.parent(of: folder)
            if let device = (try? Alias(target: folder))?.device { return device }
        }
        return nil
    }

    /// The likeliest target of a record, and the record to have in its place
    /// where it is out of date. A minimal record is never changed.
    public func resolve(_ record: AliasContents, from file: String? = nil) throws(MacError) -> (path: String, updated: AliasContents?) {
        guard let path = candidates(record, from: file).first else { throw .fileNotFound }
        return (path, record.isMinimal ? nil : update(record, for: path, from: file))
    }

    /// The record that an item would have now, where that is another one.
    private func update(_ record: AliasContents, for path: String, from file: String?) -> AliasContents? {
        guard var now = try? self.record(of: path, from: file) else { return nil }
        // One that isn't resolved from a file keeps how far it was from one.
        if file == nil { now.levels = record.levels }
        // Where a file system doesn't keep when an item was made, that seems to change with the item.
        now.volumeDate = record.volumeDate
        if now.targetNumber == record.targetNumber { now.targetDate = record.targetDate }
        return now == record ? nil : now
    }

    /// Whether a record should be made again for its target.
    public func isOutOfDate(_ record: AliasContents, for path: String) -> Bool { update(record, for: path, from: nil) != nil }

    /// The name of the target (0), of a folder above it, or of its volume
    /// (-1). There are no servers (-2) or zones (-3).
    public func name(_ index: Int, in record: AliasContents) throws(MacError) -> String {
        switch index {
        case 0: return record.targetName
        case -1: return record.volumeName
        case -3, -2: return ""
        case 1...:
            let folders = record.path.split(separator: "/").dropLast()
            // The top folder has the volume's name.
            return index <= folders.count ? FileNames.hfs(String(folders[folders.count - index])) : index == folders.count + 1 && !record.path.isEmpty ? record.volumeName : ""
        default: throw .parameter
        }
    }

    // MARK: Alias files

    /// 'alis', the type of the resource an alias file has its record in.
    private static let resourceType = GraphiteCore.FourCharCode(0x616C_6973)

    private func link(_ path: String) -> String? { try? FileManager.default.destinationOfSymbolicLink(atPath: path) }

    /// Whether an item stands for another: a file with the Finder's flag for
    /// one, or a symbolic link.
    public func isAlias(_ path: String) -> Bool {
        if link(path) != nil { return true }
        guard let item = try? Alias(target: path), !item.isDirectory, let info = try? files.finderInfo(at: path) else { return false }
        return info.bytes[8] & 0x80 != 0
    }

    /// Where an alias file leads, by one step.
    private func target(ofFile path: String) throws(MacError) -> String {
        if let link = link(path) {
            let whole = link.hasPrefix("/") ? link : ReferencedFiles.join(ReferencedFiles.parent(of: path), link)
            let folder = URL(fileURLWithPath: ReferencedFiles.parent(of: whole)).resolvingSymlinksInPath().path, name = ReferencedFiles.name(of: whole)
            let target = name.isEmpty || name == "." || name == ".." ? URL(fileURLWithPath: whole).resolvingSymlinksInPath().path : ReferencedFiles.join(folder, name)
            guard self.link(target) != nil || (try? Alias(target: target)) != nil else { throw .fileNotFound }
            return target
        }
        let fork = try Fork(path: path, kind: .resource, permission: .read)
        defer { try? fork.close() }
        let file = try ResourceFile(fork: fork)
        guard let resource = file.resources(ofType: Self.resourceType).first else { throw .resourceNotFound }
        guard let record = AliasContents(try file.bytes(type: Self.resourceType, id: resource.id)) else { throw .parameter }
        return try resolve(record, from: path).path
    }

    /// What an item stands for: the item itself where it is no alias. A chain
    /// of aliases is followed to its end, or for a step.
    public func resolveFile(_ path: String, followingChains: Bool) throws(MacError) -> (path: String, wasAlias: Bool) {
        var path = path, steps = 0
        while isAlias(path), steps == 0 || followingChains {
            // Aliases can lead to each other.
            guard steps < 32 else { throw .fileNotFound }
            path = try target(ofFile: path)
            steps += 1
        }
        return (path, steps > 0)
    }
}
