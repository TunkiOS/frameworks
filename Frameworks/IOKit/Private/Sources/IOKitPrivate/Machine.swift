/// A network interface as the system lists it.
public struct NetworkInterface: Equatable, Sendable {
    public var name: String, address: [UInt8], flags: UInt32, mtu: Int
    public init(name: String, address: [UInt8], flags: UInt32, mtu: Int) { (self.name, self.address, self.flags, self.mtu) = (name, address, flags, mtu) }

    /// Whether there is a network adapter behind it, and not only software.
    var isAdapter: Bool { ["en", "eth", "wl"].contains { name.hasPrefix($0) } && address.count == 6 && address.contains { $0 != 0 } }
    var prefix: String { String(name.prefix { !$0.isNumber }) }
    var unit: Int { Int(name.drop { !$0.isNumber }) ?? 0 }
}

/// What the registry tells of the machine.
public struct Machine: Sendable {
    public var model: String, identifier: String, kernel: String, build: String, interfaces: [NetworkInterface]
    public init(model: String, identifier: String, kernel: String, build: String, interfaces: [NetworkInterface]) {
        (self.model, self.identifier, self.kernel, self.build, self.interfaces) = (model, identifier, kernel, build, interfaces)
    }

    /// Something to tell the machine from others in place of a serial number, which isn't known: twelve characters of its identifier.
    var serialNumber: String { String(identifier.filter { $0 != "-" }.suffix(12)) }

    /// Puts the machine into an empty registry.
    public func fill(_ registry: Registry) {
        registry.root.properties = [
            "IOKitBuildVersion": .string(kernel), "OS Build Version": .string(build),
            "IORegistryPlanes": .dictionary([Registry.servicePlane: .string(Registry.servicePlane), Registry.deviceTreePlane: .string(Registry.deviceTreePlane)]),
        ]
        func text(_ value: String) -> RegistryValue { .data(Array(value.utf8) + [0]) }
        let platform = RegistryEntry(className: "IOPlatformExpertDevice", name: model, properties: [
            "IOPlatformUUID": .string(identifier), "IOPlatformSerialNumber": .string(serialNumber),
            "model": text(model), "compatible": text(model), "manufacturer": text("Apple Inc."), "name": text("device-tree"),
        ])
        registry.add(platform, to: registry.root)
        registry.add(RegistryEntry(className: "IOPMrootDomain", name: "IOPMrootDomain"), to: platform)
        registry.add(RegistryEntry(className: "IOResources", name: "IOResources"), to: platform)
        let adapters = interfaces.filter(\.isAdapter).sorted { ($0.prefix, $0.unit) < ($1.prefix, $1.unit) }
        for (index, interface) in adapters.enumerated() {
            let controller = RegistryEntry(className: "IOEthernetController", name: "IOEthernetController", location: String(index, radix: 16), properties: [
                "IOMACAddress": .data(interface.address), "IOLinkStatus": .integer(interface.flags & 0x40 != 0 ? 3 : 1),
            ])
            registry.add(controller, to: platform)
            registry.add(RegistryEntry(className: "IOEthernetInterface", name: interface.name, properties: [
                "BSD Name": .string(interface.name), "IOInterfaceNamePrefix": .string(interface.prefix), "IOInterfaceUnit": .integer(Int64(interface.unit)),
                "IOInterfaceType": .integer(6), "IOInterfaceFlags": .integer(Int64(interface.flags)), "IOInterfaceState": .integer(3),
                "IOMaxTransferUnit": .integer(Int64(interface.mtu)), "IOMediaAddressLength": .integer(6), "IOMediaHeaderLength": .integer(14),
                "IOPrimaryInterface": .boolean(index == 0), "IOBuiltin": .boolean(true), "IOLocation": .string(""),
            ]), to: controller)
        }
    }
}
