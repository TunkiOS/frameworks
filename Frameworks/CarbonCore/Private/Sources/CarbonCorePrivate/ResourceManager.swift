// The Resource Manager over GraphiteResources' chain of open files: a
// resource read once is one handle, which every later Get of it answers
// with until it is released, detached or its file closes. A bundled
// application starts with its resource map open, the shared and the
// localized files as one, as CFBundleOpenBundleResourceMap opens it.

import Foundation
import GraphiteCore
import GraphiteFiles
import GraphiteResources

/// The Resource Manager's result codes.
public enum ResourceStatus {
    public static let notFound: Int16 = -192
    public static let fileNotFound: Int16 = -193
    public static let attributes: Int16 = -198
    public static let mapRead: Int16 = -199
    public static let addFailed: Int16 = -194
    public static let writePermission: Int16 = -61
    public static let parameter: Int16 = -50
}

public final class ResourceManager {

    /// A fork with a resource map and no resources.
    public static var emptyFork: [UInt8] { ResourceMap.emptyFork }

    nonisolated(unsafe) public static let shared = ResourceManager(chain: ResourceChain(fileSystem: ClassicFiles.shared.files))

    public let chain: ResourceChain
    public let memory: MemoryManager

    /// ResError: the last call's result.
    public private(set) var lastError: Int16 = 0

    private struct Key: Hashable {
        var reference: Int16
        var type: UInt32
        var id: Int16
    }

    /// Where each resource's handle came from, and each read resource's
    /// handle.
    private var origins: [UInt: Key] = [:]
    private var handles: [Key: UInt] = [:]

    private var openedApplication = false

    /// The files opened for the application's own resources.
    private(set) var applicationFiles: Set<Int16> = []

    /// The resources whose handles hold what their file is to have.
    private var changed: Set<UInt> = []

    /// Turns a resource's bytes from those of its file into those a program
    /// sees, or back, where a program has a converter for them; nothing for
    /// the bytes as they are.
    public var convert: ((_ type: UInt32, _ id: Int16, _ bytes: [UInt8], _ reading: Bool) -> [UInt8])?

    private func loaded(_ key: Key, _ bytes: [UInt8]) -> [UInt8] { converted(key, bytes, reading: true) }

    /// What the program's converter makes of the bytes. Off Apple platforms the system's own type whose numbers a program reads,
    /// a component's, is in the order of this processor without one.
    private func converted(_ key: Key, _ bytes: [UInt8], reading: Bool) -> [UInt8] {
        let converted = convert?(key.type, key.id, bytes, reading) ?? bytes
        #if !canImport(Darwin) && _endian(little)
        if key.type == ComponentResource.type, converted == bytes { return ComponentResource.swapped(bytes) }
        #endif
        return converted
    }

    public init(chain: ResourceChain = ResourceChain(fileSystem: FileSystem()),
                memory: MemoryManager = .shared) {
        self.chain = chain
        self.memory = memory
        memory.resourceDisposed = { [unowned self] handle in self.forget(handle) }
    }

    private func status(_ error: MacError) -> Int16 { Int16(truncatingIfNeeded: error.code) }

    // MARK: The application's resources

    /// The main bundle's resource file, named for its executable, and the
    /// localized one beside it, opened the first time a resource is asked
    /// for; nothing when the program isn't a bundle with one.
    public func openApplicationIfNeeded(bundle: Bundle = .main) {
        guard !openedApplication else { return }
        openedApplication = true
        guard let resources = bundle.resourcePath,
              let name = (bundle.infoDictionary?["CFBundleExecutable"] as? String) ?? bundle.executableURL?.lastPathComponent else { return }
        let base = resources + "/" + name + ".rsrc"
        guard FileManager.default.fileExists(atPath: base) else { return }
        let localized = bundle.path(forResource: name, ofType: "rsrc")
        chain.openApplication(base: base, localized: localized)
        applicationFiles = Set(chain.files.map(\.reference))
    }

    // MARK: Getting resources

    /// The resource's handle: the one given before, or a new one holding
    /// its bytes (empty when SetResLoad is off). 0 and resNotFound if no
    /// open file has it.
    private func handle(for found: () throws(MacError) -> ResourceChain.Found) -> UInt {
        openApplicationIfNeeded()
        let result: ResourceChain.Found
        do { result = try found() } catch {
            lastError = status(error)
            return 0
        }
        let key = Key(reference: result.reference, type: result.resource.type.rawValue, id: result.resource.id)
        if let existing = handles[key] {
            if memory.block(of: existing) == 0, let bytes = result.bytes { memory.setBytes(loaded(key, bytes), of: existing) }
            lastError = 0
            return existing
        }
        let handle: UInt
        if let bytes = result.bytes.map({ loaded(key, $0) }) {
            handle = memory.newHandle(bytes.count)
            guard handle != 0 else { lastError = memory.lastError; return 0 }
            memory.setBytes(bytes, of: handle)
        } else {
            handle = memory.newEmptyHandle()
        }
        memory.change(handle, set: .resource)
        handles[key] = handle
        origins[handle] = key
        lastError = 0
        return handle
    }

    public func get(type: UInt32, id: Int16, oneFile: Bool = false) -> UInt {
        handle { () throws(MacError) in try chain.get(type: FourCharCode(rawValue: type), id: id, oneFile: oneFile) }
    }

    public func get(type: UInt32, named name: PascalString, oneFile: Bool = false) -> UInt {
        handle { () throws(MacError) in try chain.get(type: FourCharCode(rawValue: type), named: name, oneFile: oneFile) }
    }

    /// GetIndResource: the index counts from 1.
    public func get(type: UInt32, index: Int, oneFile: Bool = false) -> UInt {
        handle { () throws(MacError) in try chain.get(type: FourCharCode(rawValue: type), index: index, oneFile: oneFile) }
    }

    public func count(type: UInt32, oneFile: Bool = false) -> Int {
        openApplicationIfNeeded()
        lastError = 0
        return chain.count(type: FourCharCode(rawValue: type), oneFile: oneFile)
    }

    public func types(oneFile: Bool = false) -> [UInt32] {
        openApplicationIfNeeded()
        lastError = 0
        return chain.types(oneFile: oneFile).map(\.rawValue)
    }

    /// GetIndType: 0 past the last type.
    public func type(at index: Int, oneFile: Bool = false) -> UInt32 {
        let all = types(oneFile: oneFile)
        return all.indices.contains(index - 1) ? all[index - 1] : 0
    }

    public func uniqueID(type: UInt32, oneFile: Bool = false) -> Int16 {
        openApplicationIfNeeded()
        lastError = 0
        return chain.uniqueID(type: FourCharCode(rawValue: type), oneFile: oneFile)
    }

    // MARK: A resource's handle

    public func isResource(_ handle: UInt) -> Bool { origins[handle] != nil }

    /// LoadResource: reads the bytes of a resource whose handle is empty.
    public func load(_ handle: UInt) {
        guard let key = origins[handle] else { lastError = ResourceStatus.notFound; return }
        guard memory.block(of: handle) == 0 else { lastError = 0; return }
        guard let file = chain.file(key.reference) else { lastError = ResourceStatus.fileNotFound; return }
        do {
            memory.setBytes(loaded(key, try file.bytes(type: FourCharCode(rawValue: key.type), id: key.id)), of: handle)
            lastError = 0
        } catch {
            lastError = status(error)
        }
    }

    /// ReleaseResource: disposes of the handle; resNotFound for a handle
    /// that isn't a resource's.
    public func release(_ handle: UInt) {
        guard origins[handle] != nil else { lastError = ResourceStatus.notFound; return }
        memory.change(handle, clear: .resource)
        forget(handle)
        memory.disposeHandle(handle)
        lastError = 0
    }

    /// DetachResource: the handle becomes the program's, the resource
    /// read again into a new one the next time it is got.
    public func detach(_ handle: UInt) {
        guard origins[handle] != nil else { lastError = ResourceStatus.notFound; return }
        memory.change(handle, clear: .resource)
        forget(handle)
        lastError = 0
    }

    private func forget(_ handle: UInt) {
        guard let key = origins.removeValue(forKey: handle) else { return }
        handles[key] = nil
        changed.remove(handle)
    }

    /// GetResInfo: the resource's ID, type and name.
    public func info(of handle: UInt) -> (id: Int16, type: UInt32, name: PascalString)? {
        guard let key = origins[handle], let file = chain.file(key.reference),
              let resource = file.resource(type: FourCharCode(rawValue: key.type), id: key.id) else {
            lastError = ResourceStatus.notFound
            return nil
        }
        lastError = 0
        return (key.id, key.type, resource.name ?? "")
    }

    public func attributes(of handle: UInt) -> UInt8 {
        guard let key = origins[handle], let file = chain.file(key.reference),
              let resource = file.resource(type: FourCharCode(rawValue: key.type), id: key.id) else {
            lastError = ResourceStatus.notFound
            return 0
        }
        lastError = 0
        return resource.attributes.rawValue
    }

    /// HomeResFile: -1 and resNotFound for a handle that isn't a resource's.
    public func home(of handle: UInt) -> Int16 {
        guard let key = origins[handle] else { lastError = ResourceStatus.notFound; return -1 }
        lastError = 0
        return key.reference
    }

    /// GetMaxResourceSize and GetResourceSizeOnDisk: the size in its file.
    public func sizeOnDisk(of handle: UInt) -> Int {
        guard let key = origins[handle], let file = chain.file(key.reference) else { lastError = ResourceStatus.notFound; return -1 }
        do {
            let size = try file.size(type: FourCharCode(rawValue: key.type), id: key.id)
            lastError = 0
            return size
        } catch {
            lastError = status(error)
            return -1
        }
    }

    // MARK: Files

    public var currentFile: Int16 { chain.current }

    public func use(_ reference: Int16) {
        do { try chain.use(reference); lastError = 0 } catch { lastError = status(error) }
    }

    /// CloseResFile: the file's resources' handles go with it.
    public func close(_ reference: Int16) {
        do {
            try writeChanges(of: reference)
            try chain.close(reference)
        } catch { lastError = status(error); return }
        for (handle, key) in origins where key.reference == reference {
            memory.change(handle, clear: .resource)
            forget(handle)
            memory.disposeHandle(handle)
        }
        lastError = 0
    }

    /// Opens a file of resources at a path, as FSOpenResourceFile does,
    /// making it current.
    @discardableResult
    public func open(path: String, dataFork: Bool = false) -> Int16 {
        do {
            let reference = try chain.open(path, fork: dataFork ? .data : .resource)
            lastError = 0
            return reference
        } catch {
            lastError = status(error)
            return -1
        }
    }

    /// A file of resources from bytes, for tests and for programs' own.
    @discardableResult
    public func open(bytes: [UInt8]) -> Int16 {
        do {
            let reference = try chain.open(bytes: bytes)
            lastError = 0
            return reference
        } catch {
            lastError = status(error)
            return -1
        }
    }

    public var loads: Bool {
        get { chain.loadsResources }
        set { chain.loadsResources = newValue }
    }

    // MARK: Changing resources

    /// Does something with a resource and its file, and keeps the result.
    private func change(_ handle: UInt, _ body: (Key, ResourceFile) throws(MacError) -> Void) {
        guard let key = origins[handle] else { lastError = ResourceStatus.notFound; return }
        guard let file = chain.file(key.reference) else { lastError = ResourceStatus.fileNotFound; return }
        do { try body(key, file); lastError = 0 } catch { lastError = status(error) }
    }

    private func stored(_ handle: UInt, _ key: Key) -> [UInt8] { converted(key, memory.bytes(of: handle), reading: false) }

    /// Puts the changed handles of a file's resources into it.
    private func writeChanges(of reference: Int16) throws(MacError) {
        guard let file = chain.file(reference) else { return }
        for handle in changed {
            guard let key = origins[handle], key.reference == reference else { continue }
            if memory.block(of: handle) != 0 { try file.writeResource(stored(handle, key), type: FourCharCode(rawValue: key.type), id: key.id) }
            changed.remove(handle)
        }
    }

    /// AddResource: a program's handle becomes a resource of the current file.
    public func add(_ handle: UInt, type: UInt32, id: Int16, name: PascalString?) {
        openApplicationIfNeeded()
        guard memory.isHandle(handle), origins[handle] == nil else { lastError = ResourceStatus.addFailed; return }
        let reference = chain.current
        guard let file = chain.file(reference) else { lastError = ResourceStatus.fileNotFound; return }
        let key = Key(reference: reference, type: type, id: id)
        do {
            try file.add(Resource(type: FourCharCode(rawValue: type), id: id, name: name), bytes: stored(handle, key))
            handles[key] = handle
            origins[handle] = key
            changed.insert(handle)
            memory.change(handle, set: .resource)
            lastError = 0
        } catch { lastError = status(error) }
    }

    /// ChangedResource: the file takes the handle's bytes when it is updated.
    public func markChanged(_ handle: UInt) {
        change(handle) { (key, file) throws(MacError) in
            try file.setBytes(stored(handle, key), type: FourCharCode(rawValue: key.type), id: key.id)
            changed.insert(handle)
        }
    }

    public func isChanged(_ handle: UInt) -> Bool { changed.contains(handle) }

    /// WriteResource: the file takes a changed handle's bytes now.
    public func write(_ handle: UInt) {
        change(handle) { (key, file) throws(MacError) in
            guard changed.contains(handle) else { return }
            try file.writeResource(stored(handle, key), type: FourCharCode(rawValue: key.type), id: key.id)
            changed.remove(handle)
        }
    }

    /// RemoveResource: the handle becomes the program's.
    public func remove(_ handle: UInt) {
        change(handle) { (key, file) throws(MacError) in
            try file.remove(type: FourCharCode(rawValue: key.type), id: key.id)
            memory.change(handle, clear: .resource)
            forget(handle)
        }
    }

    /// SetResInfo: a new ID, and a new name where there is one.
    public func setInfo(of handle: UInt, id: Int16, name: PascalString?) {
        change(handle) { (key, file) throws(MacError) in
            if id != key.id, file.resource(type: FourCharCode(rawValue: key.type), id: id) != nil { throw .addResourceFailed }
            try file.setInfo(type: FourCharCode(rawValue: key.type), id: key.id, newID: id, name: name.map { .some($0) })
            var moved = key
            moved.id = id
            handles[key] = nil
            handles[moved] = handle
            origins[handle] = moved
        }
    }

    public func setAttributes(of handle: UInt, to attributes: UInt8) {
        change(handle) { (key, file) throws(MacError) in
            try file.setAttributes(ResourceAttributes(rawValue: attributes), type: FourCharCode(rawValue: key.type), id: key.id)
        }
    }

    /// ReadPartialResource: some of the bytes in the file, whatever the handle holds.
    public func read(_ handle: UInt, at offset: Int, count: Int) -> [UInt8] {
        var result: [UInt8] = []
        change(handle) { (key, file) throws(MacError) in
            guard offset >= 0, count >= 0 else { throw .parameter }
            let bytes = try file.bytes(type: FourCharCode(rawValue: key.type), id: key.id)
            result = Array(bytes.dropFirst(offset).prefix(count))
        }
        return result
    }

    /// WritePartialResource: changes bytes in the file, which grows for them; the handle stays.
    public func write(_ bytes: [UInt8], to handle: UInt, at offset: Int) {
        change(handle) { (key, file) throws(MacError) in
            guard offset >= 0 else { throw .parameter }
            let type = FourCharCode(rawValue: key.type)
            var all = try file.bytes(type: type, id: key.id)
            if all.count < offset + bytes.count { all += [UInt8](repeating: 0, count: offset + bytes.count - all.count) }
            all.replaceSubrange(offset..<offset + bytes.count, with: bytes)
            try file.setBytes(all, type: type, id: key.id)
            changed.remove(handle)
        }
    }

    /// SetResourceSize: the size in the file; zeros where it grows.
    public func setSizeOnDisk(of handle: UInt, to size: Int) {
        change(handle) { (key, file) throws(MacError) in
            guard size >= 0 else { throw .parameter }
            let type = FourCharCode(rawValue: key.type), bytes = try file.bytes(type: type, id: key.id)
            try file.setBytes(Array(bytes.prefix(size)) + [UInt8](repeating: 0, count: max(0, size - bytes.count)), type: type, id: key.id)
        }
    }

    // MARK: Files that change

    /// UpdateResFile: writes what changed in a file.
    public func update(_ reference: Int16) {
        do {
            guard chain.file(reference) != nil else { throw MacError.resourceFileNotFound }
            try writeChanges(of: reference)
            try chain.update(reference)
            lastError = 0
        } catch let error as MacError { lastError = status(error) } catch {}
    }

    /// GetResFileAttrs: nothing for a file that isn't open.
    public func fileAttributes(of reference: Int16) -> UInt16? {
        guard let file = chain.file(reference) else { lastError = ResourceStatus.fileNotFound; return nil }
        lastError = 0
        return file.attributes.rawValue
    }

    public func setFileAttributes(of reference: Int16, to attributes: UInt16) {
        guard let file = chain.file(reference) else { lastError = ResourceStatus.fileNotFound; return }
        file.attributes = ResourceFileAttributes(rawValue: attributes)
        lastError = 0
    }

    /// The file of a path or a fork's path, if it is open, and whether it is searched.
    public func openFile(path: String) -> (reference: Int16, isSearched: Bool)? {
        if let open = chain.files.first(where: { $0.file.fork?.path == path }) { return (open.reference, true) }
        return chain.orphans.first { $0.file.fork?.path == path }.map { ($0.reference, false) }
    }

    /// Opens the resources in a file's or fork's bytes, in the chain or out of it.
    public func open(path: String, permission: Int8, orphan: Bool = false) -> Int16 {
        openApplicationIfNeeded()
        do {
            let permission = ForkPermission(permission)
            let reference = orphan ? try chain.openOrphan(path, fork: .data, permission: permission) : try chain.open(path, fork: .data, permission: permission)
            lastError = 0
            return reference
        } catch {
            lastError = status(error)
            return -1
        }
    }

    /// DetachResourceFile: takes a file out of the chain.
    public func detachFile(_ reference: Int16) {
        do { try chain.detach(reference); lastError = 0 } catch { lastError = status(error) }
    }

    /// InsertResourceFile: puts a detached file above all others, or below them.
    public func insertFile(_ reference: Int16, above: Bool) {
        do { try chain.insert(reference, at: above ? 0 : chain.files.count); lastError = 0 } catch { lastError = status(error) }
    }

    /// A handle that isn't a resource's, for calls that only say so.
    public func fail(_ code: Int16) { lastError = code }
}
