import Foundation
import IOKitPrivate

// MARK: Entries

@_cdecl("IORegistryGetRootEntry") @implementation
public func IORegistryGetRootEntry(_ mainPort: mach_port_t) -> io_registry_entry_t { System.use { $0.name($0.registry.root) } }

@_cdecl("IORegistryEntryFromPath") @implementation
public func IORegistryEntryFromPath(_ mainPort: mach_port_t, _ path: UnsafePointer<CChar>!) -> io_registry_entry_t {
    System.use { $0.name($0.registry.entry(at: text(path))) }
}

@_cdecl("IORegistryEntryCopyFromPath") @implementation
public func IORegistryEntryCopyFromPath(_ mainPort: mach_port_t, _ path: CFString!) -> io_registry_entry_t {
    System.use { $0.name($0.registry.entry(at: path as String? ?? "")) }
}

@_cdecl("IORegistryEntryGetName") @implementation
public func IORegistryEntryGetName(_ entry: io_registry_entry_t, _ name: UnsafeMutablePointer<CChar>!) -> kern_return_t {
    IORegistryEntryGetNameInPlane(entry, nil, name)
}

@_cdecl("IORegistryEntryGetNameInPlane") @implementation
public func IORegistryEntryGetNameInPlane(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ name: UnsafeMutablePointer<CChar>!) -> kern_return_t {
    System.use { system in
        guard let object = system.names.object(entry) else { return noSuchObject }
        guard let entry = object as? RegistryEntry else { return badArgument }
        write(entry.name, to: name, size: nameSize)
        return kernSuccess
    }
}

@_cdecl("IORegistryEntryGetLocationInPlane") @implementation
public func IORegistryEntryGetLocationInPlane(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ location: UnsafeMutablePointer<CChar>!) -> kern_return_t {
    withEntry(entry) { entry, _ in
        guard let place = entry.location else { return notFound }
        write(place, to: location, size: nameSize)
        return kernSuccess
    }
}

@_cdecl("IORegistryEntryGetPath") @implementation
public func IORegistryEntryGetPath(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ path: UnsafeMutablePointer<CChar>!) -> kern_return_t {
    withEntry(entry) { entry, system in
        guard let found = system.registry.path(of: entry, plane: text(plane)), found.utf8.count < pathSize else { return badArgument }
        write(found, to: path, size: pathSize)
        return kernSuccess
    }
}

@_cdecl("IORegistryEntryCopyPath") @implementation
public func IORegistryEntryCopyPath(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!) -> Unmanaged<CFString>! {
    System.use { system in system.entry(entry).flatMap { system.registry.path(of: $0, plane: text(plane)) }.map { owned($0 as NSString) } }
}

@_cdecl("IORegistryEntryGetRegistryEntryID") @implementation
public func IORegistryEntryGetRegistryEntryID(_ entry: io_registry_entry_t, _ entryID: UnsafeMutablePointer<UInt64>!) -> kern_return_t {
    withEntry(entry) { entry, _ in
        entryID.pointee = entry.identifier
        return kernSuccess
    }
}

@_cdecl("IORegistryEntryInPlane") @implementation
public func IORegistryEntryInPlane(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!) -> boolean_t {
    System.use { system in system.entry(entry).map { system.registry.contains($0, plane: text(plane)) ? 1 : 0 } ?? 0 }
}

// MARK: Properties

@_cdecl("IORegistryEntryCreateCFProperties") @implementation
public func IORegistryEntryCreateCFProperties(_ entry: io_registry_entry_t, _ properties: UnsafeMutablePointer<Unmanaged<CFMutableDictionary>?>!,
                                              _ allocator: CFAllocator!, _ options: IOOptionBits) -> kern_return_t {
    withEntry(entry) { entry, _ in
        properties.pointee = owned(entry.properties.object)
        return kernSuccess
    }
}

@_cdecl("IORegistryEntryCreateCFProperty") @implementation
public func IORegistryEntryCreateCFProperty(_ entry: io_registry_entry_t, _ key: CFString!, _ allocator: CFAllocator!, _ options: IOOptionBits) -> Unmanaged<CFTypeRef>! {
    System.use { system in system.entry(entry)?.properties[key as String? ?? ""].map { owned($0.object) } }
}

// An object that Swift returns as it is would be autoreleased, and the caller owns this one.
@_cdecl("IORegistryEntrySearchCFProperty")
public func searchProperty(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>?, _ key: CFString?, _ allocator: CFAllocator?,
                           _ options: IOOptionBits) -> Unmanaged<CFTypeRef>? {
    System.use { system in
        guard let entry = system.entry(entry), let key = key as String? else { return nil }
        return system.registry.property(key, of: entry, plane: text(plane), walk: RegistryWalk(rawValue: options)).map { owned($0.object) }
    }
}

@_cdecl("IORegistryEntryGetProperty") @implementation
public func IORegistryEntryGetProperty(_ entry: io_registry_entry_t, _ propertyName: UnsafePointer<CChar>!, _ buffer: UnsafeMutablePointer<CChar>!,
                                       _ size: UnsafeMutablePointer<UInt32>!) -> kern_return_t {
    withEntry(entry) { entry, _ in
        guard let value = entry.properties[text(propertyName)] else { return noResources }
        guard let bytes = value.plainBytes else { return badArgument }
        guard bytes.count <= Int(size.pointee) else { return kern_return_t(bitPattern: 0xE000_02BF) }
        UnsafeMutableRawPointer(buffer).copyMemory(from: bytes, byteCount: bytes.count)
        size.pointee = UInt32(bytes.count)
        return kernSuccess
    }
}

@_cdecl("IORegistryEntrySetCFProperties") @implementation
public func IORegistryEntrySetCFProperties(_ entry: io_registry_entry_t, _ properties: CFTypeRef!) -> kern_return_t {
    withEntry(entry) { _, _ in unsupported }
}

@_cdecl("IORegistryEntrySetCFProperty") @implementation
public func IORegistryEntrySetCFProperty(_ entry: io_registry_entry_t, _ propertyName: CFString!, _ property: CFTypeRef!) -> kern_return_t {
    withEntry(entry) { _, _ in unsupported }
}

// MARK: Neighbors

/// Makes an iterator over the entries around one.
private func iterate(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>?, _ walk: RegistryWalk, _ iterator: UnsafeMutablePointer<io_iterator_t>) -> kern_return_t {
    if walk.contains(.recursively), !walk.contains(.parents) { Platform.start() }
    return withEntry(entry) { entry, system in
        iterator.pointee = system.name(RegistryIterator(registry: system.registry, start: entry, plane: text(plane), walk: walk))
        return kernSuccess
    }
}

private func isPlane(_ plane: UnsafePointer<CChar>?) -> Bool { System.use { $0.registry.isPlane(text(plane)) } }

@_cdecl("IORegistryCreateIterator") @implementation
public func IORegistryCreateIterator(_ mainPort: mach_port_t, _ plane: UnsafePointer<CChar>!, _ options: IOOptionBits, _ iterator: UnsafeMutablePointer<io_iterator_t>!) -> kern_return_t {
    let root = IORegistryGetRootEntry(mainPort)
    defer { IOObjectRelease(root) }
    return IORegistryEntryCreateIterator(root, plane, options, iterator)
}

@_cdecl("IORegistryEntryCreateIterator") @implementation
public func IORegistryEntryCreateIterator(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ options: IOOptionBits,
                                          _ iterator: UnsafeMutablePointer<io_iterator_t>!) -> kern_return_t {
    isPlane(plane) ? iterate(entry, plane, RegistryWalk(rawValue: options), iterator) : badArgument
}

// QUIRK: in a plane that doesn't exist, the iterators over neighbors are zero without an error, while the functions that give one
// neighbor fail. Observed on macOS 27.0; Tests/main.m pins it.
@_cdecl("IORegistryEntryGetChildIterator") @implementation
public func IORegistryEntryGetChildIterator(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ iterator: UnsafeMutablePointer<io_iterator_t>!) -> kern_return_t {
    guard isPlane(plane) else { iterator.pointee = 0; return kernSuccess }
    return iterate(entry, plane, [], iterator)
}

@_cdecl("IORegistryEntryGetParentIterator") @implementation
public func IORegistryEntryGetParentIterator(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ iterator: UnsafeMutablePointer<io_iterator_t>!) -> kern_return_t {
    guard isPlane(plane) else { iterator.pointee = 0; return kernSuccess }
    return iterate(entry, plane, .parents, iterator)
}

@_cdecl("IORegistryEntryGetChildEntry") @implementation
public func IORegistryEntryGetChildEntry(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ child: UnsafeMutablePointer<io_registry_entry_t>!) -> kern_return_t {
    withEntry(entry) { entry, system in
        child.pointee = system.name(system.registry.children(of: entry, plane: text(plane)).first)
        return child.pointee == 0 ? noDevice : kernSuccess
    }
}

@_cdecl("IORegistryEntryGetParentEntry") @implementation
public func IORegistryEntryGetParentEntry(_ entry: io_registry_entry_t, _ plane: UnsafePointer<CChar>!, _ parent: UnsafeMutablePointer<io_registry_entry_t>!) -> kern_return_t {
    withEntry(entry) { entry, system in
        parent.pointee = system.name(system.registry.parent(of: entry, plane: text(plane)))
        return parent.pointee == 0 ? noDevice : kernSuccess
    }
}
