import Testing
@testable import IOKitPrivate

/// A machine with two network adapters, and what is not one.
private func registry() -> Registry {
    let registry = Registry()
    Machine(model: "Model1,1", identifier: "01234567-89AB-CDEF-0123-456789ABCDEF", kernel: "Kernel 1", build: "1A1", interfaces: [
        NetworkInterface(name: "en1", address: [2, 0, 0, 0, 0, 2], flags: 0, mtu: 1500),
        NetworkInterface(name: "lo0", address: [], flags: 0x49, mtu: 16384),
        NetworkInterface(name: "en0", address: [2, 0, 0, 0, 0, 1], flags: 0x40, mtu: 1500),
    ]).fill(registry)
    return registry
}
private func names(_ entries: [RegistryEntry]) -> [String] { entries.map(\.name) }
private func all(_ iterator: EntryIterator) -> [String] { Array(sequence(state: iterator) { $0.next()?.name }) }

@Suite struct RegistryTests {
    private let service = Registry.servicePlane, tree = Registry.deviceTreePlane

    @Test func classes() {
        #expect(ClassTree.parent(of: "IOEthernetInterface") == "IONetworkInterface" && ClassTree.parent(of: "OSObject") == nil && ClassTree.parent(of: "Nope") == nil)
        #expect(ClassTree.class("IOEthernetInterface", isKindOf: "IOService") && ClassTree.class("IOMedia", isKindOf: "IOMedia") && !ClassTree.class("IOMedia", isKindOf: "IOHIDDevice"))
        #expect(ClassTree.bundle(of: "IOService") == "__kernel__" && ClassTree.bundle(of: "Nope") == nil)
    }

    @Test func machine() throws {
        let registry = registry(), platform = try #require(registry.platform)
        #expect(platform.properties["IOPlatformSerialNumber"] == .string("456789ABCDEF") && platform.properties["model"] == .data(Array("Model1,1".utf8) + [0]))
        #expect(registry.root.properties["IOKitBuildVersion"] == .string("Kernel 1"))
        let interfaces = registry.services(matching: ["IOProviderClass": .string("IONetworkInterface")])
        #expect(names(interfaces) == ["en0", "en1"])
        #expect(interfaces[0].properties["IOPrimaryInterface"] == .boolean(true) && interfaces[1].properties["IOPrimaryInterface"] == .boolean(false))
        #expect(interfaces[0].parent?.properties["IOLinkStatus"] == .integer(3) && interfaces[1].parent?.properties["IOLinkStatus"] == .integer(1))
    }

    @Test func planes() throws {
        let registry = registry(), platform = try #require(registry.platform), interface = try #require(registry.services(matching: ["BSD Name": .string("en1")]).first)
        #expect(registry.path(of: platform, plane: service) == "IOService:/" && registry.path(of: platform, plane: tree) == "IODeviceTree:/")
        let path = try #require(registry.path(of: interface, plane: service))
        #expect(path == "IOService:/IOEthernetController@1/en1" && registry.entry(at: path) === interface)
        #expect(registry.path(of: interface, plane: tree) == nil && registry.path(of: registry.root, plane: service) == nil && registry.path(of: platform, plane: "Nope") == nil)
        for wrong in ["", "/", "IOService", "IOService:", "Nope:/", "IOService:/nope", "IODeviceTree:/IOEthernetController@1"] { #expect(registry.entry(at: wrong) == nil) }
        #expect(registry.contains(interface, plane: "Nope") && !registry.contains(interface, plane: tree) && registry.children(of: platform, plane: "Nope").isEmpty)
        #expect(names(registry.entries(from: interface, plane: service, walk: [.recursively, .parents])) == ["IOEthernetController", "Model1,1", "Root"])
        #expect(names(registry.entries(from: interface, plane: service, walk: .parents)) == ["IOEthernetController"])
        #expect(registry.property("IOMACAddress", of: interface, plane: service, walk: [.recursively, .parents]) == .data([2, 0, 0, 0, 0, 2]))
        #expect(registry.property("IOMACAddress", of: interface, plane: service, walk: .parents) == nil)
    }

    @Test func matching() throws {
        let registry = registry(), platform = try #require(registry.platform)
        func count(_ query: [String: RegistryValue]) -> Int { registry.services(matching: query).count }
        let services = count([:])
        #expect(services == 7 && count(["Nope": .integer(1)]) == services && count(["IOProviderClass": .integer(1)]) == services && count(["IORegistryEntryID": .string("x")]) == services)
        #expect(count(["IONameMatch": .string("en0")]) == 1 && count(["IONameMatch": .array([.string("zz"), .string("en0")])]) == 1 && count(["IONameMatch": .integer(1)]) == 0)
        #expect(count(["IORegistryEntryID": .integer(Int64(platform.identifier))]) == 1 && count(["IOPathMatch": .string("IOService:/")]) == 1)
        #expect(count(["IOPropertyExistsMatch": .string("BSD Name")]) == 2 && count(["IOPropertyExistsMatch": .array([.string("zz"), .string("IOPlatformUUID")])]) == 1)
        #expect(count(["IOPropertyMatch": .dictionary(["IOPrimaryInterface": .boolean(true)])]) == 1 && count(["IOPropertyMatch": .dictionary(["IOPrimaryInterface": .integer(1)])]) == 0)
        #expect(count(["BSD Name": .string("en0"), "IOParentMatch": .dictionary(["IOProviderClass": .string("IOPlatformExpertDevice")])]) == 1)
        #expect(count(["IOParentMatch": .dictionary(["IOProviderClass": .string("IOMedia")])]) == 0)
    }

    @Test func plainBytes() {
        #expect(RegistryValue.boolean(true).plainBytes == [0x59, 0x65, 0x73, 0] && RegistryValue.boolean(false).plainBytes == [0x4E, 0x6F, 0])
        #expect(RegistryValue.integer(0x102).plainBytes == [2, 1, 0, 0] && RegistryValue.integer(1 << 32).plainBytes == [0, 0, 0, 0, 1, 0, 0, 0])
        #expect(RegistryValue.string("a").plainBytes == [97, 0] && RegistryValue.data([1]).plainBytes == [1] && RegistryValue.array([]).plainBytes == nil)
    }

    @Test func iterators() throws {
        let registry = registry(), walk = RegistryIterator(registry: registry, start: registry.root, plane: service, walk: [])
        #expect(all(walk) == ["Model1,1"])
        walk.reset()
        _ = walk.next()
        walk.enter()
        #expect(all(walk) == ["IOPMrootDomain", "IOResources", "IOEthernetController", "IOEthernetController"])
        #expect(walk.exit() && !walk.exit() && walk.isValid)
        let deep = RegistryIterator(registry: registry, start: registry.root, plane: service, walk: .recursively)
        #expect(all(deep) == ["Model1,1", "IOPMrootDomain", "IOResources", "IOEthernetController", "en0", "IOEthernetController", "en1"])
        // It no longer fits once an entry has come, until it starts again.
        registry.add(RegistryEntry(className: "IOMedia", name: "disk"), to: try #require(registry.platform))
        #expect(!deep.isValid)
        deep.reset()
        #expect(deep.isValid && all(deep).last == "disk")
        let services = ServiceIterator(services: registry.services(matching: ["IOProviderClass": .string("IOMedia")]))
        #expect(all(services) == ["disk"] && all(services) == [])
        services.reset()
        #expect(all(services) == ["disk"])
    }

    @Test func notifications() throws {
        let registry = registry(), platform = try #require(registry.platform), query: [String: RegistryValue] = ["IOProviderClass": .string("IOMedia")]
        var calls = 0
        let came = ServiceNotification(registry: registry, event: .matched, query: query) { calls += 1 }
        let went = ServiceNotification(registry: registry, event: .terminated, query: query) { calls += 10 }
        #expect(all(came) == [] && all(went) == [])
        let disk = RegistryEntry(className: "IOMedia", name: "disk"), other = RegistryEntry(className: "IOHIDDevice", name: "pad")
        for entry in [disk, other] {
            registry.add(entry, to: platform)
            for notification in [came, went] { notification.note(entry, terminated: false, in: registry) }
        }
        #expect(calls == 1 && all(came) == ["disk"] && all(went) == [])
        for notification in [came, went] { notification.note(disk, terminated: true, in: registry) }
        #expect(calls == 11 && all(went) == ["disk"])
        #expect(registry.remove(disk).count == 1 && !disk.isRegistered && registry.remove(disk).isEmpty)
    }

    @Test func objectNames() {
        let names = ObjectNames<RegistryEntry>(), one = RegistryEntry(className: "IOMedia", name: "1"), two = RegistryEntry(className: "IOMedia", name: "2")
        let name = names.name(for: one)
        #expect(name != 0 && names.name(for: one) == name && names.name(for: two) != name && names.count(name) == 2 && names.object(name) === one)
        #expect(names.retain(name) && names.count(name) == 3 && !names.retain(5) && !names.release(5))
        for _ in 0..<3 { #expect(names.release(name)) }
        #expect(!names.release(name) && names.object(name) == nil && names.count(name) == 0)
    }
}
