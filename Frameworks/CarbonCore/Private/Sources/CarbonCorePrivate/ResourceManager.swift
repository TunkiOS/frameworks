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
}

public final class ResourceManager {

    nonisolated(unsafe) public static let shared = ResourceManager()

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
            if memory.block(of: existing) == 0, let bytes = result.bytes { memory.setBytes(bytes, of: existing) }
            lastError = 0
            return existing
        }
        let handle: UInt
        if let bytes = result.bytes {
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
            memory.setBytes(try file.bytes(type: FourCharCode(rawValue: key.type), id: key.id), of: handle)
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
        do { try chain.close(reference) } catch { lastError = status(error); return }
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
}
