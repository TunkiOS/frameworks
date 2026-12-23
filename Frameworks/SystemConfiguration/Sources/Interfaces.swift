import Foundation
import SystemConfigurationPrivate

/// The object behind an `SCNetworkInterfaceRef`: something of the machine, or a layer on top of another interface.
final class InterfaceObject: ConfigurationObject {
    override class var type: CFTypeID { ObjectType.interface }

    let device: InterfaceDescription?, kind: NSString, lower: InterfaceObject?
    let deviceName: NSString?, displayName: NSString, hardwareAddress: NSString?, upperTypes: NSArray?, protocolTypes: NSArray?

    private init(device: InterfaceDescription?, type: String, displayName: String, lower: InterfaceObject?) {
        (self.device, kind, self.lower) = (device, type as NSString, lower)
        (deviceName, self.displayName, hardwareAddress) = (device?.device as NSString?, displayName as NSString, device?.hardwareAddress as NSString?)
        (upperTypes, protocolTypes) = (InterfaceLayers.types(over: type) as NSArray?, InterfaceLayers.protocols(over: type) as NSArray?)
    }
    convenience init(_ device: InterfaceDescription) { self.init(device: device, type: device.type, displayName: device.displayName, lower: nil) }
    /// A layer over an interface.
    convenience init(_ type: String, over lower: InterfaceObject) {
        self.init(device: nil, type: type, displayName: lower.kind == "IPv4" ? type : "\(type) --> \(lower.displayName)", lower: lower)
    }

    /// The interface that stands for the Internet Protocol, which tunnels go over.
    static let version4 = InterfaceObject(device: nil, type: "IPv4", displayName: "IPv4", lower: nil)

    /// Those of the machine, as they are now.
    static func all() -> [InterfaceObject] { InterfaceDescription.all(in: NetworkReader.interfaces()).map(InterfaceObject.init) }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? InterfaceObject else { return false }
        return kind == other.kind && deviceName == other.deviceName && lower == other.lower
    }
    override var hash: Int { kind.hash ^ (deviceName?.hash ?? 0) }
    override var description: String { "<SCNetworkInterface \(Unmanaged.passUnretained(self).toOpaque())> {type = \(kind), name = \(displayName)}" }
}

@_cdecl("SCKMakeIPv4Interface") func makeVersion4Interface() -> Unmanaged<AnyObject>? { owned(InterfaceObject.version4) }

private func interface(_ reference: AnyObject?) throws -> InterfaceObject {
    guard let interface = reference as? InterfaceObject else { throw Failure(.invalidArgument) }
    return interface
}
private func get(_ reference: AnyObject?, _ body: (InterfaceObject) -> AnyObject?) -> Unmanaged<AnyObject>? { borrowed(attempt { try interface(reference) }.flatMap(body)) }

@_cdecl("SCNetworkInterfaceCopyAll") public func interfaceCopyAll() -> Unmanaged<AnyObject>? { owned(InterfaceObject.all() as NSArray) }
@_cdecl("SCNetworkInterfaceGetBSDName") public func interfaceDeviceName(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.deviceName) }
@_cdecl("SCNetworkInterfaceGetInterfaceType") public func interfaceKind(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.kind) }
@_cdecl("SCNetworkInterfaceGetInterface") public func interfaceLower(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.lower) }
@_cdecl("SCNetworkInterfaceGetLocalizedDisplayName") public func interfaceDisplayName(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.displayName) }
@_cdecl("SCNetworkInterfaceGetHardwareAddressString") public func interfaceHardwareAddress(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.hardwareAddress) }
@_cdecl("SCNetworkInterfaceGetSupportedInterfaceTypes") public func interfaceUpperTypes(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.upperTypes) }
@_cdecl("SCNetworkInterfaceGetSupportedProtocolTypes") public func interfaceProtocolTypes(_ reference: AnyObject?) -> Unmanaged<AnyObject>? { get(reference, \.protocolTypes) }

@_cdecl("SCNetworkInterfaceCreateWithInterface")
public func interfaceCreate(over reference: AnyObject?, _ type: CFString?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let lower = try interface(reference)
        guard let type = type as String?, InterfaceLayers.types(over: lower.kind as String)?.contains(type) == true else { throw Failure(.invalidArgument) }
        return InterfaceObject(type, over: lower)
    })
}

// Nothing but its protocols can be configured of an interface here.
@_cdecl("SCNetworkInterfaceGetConfiguration")
public func interfaceConfiguration(_ reference: AnyObject?) -> Unmanaged<AnyObject>? {
    _ = succeeds { throw Failure(.invalidArgument) }
    return nil
}

@_cdecl("SCNetworkInterfaceCopyMTU")
public func interfaceCopyMTU(_ reference: AnyObject?, _ current: UnsafeMutablePointer<Int32>?, _ least: UnsafeMutablePointer<Int32>?, _ most: UnsafeMutablePointer<Int32>?) -> Bool {
    succeeds {
        guard let name = try interface(reference).deviceName as String?, let found = NetworkReader.interfaces().first(where: { $0.name == name }) else { throw Failure(.invalidArgument) }
        current?.pointee = Int32(found.mtu)
        // The limits are those of the hardware, which aren't known.
        least?.pointee = -1
        most?.pointee = -1
    }
}

// MARK: Captive networks

@_cdecl("CNCopySupportedInterfaces")
public func captiveInterfaces() -> Unmanaged<AnyObject>? {
    owned(attempt {
        let names = NetworkReader.interfaces().filter { $0.isWireless && $0.isConfigurable }.map(\.name)
        guard !names.isEmpty else { throw Failure(.noKey) }
        return names as NSArray
    })
}

#if os(iOS)
// Only programs the system trusts with a person's whereabouts are told of the network, and here none is.
@_cdecl("CNCopyCurrentNetworkInfo")
public func captiveNetwork(_ interface: CFString?) -> Unmanaged<AnyObject>? {
    _ = succeeds { throw Failure(.noKey) }
    return nil
}
#endif
