import Testing
@testable import SystemConfigurationPrivate

@Test func keysHaveTheirPlaces() {
    #expect(StoreKey.global("State:", "IPv4") == "State:/Network/Global/IPv4")
    #expect(StoreKey.interfaces("State:") == "State:/Network/Interface")
    #expect(StoreKey.interface("State:", "en0", nil) == "State:/Network/Interface/en0")
    #expect(StoreKey.service("Setup:", "X", "DNS") == "Setup:/Network/Service/X/DNS")
}

@Test func patternsMatchWholeKeys() throws {
    let pattern = try #require(KeyPattern("State:/Network/Global/.*"))
    #expect(pattern.matches("State:/Network/Global/IPv4") && !pattern.matches("x State:/Network/Global/IPv4"))
    let either = try #require(KeyPattern("a|b"))
    #expect(either.matches("a") && either.matches("b") && !either.matches("ab") && !either.matches("ax"))
    #expect(KeyPattern("(") == nil)
    // It would be fine if it were only put between parentheses.
    #expect(KeyPattern("a)|(b") == nil)
}

@Test func sessionsHearOfWhatTheyWatch() throws {
    var watch = KeyWatch()
    let early = watch.note(["a"])
    #expect(!early)
    try watch.watch(["a"], patterns: ["b.*"])
    let isNew = watch.note(["a", "bc", "z"]), isNewAgain = watch.note(["a"])
    #expect(isNew && !isNewAgain)
    let changes = watch.take(), rest = watch.take()
    #expect(changes == ["a", "bc"] && rest.isEmpty)
    #expect(throws: Failure(.invalidArgument)) { try watch.watch([], patterns: ["("]) }
    // What failed changed nothing.
    let isStillWatched = watch.note(["a"])
    #expect(isStillWatched)
}

@Test func changesAreFound() {
    let old: StoreDictionary = ["a": .integer(1), "b": .integer(2), "c": .string("x")], new: StoreDictionary = ["a": .integer(1), "b": .integer(3), "d": .array([])]
    #expect(changedKeys(from: old, to: new) == ["b", "c", "d"])
}

@Test func statusesHaveTheirCodes() {
    #expect(Status.needsLock.rawValue == 1007 && Status.notifierActive.rawValue == 2003 && Status.tooManyLinks.rawValue == 3006 && Status.ignoredConnection.rawValue == 5002)
    #expect(Set(Status.allCases.map(\.text.description)).count == Status.allCases.count)
}

private let network = NetworkState(
    interfaces: [
        Interface(name: "lo0", index: 1, kind: .loopback),
        {
            var interface = Interface(name: "en0", index: 4, kind: .ethernet, hardwareAddress: [2, 0, 0, 0, 0, 0x1F])
            interface.addresses = [InterfaceAddress(address: IPAddress("192.0.2.10")!, prefixLength: 24, broadcast: IPAddress("192.0.2.255")),
                                   InterfaceAddress(address: IPAddress("fe80::1")!, prefixLength: 64), InterfaceAddress(address: IPAddress("2001:db8::a")!, prefixLength: 64)]
            return interface
        }(),
        Interface(name: "en1", index: 5, kind: .ethernet, isActive: false, isWireless: true),
        Interface(name: "awdl0", index: 6, kind: .ethernet),
    ],
    routes: [DefaultRoute(isVersion4: true, router: IPAddress("192.0.2.1"), interfaceIndex: 4)],
    resolver: Resolver(servers: ["192.0.2.1"], searchDomains: ["example.com"]))

@Test func theStoreTellsOfTheNetwork() throws {
    let tree = NetworkConfiguration.standard(for: InterfaceDescription.all(in: network.interfaces), computerName: "Mac", hostName: "mac")
    let contents = StoreContents.all(network: network, preferences: tree, user: ConsoleUser(name: "me", user: 501, group: 20))
    func entry(_ key: String) throws -> StoreDictionary { try #require(contents[key]?.dictionary) }
    #expect(try entry("State:/Network/Interface")["Interfaces"] == .strings(["lo0", "en0", "en1", "awdl0"]))
    #expect(try entry("State:/Network/Interface/en0/IPv4") == ["Addresses": .strings(["192.0.2.10"]), "SubnetMasks": .strings(["255.255.255.0"]), "BroadcastAddresses": .strings(["192.0.2.255"])])
    #expect(try entry("State:/Network/Interface/en0/IPv6")["PrefixLength"] == .integers([64, 64]))
    #expect(try entry("State:/Network/Interface/en1/Link") == ["Active": .integer(0)])
    #expect(try entry("State:/Network/Global/IPv4") == ["PrimaryInterface": .string("en0"), "PrimaryService": .string("en0"), "Router": .string("192.0.2.1")])
    #expect(contents["State:/Network/Global/IPv6"] == nil && contents["State:/Network/Interface/lo0/Link"] == nil)
    #expect(try entry("State:/Network/Service/en0/IPv6")["Addresses"] == .strings(["2001:db8::a"]))
    #expect(try entry("State:/Network/Service/en0/DNS") == entry("State:/Network/Global/DNS"))
    #expect(try entry("State:/Users/ConsoleUser")["UID"] == .integer(501))

    #expect(try entry("Setup:") == ["CurrentSet": .string("/Sets/Automatic")] && entry("Setup:/") == ["UserDefinedName": .string("Automatic")])
    #expect(try entry("Setup:/System")["ComputerName"] == .string("Mac") && entry("Setup:/Network/HostNames") == ["LocalHostName": .string("mac")])
    #expect(try entry("Setup:/Network/Global/IPv4")["ServiceOrder"] == .strings(["en0", "en1"]))
    #expect(try entry("Setup:/Network/Service/en1") == ["UserDefinedName": .string("Wi-Fi")])
    #expect(try entry("Setup:/Network/Service/en0/IPv4") == ["ConfigMethod": .string("DHCP")])
    // An empty dictionary has no key.
    #expect(contents["Setup:/Network/Service/en0/DNS"] == nil)
}

@Test func whatIsTurnedOffIsNotInTheStore() throws {
    var tree = NetworkConfiguration.standard(for: InterfaceDescription.all(in: network.interfaces), computerName: "Mac", hostName: "mac")
    try tree.setEnabled(false, service: "en1")
    try tree.setEnabled(false, "IPv4", inService: "en0")
    let contents = StoreContents.setup(tree)
    #expect(contents["Setup:/Network/Service/en1"] == nil && contents["Setup:/Network/Service/en1/IPv4"] == nil)
    #expect(contents["Setup:/Network/Service/en0/IPv4"] == nil && contents["Setup:/Network/Service/en0/IPv6"] != nil)
}

@Test func localNamesAreSingleLabels() {
    #expect(StoreContents.localName("my-mac.local") == "my-mac")
    #expect(StoreContents.localName("-Zoë's Mac-") == "Zo--s-Mac")
    #expect(StoreContents.localName("") == "localhost")
}

@Test func reachabilityFollowsTheRoutes() throws {
    func flags(_ name: String, _ state: NetworkState = network) throws -> Reachability { state.reachability(of: try #require(ReachabilityTarget(name: name))) }
    #expect(try flags("127.9.9.9").rawValue == 0x30002 && flags("::1").rawValue == 0x30002 && flags("localhost").rawValue == 0x30002)
    #expect(try flags("192.0.2.10").rawValue == 0x30002 && flags("192.0.2.77").rawValue == 0x20002)
    #expect(try flags("198.51.100.1").rawValue == 2 && flags("example.com").rawValue == 2 && flags("0.0.0.0").rawValue == 2)
    #expect(try flags("169.254.1.1").rawValue == 0x20002 && flags("224.0.0.1").rawValue == 0x20002)
    // There is no way out for version 6.
    #expect(try flags("2001:db8:1::1").isEmpty && flags("fe80::2").isEmpty && flags("ff02::1").isEmpty && flags("::").rawValue == 2)
    var alone = network
    alone.routes = []
    #expect(try flags("example.com", alone).isEmpty && flags("169.254.1.1", alone).isEmpty && flags("127.0.0.1", alone).rawValue == 0x30002)
    var tunnel = network
    tunnel.interfaces[1].isPointToPoint = true
    #expect(try flags("198.51.100.1", tunnel) == [.reachable, .transientConnection])
    #expect(ReachabilityTarget(name: "") == nil && ReachabilityTarget(local: nil, remote: nil) == nil)
    #expect(ReachabilityTarget(local: IPAddress("127.0.0.1"), remote: IPAddress("192.0.2.1")) == .address(IPAddress("192.0.2.1")!))
}

@Test func addressesAreRead() throws {
    #expect(SocketAddress([16, 2, 0, 0, 192, 0, 2, 1] + [UInt8](repeating: 0, count: 8))?.address.text == "192.0.2.1")
    var six: [UInt8] = [28, 30, 0, 0, 0, 0, 0, 0, 0xFE, 0x80, 0, 7] + [UInt8](repeating: 0, count: 16)
    six[23] = 9
    #expect(SocketAddress(six)?.address.text == "fe80::9")
    #expect(SocketAddress([3, 2, 0]) == nil && SocketAddress([16, 99] + [UInt8](repeating: 0, count: 14)) == nil && SocketAddress([]) == nil)
    let address = try #require(IPAddress("10.1.2.3"))
    #expect(address.shares(12, bitsWith: IPAddress("10.15.0.0")!) && !address.shares(13, bitsWith: IPAddress("10.15.0.0")!) && !address.shares(0, bitsWith: IPAddress("::1")!))
}

private func message(flags: Int, index: UInt8, addresses: [Int: [UInt8]]) -> [UInt8] {
    var bytes = [UInt8](repeating: 0, count: 92)
    bytes[4] = index
    for shift in 0..<4 { bytes[8 + shift] = UInt8(flags >> (shift * 8) & 0xFF) }
    for (bit, address) in addresses.sorted(by: { $0.key < $1.key }) {
        bytes[12] |= 1 << bit
        bytes += address + [UInt8](repeating: 0, count: address.isEmpty ? 4 : -address.count & 3)
    }
    bytes[0] = UInt8(bytes.count)
    return bytes
}

@Test func routingMessagesAreRead() {
    let any: [UInt8] = [16, 2] + [UInt8](repeating: 0, count: 14), router: [UInt8] = [16, 2, 0, 0, 192, 0, 2, 1] + [UInt8](repeating: 0, count: 8)
    let network: [UInt8] = [16, 2, 0, 0, 10, 0, 0, 0] + [UInt8](repeating: 0, count: 8)
    let messages = message(flags: 0x3, index: 4, addresses: [0: any, 1: router, 2: []])
        + message(flags: 0x100_0003, index: 5, addresses: [0: any, 1: router, 2: []])
        + message(flags: 0x3, index: 6, addresses: [0: network, 1: router, 2: [5, 0, 0, 0, 255]])
        + message(flags: 0x5, index: 7, addresses: [0: any, 1: router])
        + message(flags: 0x1, index: 8, addresses: [0: any, 2: []])
    #expect(NetworkState.routes(in: messages) == [DefaultRoute(isVersion4: true, router: IPAddress("192.0.2.1"), interfaceIndex: 4), DefaultRoute(isVersion4: true, router: nil, interfaceIndex: 8)])
    #expect(NetworkState.routes(in: Array(messages.dropLast(8))).count == 1 && NetworkState.routes(in: [1, 2, 3]).isEmpty)
}

@Test func resolverFilesAreRead() {
    let file = "# made by hand\ndomain example.org\nnameserver 192.0.2.1\nnameserver\t2001:db8::1 # second\nsearch a.example b.example\nsearch c.example\noptions x\n"
    #expect(Resolver(file: file) == Resolver(servers: ["192.0.2.1", "2001:db8::1"], searchDomains: ["c.example"], domain: "example.org"))
}
