/// The numbers that channels of other devices are accepted on. What needs the same number shares it.
public final class Listeners: @unchecked Sendable {
    private struct Port: Hashable {
        var proto: ChannelProtocol, number: UInt16
    }
    private let radio: any ClassicRadio, uses = Guarded<[Port: Int]>([:])
    public init(radio: any ClassicRadio) { self.radio = radio }

    /// Listens on a number, or on one that the system chooses, and gives the number. It waits.
    public func add(_ proto: ChannelProtocol, _ number: UInt16) -> (Result, UInt16) {
        let isShared = uses { uses in
            guard number != 0, let count = uses[Port(proto: proto, number: number)] else { return false }
            uses[Port(proto: proto, number: number)] = count + 1
            return true
        }
        if isShared { return (.success, number) }
        let (result, given): (Result, UInt16) = waiting { done in radio.listen(proto, number) { done(($0, $1)) } }
        if result == .success { uses { $0[Port(proto: proto, number: given), default: 0] += 1 } }
        return (result, given)
    }

    public func remove(_ proto: ChannelProtocol, _ number: UInt16) {
        let isLast = uses { uses in
            let port = Port(proto: proto, number: number)
            guard let count = uses[port] else { return false }
            uses[port] = count > 1 ? count - 1 : nil
            return count == 1
        }
        if isLast { radio.stopListening(proto, number) }
    }
}

/// A service of this computer that other devices can find.
public struct Publication: Sendable {
    /// The record as it was announced: with other numbers than were asked for, if those were in use.
    public let record: ServiceRecord
    let identifier: UInt64
    let ports: [(ChannelProtocol, UInt16)]
}

/// The services of this computer.
public final class Publisher: @unchecked Sendable {
    private struct Port: Hashable {
        var proto: ChannelProtocol, number: UInt16
    }
    private let radio: any ClassicRadio, listeners: Listeners, taken = Guarded<Set<Port>>([])
    public init(radio: any ClassicRadio, listeners: Listeners) { (self.radio, self.listeners) = (radio, listeners) }

    /// Listens for a record's channels, and announces it. A number that is in use, here or elsewhere, is replaced. It waits.
    public func publish(_ record: ServiceRecord) -> (Result, Publication?) {
        guard radio.controller() != nil else { return (.noDevice, nil) }
        guard record.encoded() != nil else { return (.badArgument, nil) }
        var record = record, ports: [(ChannelProtocol, UInt16)] = []
        func fail(_ result: Result) -> (Result, Publication?) {
            for port in ports { release(port) }
            return (result, nil)
        }
        for proto in [ChannelProtocol.rfcomm, .l2cap] {
            guard let wanted = record.parameter(ofProtocol: proto.uuid) else { continue }
            guard let number = UInt16(exactly: wanted) else { return fail(.badArgument) }
            let isTaken = taken { !$0.insert(Port(proto: proto, number: number)).inserted } && number != 0
            var (result, given) = isTaken ? (Result.error, 0) : listeners.add(proto, number)
            if result != .success, !isTaken { taken { _ = $0.remove(Port(proto: proto, number: number)) } }
            if result == .error { (result, given) = listeners.add(proto, 0) }
            // Where channels can't be listened for, something else may do it.
            if result == .unsupported { continue }
            guard result == .success else { return fail(result) }
            if given != number {
                taken { taken in
                    if number == 0 { taken.remove(Port(proto: proto, number: 0)) }
                    taken.insert(Port(proto: proto, number: given))
                }
                record = record.replacingParameter(ofProtocol: proto.uuid, with: given)
            }
            ports.append((proto, given))
        }
        guard let bytes = record.encoded() else { return fail(.badArgument) }
        let (result, identifier): (Result, UInt64) = waiting { done in radio.publish(bytes) { done(($0, $1)) } }
        guard result == .success else { return fail(result) }
        return (.success, Publication(record: record, identifier: identifier, ports: ports))
    }

    private func release(_ port: (ChannelProtocol, UInt16)) {
        taken { _ = $0.remove(Port(proto: port.0, number: port.1)) }
        listeners.remove(port.0, port.1)
    }

    public func remove(_ publication: Publication) -> Result {
        for port in publication.ports { release(port) }
        return radio.unpublish(publication.identifier)
    }
}
