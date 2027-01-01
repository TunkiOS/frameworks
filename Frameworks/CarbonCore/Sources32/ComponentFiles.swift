// Components in files, in the 32-bit CarbonCore off Apple platforms: what registers those that a file's 'thng' resources
// describe, finds their code and gets their resources.
//
// The code of a component is a function of the executable of the bundle that the file is in, or of the program. A resource of the
// type 'dlle' has its name.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation
import GraphiteCore
import GraphiteFiles
import GraphiteResources
#if canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif

private var resources: ResourceManager { ResourceManager.shared }

private let noFile: Int16 = -1, parameterError: Int16 = -50
private let noDuplicates: Int16 = 2, afterExisting: Int16 = 4

private func address(_ handle: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: handle) }

/// A file of resources that is open for a moment, or longer if the program opened it itself.
private struct OpenedFile {
    let reference: Int16
    private let wasOpen: Bool, current: Int16

    init?(_ place: ResourceFilePlace) {
        resources.openApplicationIfNeeded()
        current = resources.currentFile
        let before = Set(resources.chain.files.map(\.reference))
        reference = place.isDataFork ? resources.open(path: place.path, permission: 1) : resources.open(path: place.path, .resource, permission: 1)
        guard reference != noFile else { return nil }
        wasOpen = before.contains(reference)
    }

    func close() {
        if !wasOpen { resources.close(reference) }
        resources.use(current)
    }
}

// MARK: Registering

/// The bytes of a resource of the current file; none for one that it hasn't, or of no type.
private func bytes(_ place: ComponentResource.Place) -> [UInt8] {
    guard place.type != 0 else { return [] }
    let handle = resources.get(type: place.type, id: place.id, oneFile: true)
    guard handle != 0 else { return [] }
    return MemoryManager.shared.bytes(of: handle)
}

/// Adds the component that a 'thng' resource of the current file describes.
private func register(_ resource: UInt, _ file: ResourceFilePlace?, _ flags: Int16) -> UInt? {
    #if _endian(big)
    let isBigEndian = true
    #else
    let isBigEndian = false
    #endif
    guard let described = ComponentResource(MemoryManager.shared.bytes(of: resource), isBigEndian: isBigEndian), let component = described.component(),
          component.code.type == ComponentResource.functionType else { return nil }
    let function = bytes(component.code).prefix { $0 != 0 }
    guard !function.isEmpty else { return nil }
    let name = bytes(described.name), info = bytes(described.info), icon = bytes(described.icon)
    var descriptor = component.descriptor
    descriptor.mask = 0
    return componentRegistry.with { registry in
        if flags & noDuplicates != 0, registry.has(descriptor) { return nil }
        let number = registry.register(descriptor, routine: 0, name: name, info: info, icon: icon, afterExisting: flags & afterExisting != 0)
        registry[number]?.resourceFile = file
        registry[number]?.function = String(decoding: function, as: UTF8.self)
        return number
    }
}

/// Does something with a file of resources as the current one.
private func with<Result>(_ file: Int16, _ body: () -> Result) -> Result {
    let current = resources.currentFile
    resources.use(file)
    defer { resources.use(current) }
    return body()
}

/// The file that an open file's reference number is of.
private func place(_ file: Int16) -> ResourceFilePlace? {
    guard let fork = resources.chain.file(file)?.fork else { return nil }
    return ResourceFilePlace(path: fork.path, isDataFork: fork.kind == .data)
}

/// Adds the component that a resource describes, whose name, information, icon and function are in the same file.
@c(RegisterComponentResource)
public func registerComponentResource(_ resource: UnsafeMutableRawPointer?, _ global: Int16) -> UnsafeMutableRawPointer? {
    let file = resources.home(of: address(resource))
    guard resources.lastError == 0 else { return nil }
    return with(file) { register(address(resource), place(file), global) }.flatMap { UnsafeMutableRawPointer(bitPattern: $0) }
}

/// Adds the components of a file, all or those that are wanted: how many there are, or how that went wrong.
private func registerAll(_ file: Int16, _ flags: Int16, wanted: [ComponentDescriptor]? = nil) -> Int32 {
    resources.openApplicationIfNeeded()
    guard resources.chain.file(file) != nil else { return Int32(ResourceStatus.fileNotFound) }
    return with(file) {
        var count: Int32 = 0, hasFailed = false
        let all = resources.count(type: ComponentResource.type, oneFile: true)
        for index in 0 ..< all {
            let resource = resources.get(type: ComponentResource.type, index: index + 1, oneFile: true)
            guard resource != 0 else { hasFailed = true; continue }
            guard let number = register(resource, place(file), flags) else { hasFailed = true; continue }
            if let wanted, !componentRegistry.with({ registry in wanted.contains { $0.matches(registry[number]!.descriptor) } }) {
                _ = componentRegistry.with { $0.unregister(number) }
                continue
            }
            count += 1
        }
        return hasFailed ? Int32(ComponentStatus.invalidID) : count
    }
}

/// Adds every component of an open file of resources, and answers how many.
@c(RegisterComponentResourceFile)
public func registerComponentResourceFile(_ file: Int16, _ global: Int16) -> Int32 { registerAll(file, global) }

/// The file of resources of a component's file, open: its resource fork, its data fork, or the file of its bundle.
private func open(_ path: String) -> OpenedFile? {
    if let bundle = Bundle(path: path), let folder = bundle.resourcePath, let name = bundle.executableURL?.lastPathComponent ?? bundle.infoDictionary?["CFBundleExecutable"] as? String {
        if let file = OpenedFile(ResourceFilePlace(path: folder + "/" + name + ".rsrc", isDataFork: true)) { return file }
    }
    return OpenedFile(ResourceFilePlace(path: path, isDataFork: false)) ?? OpenedFile(ResourceFilePlace(path: path, isDataFork: true))
}

private func registerFile(_ path: String?, _ flags: Int16, _ entries: UnsafeRawPointer? = nil, _ count: UInt32 = 0) -> Int16 {
    guard let path else { return parameterError }
    guard let file = open(path) else { return resources.lastError }
    defer { file.close() }
    let wanted = entries.map { entries in
        (0 ..< Int(count)).map { index in
            func word(_ field: Int) -> UInt32 { entries.loadUnaligned(fromByteOffset: 20 * index + 4 * field, as: UInt32.self) }
            return ComponentDescriptor(type: word(0), subtype: word(1), manufacturer: word(2), flags: word(3), mask: word(4))
        }
    }
    return Int16(truncatingIfNeeded: min(registerAll(file.reference, flags, wanted: wanted), 0))
}

private func path(ofSpec spec: UnsafeRawPointer?) -> String? { spec.flatMap { ReferencedFiles.shared.files.path(of: FileSpec(record: $0)) } }

private func path(ofRef ref: UnsafeRawPointer?) -> String? {
    guard let ref, let reference = FileReference(ref) else { return nil }
    return try? ReferencedFiles.shared.path(of: reference)
}

/// Adds every component of the file that a spec names.
@c(RegisterComponentFile)
public func registerComponentFile(_ spec: UnsafeRawPointer?, _ global: Int16) -> Int16 { registerFile(path(ofSpec: spec), global) }

/// Adds the components of the file that a spec names that are what is described, or all without descriptions.
@c(RegisterComponentFileEntries)
public func registerComponentFileEntries(_ spec: UnsafeRawPointer?, _ global: Int16, _ entries: UnsafeRawPointer?, _ count: UInt32) -> Int16 {
    registerFile(path(ofSpec: spec), global, entries, count)
}

/// Adds every component of a file.
@c(RegisterComponentFileRef)
public func registerComponentFileRef(_ ref: UnsafeRawPointer?, _ global: Int16) -> Int16 { registerFile(path(ofRef: ref), global) }

/// Adds the components of a file that are what is described, or all without descriptions.
@c(RegisterComponentFileRefEntries)
public func registerComponentFileRefEntries(_ ref: UnsafeRawPointer?, _ global: Int16, _ entries: UnsafeRawPointer?, _ count: UInt32) -> Int16 {
    registerFile(path(ofRef: ref), global, entries, count)
}

// MARK: Code

/// The procedure of a component that was registered from a file, whose library is loaded now.
func componentRoutine(_ component: ComponentRegistry.Component) -> UInt? {
    guard let function = component.function else { return nil }
    if let path = component.resourceFile?.path, let end = path.range(of: "/Contents/Resources/"), let executable = Bundle(path: String(path[..<end.lowerBound]))?.executablePath,
       let library = dlopen(executable, RTLD_NOW | RTLD_LOCAL), let found = dlsym(library, function) {
        return UInt(bitPattern: found)
    }
    // The program itself, and what it is linked with.
    return dlopen(nil, RTLD_NOW).flatMap { dlsym($0, function) }.map { UInt(bitPattern: $0) }
}

// MARK: Resources

/// Where a component's resources are; the result says why there are none.
private func resourceFile(of component: UnsafeRawPointer?) -> (place: ResourceFilePlace?, result: Int16) {
    guard let found = componentRegistry.with({ $0[UInt(bitPattern: component)] }) else { return (nil, ComponentStatus.invalidID) }
    return (found.resourceFile, found.resourceFile == nil ? ResourceStatus.notFound : 0)
}

/// Opens a component's file of resources, which is the current one then.
@c(OpenAComponentResFile)
public func openAComponentResFile(_ component: UnsafeMutableRawPointer?, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    reference?.pointee = noFile
    let found = resourceFile(of: component)
    guard let place = found.place else { return found.result == ResourceStatus.notFound ? parameterError : found.result }
    guard let file = OpenedFile(place) else { return resources.lastError }
    reference?.pointee = file.reference
    return 0
}

/// Opens a component's file of resources; -1 for one that has none.
@c(OpenComponentResFile)
public func openComponentResFile(_ component: UnsafeMutableRawPointer?) -> Int16 {
    resourceFile(of: component).place.flatMap(OpenedFile.init)?.reference ?? noFile
}

/// Closes a component's file of resources.
@c(CloseComponentResFile)
public func closeComponentResFile(_ reference: Int16) -> Int16 {
    guard reference != noFile else { return ResourceStatus.fileNotFound }
    resources.close(reference)
    return resources.lastError
}

/// Gets a copy of a resource of a component's file, in a handle for the caller to dispose of.
@c(GetComponentResource)
public func getComponentResource(_ component: UnsafeMutableRawPointer?, _ type: UInt32, _ id: Int16, _ resource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    resource?.pointee = nil
    let found = resourceFile(of: component)
    guard let place = found.place else { return found.result }
    guard let file = OpenedFile(place) else { return resources.lastError }
    defer { file.close() }
    let handle = with(file.reference) { resources.get(type: type, id: id, oneFile: true) }
    guard handle != 0 else { return resources.lastError == 0 ? ResourceStatus.notFound : resources.lastError }
    guard let resource else { return 0 }
    // The program may have the resource itself, so it gets a copy.
    resource.pointee = makeHandle(MemoryManager.shared.bytes(of: handle)).map { UnsafeMutableRawPointer($0) }
    return resource.pointee == nil ? MemoryManager.shared.lastError : 0
}

/// Gets a string from a list in a component's file, by its place from 1.
@c(GetComponentIndString)
public func getComponentIndString(_ component: UnsafeMutableRawPointer?, _ string: UnsafeMutablePointer<UInt8>?, _ list: Int16, _ index: Int16) -> Int16 {
    var handle: UnsafeMutableRawPointer?
    let result = getComponentResource(component, 0x5354_5223, list, &handle)
    guard result == 0, let handle else { return result }
    defer { MemoryManager.shared.disposeHandle(UInt(bitPattern: handle)) }
    guard let found = try? StringList(bytes: MemoryManager.shared.bytes(of: UInt(bitPattern: handle))), index > 0, Int(index) <= found.strings.count else { return ResourceStatus.notFound }
    let bytes = found[Int(index)].bytes
    string?.pointee = UInt8(bytes.count)
    for (place, byte) in bytes.enumerated() { string?[place + 1] = byte }
    return 0
}

/// Gets a resource that a component gives to others, from its file.
@c(GetComponentPublicResource)
public func getComponentPublicResource(_ component: UnsafeMutableRawPointer?, _ type: UInt32, _ id: Int16, _ resource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    getComponentResource(component, type, id, resource)
}

/// Gets a string from a list that a component gives to others, from its file.
@c(GetComponentPublicIndString)
public func getComponentPublicIndString(_ component: UnsafeMutableRawPointer?, _ string: UnsafeMutablePointer<UInt8>?, _ list: Int16, _ index: Int16) -> Int16 {
    getComponentIndString(component, string, list, index)
}
#endif
