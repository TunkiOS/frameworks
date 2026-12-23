import Darwin
import Dispatch
import Foundation

/// What is behind nw_group_descriptor_t.
final class GroupDescription: NSObject, OS_nw_group_descriptor {
    struct Settings {
        var endpoints: [EndpointObject]
        var refusesUnicast = false
        var source: EndpointObject?
    }
    let isMulticast: Bool
    let settings: Guarded<Settings>
    init(isMulticast: Bool, _ settings: Settings) { (self.isMulticast, self.settings) = (isMulticast, Guarded(settings)) }
    func duplicate() -> GroupDescription { GroupDescription(isMulticast: isMulticast, settings.value) }

    override var description: String {
        let members = settings.value.endpoints.enumerated().map { "\($0.offset) - \($0.element)" }.joined(separator: ", ")
        return "<\(isMulticast ? "multicast" : "multiplex") [\(members)]>"
    }
}

/// What is behind nw_connection_group_t: everyone who listens to some multicast addresses.
final class ConnectionGroup: NSObject, OS_nw_connection_group {
    /// The numbers of the C interface.
    enum Status: UInt32 { case invalid, waiting, ready, failed, cancelled }
    struct Handlers {
        var queue: DispatchQueue?
        var state: (@convention(block) (UInt32, AnyObject?) -> Void)?
        var receive: (@convention(block) (AnyObject?, AnyObject, Bool) -> Void)?
        var maximum = 65535, dropsLonger = false
        var connection: (@convention(block) (AnyObject) -> Void)?
    }

    private static let counter = Counter()
    let group: GroupDescription
    let parameters: Parameters
    let handlers = Guarded(Handlers())
    private let number = ConnectionGroup.counter.next()
    private let work = DispatchQueue(label: "Network.connection-group")
    // Only used on the queue.
    private var status = Status.invalid, error: NetworkError?
    private var channel: Channel?
    private var itself: ConnectionGroup?

    init(_ group: GroupDescription, _ parameters: Parameters) { (self.group, self.parameters) = (group.duplicate(), parameters.duplicate()) }

    private func tell(_ body: @escaping (Handlers) -> Void) { (handlers.value.queue ?? .global()).async { [handlers] in body(handlers.value) } }
    private func become(_ status: Status, _ error: NetworkError? = nil) {
        (self.status, self.error) = (status, error)
        tell { [handlers] old in
            old.state?(status.rawValue, error)
            if status == .cancelled { handlers.value = Handlers(queue: old.queue) }
        }
    }

    /// It keeps itself until it is cancelled.
    func start() {
        work.async { [self] in
            guard status == .invalid else { return }
            itself = self
            if let error = open() { become(.failed, error) } else { become(.ready) }
        }
    }

    private func open() -> NetworkError? {
        // Several streams with one peer would need QUIC.
        guard group.isMulticast else { return .unsupported }
        let settings = group.settings.value, addresses = settings.endpoints.compactMap(\.address)
        guard let first = addresses.first else { return .invalid }
        let descriptor = Sockets.make(first.family, isStream: false)
        guard descriptor >= 0 else { return .last }
        Sockets.set(descriptor, SOL_SOCKET, SO_REUSEADDR, 1)
        Sockets.set(descriptor, SOL_SOCKET, SO_REUSEPORT, 1)
        Sockets.apply(parameters, to: descriptor, isVersion4: first.isVersion4)
        // A socket that is bound to the group gets nothing that is sent to the machine itself.
        let local = settings.refusesUnicast ? first : .any(isVersion4: first.isVersion4, port: first.port)
        guard Sockets.bind(descriptor, to: local), addresses.allSatisfy({ join($0, from: settings.source?.address, descriptor) }) else {
            let error = NetworkError.last
            close(descriptor)
            return error
        }
        channel = Channel(descriptor, on: work, read: { [weak self] in self?.receive() })
        channel?.setReading(true)
        return nil
    }

    private func join(_ address: SocketAddress, from source: SocketAddress?, _ descriptor: Int32) -> Bool {
        let interface = parameters.settings.value.requiredInterface?.index ?? 0
        // The structures group_req and group_source_req, which are the same for both versions of IP: the interface, and socket addresses in
        // places of 128 bytes, packed to 4.
        func place(_ address: SocketAddress) -> [UInt8] { address.bytes + [UInt8](repeating: 0, count: 128 - address.bytes.count) }
        var request = withUnsafeBytes(of: interface) { Array($0) } + place(address)
        if let source { request += place(source) }
        return setsockopt(descriptor, address.isVersion4 ? IPPROTO_IP : IPPROTO_IPV6, source == nil ? MCAST_JOIN_GROUP : MCAST_JOIN_SOURCE_GROUP,
                          &request, socklen_t(request.count)) == 0
    }

    private func receive() {
        guard let descriptor = channel?.descriptor else { return }
        let local = SocketAddress.local(descriptor)
        for _ in 0..<64 {
            var buffer = [UInt8](repeating: 0, count: 65536)
            let (address, count) = SocketAddress.from { Int32(clamping: recvfrom(descriptor, &buffer, buffer.count, 0, $0, $1)) }
            guard count >= 0 else { return }
            let handlers = handlers.value, isTooLong = count > handlers.maximum
            if isTooLong, handlers.dropsLonger { continue }
            let bytes = Array(buffer.prefix(min(Int(count), handlers.maximum)))
            let context = ContentContext("group", metadata: [Metadata(.udp)], envelope: .init(remote: address, local: local))
            tell { $0.receive?(bytes.isEmpty ? nil : bytes.dispatchData, context, !isTooLong) }
        }
    }

    /// Sends to a peer, or to the first address of the group.
    func send(_ bytes: [UInt8], to address: SocketAddress?, _ completion: (@convention(block) (AnyObject?) -> Void)?) {
        work.async { [self] in
            var error: NetworkError?
            if status == .cancelled { error = .cancelled }
            else if let descriptor = channel?.descriptor, let target = address ?? group.settings.value.endpoints.first?.address {
                if target.access({ sendto(descriptor, bytes, bytes.count, 0, $0, $1) }) < 0 { error = .last }
            } else { error = .notConnected }
            tell { _ in completion?(error) }
        }
    }

    func cancel() {
        work.async { [self] in
            guard status != .cancelled else { return }
            channel?.close()
            channel = nil
            become(.cancelled, error)
            itself = nil
        }
    }

    /// A connection with one of the group alone.
    func connection(to endpoint: EndpointObject) -> Connection? { group.isMulticast ? Connection(to: endpoint, parameters) : nil }

    override var description: String { "[G\(number) \(parameters)]" }
}

private func isMulticast(_ endpoint: EndpointObject) -> Bool { endpoint.address?.isMulticast ?? false }

/// QUIRK: only multicast addresses are let in, but no two of them have to fit together. Observed on macOS 27.0; Tests/main.m, "groups".
@_cdecl("nw_group_descriptor_create_multicast") public func createMulticast(_ endpoint: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let endpoint = endpoint as? EndpointObject, isMulticast(endpoint) else { return nil }
    return owned(GroupDescription(isMulticast: true, .init(endpoints: [endpoint])))
}
@_cdecl("nw_group_descriptor_create_multiplex") public func createMultiplex(_ endpoint: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((endpoint as? EndpointObject).map { GroupDescription(isMulticast: false, .init(endpoints: [$0])) })
}
@_cdecl("nw_group_descriptor_add_endpoint") public func addToGroup(_ object: AnyObject?, _ endpoint: AnyObject?) -> Bool {
    guard let group = object as? GroupDescription, group.isMulticast, let endpoint = endpoint as? EndpointObject, isMulticast(endpoint) else { return false }
    group.settings.access { $0.endpoints.append(endpoint) }
    return true
}
@_cdecl("nw_group_descriptor_enumerate_endpoints") public func eachOfGroup(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = (object as? GroupDescription)?.settings.value.endpoints.allSatisfy { body($0) }
}
@_cdecl("nw_multicast_group_descriptor_set_specific_source") public func setSource(_ object: AnyObject?, _ endpoint: AnyObject?) {
    (object as? GroupDescription)?.settings.access { $0.source = endpoint as? EndpointObject }
}
@_cdecl("nw_multicast_group_descriptor_set_disable_unicast_traffic") public func setRefusesUnicast(_ object: AnyObject?, _ isOn: Bool) {
    (object as? GroupDescription)?.settings.access { $0.refusesUnicast = isOn }
}
@_cdecl("nw_multicast_group_descriptor_get_disable_unicast_traffic") public func refusesUnicast(_ object: AnyObject?) -> Bool {
    (object as? GroupDescription)?.settings.value.refusesUnicast ?? false
}

private func group(_ object: AnyObject?) -> ConnectionGroup? { object as? ConnectionGroup }
private func envelope(_ context: AnyObject?) -> ContentContext.Envelope? { (context as? ContentContext)?.envelope }

/// QUIRK: a multicast group needs UDP, and a multiplex group a protocol with several streams. Observed on macOS 27.0; Tests/main.m, "groups".
@_cdecl("nw_connection_group_create") public func createGroup(_ description: AnyObject?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let description = description as? GroupDescription, let parameters = parameters as? Parameters,
          parameters.stack.protocols.value.transport?.definition.kind == (description.isMulticast ? .udp : .quic) else { return nil }
    return owned(ConnectionGroup(description, parameters))
}
@_cdecl("nw_connection_group_copy_descriptor") public func groupDescription(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(group(object)?.group.duplicate()) }
@_cdecl("nw_connection_group_copy_parameters") public func groupParameters(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(group(object)?.parameters.duplicate()) }
@_cdecl("nw_connection_group_set_queue") public func setGroupQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { group(object)?.handlers.access { $0.queue = queue } }
@_cdecl("nw_connection_group_set_state_changed_handler") public func setGroupState(_ object: AnyObject?, _ block: (@convention(block) (UInt32, AnyObject?) -> Void)?) {
    group(object)?.handlers.access { $0.state = block }
}
@_cdecl("nw_connection_group_set_receive_handler")
public func setGroupReceive(_ object: AnyObject?, _ maximum: UInt32, _ dropsLonger: Bool, _ block: (@convention(block) (AnyObject?, AnyObject, Bool) -> Void)?) {
    group(object)?.handlers.access { ($0.maximum, $0.dropsLonger, $0.receive) = (Int(maximum), dropsLonger, block) }
}
@_cdecl("nw_connection_group_set_new_connection_handler") public func setGroupConnection(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) {
    group(object)?.handlers.access { $0.connection = block }
}
@_cdecl("nw_connection_group_start") public func startGroup(_ object: AnyObject?) { group(object)?.start() }
@_cdecl("nw_connection_group_cancel") public func cancelGroup(_ object: AnyObject?) { group(object)?.cancel() }
@_cdecl("nw_connection_group_send_message")
public func sendToGroup(_ object: AnyObject?, _ data: AnyObject?, _ endpoint: AnyObject?, _ context: AnyObject?, _ block: (@convention(block) (AnyObject?) -> Void)?) {
    group(object)?.send(Array(data: data), to: (endpoint as? EndpointObject)?.address, block)
}
@_cdecl("nw_connection_group_reply") public func reply(_ object: AnyObject?, _ inbound: AnyObject?, _ outbound: AnyObject?, _ data: AnyObject?) {
    if let remote = envelope(inbound)?.remote { group(object)?.send(Array(data: data), to: remote, nil) }
}
@_cdecl("nw_connection_group_copy_remote_endpoint_for_message") public func messageRemote(_ object: AnyObject?, _ context: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(envelope(context)?.remote.map { EndpointObject($0) })
}
@_cdecl("nw_connection_group_copy_local_endpoint_for_message") public func messageLocal(_ object: AnyObject?, _ context: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(envelope(context)?.local.map { EndpointObject($0) })
}
@_cdecl("nw_connection_group_copy_path_for_message") public func messagePath(_ object: AnyObject?, _ context: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(envelope(context).map { Path(local: $0.local, remote: $0.remote) })
}
@_cdecl("nw_connection_group_copy_protocol_metadata_for_message")
public func messageMetadata(_ object: AnyObject?, _ context: AnyObject?, _ definition: AnyObject?) -> Unmanaged<AnyObject>? { contextMetadata(context, definition) }
/// That would be the connection's of a multiplex group.
@_cdecl("nw_connection_group_copy_protocol_metadata") public func groupMetadata(_ object: AnyObject?, _ definition: AnyObject?) -> Unmanaged<AnyObject>? { nil }
@_cdecl("nw_connection_group_extract_connection_for_message") public func extractSender(_ object: AnyObject?, _ context: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(envelope(context)?.remote.flatMap { group(object)?.connection(to: EndpointObject($0)) })
}
@_cdecl("nw_connection_group_extract_connection") public func extractConnection(_ object: AnyObject?, _ endpoint: AnyObject?, _ options: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((endpoint as? EndpointObject).flatMap { group(object)?.connection(to: $0) })
}
@_cdecl("nw_connection_group_reinsert_extracted_connection") public func reinsertConnection(_ object: AnyObject?, _ connection: AnyObject?) -> Bool { false }
