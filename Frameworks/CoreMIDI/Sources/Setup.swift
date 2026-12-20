import Foundation

// Changes to the set of devices, entities and endpoints: the operations a
// program uses to describe hardware it knows about, and the entries of the
// old setup interface, which the system no longer supports.

/// Makes an external device, one that stands for hardware connected to the computer.
@c(MIDIExternalDeviceCreate)
public func externalDeviceCreate(_ name: UnsafeRawPointer?, _ maker: UnsafeRawPointer?, _ model: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let name = text(name), let out else { return MIDIStatus.paramError }
    let hub = Hub.shared
    let node = hub.with { () -> Node in
        let made = hub.add(.device, name: name)
        made.external = true
        if let maker = text(maker) { made.properties["manufacturer"] = maker }
        if let model = text(model) { made.properties["model"] = model }
        return made
    }
    out.pointee = node.ref
    return MIDIStatus.ok
}

private func makeEntity(_ device: UInt32, _ name: UnsafeRawPointer?, protocolID: Int32, embedded: Bool, sources: UInt, destinations: UInt, out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let hub = Hub.shared
    guard let owner = hub.node(device), owner.kind == .device, let name = text(name), let out, protocolID == 1 || protocolID == 2, sources <= 1024, destinations <= 1024 else { return MIDIStatus.paramError }
    var added: [Node] = []
    let entity = hub.with { () -> Node in
        let made = hub.add(.entity, name: name, parent: device)
        made.external = owner.external
        made.properties["embedded"] = NSNumber(value: Int32(embedded ? 1 : 0))
        owner.entities.append(made.ref)
        added.append(made)
        for index in 0..<sources { added.append(addEndpoint(to: made, source: true, index: Int(index), protocolID: protocolID)) }
        for index in 0..<destinations { added.append(addEndpoint(to: made, source: false, index: Int(index), protocolID: protocolID)) }
        return made
    }
    out.pointee = entity.ref
    for node in added { hub.post(.objectAdded, object: node.ref, type: node.objectType, parent: node.parent, parentType: hub.node(node.parent)?.objectType ?? -1) }
    hub.post(.setupChanged)
    return MIDIStatus.ok
}

/// Makes an endpoint of an entity. Call with the registry's lock held.
private func addEndpoint(to entity: Node, source: Bool, index: Int, protocolID: Int32) -> Node {
    let node = Hub.shared.add(source ? .source : .destination, name: entity.name + (source ? " Source " : " Destination ") + String(index + 1), parent: entity.ref)
    node.external = entity.external
    node.protocolID = protocolID
    if source { entity.sources.append(node.ref) } else { entity.destinations.append(node.ref) }
    return node
}

/// Adds an entity with sources and destinations to a device, for a protocol.
@c(MIDIDeviceNewEntity)
public func deviceNewEntity(_ device: UInt32, _ name: UnsafeRawPointer?, _ protocolID: Int32, _ embedded: UInt8, _ sources: UInt, _ destinations: UInt, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makeEntity(device, name, protocolID: protocolID, embedded: embedded != 0, sources: sources, destinations: destinations, out: out)
}

/// Adds an entity with sources and destinations to a device.
@c(MIDIDeviceAddEntity)
public func deviceAddEntity(_ device: UInt32, _ name: UnsafeRawPointer?, _ embedded: UInt8, _ sources: UInt, _ destinations: UInt, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makeEntity(device, name, protocolID: 1, embedded: embedded != 0, sources: sources, destinations: destinations, out: out)
}

/// Removes an entity, and its endpoints, from a device.
@c(MIDIDeviceRemoveEntity)
public func deviceRemoveEntity(_ device: UInt32, _ entity: UInt32) -> Int32 {
    let hub = Hub.shared
    guard let owner = hub.node(device), owner.kind == .device, let node = hub.node(entity), node.kind == .entity, node.parent == device else { return MIDIStatus.paramError }
    let children = hub.with { node.sources + node.destinations }
    for ref in children { if let child = hub.node(ref) { hub.destroyEndpoint(child) } }
    hub.with { owner.entities.removeAll { $0 == entity } }
    hub.remove(entity)
    hub.post(.objectRemoved, object: entity, type: node.objectType, parent: device, parentType: owner.objectType)
    hub.post(.setupChanged)
    return MIDIStatus.ok
}

/// Changes how many sources and destinations an entity has.
@c(MIDIEntityAddOrRemoveEndpoints)
public func entityAddOrRemoveEndpoints(_ entity: UInt32, _ sources: UInt, _ destinations: UInt) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(entity), node.kind == .entity, sources <= 1024, destinations <= 1024 else { return MIDIStatus.paramError }
    var gone: [Node] = []
    var added: [Node] = []
    hub.with {
        while node.sources.count > Int(sources) { if let last = node.sources.last, let item = hub.node(last) { gone.append(item); node.sources.removeLast() } }
        while node.destinations.count > Int(destinations) { if let last = node.destinations.last, let item = hub.node(last) { gone.append(item); node.destinations.removeLast() } }
        while node.sources.count < Int(sources) { added.append(addEndpoint(to: node, source: true, index: node.sources.count, protocolID: 1)) }
        while node.destinations.count < Int(destinations) { added.append(addEndpoint(to: node, source: false, index: node.destinations.count, protocolID: 1)) }
    }
    for item in gone { hub.destroyEndpoint(item) }
    for item in added { hub.post(.objectAdded, object: item.ref, type: item.objectType, parent: entity, parentType: node.objectType) }
    hub.post(.setupChanged)
    return MIDIStatus.ok
}

/// Adds a device to the system. Devices made by this interface are already present, so this checks that it is one.
@c(MIDISetupAddDevice)
public func setupAddDevice(_ device: UInt32) -> Int32 {
    guard let node = Hub.shared.node(device), node.kind == .device else { return MIDIStatus.paramError }
    return MIDIStatus.ok
}

/// Removes a device, with its entities and endpoints, from the system.
@c(MIDISetupRemoveDevice)
public func setupRemoveDevice(_ device: UInt32) -> Int32 { removeDevice(device, external: false) }

/// Adds an external device to the system.
@c(MIDISetupAddExternalDevice)
public func setupAddExternalDevice(_ device: UInt32) -> Int32 { setupAddDevice(device) }

/// Removes an external device from the system.
@c(MIDISetupRemoveExternalDevice)
public func setupRemoveExternalDevice(_ device: UInt32) -> Int32 { removeDevice(device, external: true) }

private func removeDevice(_ device: UInt32, external: Bool) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(device), node.kind == .device, node.external == external else { return MIDIStatus.paramError }
    for entity in hub.with({ node.entities }) { _ = deviceRemoveEntity(device, entity) }
    hub.remove(device)
    hub.post(.objectRemoved, object: device, type: node.objectType)
    hub.post(.setupChanged)
    return MIDIStatus.ok
}

// The old setup interface: the system answers that there is no setup.

@c(MIDISetupCreate) public func setupCreate(_ out: UnsafeMutablePointer<UInt32>?) -> Int32 { MIDIStatus.notPermitted }
@c(MIDISetupDispose) public func setupDispose(_ setup: UInt32) -> Int32 { MIDIStatus.notPermitted }
@c(MIDISetupInstall) public func setupInstall(_ setup: UInt32) -> Int32 { MIDIStatus.notPermitted }
@c(MIDISetupGetCurrent) public func setupGetCurrent(_ out: UnsafeMutablePointer<UInt32>?) -> Int32 { MIDIStatus.noCurrentSetup }
@c(MIDISetupToData) public func setupToData(_ setup: UInt32, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 { MIDIStatus.notPermitted }
@c(MIDISetupFromData) public func setupFromData(_ data: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 { MIDIStatus.notPermitted }
@c(MIDIGetSerialPortOwner) public func getSerialPortOwner(_ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 { MIDIStatus.notPermitted }
@c(MIDISetSerialPortOwner) public func setSerialPortOwner(_ name: UnsafeRawPointer?, _ driver: UnsafeRawPointer?) -> Int32 { MIDIStatus.notPermitted }
@c(MIDIGetSerialPortDrivers) public func getSerialPortDrivers(_ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 { MIDIStatus.notPermitted }
