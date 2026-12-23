/// Who sits at the machine.
public struct ConsoleUser: Equatable, Sendable {
    public var name: String, user: UInt32, group: UInt32
    public init(name: String, user: UInt32, group: UInt32) { (self.name, self.user, self.group) = (name, user, group) }
}

/// What the dynamic store has.
public enum StoreContents {
    public static func all(network: NetworkState, preferences: PreferenceTree, user: ConsoleUser?) -> StoreDictionary {
        var contents = setup(preferences)
        contents.merge(state(network, preferences)) { _, new in new }
        if let user {
            contents[StoreKey.consoleUser] = .dictionary(["Name": .string(user.name), "UID": .integer(Int64(user.user)), "GID": .integer(Int64(user.group))])
        }
        return contents
    }

    // MARK: Setup

    /// What the preferences say of the current set, and of the machine.
    static func setup(_ tree: PreferenceTree) -> StoreDictionary {
        var contents: StoreDictionary = [:]
        if let set = tree.currentSet, let value = try? tree.value(at: NetworkConfiguration.path(set: set)) {
            contents[StoreKey.setup] = .dictionary([NetworkConfiguration.currentSetKey: .string(NetworkConfiguration.path(set: set))])
            add(value, at: StoreKey.setup, in: tree, to: &contents)
        }
        if let system = try? tree.value(at: "/System") { add(system, at: StoreKey.setup, in: tree, to: &contents) }
        return contents
    }

    /// Adds a dictionary under a key, and each dictionary in it under a key of its own.
    private static func add(_ value: StoreDictionary, at key: String, in tree: PreferenceTree, to contents: inout StoreDictionary) {
        var value = value
        if let link = value[PreferenceTree.linkKey]?.string {
            guard let target = try? tree.value(at: link) else { return }
            value = target
        }
        guard value[NetworkConfiguration.inactiveKey] == nil else { return }
        let own = value.filter { $0.value.dictionary == nil }
        // The set itself has a key that ends in a slash.
        if !own.isEmpty { contents[key == StoreKey.setup ? key + "/" : key] = .dictionary(own) }
        for (name, child) in value { if let child = child.dictionary { add(child, at: "\(key)/\(name)", in: tree, to: &contents) } }
    }

    // MARK: State

    static func state(_ network: NetworkState, _ tree: PreferenceTree) -> StoreDictionary {
        var contents: StoreDictionary = [:]
        func set(_ key: String, _ value: StoreDictionary) { contents[key] = .dictionary(value) }
        // A service without preferences of its own is named for its interface.
        func service(_ interface: Interface) -> String { tree.service(onDevice: interface.name) ?? interface.name }

        set(StoreKey.interfaces(StoreKey.state), ["Interfaces": .strings(network.interfaces.map(\.name))])
        for interface in network.interfaces {
            let name = interface.name, four = interface.addresses.filter(\.address.isVersion4), six = interface.addresses.filter { !$0.address.isVersion4 }
            if interface.kind == .ethernet { set(StoreKey.interface(StoreKey.state, name, "Link"), ["Active": .integer(interface.isActive ? 1 : 0)]) }
            let masks = StoreValue.strings(four.map { mask($0.prefixLength) })
            if !four.isEmpty {
                var value: StoreDictionary = ["Addresses": .strings(four.map(\.address.text)), "SubnetMasks": masks]
                let broadcasts = four.compactMap(\.broadcast?.text)
                if !broadcasts.isEmpty { value["BroadcastAddresses"] = .strings(broadcasts) }
                set(StoreKey.interface(StoreKey.state, name, "IPv4"), value)
            }
            if !six.isEmpty {
                set(StoreKey.interface(StoreKey.state, name, "IPv6"),
                    ["Addresses": .strings(six.map(\.address.text)), "PrefixLength": .integers(six.map(\.prefixLength)), "Flags": .integers(six.map(\.flags))])
            }
            guard interface.isConfigurable else { continue }
            if !four.isEmpty {
                var value: StoreDictionary = ["Addresses": .strings(four.map(\.address.text)), "SubnetMasks": masks, "InterfaceName": .string(name)]
                if let router = router(of: interface, isVersion4: true, network) { value["Router"] = .string(router) }
                set(StoreKey.service(StoreKey.state, service(interface), "IPv4"), value)
            }
            let global = six.filter { !$0.address.isLinkLocal }
            if !global.isEmpty {
                var value: StoreDictionary = ["Addresses": .strings(global.map(\.address.text)), "PrefixLength": .integers(global.map(\.prefixLength)), "InterfaceName": .string(name)]
                if let router = router(of: interface, isVersion4: false, network) { value["Router"] = .string(router) }
                set(StoreKey.service(StoreKey.state, service(interface), "IPv6"), value)
            }
        }

        for isVersion4 in [true, false] {
            guard let route = network.defaultRoute(isVersion4: isVersion4), let interface = network.interface(of: route) else { continue }
            var value: StoreDictionary = ["PrimaryInterface": .string(interface.name), "PrimaryService": .string(service(interface))]
            if let router = route.router { value["Router"] = .string(router.text) }
            set(StoreKey.global(StoreKey.state, isVersion4 ? "IPv4" : "IPv6"), value)
        }

        var names: StoreDictionary = [:]
        if !network.resolver.servers.isEmpty { names["ServerAddresses"] = .strings(network.resolver.servers) }
        if !network.resolver.searchDomains.isEmpty { names["SearchDomains"] = .strings(network.resolver.searchDomains) }
        if let domain = network.resolver.domain { names["DomainName"] = .string(domain) }
        if !names.isEmpty {
            set(StoreKey.global(StoreKey.state, "DNS"), names)
            if let primary = (network.defaultRoute(isVersion4: true) ?? network.defaultRoute(isVersion4: false)).flatMap(network.interface(of:)) {
                set(StoreKey.service(StoreKey.state, service(primary), "DNS"), names)
            }
        }
        set(StoreKey.proxies, NetworkConfiguration.defaultProxies)
        return contents
    }

    private static func router(of interface: Interface, isVersion4: Bool, _ network: NetworkState) -> String? {
        network.routes.first { $0.isVersion4 == isVersion4 && $0.interfaceIndex == interface.index }?.router?.text
    }

    static func mask(_ length: Int) -> String {
        (0..<4).map { index in
            let bits = min(max(length - index * 8, 0), 8)
            return String(bits == 0 ? 0 : UInt8.max << (8 - bits))
        }.joined(separator: ".")
    }

    /// The machine's name on its local network, from the name it has in all: what stands before the first dot, with only what is allowed there.
    public static func localName(_ hostName: String) -> String {
        let first = hostName.prefix { $0 != "." }.map { $0.isASCII && ($0.isLetter || $0.isNumber) ? $0 : "-" }
        let name = String(String(first).drop { $0 == "-" }.reversed().drop { $0 == "-" }.reversed().prefix(63))
        return name.isEmpty ? "localhost" : name
    }
}
