import CoreMIDIPrivate
import Foundation

// Thru connections: routes held by the MIDI system that copy data from
// sources to destinations, filtering and changing it on the way.
//
// Supported: channel mapping, velocity and note ranges, the filters for
// system messages and controllers, the transforms of note number, velocity,
// pressure, program, pitch bend, and seven-bit control transforms with
// value maps. Control transforms on fourteen-bit controllers, RPNs and NRPNs
// are kept in the parameters but not applied.

/// A parsed parameter block: the fixed part, the control transforms and the value maps that follow.
struct ThruParameters {
    var base: MIDIThruConnectionParams
    var controls: [MIDIControlTransform]
    var maps: [[UInt8]]

    init?(_ data: Data) {
        let fixed = MemoryLayout<MIDIThruConnectionParams>.size
        guard data.count >= fixed else { return nil }
        base = data.withUnsafeBytes { $0.loadUnaligned(as: MIDIThruConnectionParams.self) }
        guard base.numSources <= 8, base.numDestinations <= 8 else { return nil }
        let controlSize = MemoryLayout<MIDIControlTransform>.stride
        let total = fixed + Int(base.numControlTransforms) * controlSize + Int(base.numMaps) * 128
        guard data.count >= total else { return nil }
        controls = (0..<Int(base.numControlTransforms)).map { index in
            data.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: fixed + index * controlSize, as: MIDIControlTransform.self) }
        }
        let mapStart = fixed + Int(base.numControlTransforms) * controlSize
        maps = (0..<Int(base.numMaps)).map { index in Array(data[(data.startIndex + mapStart + index * 128)..<(data.startIndex + mapStart + (index + 1) * 128)]) }
    }

    /// The source endpoints, as the pairs of reference and identifier they name.
    var sources: [MIDIThruConnectionEndpoint] { withUnsafeBytes(of: base.sources) { Array($0.bindMemory(to: MIDIThruConnectionEndpoint.self).prefix(Int(base.numSources))) } }
    var destinations: [MIDIThruConnectionEndpoint] { withUnsafeBytes(of: base.destinations) { Array($0.bindMemory(to: MIDIThruConnectionEndpoint.self).prefix(Int(base.numDestinations))) } }
}

private func channelMap(_ base: MIDIThruConnectionParams) -> [UInt8] { withUnsafeBytes(of: base.channelMap) { Array($0) } }

/// Fixes each endpoint of a parameter block so that it carries both its reference and its identifier, the one the caller left out being found from the other. Returns nil for an endpoint that does not exist.
private func resolved(_ data: Data) -> Data? {
    guard let parameters = ThruParameters(data) else { return nil }
    let hub = Hub.shared
    func fix(_ list: [MIDIThruConnectionEndpoint]) -> [MIDIThruConnectionEndpoint]? {
        var fixed: [MIDIThruConnectionEndpoint] = []
        for entry in list {
            var item = entry
            if item.endpointRef != 0, let node = hub.node(item.endpointRef), node.kind.isEndpoint {
                item.uniqueID = (node.properties["uniqueID"] as? NSNumber)?.int32Value ?? item.uniqueID
            } else if item.uniqueID != 0, let node = hub.find(uniqueID: item.uniqueID), node.kind.isEndpoint {
                item.endpointRef = node.ref
            } else if item.endpointRef != 0 {
                return nil
            }
            fixed.append(item)
        }
        return fixed
    }
    guard let sources = fix(parameters.sources), let destinations = fix(parameters.destinations) else { return nil }
    var result = data
    let sourceOffset = MemoryLayout<MIDIThruConnectionParams>.offset(of: \.sources)!
    let destinationOffset = MemoryLayout<MIDIThruConnectionParams>.offset(of: \.destinations)!
    let stride = MemoryLayout<MIDIThruConnectionEndpoint>.stride
    result.withUnsafeMutableBytes { raw in
        for (index, entry) in sources.enumerated() { raw.storeBytes(of: entry, toByteOffset: sourceOffset + index * stride, as: MIDIThruConnectionEndpoint.self) }
        for (index, entry) in destinations.enumerated() { raw.storeBytes(of: entry, toByteOffset: destinationOffset + index * stride, as: MIDIThruConnectionEndpoint.self) }
    }
    return result
}

/// Fills a parameter block with the defaults.
@c(MIDIThruConnectionParamsInitialize)
public func thruParamsInitialize(_ params: UnsafeMutablePointer<MIDIThruConnectionParams>) {
    var fresh = MIDIThruConnectionParams()
    withUnsafeMutableBytes(of: &fresh.channelMap) { for index in 0..<16 { $0[index] = UInt8(index) } }
    fresh.highNote = 127
    params.pointee = fresh
}

/// Creates a thru connection.
@c(MIDIThruConnectionCreate)
public func thruConnectionCreate(_ owner: UnsafeRawPointer?, _ data: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let data, let out else { return MIDIStatus.paramError }
    let blob = Unmanaged<CFData>.fromOpaque(data).takeUnretainedValue() as Data
    guard let fixed = resolved(blob) else { return MIDIStatus.paramError }
    let hub = Hub.shared
    let node = hub.with { () -> Node in
        let made = hub.add(.thruConnection)
        made.thruParams = fixed
        made.thruOwner = text(owner)
        return made
    }
    out.pointee = node.ref
    hub.post(.thruConnectionsChanged)
    return MIDIStatus.ok
}

/// Removes a thru connection.
@c(MIDIThruConnectionDispose)
public func thruConnectionDispose(_ connection: UInt32) -> Int32 {
    guard let node = Hub.shared.node(connection), node.kind == .thruConnection else { return MIDIStatus.paramError }
    Hub.shared.remove(connection)
    Hub.shared.post(.thruConnectionsChanged)
    return MIDIStatus.ok
}

/// Reads a connection's parameters.
@c(MIDIThruConnectionGetParams)
public func thruConnectionGetParams(_ connection: UInt32, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let node = Hub.shared.node(connection), node.kind == .thruConnection, let out else { return MIDIStatus.paramError }
    out.pointee = UnsafeRawPointer(Unmanaged.passRetained(Hub.shared.with { node.thruParams } as NSData).toOpaque())
    return MIDIStatus.ok
}

/// Replaces a connection's parameters.
@c(MIDIThruConnectionSetParams)
public func thruConnectionSetParams(_ connection: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    guard let node = Hub.shared.node(connection), node.kind == .thruConnection, let data else { return MIDIStatus.paramError }
    let blob = Unmanaged<CFData>.fromOpaque(data).takeUnretainedValue() as Data
    guard let fixed = resolved(blob) else { return MIDIStatus.paramError }
    Hub.shared.with { node.thruParams = fixed }
    Hub.shared.post(.thruConnectionsChanged)
    return MIDIStatus.ok
}

/// Finds the connections a persistent owner made, as data holding their references.
@c(MIDIThruConnectionFind)
public func thruConnectionFind(_ owner: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let name = text(owner), let out else { return MIDIStatus.paramError }
    var refs: [UInt32] = Hub.shared.all(.thruConnection).filter { $0.thruOwner == name }.map { $0.ref }
    let data = Data(bytes: &refs, count: refs.count * MemoryLayout<UInt32>.size)
    out.pointee = UnsafeRawPointer(Unmanaged.passRetained(data as NSData).toOpaque())
    return MIDIStatus.ok
}

// MARK: Applying a connection

private func clamp(_ value: Int, _ high: Int) -> Int { max(0, min(high, value)) }

/// Applies a transform to a value no larger than `high`; nil means the message is dropped.
private func apply(_ transform: MIDITransformType, _ param: Int, to value: Int, high: Int, maps: [[UInt8]]) -> Int? {
    switch transform {
    case .none, .mapControl: return value
    case .filterOut: return nil
    case .add: return clamp(value + param, high)
    case .scale: return clamp((value * param) >> 12, high)
    case .minValue: return max(value, min(param, high))
    case .maxValue: return min(value, max(param, 0))
    case .mapValue:
        guard param >= 0, param < maps.count, value < 128 else { return value }
        return Int(maps[param][value])
    @unknown default: return value
    }
}

/// What a connection does to one message; nil drops it.
func transformed(_ message: [UInt8], by parameters: ThruParameters) -> [UInt8]? {
    guard let status = message.first else { return nil }
    let base = parameters.base
    if status >= 0xF0 {
        switch status {
        case 0xF0: return base.filterOutSysEx != 0 ? nil : message
        case 0xF1: return base.filterOutMTC != 0 ? nil : message
        case 0xF6: return base.filterOutTuneRequest != 0 ? nil : message
        case 0xF8, 0xFA, 0xFB, 0xFC: return base.filterOutBeatClock != 0 ? nil : message
        default: return message
        }
    }
    let kind = status >> 4
    let mapped = channelMap(base)[Int(status & 0xF)]
    if mapped == 0xFF { return nil }
    var out = message
    out[0] = (kind << 4) | (mapped & 0xF)
    let maps = parameters.maps
    func notePasses(_ note: UInt8) -> Bool {
        if base.highNote >= base.lowNote { return note >= base.lowNote && note <= base.highNote }
        return note < base.lowNote && note > base.highNote
    }
    switch kind {
    case 0x8, 0x9, 0xA:
        guard message.count >= 3, notePasses(message[1]) else { return nil }
        guard let note = apply(base.noteNumber.transform, Int(base.noteNumber.param), to: Int(message[1]), high: 127, maps: maps) else { return nil }
        out[1] = UInt8(note)
        if kind == 0x9 && message[2] > 0 {
            if message[2] < base.lowVelocity { return nil }
            if base.highVelocity != 0 && message[2] > base.highVelocity { return nil }
        }
        let transform = kind == 0xA ? base.keyPressure : base.velocity
        if kind == 0x9 && message[2] == 0 { return out }
        guard let value = apply(transform.transform, Int(transform.param), to: Int(message[2]), high: 127, maps: maps) else { return nil }
        out[2] = UInt8(value)
        return out
    case 0xB:
        guard message.count >= 3, base.filterOutAllControls == 0 else { return nil }
        var number = Int(message[1])
        var value = Int(message[2])
        for control in parameters.controls where control.controlType.rawValue == 0 && Int(control.controlNumber) == Int(message[1]) {
            switch control.transform {
            case .mapControl: number = clamp(Int(control.param), 127)
            default:
                guard let changed = apply(control.transform, Int(control.param), to: value, high: 127, maps: maps) else { return nil }
                value = changed
            }
        }
        out[1] = UInt8(number)
        out[2] = UInt8(value)
        return out
    case 0xC:
        guard message.count >= 2, let value = apply(base.programChange.transform, Int(base.programChange.param), to: Int(message[1]), high: 127, maps: maps) else { return nil }
        out[1] = UInt8(value)
        return out
    case 0xD:
        guard message.count >= 2, let value = apply(base.channelPressure.transform, Int(base.channelPressure.param), to: Int(message[1]), high: 127, maps: maps) else { return nil }
        out[1] = UInt8(value)
        return out
    case 0xE:
        guard message.count >= 3 else { return nil }
        let bend = Int(message[1]) | Int(message[2]) << 7
        guard let value = apply(base.pitchBend.transform, Int(base.pitchBend.param), to: bend, high: 16383, maps: []) else { return nil }
        out[1] = UInt8(value & 0x7F)
        out[2] = UInt8(value >> 7)
        return out
    default:
        return message
    }
}

extension Hub {
    /// Sends messages from a source through a connection to its destinations, if the connection starts at that source.
    func applyThru(_ connection: Node, from source: UInt32, _ messages: [TimedMessage]) {
        guard let parameters = ThruParameters(with { connection.thruParams }) else { return }
        guard parameters.sources.contains(where: { $0.endpointRef == source }) else { return }
        let changed = messages.compactMap { message in transformed(message.bytes, by: parameters).map { TimedMessage(time: message.time, bytes: $0) } }
        guard !changed.isEmpty else { return }
        for destination in parameters.destinations where destination.endpointRef != 0 { send(to: destination.endpointRef, changed) }
    }
}
