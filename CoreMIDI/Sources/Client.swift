import Foundation

// Clients, ports, and the queries over devices, entities and endpoints.

private func makeClient(_ name: UnsafeRawPointer?, proc: UnsafeRawPointer?, refCon: UnsafeMutableRawPointer?, block: UnsafeMutableRawPointer?, out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let name = text(name), let out else { return MIDIStatus.paramError }
    let hub = Hub.shared
    hub.ensurePlatform()
    let client = hub.with { () -> Node in
        let made = hub.add(.client, name: name)
        made.notifyProc = proc
        made.notifyRefCon = refCon
        made.notifyBlock = block.map { UnsafeMutableRawPointer(blockCopy($0)) }
        made.runLoop = CFRunLoopGetCurrent()
        return made
    }
    MIDIPlatform.shared.retain()
    out.pointee = client.ref
    return MIDIStatus.ok
}

/// Creates a client that is told of changes through a function.
@c(MIDIClientCreate)
public func clientCreate(_ name: UnsafeRawPointer?, _ proc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makeClient(name, proc: proc, refCon: refCon, block: nil, out: out)
}

/// Creates a client that is told of changes through a block.
@c(MIDIClientCreateWithBlock)
public func clientCreateWithBlock(_ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?, _ block: UnsafeMutableRawPointer?) -> Int32 {
    makeClient(name, proc: nil, refCon: nil, block: block, out: out)
}

/// Disposes of a client with its ports and virtual endpoints.
@c(MIDIClientDispose)
public func clientDispose(_ client: UInt32) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(client), node.kind == .client else { return MIDIStatus.paramError }
    let owned = hub.with { hub.all(.inputPort) + hub.all(.outputPort) + hub.all(.source) + hub.all(.destination) }.filter { $0.owner == client }
    for item in owned {
        if item.kind.isEndpoint { hub.destroyEndpoint(item) } else { _ = portDispose(item.ref) }
    }
    hub.remove(client)
    if let block = node.notifyBlock { blockRelease(block) }
    MIDIPlatform.shared.release()
    return MIDIStatus.ok
}

private func makePort(_ client: UInt32, _ name: UnsafeRawPointer?, kind: NodeKind, receiver: Receiver, protocolID: Int32, out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let hub = Hub.shared
    guard let name = text(name), let out, let owner = hub.node(client), owner.kind == .client else { return MIDIStatus.paramError }
    let port = hub.with { () -> Node in
        let made = hub.add(kind, name: name)
        made.owner = client
        made.receiver = receiver
        made.protocolID = protocolID
        return made
    }
    out.pointee = port.ref
    return MIDIStatus.ok
}

/// Creates an input port that receives packet lists through a function.
@c(MIDIInputPortCreate)
public func inputPortCreate(_ client: UInt32, _ name: UnsafeRawPointer?, _ proc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let proc else { return MIDIStatus.paramError }
    return makePort(client, name, kind: .inputPort, receiver: .readProc(proc, refCon), protocolID: 1, out: out)
}

/// Creates an input port that receives packet lists through a block.
@c(MIDIInputPortCreateWithBlock)
public func inputPortCreateWithBlock(_ client: UInt32, _ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?, _ block: UnsafeMutableRawPointer?) -> Int32 {
    guard let block else { return MIDIStatus.paramError }
    return makePort(client, name, kind: .inputPort, receiver: .readBlock(blockCopy(block)), protocolID: 1, out: out)
}

/// Creates an input port that receives event lists in a protocol through a block.
@c(MIDIInputPortCreateWithProtocol)
public func inputPortCreateWithProtocol(_ client: UInt32, _ name: UnsafeRawPointer?, _ protocolID: Int32, _ out: UnsafeMutablePointer<UInt32>?, _ block: UnsafeMutableRawPointer?) -> Int32 {
    guard let block, protocolID == 1 || protocolID == 2 else { return MIDIStatus.paramError }
    return makePort(client, name, kind: .inputPort, receiver: .receiveBlock(blockCopy(block)), protocolID: protocolID, out: out)
}

/// Creates an output port.
@c(MIDIOutputPortCreate)
public func outputPortCreate(_ client: UInt32, _ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makePort(client, name, kind: .outputPort, receiver: .none, protocolID: 1, out: out)
}

/// Disposes of a port, disconnecting its sources.
@c(MIDIPortDispose)
public func portDispose(_ port: UInt32) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(port), node.kind == .inputPort || node.kind == .outputPort else { return MIDIStatus.paramError }
    let sources = hub.with { Array(node.connections.keys) }
    for ref in sources { if let source = hub.node(ref) { hub.unlisten(source) } }
    hub.with {
        switch node.receiver {
        case .readBlock(let block), .receiveBlock(let block): blockRelease(block)
        default: break
        }
    }
    hub.remove(port)
    return MIDIStatus.ok
}

/// Connects a source to an input port.
@c(MIDIPortConnectSource)
public func portConnectSource(_ port: UInt32, _ source: UInt32, _ refCon: UnsafeMutableRawPointer?) -> Int32 {
    let hub = Hub.shared
    guard let input = hub.node(port), input.kind == .inputPort, let endpoint = hub.node(source), endpoint.kind.isEndpoint else { return MIDIStatus.paramError }
    guard endpoint.kind == .source else { return MIDIStatus.wrongEndpointType }
    let fresh = hub.with { () -> Bool in
        let isNew = input.connections[source] == nil
        input.connections[source] = .some(refCon)
        return isNew
    }
    if fresh { hub.listen(endpoint) }
    return MIDIStatus.ok
}

/// Disconnects a source from an input port.
@c(MIDIPortDisconnectSource)
public func portDisconnectSource(_ port: UInt32, _ source: UInt32) -> Int32 {
    let hub = Hub.shared
    guard let input = hub.node(port), input.kind == .inputPort, let endpoint = hub.node(source), endpoint.kind.isEndpoint else { return MIDIStatus.paramError }
    let had = hub.with { input.connections.removeValue(forKey: source) != nil }
    guard had else { return MIDIStatus.noConnection }
    hub.unlisten(endpoint)
    return MIDIStatus.ok
}

// MARK: Virtual endpoints

private func makeEndpoint(_ client: UInt32, _ name: UnsafeRawPointer?, source: Bool, protocolID: Int32, receiver: Receiver, out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let hub = Hub.shared
    guard let name = text(name), let out, let owner = hub.node(client), owner.kind == .client, protocolID == 1 || protocolID == 2 else { return MIDIStatus.paramError }
    hub.ensurePlatform()
    let platformID = MIDIPlatform.shared.createVirtual(name: name, source: source) ?? 0
    let node = hub.with { () -> Node in
        let made = hub.add(source ? .source : .destination, name: name)
        made.owner = client
        made.localVirtual = true
        made.platformID = platformID
        made.protocolID = protocolID
        made.receiver = receiver
        return made
    }
    out.pointee = node.ref
    hub.post(.objectAdded, object: node.ref, type: node.objectType)
    hub.post(.setupChanged)
    return MIDIStatus.ok
}

/// Creates a virtual source.
@c(MIDISourceCreate)
public func sourceCreate(_ client: UInt32, _ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makeEndpoint(client, name, source: true, protocolID: 1, receiver: .none, out: out)
}

/// Creates a virtual source that speaks a protocol.
@c(MIDISourceCreateWithProtocol)
public func sourceCreateWithProtocol(_ client: UInt32, _ name: UnsafeRawPointer?, _ protocolID: Int32, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    makeEndpoint(client, name, source: true, protocolID: protocolID, receiver: .none, out: out)
}

/// Creates a virtual destination that receives packet lists through a function.
@c(MIDIDestinationCreate)
public func destinationCreate(_ client: UInt32, _ name: UnsafeRawPointer?, _ proc: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let proc else { return MIDIStatus.paramError }
    return makeEndpoint(client, name, source: false, protocolID: 1, receiver: .readProc(proc, refCon), out: out)
}

/// Creates a virtual destination that receives packet lists through a block.
@c(MIDIDestinationCreateWithBlock)
public func destinationCreateWithBlock(_ client: UInt32, _ name: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?, _ block: UnsafeMutableRawPointer?) -> Int32 {
    guard let block else { return MIDIStatus.paramError }
    return makeEndpoint(client, name, source: false, protocolID: 1, receiver: .readBlock(blockCopy(block)), out: out)
}

/// Creates a virtual destination that receives event lists in a protocol through a block.
@c(MIDIDestinationCreateWithProtocol)
public func destinationCreateWithProtocol(_ client: UInt32, _ name: UnsafeRawPointer?, _ protocolID: Int32, _ out: UnsafeMutablePointer<UInt32>?, _ block: UnsafeMutableRawPointer?) -> Int32 {
    guard let block else { return MIDIStatus.paramError }
    return makeEndpoint(client, name, source: false, protocolID: protocolID, receiver: .receiveBlock(blockCopy(block)), out: out)
}

/// Disposes of a virtual endpoint.
@c(MIDIEndpointDispose)
public func endpointDispose(_ endpoint: UInt32) -> Int32 {
    let hub = Hub.shared
    guard let node = hub.node(endpoint), node.kind.isEndpoint else { return MIDIStatus.paramError }
    guard node.localVirtual else { return MIDIStatus.wrongEndpointType }
    switch node.receiver {
    case .readBlock(let block), .receiveBlock(let block): blockRelease(block)
    default: break
    }
    hub.destroyEndpoint(node)
    return MIDIStatus.ok
}

// MARK: Queries

/// The number of devices.
@c(MIDIGetNumberOfDevices)
public func getNumberOfDevices() -> UInt {
    Hub.shared.ensurePlatform()
    return UInt(Hub.shared.all(.device).count)
}

/// The device at an index.
@c(MIDIGetDevice)
public func getDevice(_ index: UInt) -> UInt32 {
    Hub.shared.ensurePlatform()
    let devices = Hub.shared.all(.device)
    return index < UInt(devices.count) ? devices[Int(index)].ref : 0
}

/// The number of external devices.
@c(MIDIGetNumberOfExternalDevices)
public func getNumberOfExternalDevices() -> UInt {
    UInt(Hub.shared.all(.device, external: true).count)
}

/// The external device at an index.
@c(MIDIGetExternalDevice)
public func getExternalDevice(_ index: UInt) -> UInt32 {
    let devices = Hub.shared.all(.device, external: true)
    return index < UInt(devices.count) ? devices[Int(index)].ref : 0
}

/// The number of entities of a device.
@c(MIDIDeviceGetNumberOfEntities)
public func deviceGetNumberOfEntities(_ device: UInt32) -> UInt {
    guard let node = Hub.shared.node(device), node.kind == .device else { return 0 }
    return Hub.shared.with { UInt(node.entities.count) }
}

/// The entity of a device at an index.
@c(MIDIDeviceGetEntity)
public func deviceGetEntity(_ device: UInt32, _ index: UInt) -> UInt32 {
    guard let node = Hub.shared.node(device), node.kind == .device else { return 0 }
    return Hub.shared.with { index < UInt(node.entities.count) ? node.entities[Int(index)] : 0 }
}

private func entityList(_ entity: UInt32, sources: Bool) -> [UInt32] {
    guard let node = Hub.shared.node(entity), node.kind == .entity else { return [] }
    return Hub.shared.with { sources ? node.sources : node.destinations }
}

/// The number of sources of an entity.
@c(MIDIEntityGetNumberOfSources)
public func entityGetNumberOfSources(_ entity: UInt32) -> UInt { UInt(entityList(entity, sources: true).count) }

/// The source of an entity at an index.
@c(MIDIEntityGetSource)
public func entityGetSource(_ entity: UInt32, _ index: UInt) -> UInt32 {
    let list = entityList(entity, sources: true)
    return index < UInt(list.count) ? list[Int(index)] : 0
}

/// The number of destinations of an entity.
@c(MIDIEntityGetNumberOfDestinations)
public func entityGetNumberOfDestinations(_ entity: UInt32) -> UInt { UInt(entityList(entity, sources: false).count) }

/// The destination of an entity at an index.
@c(MIDIEntityGetDestination)
public func entityGetDestination(_ entity: UInt32, _ index: UInt) -> UInt32 {
    let list = entityList(entity, sources: false)
    return index < UInt(list.count) ? list[Int(index)] : 0
}

/// The device an entity belongs to.
@c(MIDIEntityGetDevice)
public func entityGetDevice(_ entity: UInt32, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let node = Hub.shared.node(entity), node.kind == .entity else { out?.pointee = 0; return MIDIStatus.objectNotFound }
    out?.pointee = node.parent
    return MIDIStatus.ok
}

/// The number of sources in the system.
@c(MIDIGetNumberOfSources)
public func getNumberOfSources() -> UInt { UInt(Hub.shared.endpoints(source: true).count) }

/// The source at an index.
@c(MIDIGetSource)
public func getSource(_ index: UInt) -> UInt32 {
    let list = Hub.shared.endpoints(source: true)
    return index < UInt(list.count) ? list[Int(index)].ref : 0
}

/// The number of destinations in the system.
@c(MIDIGetNumberOfDestinations)
public func getNumberOfDestinations() -> UInt { UInt(Hub.shared.endpoints(source: false).count) }

/// The destination at an index.
@c(MIDIGetDestination)
public func getDestination(_ index: UInt) -> UInt32 {
    let list = Hub.shared.endpoints(source: false)
    return index < UInt(list.count) ? list[Int(index)].ref : 0
}

/// The entity an endpoint belongs to; an endpoint with none, such as a virtual one, has no entity.
@c(MIDIEndpointGetEntity)
public func endpointGetEntity(_ endpoint: UInt32, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let node = Hub.shared.node(endpoint), node.kind.isEndpoint, node.parent != 0 else { out?.pointee = 0; return MIDIStatus.objectNotFound }
    out?.pointee = node.parent
    return MIDIStatus.ok
}
