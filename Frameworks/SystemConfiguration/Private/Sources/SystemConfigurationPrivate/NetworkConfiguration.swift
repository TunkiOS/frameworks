/// What a person can configure, as a program is shown it: a name, a type, and what names it in preferences.
public struct InterfaceDescription: Equatable, Sendable {
    public var device: String, type: String, hardware: String, displayName: String
    public var hardwareAddress: String?, mtu: Int

    static let ethernet = "Ethernet", wireless = "IEEE80211"

    /// Describes the interfaces that can be configured, in the order the machine has them.
    public static func all(in interfaces: [Interface]) -> [InterfaceDescription] {
        var hasEthernet = false
        return interfaces.filter(\.isConfigurable).map { interface in
            var name = "Wi-Fi"
            if !interface.isWireless {
                name = hasEthernet ? "Ethernet Adapter (\(interface.name))" : "Ethernet"
                hasEthernet = true
            }
            return InterfaceDescription(device: interface.name, type: interface.isWireless ? wireless : ethernet, hardware: interface.isWireless ? "AirPort" : ethernet,
                                        displayName: name, hardwareAddress: interface.hardwareAddressText, mtu: interface.mtu)
        }
    }

    public init(device: String, type: String, hardware: String, displayName: String, hardwareAddress: String?, mtu: Int) {
        (self.device, self.type, self.hardware, self.displayName) = (device, type, hardware, displayName)
        (self.hardwareAddress, self.mtu) = (hardwareAddress, mtu)
    }

    /// An interface as preferences remember it. The machine need not have it now.
    init?(_ entry: StoreDictionary) {
        guard let device = entry["DeviceName"]?.string else { return nil }
        let hardware = entry["Hardware"]?.string ?? Self.ethernet
        self.init(device: device, type: hardware == "AirPort" ? Self.wireless : hardware, hardware: hardware, displayName: entry["UserDefinedName"]?.string ?? device,
                  hardwareAddress: nil, mtu: 0)
    }

    var entry: StoreDictionary {
        ["DeviceName": .string(device), "Hardware": .string(hardware), "Type": .string(Self.ethernet), "UserDefinedName": .string(displayName)]
    }
}

/// Which types of interface can be put on top of another, and which protocols go over one.
public enum InterfaceLayers {
    public static func types(over type: String) -> [String]? {
        switch type {
        case "Ethernet", "IEEE80211", "L2TP": ["PPP"]
        case "IPv4": ["6to4", "L2TP", "IPSec"]
        default: nil
        }
    }
    public static func protocols(over type: String) -> [String]? {
        ["Ethernet", "IEEE80211", "PPP"].contains(type) ? NetworkConfiguration.protocolTypes : nil
    }
}

/// The locations and services in a tree of preferences.
///
/// A location, or set, has links to its services and their order. A service has an interface, and a dictionary for each protocol.
public enum NetworkConfiguration {
    public static let protocolTypes = ["DNS", "IPv4", "IPv6", "Proxies", "SMB"]
    static let inactiveKey = "__INACTIVE__", nameKey = "UserDefinedName", currentSetKey = "CurrentSet"
    static var defaultProxies: StoreDictionary { ["ExceptionsList": .strings(["*.local", "169.254/16"]), "FTPPassive": .integer(1)] }

    static func path(set: String) -> String { "/Sets/\(set)" }
    static func path(service: String) -> String { "/NetworkServices/\(service)" }

    /// The preferences of a machine nobody has configured: one location, with a service for each interface that gets its addresses by itself.
    public static func standard(for interfaces: [InterfaceDescription], computerName: String, hostName: String) -> PreferenceTree {
        var tree = PreferenceTree()
        let identifier = "Automatic"
        try? tree.set([nameKey: .string(identifier)], at: path(set: identifier))
        for interface in interfaces {
            // A service is named for its device, so that it is the same one each time.
            try? tree.addService(interface.device, on: interface)
            try? tree.addDefaultProtocols(toService: interface.device)
            try? tree.add(service: interface.device, toSet: identifier)
        }
        tree.root[currentSetKey] = .string(path(set: identifier))
        try? tree.setComputerName(computerName, encoding: 0x0800_0100)
        try? tree.setLocalHostName(hostName)
        return tree
    }
}

extension PreferenceTree {
    private typealias Configuration = NetworkConfiguration

    // MARK: Sets

    public var currentSet: String? {
        guard let path = root[Configuration.currentSetKey]?.string, path.hasPrefix("/Sets/"), (try? value(at: path)) != nil else { return nil }
        return String(path.dropFirst("/Sets/".count))
    }
    public var sets: [String] { root["Sets"]?.dictionary?.keys.sorted() ?? [] }
    public func hasSet(_ set: String) -> Bool { root["Sets"]?.dictionary?[set] != nil }

    public mutating func addSet(_ set: String) throws { try self.set([:], at: Configuration.path(set: set)) }
    public mutating func makeCurrent(set: String) throws {
        guard hasSet(set) else { throw Failure(.noKey) }
        root[Configuration.currentSetKey] = .string(Configuration.path(set: set))
    }
    /// Removes a set, which must not be the current one.
    public mutating func remove(set: String) throws {
        guard currentSet != set else { throw Failure(.invalidArgument) }
        try remove(at: Configuration.path(set: set))
    }

    public func name(ofSet set: String) -> String? { (try? value(at: Configuration.path(set: set)))?[Configuration.nameKey]?.string }
    public mutating func setName(_ name: String?, ofSet set: String) throws {
        if let name, sets.contains(where: { $0 != set && self.name(ofSet: $0) == name }) { throw Failure(.keyExists) }
        try update(Configuration.path(set: set)) { $0[Configuration.nameKey] = name.map(StoreValue.string) }
    }

    private func globalPath(ofSet set: String) -> String { Configuration.path(set: set) + "/Network/Global/IPv4" }
    public func serviceOrder(ofSet set: String) -> [String]? { (try? value(at: globalPath(ofSet: set)))?["ServiceOrder"]?.array?.compactMap(\.string) }
    // QUIRK: an order with nothing in it is not kept, and neither is a set that has nothing else then, as on macOS 27.0; Tests/main.m, "empty
    // order".
    public mutating func setServiceOrder(_ order: [String], ofSet set: String) throws {
        try update(globalPath(ofSet: set)) { $0["ServiceOrder"] = order.isEmpty ? nil : .strings(order) }
        if try value(at: globalPath(ofSet: set)).isEmpty { try remove(at: globalPath(ofSet: set)) }
    }

    private func path(ofService service: String, inSet set: String) -> String { Configuration.path(set: set) + "/Network/Service/\(service)" }

    /// The services of a set: first those that have a place in its order.
    public func services(ofSet set: String) -> [String] {
        let services = ((try? value(at: Configuration.path(set: set) + "/Network/Service"))?.keys.sorted() ?? []).filter(hasService)
        let order = serviceOrder(ofSet: set) ?? []
        return order.filter(services.contains) + services.filter { !order.contains($0) }
    }

    /// Adds a service to a set. If the set has one of that name, the new one gets a number.
    public mutating func add(service: String, toSet set: String) throws {
        guard hasService(service) else { throw Failure(.invalidArgument) }
        guard !services(ofSet: set).contains(service) else { return }
        let names = Set(services(ofSet: set).compactMap(name(ofService:)))
        if let name = name(ofService: service), names.contains(name) {
            let free = (2...).lazy.map { "\(name) \($0)" }.first { !names.contains($0) }!
            try update(Configuration.path(service: service)) { $0[Configuration.nameKey] = .string(free) }
        }
        try setLink(Configuration.path(service: service), at: path(ofService: service, inSet: set))
        try setServiceOrder((serviceOrder(ofSet: set) ?? []) + [service], ofSet: set)
    }

    /// Takes a service out of a set, if it is in it.
    public mutating func remove(service: String, fromSet set: String) throws {
        try? remove(at: path(ofService: service, inSet: set))
        if let order = serviceOrder(ofSet: set), order.contains(service) { try setServiceOrder(order.filter { $0 != service }, ofSet: set) }
    }

    public func set(_ set: String, containsDevice device: String) -> Bool { services(ofSet: set).contains { interface(ofService: $0)?.device == device } }

    // MARK: Services

    public var services: [String] { root["NetworkServices"]?.dictionary?.keys.sorted() ?? [] }
    public func hasService(_ service: String) -> Bool { root["NetworkServices"]?.dictionary?[service] != nil }
    private func entry(ofService service: String) -> StoreDictionary? { root["NetworkServices"]?.dictionary?[service]?.dictionary }

    public mutating func addService(_ service: String, on interface: InterfaceDescription) throws {
        try set(["Interface": .dictionary(interface.entry), Configuration.nameKey: .string(interface.displayName)], at: Configuration.path(service: service))
    }

    /// Removes a service, also from every set.
    public mutating func remove(service: String) throws {
        guard hasService(service) else { throw Failure(.invalidArgument) }
        for set in sets { try remove(service: service, fromSet: set) }
        try remove(at: Configuration.path(service: service))
    }

    public func interface(ofService service: String) -> InterfaceDescription? { entry(ofService: service)?["Interface"]?.dictionary.flatMap(InterfaceDescription.init) }
    /// The service that uses a device, first of the current set.
    public func service(onDevice device: String) -> String? {
        ((currentSet.map(services(ofSet:)) ?? []) + services).first { interface(ofService: $0)?.device == device }
    }

    /// A service's name, or that of its interface if it was given none.
    public func name(ofService service: String) -> String? { entry(ofService: service)?[Configuration.nameKey]?.string ?? interface(ofService: service)?.displayName }
    public mutating func setName(_ name: String?, ofService service: String) throws {
        guard hasService(service) else { throw Failure(.invalidArgument) }
        if let name {
            let others = sets.map(services(ofSet:)).filter { $0.contains(service) }.joined()
            if others.contains(where: { $0 != service && self.name(ofService: $0) == name }) { throw Failure(.keyExists) }
        }
        try update(Configuration.path(service: service)) { $0[Configuration.nameKey] = name.map(StoreValue.string) }
    }

    public func isEnabled(service: String) -> Bool { entry(ofService: service).map(Self.isActive) ?? true }
    public mutating func setEnabled(_ isEnabled: Bool, service: String) throws {
        guard hasService(service) else { throw Failure(.invalidArgument) }
        try update(Configuration.path(service: service)) { Self.setActive(isEnabled, &$0) }
    }

    private static func isActive(_ entry: StoreDictionary) -> Bool { entry[Configuration.inactiveKey] == nil }
    private static func setActive(_ isActive: Bool, _ entry: inout StoreDictionary) { entry[Configuration.inactiveKey] = isActive ? nil : .integer(1) }

    // MARK: Protocols

    private func path(of type: String, _ service: String) -> String { Configuration.path(service: service) + "/\(type)" }

    /// The types of a service's protocols, or nothing if there is no such service.
    public func protocols(ofService service: String) -> [String]? {
        entry(ofService: service).map { entry in Configuration.protocolTypes.filter { entry[$0] != nil } }
    }

    public mutating func addProtocol(_ type: String, toService service: String) throws {
        guard let existing = protocols(ofService: service), Configuration.protocolTypes.contains(type) else { throw Failure(.invalidArgument) }
        guard !existing.contains(type) else { throw Failure(.keyExists) }
        try set([:], at: path(of: type, service))
    }

    public mutating func removeProtocol(_ type: String, fromService service: String) throws {
        guard protocols(ofService: service)?.contains(type) == true else { throw Failure(.noKey) }
        try remove(at: path(of: type, service))
    }

    /// Gives a service what one has that nobody has configured: addresses from the network, and no proxies.
    public mutating func addDefaultProtocols(toService service: String) throws {
        guard hasService(service) else { throw Failure(.invalidArgument) }
        let standard: StoreDictionary = [
            "DNS": .dictionary([:]), "IPv4": .dictionary(["ConfigMethod": .string("DHCP")]), "IPv6": .dictionary(["ConfigMethod": .string("Automatic")]),
            "Proxies": .dictionary(Configuration.defaultProxies), "SMB": .dictionary([:]),
        ]
        try update(Configuration.path(service: service)) { $0.merge(standard) { _, new in new } }
    }

    /// What a protocol is configured with, or nothing if that is empty.
    public func configuration(of type: String, inService service: String) -> StoreDictionary? {
        guard let entry = entry(ofService: service)?[type]?.dictionary, entry.contains(where: { $0.key != Configuration.inactiveKey }) else { return nil }
        return entry
    }

    /// Configures a protocol. Whether it is in use stays as it is.
    public mutating func configure(_ type: String, inService service: String, with configuration: StoreDictionary) throws {
        guard protocols(ofService: service)?.contains(type) == true else { throw Failure(.noKey) }
        var configuration = configuration
        Self.setActive(isEnabled(type, inService: service), &configuration)
        try set(configuration, at: path(of: type, service))
    }

    public func isEnabled(_ type: String, inService service: String) -> Bool { entry(ofService: service)?[type]?.dictionary.map(Self.isActive) ?? false }
    public mutating func setEnabled(_ isEnabled: Bool, _ type: String, inService service: String) throws {
        guard protocols(ofService: service)?.contains(type) == true else { throw Failure(.noKey) }
        try update(path(of: type, service)) { Self.setActive(isEnabled, &$0) }
    }
}
