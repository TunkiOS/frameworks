import CoreMIDIPrivate
import Foundation
import CoreFoundation

// Sending and receiving, and the helpers that build packet and event lists.

private let packetHeader = 10
private let eventHeader = 12

private func packetData(_ packet: UnsafeMutablePointer<MIDIPacket>) -> UnsafeMutablePointer<UInt8> {
    UnsafeMutableRawPointer(packet).advanced(by: packetHeader).assumingMemoryBound(to: UInt8.self)
}

private func packetEnd(_ packet: UnsafeMutablePointer<MIDIPacket>) -> UnsafeMutablePointer<MIDIPacket> {
    var end = UInt(bitPattern: packetData(packet)) + UInt(packet.pointee.length)
#if arch(arm64) || arch(arm)
    end = (end + 3) & ~UInt(3)
#endif
    return UnsafeMutablePointer<MIDIPacket>(bitPattern: end)!
}

/// Prepares a packet list; returns where the first packet goes.
@c(MIDIPacketListInit)
public func packetListInit(_ list: UnsafeMutablePointer<MIDIPacketList>) -> UnsafeMutablePointer<MIDIPacket> {
    list.pointee.numPackets = 0
    return UnsafeMutableRawPointer(list).advanced(by: 4).assumingMemoryBound(to: MIDIPacket.self)
}

/// Adds a packet to a list of `listSize` bytes; returns where the next goes, or null if it does not fit.
@c(MIDIPacketListAdd)
public func packetListAdd(_ list: UnsafeMutablePointer<MIDIPacketList>, _ listSize: UInt, _ current: UnsafeMutablePointer<MIDIPacket>, _ time: UInt64, _ count: UInt, _ data: UnsafePointer<UInt8>) -> UnsafeMutablePointer<MIDIPacket>? {
    let limit = UInt(bitPattern: list) + listSize
    guard count <= 65535, UInt(bitPattern: current) + UInt(packetHeader) + count <= limit else { return nil }
    current.pointee.timeStamp = time
    current.pointee.length = UInt16(count)
    packetData(current).update(from: data, count: Int(count))
    list.pointee.numPackets += 1
    return packetEnd(current)
}

/// Prepares an event list for a protocol; returns where the first packet goes.
@c(MIDIEventListInit)
public func eventListInit(_ list: UnsafeMutablePointer<MIDIEventList>, _ protocolID: Int32) -> UnsafeMutablePointer<MIDIEventPacket> {
    list.pointee.protocol = MIDIProtocolID(rawValue: protocolID) ?? ._1_0
    list.pointee.numPackets = 0
    return UnsafeMutableRawPointer(list).advanced(by: 8).assumingMemoryBound(to: MIDIEventPacket.self)
}

/// Adds a packet of words to an event list of `listSize` bytes; returns where the next goes, or null if it does not fit.
@c(MIDIEventListAdd)
public func eventListAdd(_ list: UnsafeMutablePointer<MIDIEventList>, _ listSize: UInt, _ current: UnsafeMutablePointer<MIDIEventPacket>, _ time: UInt64, _ count: UInt, _ words: UnsafePointer<UInt32>) -> UnsafeMutablePointer<MIDIEventPacket>? {
    let limit = UInt(bitPattern: list) + listSize
    guard count <= 64, UInt(bitPattern: current) + UInt(eventHeader) + count * 4 <= limit else { return nil }
    current.pointee.timeStamp = time
    current.pointee.wordCount = UInt32(count)
    UnsafeMutableRawPointer(current).advanced(by: eventHeader).assumingMemoryBound(to: UInt32.self).update(from: words, count: Int(count))
    list.pointee.numPackets += 1
    return UnsafeMutableRawPointer(current).advanced(by: eventHeader + Int(count) * 4).assumingMemoryBound(to: MIDIEventPacket.self)
}

/// The messages in a packet list.
func messages(in list: UnsafePointer<MIDIPacketList>) -> [TimedMessage] {
    var result: [TimedMessage] = []
    var packet = UnsafeMutableRawPointer(mutating: list).advanced(by: 4).assumingMemoryBound(to: MIDIPacket.self)
    for _ in 0..<list.pointee.numPackets {
        let bytes = Array(UnsafeBufferPointer(start: packetData(packet), count: Int(packet.pointee.length)))
        for message in splitMessages(bytes) { result.append(TimedMessage(time: packet.pointee.timeStamp, bytes: message)) }
        packet = packetEnd(packet)
    }
    return result
}

/// The messages in an event list, in their MIDI 1.0 form.
func messages(in list: UnsafePointer<MIDIEventList>) -> [TimedMessage] {
    var result: [TimedMessage] = []
    var pending: [UInt8] = []
    var packet = UnsafeMutableRawPointer(mutating: list).advanced(by: 8).assumingMemoryBound(to: MIDIEventPacket.self)
    for _ in 0..<list.pointee.numPackets {
        let words = Array(UnsafeBufferPointer(start: UnsafeMutableRawPointer(packet).advanced(by: eventHeader).assumingMemoryBound(to: UInt32.self), count: Int(packet.pointee.wordCount)))
        for message in midi1Messages(fromWords: words, pending: &pending) { result.append(TimedMessage(time: packet.pointee.timeStamp, bytes: message)) }
        packet = UnsafeMutableRawPointer(packet).advanced(by: eventHeader + words.count * 4).assumingMemoryBound(to: MIDIEventPacket.self)
    }
    return result
}

// MARK: Sending

/// Sends packets to a destination. Like the system's function, it reports success whatever happens to the data.
@c(MIDISend)
public func send(_ port: UInt32, _ destination: UInt32, _ list: UnsafePointer<MIDIPacketList>?) -> Int32 {
    guard let list, let output = Hub.shared.node(port), output.kind == .outputPort else { return MIDIStatus.ok }
    Hub.shared.send(to: destination, messages(in: list))
    return MIDIStatus.ok
}

/// Sends events to a destination.
@c(MIDISendEventList)
public func sendEventList(_ port: UInt32, _ destination: UInt32, _ list: UnsafePointer<MIDIEventList>?) -> Int32 {
    guard let list, let output = Hub.shared.node(port), output.kind == .outputPort else { return MIDIStatus.ok }
    Hub.shared.send(to: destination, messages(in: list))
    return MIDIStatus.ok
}

/// Delivers packets from a virtual source.
@c(MIDIReceived)
public func received(_ source: UInt32, _ list: UnsafePointer<MIDIPacketList>?) -> Int32 {
    guard let list else { return MIDIStatus.ok }
    Hub.shared.emit(from: source, messages(in: list))
    return MIDIStatus.ok
}

/// Delivers events from a virtual source.
@c(MIDIReceivedEventList)
public func receivedEventList(_ source: UInt32, _ list: UnsafePointer<MIDIEventList>?) -> Int32 {
    guard let list else { return MIDIStatus.ok }
    Hub.shared.emit(from: source, messages(in: list))
    return MIDIStatus.ok
}

/// Sends a system exclusive message in the background and then calls the request's completion function.
@c(MIDISendSysex)
public func sendSysex(_ request: UnsafeMutablePointer<MIDISysexSendRequest>?) -> Int32 {
    guard let request, let node = Hub.shared.node(request.pointee.destination), node.kind == .destination else { return MIDIStatus.paramError }
    let bytes = Array(UnsafeBufferPointer(start: request.pointee.data, count: Int(request.pointee.bytesToSend)))
    let destination = request.pointee.destination
    let address = UInt(bitPattern: request)
    Hub.shared.deliveryQueue.async {
        Hub.shared.send(to: destination, splitMessages(bytes).map { TimedMessage(time: 0, bytes: $0) })
        let pointer = UnsafeMutablePointer<MIDISysexSendRequest>(bitPattern: address)!
        pointer.pointee.bytesToSend = 0
        pointer.pointee.complete = true
        pointer.pointee.completionProc(pointer)
    }
    return MIDIStatus.ok
}

/// Sends a seven-bit system exclusive message given as Universal MIDI Packet words, in the background.
@c(MIDISendUMPSysex)
public func sendUMPSysex(_ request: UnsafeMutablePointer<MIDISysexSendRequestUMP>?) -> Int32 {
    guard let request, let node = Hub.shared.node(request.pointee.destination), node.kind == .destination else { return MIDIStatus.paramError }
    let words = Array(UnsafeBufferPointer(start: request.pointee.words, count: Int(request.pointee.wordsToSend)))
    let destination = request.pointee.destination
    let address = UInt(bitPattern: request)
    Hub.shared.deliveryQueue.async {
        var pending: [UInt8] = []
        let found = midi1Messages(fromWords: words, pending: &pending)
        Hub.shared.send(to: destination, found.map { TimedMessage(time: 0, bytes: $0) })
        let pointer = UnsafeMutablePointer<MIDISysexSendRequestUMP>(bitPattern: address)!
        pointer.pointee.wordsToSend = 0
        pointer.pointee.complete = true
        pointer.pointee.completionProc(pointer)
    }
    return MIDIStatus.ok
}

/// Eight-bit system exclusive messages have no MIDI 1.0 form to send through a platform that carries only MIDI 1.0 bytes, so they are refused.
@c(MIDISendUMPSysex8)
public func sendUMPSysex8(_ request: UnsafeMutablePointer<MIDISysexSendRequestUMP>?) -> Int32 {
    request == nil ? MIDIStatus.paramError : MIDIStatus.notPermitted
}

/// Extracts one group's system exclusive bytes from an event packet, without the framing bytes.
@c(MIDIEventPacketSysexBytesForGroup)
public func eventPacketSysexBytes(_ packet: UnsafePointer<MIDIEventPacket>?, _ group: UInt8, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let packet, let out else { return MIDIStatus.paramError }
    let count = Int(packet.pointee.wordCount)
    let words = Array(UnsafeBufferPointer(start: UnsafeRawPointer(packet).advanced(by: eventHeader).assumingMemoryBound(to: UInt32.self), count: count))
    var bytes: [UInt8] = []
    var index = 0
    while index < words.count {
        let word = words[index]
        let size = wordCount(forType: word >> 28)
        if word >> 28 == 3, index + 1 < words.count, UInt8((word >> 24) & 0xF) == group {
            let used = Int(min((word >> 16) & 0xF, 6))
            let pieces = [UInt8(truncatingIfNeeded: word >> 8), UInt8(truncatingIfNeeded: word), UInt8(truncatingIfNeeded: words[index + 1] >> 24),
                          UInt8(truncatingIfNeeded: words[index + 1] >> 16), UInt8(truncatingIfNeeded: words[index + 1] >> 8), UInt8(truncatingIfNeeded: words[index + 1])]
            bytes.append(contentsOf: pieces[0..<used])
        }
        index += size
    }
    out.pointee = UnsafeRawPointer(Unmanaged.passRetained(Data(bytes) as NSData).toOpaque())
    return MIDIStatus.ok
}

/// Discards data waiting to be sent to a destination. Nothing is held back here, so there is nothing to discard.
@c(MIDIFlushOutput)
public func flushOutput(_ destination: UInt32) -> Int32 {
    if destination != 0 {
        guard let node = Hub.shared.node(destination), node.kind == .destination else { return MIDIStatus.paramError }
    }
    return MIDIStatus.ok
}

/// Rereads the system's endpoints.
@c(MIDIRestart)
public func restart() -> Int32 {
    Hub.shared.ensurePlatform()
    Hub.shared.refreshPlatform(announce: true)
    return MIDIStatus.ok
}
