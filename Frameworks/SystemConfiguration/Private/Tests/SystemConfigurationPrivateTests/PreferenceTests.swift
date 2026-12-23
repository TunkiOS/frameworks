import Testing
@testable import SystemConfigurationPrivate

@Test func pathsLeadThroughDictionaries() throws {
    var tree = PreferenceTree(["a": .string("2")])
    try tree.set(["k": .integer(1)], at: "/m/n/o")
    #expect(try tree.value(at: "/m/n") == ["o": .dictionary(["k": .integer(1)])] && tree.value(at: "/").count == 2)
    for path in ["/a", "/nope", "nope", "/m/n/o/k"] { #expect(throws: Failure(.noKey)) { try tree.value(at: path) } }
    #expect(throws: Failure(.noKey)) { try tree.set([:], at: "/a/b") }
    #expect(try tree.addChild("X", at: "/fresh") == "/fresh/X" && tree.value(at: "/fresh/X").isEmpty)
}

@Test func linksAreFollowed() throws {
    var tree = PreferenceTree()
    try tree.set(["k": .integer(1)], at: "/m/n/o")
    try tree.setLink("/m/n", at: "/link")
    #expect(try tree.link(at: "/link") == "/m/n" && tree.value(at: "/link/o") == ["k": .integer(1)] && tree.value(at: "/link").keys.first == "o")
    #expect(throws: Failure(.noKey)) { try tree.link(at: "/m") }
    #expect(throws: Failure(.noKey)) { try tree.setLink("/nope", at: "/other") }
    try tree.set([:], at: "/link/w")
    #expect(try tree.value(at: "/m/n/w").isEmpty)
    // The last link of a path is followed only once.
    try tree.setLink("/link", at: "/second")
    #expect(try tree.value(at: "/second") == ["__LINK__": .string("/m/n")])
    let circle = PreferenceTree(["x": .dictionary(["__LINK__": .string("/x/y")])])
    #expect(throws: Failure(.tooManyLinks)) { try circle.value(at: "/x/y") }
}

@Test func removingTakesEmptyPlacesAlong() throws {
    var tree = PreferenceTree()
    try tree.set([:], at: "/m/n/o")
    try tree.set([:], at: "/m/n/w")
    try tree.remove(at: "/m/n/o")
    #expect(try tree.value(at: "/m/n") == ["w": .dictionary([:])])
    try tree.remove(at: "/m/n/w")
    #expect(tree.root.isEmpty)
    #expect(throws: Failure(.noKey)) { try tree.remove(at: "/m") }
}

@Test func namesOfTheMachineAreChecked() throws {
    var tree = PreferenceTree()
    try tree.setComputerName("My Mac", encoding: 1)
    try tree.setLocalHostName("my-mac")
    #expect(try tree.value(at: "/System/System") == ["ComputerName": .string("My Mac"), "ComputerNameEncoding": .integer(1)])
    for name in ["my mac", "a.b", "", "-a", "a-", String(repeating: "a", count: 64)] { #expect(throws: Failure(.invalidArgument)) { try tree.setLocalHostName(name) } }
    #expect(try tree.value(at: "/System/Network/HostNames") == ["LocalHostName": .string("my-mac")])
    try tree.setComputerName(nil, encoding: 0)
    #expect(try tree.value(at: "/System/System").isEmpty)
}

private let wired = Interface(name: "en0", index: 1, kind: .ethernet), wireless = Interface(name: "en1", index: 2, kind: .ethernet, hardwareAddress: [0, 0xAB], isWireless: true)
private let interfaces = InterfaceDescription.all(in: [wired, wireless, Interface(name: "en5", index: 3, kind: .ethernet), Interface(name: "utun0", index: 4, kind: .other), Interface(name: "ap1", index: 5, kind: .ethernet)])

@Test func interfacesAreDescribed() {
    #expect(interfaces.map(\.displayName) == ["Ethernet", "Wi-Fi", "Ethernet Adapter (en5)"] && interfaces.map(\.type) == ["Ethernet", "IEEE80211", "Ethernet"])
    #expect(interfaces[1].hardwareAddress == "00:ab" && interfaces[0].hardwareAddress == nil)
    #expect(InterfaceDescription(interfaces[1].entry)?.type == "IEEE80211")
    #expect(InterfaceLayers.types(over: "IPv4") == ["6to4", "L2TP", "IPSec"] && InterfaceLayers.types(over: "PPP") == nil && InterfaceLayers.protocols(over: "IPv4") == nil)
}

@Test func setsHoldServicesInOrder() throws {
    var tree = PreferenceTree()
    #expect(tree.currentSet == nil && tree.sets.isEmpty)
    try tree.addSet("S")
    try tree.addSet("T")
    try tree.setName("One", ofSet: "S")
    #expect(throws: Failure(.keyExists)) { try tree.setName("One", ofSet: "T") }
    for service in ["B", "A"] {
        try tree.addService(service, on: interfaces[0])
        try tree.add(service: service, toSet: "S")
        try tree.add(service: service, toSet: "S")
    }
    #expect(tree.services(ofSet: "S") == ["B", "A"] && tree.serviceOrder(ofSet: "S") == ["B", "A"] && tree.services == ["A", "B"])
    #expect(tree.name(ofService: "B") == "Ethernet" && tree.name(ofService: "A") == "Ethernet 2")
    #expect(tree.set("S", containsDevice: "en0") && !tree.set("S", containsDevice: "en1") && !tree.set("T", containsDevice: "en0"))
    #expect(throws: Failure(.keyExists)) { try tree.setName("Ethernet", ofService: "A") }
    try tree.setName(nil, ofService: "A")
    #expect(tree.name(ofService: "A") == "Ethernet")

    try tree.makeCurrent(set: "S")
    #expect(tree.currentSet == "S" && tree.service(onDevice: "en0") == "B")
    #expect(throws: Failure(.invalidArgument)) { try tree.remove(set: "S") }
    try tree.remove(set: "T")
    try tree.remove(service: "B", fromSet: "S")
    #expect(tree.services(ofSet: "S") == ["A"] && tree.hasService("B"))
    try tree.remove(service: "A")
    #expect(tree.serviceOrder(ofSet: "S") == nil && tree.sets == ["S"] && tree.services == ["B"])
    #expect(throws: Failure(.invalidArgument)) { try tree.remove(service: "A") }
    // A set without a name goes with its last service, and comes back with the next.
    try tree.setName(nil, ofSet: "S")
    try tree.add(service: "B", toSet: "S")
    try tree.remove(service: "B", fromSet: "S")
    #expect(tree.sets.isEmpty)
    try tree.add(service: "B", toSet: "S")
    #expect(tree.services(ofSet: "S") == ["B"])
}

@Test func servicesHaveProtocols() throws {
    var tree = PreferenceTree()
    try tree.addService("A", on: interfaces[1])
    #expect(tree.protocols(ofService: "A") == [] && tree.protocols(ofService: "B") == nil)
    try tree.addDefaultProtocols(toService: "A")
    #expect(tree.protocols(ofService: "A") == NetworkConfiguration.protocolTypes)
    #expect(tree.configuration(of: "IPv4", inService: "A") == ["ConfigMethod": .string("DHCP")] && tree.configuration(of: "DNS", inService: "A") == nil)
    #expect(throws: Failure(.keyExists)) { try tree.addProtocol("IPv4", toService: "A") }
    #expect(throws: Failure(.invalidArgument)) { try tree.addProtocol("AppleTalk", toService: "A") }
    try tree.removeProtocol("IPv6", fromService: "A")
    #expect(throws: Failure(.noKey)) { try tree.removeProtocol("IPv6", fromService: "A") }

    // Turning a protocol off is remembered beside what it is configured with.
    try tree.setEnabled(false, "IPv4", inService: "A")
    try tree.configure("IPv4", inService: "A", with: ["ConfigMethod": .string("Manual")])
    #expect(!tree.isEnabled("IPv4", inService: "A") && tree.configuration(of: "IPv4", inService: "A")?["__INACTIVE__"] == .integer(1))
    try tree.configure("IPv4", inService: "A", with: [:])
    #expect(tree.configuration(of: "IPv4", inService: "A") == nil && !tree.isEnabled("IPv4", inService: "A"))
    try tree.setEnabled(true, "IPv4", inService: "A")
    #expect(tree.isEnabled("IPv4", inService: "A"))
    #expect(tree.isEnabled(service: "A"))
    try tree.setEnabled(false, service: "A")
    #expect(!tree.isEnabled(service: "A"))
}
