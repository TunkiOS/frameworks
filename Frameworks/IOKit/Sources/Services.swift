import Foundation
import IOKitPrivate

// MARK: Matching dictionaries

/// A matching dictionary with one key. An object that Swift returns as it is would be autoreleased, and the caller owns this one.
private func matching(_ key: String, _ value: NSObject) -> Unmanaged<CFMutableDictionary> { owned(NSMutableDictionary(dictionary: [key: value])) }

/// The same for a string. Without one there is no dictionary.
private func matching(_ key: String, _ value: UnsafePointer<CChar>?) -> Unmanaged<CFMutableDictionary>? {
    value.map { matching(key, String(cString: $0) as NSString) }
}

@_cdecl("IOServiceMatching")
public func classMatching(_ name: UnsafePointer<CChar>?) -> Unmanaged<CFMutableDictionary>? { matching("IOProviderClass", name) }

@_cdecl("IOServiceNameMatching")
public func nameMatching(_ name: UnsafePointer<CChar>?) -> Unmanaged<CFMutableDictionary>? { matching("IONameMatch", name) }

@_cdecl("IOBSDNameMatching")
public func deviceNameMatching(_ mainPort: mach_port_t, _ options: UInt32, _ bsdName: UnsafePointer<CChar>?) -> Unmanaged<CFMutableDictionary>? {
    matching("BSD Name", bsdName)
}

@_cdecl("IOOpenFirmwarePathMatching")
public func deviceTreePathMatching(_ mainPort: mach_port_t, _ options: UInt32, _ path: UnsafePointer<CChar>?) -> Unmanaged<CFMutableDictionary>? {
    path.map { matching("IOPathMatch", "IODeviceTree:" + String(cString: $0) as NSString) }
}

@_cdecl("IORegistryEntryIDMatching")
public func identifierMatching(_ entryID: UInt64) -> Unmanaged<CFMutableDictionary>? { matching("IORegistryEntryID", entryID as NSNumber) }

@_cdecl("IOServiceOFPathToBSDName")
public func deviceName(_ mainPort: mach_port_t, _ openFirmwarePath: UnsafePointer<CChar>?, _ bsdName: UnsafeMutablePointer<CChar>?) -> kern_return_t { notFound }

// MARK: Finding services

/// What a dictionary asks for, once the devices it may ask for are known.
private func query(_ matching: CFDictionary) -> [String: RegistryValue] {
    let query = [String: RegistryValue](matching as NSDictionary)
    let wanted = query["IOProviderClass"]?.string
    if wanted.map({ wanted in ["IOHIDDevice", "AppleSmartBattery"].contains { ClassTree.class($0, isKindOf: wanted) } }) ?? true { Platform.start() }
    return query
}

@_cdecl("IOServiceGetMatchingService")
public func matchingService(_ mainPort: mach_port_t, _ matching: Unmanaged<CFDictionary>?) -> io_service_t {
    // The function takes the dictionary over.
    guard let query = matching.map({ query($0.takeRetainedValue()) }) else { return 0 }
    return System.use { $0.name($0.registry.services(matching: query).first) }
}

@_cdecl("IOServiceGetMatchingServices")
public func matchingServices(_ mainPort: mach_port_t, _ matching: Unmanaged<CFDictionary>?, _ existing: UnsafeMutablePointer<io_iterator_t>) -> kern_return_t {
    guard let query = matching.map({ query($0.takeRetainedValue()) }) else { return badArgument }
    System.use { system in
        let services = system.registry.services(matching: query)
        // With nothing found there is no iterator either.
        existing.pointee = services.isEmpty ? 0 : system.name(ServiceIterator(services: services))
    }
    return kernSuccess
}

@_cdecl("IOServiceMatchPropertyTable") @implementation
public func IOServiceMatchPropertyTable(_ service: io_service_t, _ matching: CFDictionary!, _ matches: UnsafeMutablePointer<boolean_t>!) -> kern_return_t {
    withEntry(service) { entry, system in
        guard entry.isService, let matching else { return badArgument }
        matches.pointee = system.registry.matches(entry, [String: RegistryValue](matching as NSDictionary)) ? 1 : 0
        return kernSuccess
    }
}

// MARK: How busy they are. Everything in the registry is ready as soon as it is there.

@_cdecl("IOServiceGetBusyState") @implementation
public func IOServiceGetBusyState(_ service: io_service_t, _ busyState: UnsafeMutablePointer<UInt32>!) -> kern_return_t {
    withEntry(service) { entry, _ in
        guard entry.isService else { return badArgument }
        busyState.pointee = 0
        return kernSuccess
    }
}

@_cdecl("IOServiceWaitQuiet") @implementation
public func IOServiceWaitQuiet(_ service: io_service_t, _ waitTime: UnsafeMutablePointer<mach_timespec_t>!) -> kern_return_t {
    withEntry(service) { entry, _ in entry.isService ? kernSuccess : badArgument }
}

@_cdecl("IOKitGetBusyState") @implementation
public func IOKitGetBusyState(_ mainPort: mach_port_t, _ busyState: UnsafeMutablePointer<UInt32>!) -> kern_return_t {
    busyState.pointee = 0
    return kernSuccess
}

@_cdecl("IOKitWaitQuiet") @implementation
public func IOKitWaitQuiet(_ mainPort: mach_port_t, _ waitTime: UnsafeMutablePointer<mach_timespec_t>!) -> kern_return_t { kernSuccess }

@_cdecl("IOKitWaitQuietWithOptions")
public func waitQuiet(_ mainPort: mach_port_t, _ waitTime: UnsafeMutablePointer<mach_timespec_t>?, _ options: IOOptionBits) -> kern_return_t { kernSuccess }

@_cdecl("IOServiceRequestProbe") @implementation
public func IOServiceRequestProbe(_ service: io_service_t, _ options: UInt32) -> kern_return_t { withEntry(service) { _, _ in unsupported } }

@_cdecl("IOServiceAuthorize") @implementation
public func IOServiceAuthorize(_ service: io_service_t, _ options: UInt32) -> kern_return_t { badArgument }

// MARK: Connections. No service here takes any but the one for power, which IOPMLib opens.

/// A connection to a service.
final class Connection: NamedObject {
    let service: RegistryEntry
    var className: String { "IOUserClient" }
    init(to service: RegistryEntry) { self.service = service }
}

/// Finds a connection and does something with it.
func withConnection(_ name: io_connect_t, or missing: kern_return_t = noSuchObject, _ body: (Connection, System) -> kern_return_t) -> kern_return_t {
    System.use { system in
        guard let object = system.names.object(name) else { return missing }
        return (object as? Connection).map { body($0, system) } ?? badArgument
    }
}

@_cdecl("IOServiceOpen") @implementation
public func IOServiceOpen(_ service: io_service_t, _ owningTask: task_port_t, _ type: UInt32, _ connect: UnsafeMutablePointer<io_connect_t>!) -> kern_return_t {
    withEntry(service) { entry, _ in
        connect.pointee = 0
        return entry.isService ? unsupported : badArgument
    }
}

@_cdecl("IOServiceOpenAsFileDescriptor") @implementation
public func IOServiceOpenAsFileDescriptor(_ service: io_service_t, _ oflag: Int32) -> Int32 { -1 }

@_cdecl("IOServiceClose") @implementation
public func IOServiceClose(_ connect: io_connect_t) -> kern_return_t { withConnection(connect) { _, system in system.names.release(connect) ? kernSuccess : noSuchObject } }

@_cdecl("IOConnectAddRef") @implementation
public func IOConnectAddRef(_ connect: io_connect_t) -> kern_return_t { IOObjectRetain(connect) }

@_cdecl("IOConnectRelease") @implementation
public func IOConnectRelease(_ connect: io_connect_t) -> kern_return_t { IOObjectRelease(connect) }

@_cdecl("IOConnectGetService") @implementation
public func IOConnectGetService(_ connect: io_connect_t, _ service: UnsafeMutablePointer<io_service_t>!) -> kern_return_t {
    withConnection(connect) { connection, system in
        service.pointee = system.name(connection.service)
        return kernSuccess
    }
}

/// The answer to whatever a connection is asked, as none has methods of its own.
private func refuse(_ connect: io_connect_t) -> kern_return_t { withConnection(connect) { _, _ in unsupported } }

@_cdecl("IOConnectSetNotificationPort") @implementation
public func IOConnectSetNotificationPort(_ connect: io_connect_t, _ type: UInt32, _ port: mach_port_t, _ reference: UInt) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectMapMemory") @implementation
public func IOConnectMapMemory(_ connect: io_connect_t, _ memoryType: UInt32, _ intoTask: task_port_t, _ atAddress: UnsafeMutablePointer<mach_vm_address_t>!,
                               _ ofSize: UnsafeMutablePointer<mach_vm_size_t>!, _ options: IOOptionBits) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectMapMemory64") @implementation
public func IOConnectMapMemory64(_ connect: io_connect_t, _ memoryType: UInt32, _ intoTask: task_port_t, _ atAddress: UnsafeMutablePointer<mach_vm_address_t>!,
                                 _ ofSize: UnsafeMutablePointer<mach_vm_size_t>!, _ options: IOOptionBits) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectUnmapMemory") @implementation
public func IOConnectUnmapMemory(_ connect: io_connect_t, _ memoryType: UInt32, _ fromTask: task_port_t, _ atAddress: mach_vm_address_t) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectUnmapMemory64") @implementation
public func IOConnectUnmapMemory64(_ connect: io_connect_t, _ memoryType: UInt32, _ fromTask: task_port_t, _ atAddress: mach_vm_address_t) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectSetCFProperties") @implementation
public func IOConnectSetCFProperties(_ connect: io_connect_t, _ properties: CFTypeRef!) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectSetCFProperty") @implementation
public func IOConnectSetCFProperty(_ connect: io_connect_t, _ propertyName: CFString!, _ property: CFTypeRef!) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectAddClient") @implementation
public func IOConnectAddClient(_ connect: io_connect_t, _ client: io_connect_t) -> kern_return_t { refuse(connect) }

@_cdecl("IOConnectCallMethod") @implementation
public func IOConnectCallMethod(_ connection: mach_port_t, _ selector: UInt32, _ input: UnsafePointer<UInt64>!, _ inputCnt: UInt32, _ inputStruct: UnsafeRawPointer!,
                                _ inputStructCnt: Int, _ output: UnsafeMutablePointer<UInt64>!, _ outputCnt: UnsafeMutablePointer<UInt32>!,
                                _ outputStruct: UnsafeMutableRawPointer!, _ outputStructCnt: UnsafeMutablePointer<Int>!) -> kern_return_t { refuse(connection) }

@_cdecl("IOConnectCallAsyncMethod") @implementation
public func IOConnectCallAsyncMethod(_ connection: mach_port_t, _ selector: UInt32, _ wake_port: mach_port_t, _ reference: UnsafeMutablePointer<UInt64>!, _ referenceCnt: UInt32,
                                     _ input: UnsafePointer<UInt64>!, _ inputCnt: UInt32, _ inputStruct: UnsafeRawPointer!, _ inputStructCnt: Int,
                                     _ output: UnsafeMutablePointer<UInt64>!, _ outputCnt: UnsafeMutablePointer<UInt32>!, _ outputStruct: UnsafeMutableRawPointer!,
                                     _ outputStructCnt: UnsafeMutablePointer<Int>!) -> kern_return_t { refuse(connection) }

@_cdecl("IOConnectCallStructMethod") @implementation
public func IOConnectCallStructMethod(_ connection: mach_port_t, _ selector: UInt32, _ inputStruct: UnsafeRawPointer!, _ inputStructCnt: Int,
                                      _ outputStruct: UnsafeMutableRawPointer!, _ outputStructCnt: UnsafeMutablePointer<Int>!) -> kern_return_t { refuse(connection) }

@_cdecl("IOConnectCallAsyncStructMethod") @implementation
public func IOConnectCallAsyncStructMethod(_ connection: mach_port_t, _ selector: UInt32, _ wake_port: mach_port_t, _ reference: UnsafeMutablePointer<UInt64>!,
                                           _ referenceCnt: UInt32, _ inputStruct: UnsafeRawPointer!, _ inputStructCnt: Int, _ outputStruct: UnsafeMutableRawPointer!,
                                           _ outputStructCnt: UnsafeMutablePointer<Int>!) -> kern_return_t { refuse(connection) }

@_cdecl("IOConnectCallScalarMethod") @implementation
public func IOConnectCallScalarMethod(_ connection: mach_port_t, _ selector: UInt32, _ input: UnsafePointer<UInt64>!, _ inputCnt: UInt32,
                                      _ output: UnsafeMutablePointer<UInt64>!, _ outputCnt: UnsafeMutablePointer<UInt32>!) -> kern_return_t { refuse(connection) }

@_cdecl("IOConnectCallAsyncScalarMethod") @implementation
public func IOConnectCallAsyncScalarMethod(_ connection: mach_port_t, _ selector: UInt32, _ wake_port: mach_port_t, _ reference: UnsafeMutablePointer<UInt64>!,
                                           _ referenceCnt: UInt32, _ input: UnsafePointer<UInt64>!, _ inputCnt: UInt32, _ output: UnsafeMutablePointer<UInt64>!,
                                           _ outputCnt: UnsafeMutablePointer<UInt32>!) -> kern_return_t { refuse(connection) }

/// The answer to a trap, which has another for a connection there is none of.
private func refuseTrap(_ connect: io_connect_t) -> kern_return_t { withConnection(connect, or: badArgument) { _, _ in unsupported } }

@_cdecl("IOConnectTrap0") @implementation
public func IOConnectTrap0(_ connect: io_connect_t, _ index: UInt32) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap1") @implementation
public func IOConnectTrap1(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap2") @implementation
public func IOConnectTrap2(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt, _ p2: UInt) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap3") @implementation
public func IOConnectTrap3(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt, _ p2: UInt, _ p3: UInt) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap4") @implementation
public func IOConnectTrap4(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt, _ p2: UInt, _ p3: UInt, _ p4: UInt) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap5") @implementation
public func IOConnectTrap5(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt, _ p2: UInt, _ p3: UInt, _ p4: UInt, _ p5: UInt) -> kern_return_t { refuseTrap(connect) }
@_cdecl("IOConnectTrap6") @implementation
public func IOConnectTrap6(_ connect: io_connect_t, _ index: UInt32, _ p1: UInt, _ p2: UInt, _ p3: UInt, _ p4: UInt, _ p5: UInt, _ p6: UInt) -> kern_return_t { refuseTrap(connect) }
