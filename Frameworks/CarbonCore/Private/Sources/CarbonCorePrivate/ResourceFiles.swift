// The Resource Manager's files by their forks: making them, opening them and
// putting them in the chain that is searched, for file systems whose
// resource forks have no path of their own.
import GraphiteCore
import GraphiteFiles
import GraphiteResources

extension ResourceStatus {
    public static let removeFailed: Int16 = -196
    public static let inMemory: Int16 = -188
    public static let writingPastEnd: Int16 = -189
    public static let outOfBounds: Int16 = -190
}

/// Where InsertResourceFile puts a file.
public enum ResourcePlace: Int16, Sendable {
    case belowSystem = 0, belowApplication = 1, aboveApplication = 2, aboveAll = 4
}

extension ResourceManager {

    /// Does something whose result ResError has then.
    private func keep<Result>(_ failed: Result, _ body: () throws(MacError) -> Result) -> Result {
        do {
            let result = try body()
            fail(0)
            return result
        } catch {
            fail(Int16(truncatingIfNeeded: error.code))
            return failed
        }
    }

    // MARK: Opening and making files

    /// Opens the resources in a fork of a file, in the chain, as the current
    /// file, or out of it: its reference number, or -1.
    public func open(path: String, _ fork: ForkKind, permission: Int8, orphan: Bool = false) -> Int16 {
        openApplicationIfNeeded()
        return keep(-1) { () throws(MacError) in
            let permission = ForkPermission(permission)
            return orphan ? try chain.openOrphan(path, fork: fork, permission: permission) : try chain.open(path, fork: fork, permission: permission)
        }
    }

    /// The same for the resource fork of a file that a spec names.
    public func open(_ spec: FileSpec, permission: Int8, orphan: Bool = false) -> Int16 {
        guard let path = keep(nil, { () throws(MacError) in try found(spec) as String? }) else { return -1 }
        return open(path: path, .resource, permission: permission, orphan: orphan)
    }

    private func found(_ spec: FileSpec) throws(MacError) -> String {
        guard let path = chain.fileSystem.path(of: spec), let found = chain.fileSystem.lookUp(path) else { throw .fileNotFound }
        return found
    }

    /// Puts an empty resource map in a file's resource fork, making the file
    /// first where there is none: dupFNErr if it has resources.
    public func create(_ spec: FileSpec, creator: UInt32 = 0, type: UInt32 = 0) {
        keep(()) { () throws(MacError) in
            guard let path = chain.fileSystem.path(of: spec) else { throw .fileNotFound }
            try chain.create(path, finderInfo: FinderInfo(type: FourCharCode(type), creator: FourCharCode(creator)))
        }
    }

    /// Puts an empty resource map in a fork of a file that is there.
    public func create(path: String, _ fork: ForkKind) {
        keep(()) { () throws(MacError) in try chain.create(path, fork: fork) }
    }

    // MARK: The chain

    /// Puts an open file at a place in the chain, taking it from the one it
    /// had. The current file stays the current one.
    public func insertFile(_ reference: Int16, _ place: Int16) {
        openApplicationIfNeeded()
        keep(()) { () throws(MacError) in
            guard let place = ResourcePlace(rawValue: place) else { throw .parameter }
            let current = chain.current
            if chain.files.contains(where: { $0.reference == reference }) { try chain.detach(reference) }
            // There is no System file, so its place is the application's.
            let application = chain.files.firstIndex { applicationFiles.contains($0.reference) } ?? chain.files.count
            switch place {
            case .aboveAll: try chain.insert(reference, at: 0)
            case .aboveApplication: try chain.insert(reference, at: application)
            case .belowApplication, .belowSystem: try chain.insert(reference, at: chain.files.count)
            }
            if current != 0, chain.current != current { try chain.use(current) }
        }
    }

    /// The first file of the chain, or the one after another: 0 after the
    /// last.
    public func file(after reference: Int16?) -> Int16 {
        openApplicationIfNeeded()
        return keep(0) { () throws(MacError) in
            guard let reference else {
                guard let first = chain.files.first else { throw .resourceFileNotFound }
                return first.reference
            }
            guard let index = chain.files.firstIndex(where: { $0.reference == reference }) else { throw .resourceFileNotFound }
            return index + 1 < chain.files.count ? chain.files[index + 1].reference : 0
        }
    }

    // MARK: Parts of a resource

    /// Reads part of a resource from its file, as much as there is, and tells
    /// what the reference says of the part and of the handle.
    public func readPart(of handle: UInt, at offset: Int, count: Int) -> [UInt8] {
        let size = sizeOnDisk(of: handle)
        guard lastError == 0 else { return [] }
        guard offset >= 0, offset <= size, count >= 0 else { fail(ResourceStatus.outOfBounds); return [] }
        let bytes = read(handle, at: offset, count: count)
        if lastError == 0 { fail(bytes.count < count ? ResourceStatus.outOfBounds : memory.block(of: handle) != 0 ? ResourceStatus.inMemory : 0) }
        return bytes
    }

    /// Changes part of a resource in its file, which grows for it.
    public func writePart(_ bytes: [UInt8], of handle: UInt, at offset: Int) {
        let size = sizeOnDisk(of: handle)
        guard lastError == 0 else { return }
        guard offset >= 0, offset <= size else { return fail(ResourceStatus.outOfBounds) }
        write(bytes, to: handle, at: offset)
        if lastError == 0 { fail(offset + bytes.count > size ? ResourceStatus.writingPastEnd : memory.block(of: handle) != 0 ? ResourceStatus.inMemory : 0) }
    }

    // MARK: Strings

    /// GetIndString: a string of a 'STR#' resource by its place from 1, empty
    /// for one it doesn't have.
    public func string(at index: Int16, ofList id: Int16) -> PascalString {
        let handle = get(type: 0x5354_5223, id: id)
        guard handle != 0 else { return PascalString() }
        if memory.block(of: handle) == 0 { load(handle) }
        guard let list = try? StringList(bytes: memory.bytes(of: handle)) else { return PascalString() }
        return list[Int(index)]
    }
}
