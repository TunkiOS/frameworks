import Foundation
import IOKitPrivate

// What a program holds of the registry are numbers, which stand for ports. They are names in a table of the framework, not ports of
// the kernel, so they mean something only to the functions here.

/// Something other than an entry that a program can hold.
protocol NamedObject: AnyObject { var className: String { get } }
extension RegistryEntry: NamedObject {}
extension EntryIterator: NamedObject {}

@_cdecl("IOMainPort") @implementation
public func IOMainPort(_ bootstrapPort: mach_port_t, _ mainPort: UnsafeMutablePointer<mach_port_t>!) -> kern_return_t {
    // Nothing is asked through the port, so any will do that isn't zero.
    mainPort.pointee = mach_task_self_
    return kernSuccess
}

@_cdecl("IOMasterPort")
public func masterPort(_ bootstrapPort: mach_port_t, _ mainPort: UnsafeMutablePointer<mach_port_t>) -> kern_return_t { IOMainPort(bootstrapPort, mainPort) }

@_cdecl("IOObjectRelease") @implementation
@discardableResult
public func IOObjectRelease(_ object: io_object_t) -> kern_return_t {
    object == 0 || System.use { $0.names.release(object) } ? kernSuccess : kernInvalidName
}

@_cdecl("IOObjectRetain") @implementation
@discardableResult
public func IOObjectRetain(_ object: io_object_t) -> kern_return_t {
    object == 0 || System.use { $0.names.retain(object) } ? kernSuccess : kernInvalidName
}

private func className(_ object: io_object_t) -> String? { System.use { ($0.names.object(object) as? any NamedObject)?.className } }

@_cdecl("IOObjectGetClass") @implementation
public func IOObjectGetClass(_ object: io_object_t, _ className: UnsafeMutablePointer<CChar>!) -> kern_return_t {
    guard let found = IOKit.className(object) else { return noSuchObject }
    write(found, to: className, size: nameSize)
    return kernSuccess
}

@_cdecl("IOObjectCopyClass") @implementation
public func IOObjectCopyClass(_ object: io_object_t) -> Unmanaged<CFString>! { className(object).map { owned($0 as NSString) } }

@_cdecl("IOObjectCopySuperclassForClass") @implementation
public func IOObjectCopySuperclassForClass(_ classname: CFString!) -> Unmanaged<CFString>! {
    (classname as String?).flatMap(ClassTree.parent(of:)).map { owned($0 as NSString) }
}

@_cdecl("IOObjectCopyBundleIdentifierForClass") @implementation
public func IOObjectCopyBundleIdentifierForClass(_ classname: CFString!) -> Unmanaged<CFString>! {
    (classname as String?).flatMap(ClassTree.bundle(of:)).map { owned($0 as NSString) }
}

@_cdecl("IOObjectConformsTo") @implementation
public func IOObjectConformsTo(_ object: io_object_t, _ className: UnsafePointer<CChar>!) -> boolean_t {
    IOKit.className(object).map { ClassTree.class($0, isKindOf: text(className)) } == true ? 1 : 0
}

@_cdecl("IOObjectIsEqualTo") @implementation
public func IOObjectIsEqualTo(_ object: io_object_t, _ anObject: io_object_t) -> boolean_t { object == anObject ? 1 : 0 }

@_cdecl("IOObjectGetUserRetainCount") @implementation
public func IOObjectGetUserRetainCount(_ object: io_object_t) -> UInt32 { System.use { $0.names.count(object) } }

@_cdecl("IOObjectGetKernelRetainCount") @implementation
public func IOObjectGetKernelRetainCount(_ object: io_object_t) -> UInt32 {
    // The registry holds an entry once, and the program's name for an object holds it once more.
    System.use { system in system.names.object(object).map { ($0 as? RegistryEntry)?.isRegistered == true ? 2 : 1 } ?? 0 }
}

@_cdecl("IOObjectGetRetainCount") @implementation
public func IOObjectGetRetainCount(_ object: io_object_t) -> UInt32 { IOObjectGetKernelRetainCount(object) }

// MARK: Iterators

@_cdecl("IOIteratorNext") @implementation
public func IOIteratorNext(_ iterator: io_iterator_t) -> io_object_t {
    System.use { $0.name(($0.names.object(iterator) as? EntryIterator)?.next()) }
}

@_cdecl("IOIteratorReset") @implementation
public func IOIteratorReset(_ iterator: io_iterator_t) { System.use { ($0.names.object(iterator) as? EntryIterator)?.reset() } }

@_cdecl("IOIteratorIsValid") @implementation
public func IOIteratorIsValid(_ iterator: io_iterator_t) -> boolean_t {
    System.use { ($0.names.object(iterator) as? EntryIterator)?.isValid == true ? 1 : 0 }
}

/// Finds an iterator that walks the registry.
private func withWalk(_ iterator: io_iterator_t, _ body: (RegistryIterator) -> kern_return_t) -> kern_return_t {
    System.use { system in
        guard let object = system.names.object(iterator) else { return noSuchObject }
        return (object as? RegistryIterator).map(body) ?? badArgument
    }
}

@_cdecl("IORegistryIteratorEnterEntry") @implementation
public func IORegistryIteratorEnterEntry(_ iterator: io_iterator_t) -> kern_return_t {
    withWalk(iterator) { walk in
        walk.enter()
        return kernSuccess
    }
}

@_cdecl("IORegistryIteratorExitEntry") @implementation
public func IORegistryIteratorExitEntry(_ iterator: io_iterator_t) -> kern_return_t { withWalk(iterator) { $0.exit() ? kernSuccess : noDevice } }
