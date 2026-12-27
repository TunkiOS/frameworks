import CoreMIDIPrivate
import Foundation
internal import CTKP

/// The block types the framework calls.
typealias ReadProcFunction = @convention(c) (UnsafePointer<MIDIPacketList>?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void
typealias ReadBlockFunction = @convention(block) (UnsafePointer<MIDIPacketList>, UnsafeMutableRawPointer?) -> Void
typealias ReceiveBlockFunction = @convention(block) (UnsafePointer<MIDIEventList>, UnsafeMutableRawPointer?) -> Void
typealias NotifyProcFunction = @convention(c) (UnsafePointer<MIDINotification>, UnsafeMutableRawPointer?) -> Void
typealias NotifyBlockFunction = @convention(block) (UnsafePointer<MIDINotification>) -> Void

@_silgen_name("_Block_copy") func blockCopy(_ block: UnsafeRawPointer) -> UnsafeMutableRawPointer
@_silgen_name("_Block_release") func blockRelease(_ block: UnsafeRawPointer)

/// What an object in the registry is.
enum NodeKind {
    case client, inputPort, outputPort, device, entity, source, destination, thruConnection

    var isEndpoint: Bool { self == .source || self == .destination }
}

/// Where a receiver wants its data: a function or block taking packet lists, or a block taking event lists.
enum Receiver {
    case none
    case readProc(UnsafeRawPointer, UnsafeMutableRawPointer?)
    case readBlock(UnsafeMutableRawPointer)
    case receiveBlock(UnsafeMutableRawPointer)
}

/// One object the MIDI system tracks: its kind, its properties and its place among the others.
final class Node {
    let ref: UInt32
    let kind: NodeKind
    var external = false
    var properties: [String: Any] = [:]
    var owner: UInt32 = 0
    var parent: UInt32 = 0
    var entities: [UInt32] = []
    var sources: [UInt32] = []
    var destinations: [UInt32] = []
    var platformID: Int32 = 0
    var localVirtual = false
    var key = ""

    var notifyProc: UnsafeRawPointer?
    var notifyRefCon: UnsafeMutableRawPointer?
    var notifyBlock: UnsafeMutableRawPointer?
    var runLoop: CFRunLoop?

    var protocolID: Int32 = 1
    var receiver = Receiver.none
    var connections: [UInt32: UnsafeMutableRawPointer?] = [:]

    var thruOwner: String?
    var thruParams = Data()

    init(ref: UInt32, kind: NodeKind) {
        self.ref = ref
        self.kind = kind
    }

    /// The MIDIObjectType this node reports.
    var objectType: Int32 {
        let base: Int32
        switch kind {
        case .device: base = 0
        case .entity: base = 1
        case .source: base = 2
        case .destination: base = 3
        default: return -1
        }
        return external ? base | 0x10 : base
    }

    var name: String { properties["name"] as? String ?? "" }
}

/// The registry of every object, and the routing of data between them. All
/// state is behind one lock; user callbacks and platform calls are made with
/// the lock released.
final class Hub: @unchecked Sendable {
    static let shared = Hub()

    private let lock = NSRecursiveLock()
    private var nodes: [UInt32: Node] = [:]
    private var order: [UInt32] = []
    private var nextRef: UInt32 = 1
    private var nextID: UInt32 = 0x1000_0000
    private var loadedPlatform = false
    /// Sources the platform delivers, counted by how many input ports listen.
    private var listeners: [Int32: Int] = [:]
    /// Partly arrived system exclusive messages by platform endpoint.
    private var pendingSysex: [Int32: [UInt8]] = [:]

    /// The queue user callbacks that receive data run on.
    let deliveryQueue = DispatchQueue(label: "org.tunki.CoreMIDI.delivery")

    private init() {}

    // MARK: Objects

    func node(_ ref: UInt32) -> Node? {
        lock.lock()
        defer { lock.unlock() }
        return nodes[ref]
    }

    func with<R>(_ body: () -> R) -> R {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    /// Makes a node and records it. Call with the lock held.
    @discardableResult
    func add(_ kind: NodeKind, name: String? = nil, parent: UInt32 = 0) -> Node {
        let node = Node(ref: nextRef, kind: kind)
        nextRef += 1
        node.parent = parent
        if let name { node.properties["name"] = name }
        if kind != .client && kind != .inputPort && kind != .outputPort && kind != .thruConnection {
            node.properties["uniqueID"] = NSNumber(value: freshUniqueID(for: node))
        }
        nodes[node.ref] = node
        order.append(node.ref)
        return node
    }

    private func uniqueIDInUse(_ id: Int32) -> Bool {
        nodes.values.contains { ($0.properties["uniqueID"] as? NSNumber)?.int32Value == id }
    }

    private func freshUniqueID(for node: Node) -> Int32 {
        if !node.key.isEmpty {
            var id = stableHash(node.key)
            while uniqueIDInUse(id) { id = id &+ 1 == 0 ? 1 : id &+ 1 }
            return id
        }
        while true {
            let candidate = Int32(truncatingIfNeeded: UInt32.random(in: 1...UInt32.max))
            if candidate != 0 && !uniqueIDInUse(candidate) { return candidate }
        }
    }

    /// Whether some node other than `node` already holds this unique identifier.
    func uniqueIDTaken(_ id: Int32, besides node: Node) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return nodes.values.contains { $0 !== node && ($0.properties["uniqueID"] as? NSNumber)?.int32Value == id }
    }

    func remove(_ ref: UInt32) {
        lock.lock()
        defer { lock.unlock() }
        nodes.removeValue(forKey: ref)
        order.removeAll { $0 == ref }
    }

    /// All the nodes of a kind in creation order, with the external flag matching.
    func all(_ kind: NodeKind, external: Bool = false) -> [Node] {
        lock.lock()
        defer { lock.unlock() }
        return order.compactMap { nodes[$0] }.filter { $0.kind == kind && $0.external == external }
    }

    func find(uniqueID: Int32) -> Node? {
        lock.lock()
        defer { lock.unlock() }
        return order.compactMap { nodes[$0] }.first { ($0.properties["uniqueID"] as? NSNumber)?.int32Value == uniqueID }
    }

    /// The endpoints, sources or destinations, that count among those the system lists: those with no owner client are hardware or other programs'; our own virtual endpoints are listed as well.
    func endpoints(source: Bool) -> [Node] {
        ensurePlatform()
        return all(source ? .source : .destination)
    }

    // MARK: Platform

    /// Reads the platform's endpoints the first time they are needed.
    func ensurePlatform() {
        lock.lock()
        let first = !loadedPlatform
        loadedPlatform = true
        lock.unlock()
        if first { refreshPlatform(announce: false) }
    }

    func platformEndpointsChanged() {
        refreshPlatform(announce: true)
    }

    /// Compares the platform's endpoints with the objects made for them, adding and removing as needed.
    func refreshPlatform(announce: Bool) {
        let found = MIDIPlatform.shared.enumerate()
        var events: [(NotificationID, Node)] = []
        lock.lock()
        let ownIDs = Set(nodes.values.filter { $0.localVirtual }.map { $0.platformID })
        let wanted = found.filter { !ownIDs.contains($0.id) }
        let wantedIDs = Set(wanted.map { $0.id })
        // Gone.
        for node in order.compactMap({ nodes[$0] }) where node.kind.isEndpoint && node.platformID != 0 && !node.localVirtual && !wantedIDs.contains(node.platformID) {
            if let entity = nodes[node.parent] {
                entity.sources.removeAll { $0 == node.ref }
                entity.destinations.removeAll { $0 == node.ref }
            }
            nodes.removeValue(forKey: node.ref)
            order.removeAll { $0 == node.ref }
            events.append((.objectRemoved, node))
            for port in nodes.values { port.connections.removeValue(forKey: node.ref) }
        }
        for entity in order.compactMap({ nodes[$0] }) where entity.kind == .entity && entity.sources.isEmpty && entity.destinations.isEmpty {
            if let device = nodes[entity.parent] { device.entities.removeAll { $0 == entity.ref } }
            nodes.removeValue(forKey: entity.ref)
            order.removeAll { $0 == entity.ref }
            events.append((.objectRemoved, entity))
        }
        for device in order.compactMap({ nodes[$0] }) where device.kind == .device && !device.external && device.entities.isEmpty && device.platformID == -1 {
            nodes.removeValue(forKey: device.ref)
            order.removeAll { $0 == device.ref }
            events.append((.objectRemoved, device))
        }
        // New.
        let known = Set(nodes.values.filter { $0.kind.isEndpoint && !$0.localVirtual }.map { $0.platformID })
        for info in wanted where !known.contains(info.id) {
            var parent: UInt32 = 0
            if !info.isVirtual, let deviceName = info.device {
                let device = nodes.values.first { $0.kind == .device && $0.platformID == -1 && $0.key == "device:" + deviceName }
                    ?? { () -> Node in
                        let made = add(.device, name: deviceName)
                        made.platformID = -1
                        made.key = "device:" + deviceName
                        if let maker = info.manufacturer { made.properties["manufacturer"] = maker }
                        if let model = info.model { made.properties["model"] = model }
                        events.append((.objectAdded, made))
                        return made
                    }()
                let entityKey = device.key + "|" + info.name
                let entity = nodes.values.first { $0.kind == .entity && $0.parent == device.ref && $0.key == entityKey }
                    ?? { () -> Node in
                        let made = add(.entity, name: info.name, parent: device.ref)
                        made.key = entityKey
                        device.entities.append(made.ref)
                        events.append((.objectAdded, made))
                        return made
                    }()
                parent = entity.ref
            }
            let node = add(info.isSource ? .source : .destination, name: info.name, parent: parent)
            node.platformID = info.id
            node.properties["protocol"] = NSNumber(value: Int32(1))
            if info.offline { node.properties["offline"] = NSNumber(value: Int32(1)) }
            if let maker = info.manufacturer { node.properties["manufacturer"] = maker }
            if let model = info.model { node.properties["model"] = model }
            if parent != 0, let entity = nodes[parent] {
                if info.isSource { entity.sources.append(node.ref) } else { entity.destinations.append(node.ref) }
            }
            events.append((.objectAdded, node))
        }
        let changed = !events.isEmpty
        lock.unlock()
        for (id, node) in events {
            let parentRef: UInt32
            let parentType: Int32
            lock.lock()
            parentRef = node.parent
            parentType = nodes[node.parent]?.objectType ?? -1
            lock.unlock()
            if announce { post(id, object: node.ref, type: node.objectType, parent: parentRef, parentType: parentType) }
        }
        if announce && changed { post(.setupChanged) }
    }

    // MARK: Notifications

    /// Sends a notification to every client, on the run loop of the thread that made it.
    func post(_ id: NotificationID, object: UInt32 = 0, type: Int32 = -1, parent: UInt32 = 0, parentType: Int32 = -1, property: String? = nil) {
        lock.lock()
        let clients = order.compactMap { nodes[$0] }.filter { $0.kind == .client }
        lock.unlock()
        for client in clients {
            guard let loop = client.runLoop else { continue }
            let proc = client.notifyProc
            let refCon = client.notifyRefCon
            let block = client.notifyBlock
            guard proc != nil || block != nil else { continue }
            CFRunLoopPerformBlock(loop, CFRunLoopMode.commonModes.rawValue) {
                Hub.deliverNotification(id, object: object, type: type, parent: parent, parentType: parentType, property: property, proc: proc, refCon: refCon, block: block)
            }
            CFRunLoopWakeUp(loop)
        }
    }

    private static func deliverNotification(_ id: NotificationID, object: UInt32, type: Int32, parent: UInt32, parentType: Int32, property: String?, proc: UnsafeRawPointer?, refCon: UnsafeMutableRawPointer?, block: UnsafeMutableRawPointer?) {
        func call(_ pointer: UnsafePointer<MIDINotification>) {
            if let proc { unsafeBitCast(proc, to: NotifyProcFunction.self)(pointer, refCon) }
            if let block { unsafeBitCast(block, to: NotifyBlockFunction.self)(pointer) }
        }
        switch id {
        case .objectAdded, .objectRemoved:
            var message = MIDIObjectAddRemoveNotification(
                messageID: MIDINotificationMessageID(rawValue: id.rawValue)!, messageSize: UInt32(MemoryLayout<MIDIObjectAddRemoveNotification>.size),
                parent: parent, parentType: MIDIObjectType(rawValue: parentType)!, child: object, childType: MIDIObjectType(rawValue: type)!)
            withUnsafePointer(to: &message) { $0.withMemoryRebound(to: MIDINotification.self, capacity: 1) { call($0) } }
        case .propertyChanged:
            var message = MIDIObjectPropertyChangeNotification(
                messageID: MIDINotificationMessageID(rawValue: id.rawValue)!, messageSize: UInt32(MemoryLayout<MIDIObjectPropertyChangeNotification>.size),
                object: object, objectType: MIDIObjectType(rawValue: type)!, propertyName: Unmanaged.passUnretained((property ?? "") as CFString))
            withUnsafePointer(to: &message) { $0.withMemoryRebound(to: MIDINotification.self, capacity: 1) { call($0) } }
        default:
            var message = MIDINotification(messageID: MIDINotificationMessageID(rawValue: id.rawValue)!, messageSize: UInt32(MemoryLayout<MIDINotification>.size))
            withUnsafePointer(to: &message) { call($0) }
        }
    }

    // MARK: Delivery

    /// Calls a receiver with messages. Runs on the delivery queue.
    func deliver(_ messages: [TimedMessage], to receiver: Receiver, protocolID: Int32, connection: UnsafeMutableRawPointer?) {
        guard !messages.isEmpty else { return }
        deliveryQueue.async {
            switch receiver {
            case .none:
                break
            case .readProc(let function, let refCon):
                Hub.withPacketList(messages) { unsafeBitCast(function, to: ReadProcFunction.self)($0, refCon, connection) }
            case .readBlock(let block):
                Hub.withPacketList(messages) { unsafeBitCast(block, to: ReadBlockFunction.self)($0, connection) }
            case .receiveBlock(let block):
                Hub.withEventList(messages, protocolID: protocolID) { unsafeBitCast(block, to: ReceiveBlockFunction.self)($0, connection) }
            }
        }
    }

    private static func withPacketList(_ messages: [TimedMessage], _ body: (UnsafePointer<MIDIPacketList>) -> Void) {
        let size = 4 + messages.reduce(0) { $0 + 12 + $1.bytes.count + 4 }
        let buffer = UnsafeMutableRawPointer.allocate(byteCount: max(size, 1024), alignment: 8)
        defer { buffer.deallocate() }
        let list = buffer.assumingMemoryBound(to: MIDIPacketList.self)
        var packet = MIDIPacketListInit(list)
        for message in messages {
            packet = message.bytes.withUnsafeBufferPointer { MIDIPacketListAdd(list, max(size, 1024), packet, message.time, $0.count, $0.baseAddress!) }
        }
        body(UnsafePointer(list))
    }

    private static func withEventList(_ messages: [TimedMessage], protocolID: Int32, _ body: (UnsafePointer<MIDIEventList>) -> Void) {
        var pieces: [(UInt64, [UInt32])] = []
        for message in messages {
            for words in umpWords(for: message.bytes, protocolID: protocolID) { pieces.append((message.time, words)) }
        }
        let size = 8 + pieces.reduce(0) { $0 + 12 + $1.1.count * 4 }
        let buffer = UnsafeMutableRawPointer.allocate(byteCount: max(size, 1024), alignment: 8)
        defer { buffer.deallocate() }
        let list = buffer.assumingMemoryBound(to: MIDIEventList.self)
        var packet = MIDIEventListInit(list, MIDIProtocolID(rawValue: protocolID) ?? ._1_0)
        for (time, words) in pieces {
            packet = words.withUnsafeBufferPointer { MIDIEventListAdd(list, max(size, 1024), packet, time, $0.count, $0.baseAddress!) }
        }
        body(UnsafePointer(list))
    }

    /// Hands messages coming out of a source to everything listening to it: input ports connected to it and thru connections that start there. Messages are in host time.
    func route(from source: UInt32, _ messages: [TimedMessage]) {
        guard !messages.isEmpty else { return }
        lock.lock()
        var targets: [(Receiver, Int32, UnsafeMutableRawPointer?)] = []
        for port in order.compactMap({ nodes[$0] }) where port.kind == .inputPort {
            if let connection = port.connections[source] { targets.append((port.receiver, port.protocolID, connection)) }
        }
        let thru = order.compactMap { nodes[$0] }.filter { $0.kind == .thruConnection }
        lock.unlock()
        for (receiver, protocolID, connection) in targets { deliver(messages, to: receiver, protocolID: protocolID, connection: connection) }
        for connection in thru { applyThru(connection, from: source, messages) }
    }

    /// Sends messages to a destination: a program's own virtual destination gets them directly, any other goes through the platform.
    func send(to destination: UInt32, _ messages: [TimedMessage]) {
        guard !messages.isEmpty else { return }
        lock.lock()
        let node = nodes[destination]
        lock.unlock()
        guard let node, node.kind == .destination else { return }
        if node.localVirtual {
            deliver(messages, to: node.receiver, protocolID: node.protocolID, connection: nil)
            return
        }
        for message in messages { _ = MIDIPlatform.shared.send(node.platformID, at: message.time, message.bytes) }
    }

    /// Delivers what a source emitted: to local listeners, and to other programs through the platform for a source this program made.
    func emit(from source: UInt32, _ messages: [TimedMessage]) {
        lock.lock()
        let node = nodes[source]
        lock.unlock()
        guard let node, node.kind == .source else { return }
        if node.localVirtual && node.platformID != 0 {
            for message in messages { _ = MIDIPlatform.shared.emit(node.platformID, at: message.time, message.bytes) }
        }
        route(from: source, messages)
    }

    /// Data arriving from the platform on an endpoint.
    func platformReceived(endpoint: Int32, time: UInt64, bytes: [UInt8]) {
        lock.lock()
        let node = nodes.values.first { $0.kind.isEndpoint && $0.platformID == endpoint }
        var data = bytes
        if var partial = pendingSysex.removeValue(forKey: endpoint) { partial.append(contentsOf: bytes); data = partial }
        lock.unlock()
        guard let node else { return }
        let messages = splitMessages(data)
        var complete: [TimedMessage] = []
        for message in messages {
            if message.first == 0xF0 && message.last != 0xF7 {
                lock.lock()
                pendingSysex[endpoint] = message
                lock.unlock()
            } else {
                complete.append(TimedMessage(time: time, bytes: message))
            }
        }
        if node.kind == .source {
            route(from: node.ref, complete)
        } else if node.localVirtual {
            deliver(complete, to: node.receiver, protocolID: node.protocolID, connection: nil)
        }
    }

    // MARK: Listening to platform sources

    /// Starts the platform delivering a source's data if no port already listens.
    func listen(_ node: Node) {
        guard node.platformID != 0 && !node.localVirtual else { return }
        lock.lock()
        let count = (listeners[node.platformID] ?? 0) + 1
        listeners[node.platformID] = count
        lock.unlock()
        if count == 1 { _ = MIDIPlatform.shared.connect(node.platformID) }
    }

    func unlisten(_ node: Node) {
        guard node.platformID != 0 && !node.localVirtual else { return }
        lock.lock()
        let count = (listeners[node.platformID] ?? 1) - 1
        listeners[node.platformID] = count > 0 ? count : nil
        lock.unlock()
        if count <= 0 { MIDIPlatform.shared.disconnect(node.platformID) }
    }

    /// Removes a node and, for a program's own endpoint, its platform endpoint, telling the clients.
    func destroyEndpoint(_ node: Node) {
        lock.lock()
        for port in nodes.values { port.connections.removeValue(forKey: node.ref) }
        if let entity = nodes[node.parent] {
            entity.sources.removeAll { $0 == node.ref }
            entity.destinations.removeAll { $0 == node.ref }
        }
        nodes.removeValue(forKey: node.ref)
        order.removeAll { $0 == node.ref }
        lock.unlock()
        if node.localVirtual && node.platformID != 0 { MIDIPlatform.shared.destroyVirtual(node.platformID) }
        post(.objectRemoved, object: node.ref, type: node.objectType)
        post(.setupChanged)
    }
}
