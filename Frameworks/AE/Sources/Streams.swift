import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// Streams: descriptors written piece by piece.

/// What an AEStreamRef points to.
final class StreamBox {
    var stream: DescriptorStream
    init(_ stream: DescriptorStream) { self.stream = stream }
}

private func box(_ reference: UnsafeMutableRawPointer?) -> StreamBox? {
    reference.map { Unmanaged<StreamBox>.fromOpaque($0).takeUnretainedValue() }
}

private func write(_ reference: UnsafeMutableRawPointer?, _ body: (inout DescriptorStream) throws(Failure) -> Void) -> Int32 {
    guard let box = box(reference) else { return Int32(Failure.parameter.rawValue) }
    return Int32(status { () throws(Failure) in try body(&box.stream) })
}

/// Opens a stream with nothing written.
@_cdecl("AEStreamOpen")
public func streamOpen() -> UnsafeMutableRawPointer? {
    Unmanaged.passRetained(StreamBox(DescriptorStream())).toOpaque()
}

/// Opens a stream that goes on writing an event's parameters. The event is taken over: its structure holds no
/// value afterwards, and closing the stream gives the event back.
@_cdecl("AEStreamOpenEvent")
public func streamOpenEvent(_ event: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    guard let value = Desc.read(event), let stream = try? DescriptorStream(event: value) else { return nil }
    Desc.dispose(event)
    return Unmanaged.passRetained(StreamBox(stream)).toOpaque()
}

/// Opens a stream that writes the parameters of a new event.
@_cdecl("AEStreamCreateEvent")
public func streamCreateEvent(_ eventClass: UInt32, _ eventID: UInt32, _ targetType: UInt32, _ targetData: UnsafeRawPointer?, _ targetLength: Int, _ returnID: Int16, _ transactionID: Int32) -> UnsafeMutableRawPointer? {
    guard let target = Desc.bytes(targetData, targetLength) else { return nil }
    let event = Descriptor.event(
        eventClass: eventClass, eventID: eventID, target: Descriptor(type: targetType, bytes: target),
        returnID: returnID == -1 ? nextReturnID() : returnID, transactionID: transactionID, sender: getpid())
    return (try? DescriptorStream(event: event)).map { Unmanaged.passRetained(StreamBox($0)).toOpaque() }
}

/// Ends a stream and hands out what was written. The stream is gone afterwards, also when nothing was written.
@_cdecl("AEStreamClose")
public func streamClose(_ reference: UnsafeMutableRawPointer?, _ result: UnsafeMutableRawPointer?) -> Int32 {
    guard let reference else { return Int32(Failure.parameter.rawValue) }
    let box = Unmanaged<StreamBox>.fromOpaque(reference).takeRetainedValue()
    do {
        Desc.write(try box.stream.close(), to: result)
        return 0
    } catch {
        Desc.clear(result)
        return Int32(error.rawValue)
    }
}

/// Opens a descriptor of a type whose data is written in parts.
@_cdecl("AEStreamOpenDesc")
public func streamOpenDescriptor(_ reference: UnsafeMutableRawPointer?, _ type: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.openData(type: type) }
}

/// Adds bytes to the descriptor that is open.
@_cdecl("AEStreamWriteData")
public func streamWriteData(_ reference: UnsafeMutableRawPointer?, _ data: UnsafeRawPointer?, _ length: Int) -> Int32 {
    guard let bytes = Desc.bytes(data, length) else { return Int32(Failure.parameter.rawValue) }
    return write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.writeData(bytes) }
}

/// Closes the descriptor that is open for data.
@_cdecl("AEStreamCloseDesc")
public func streamCloseDescriptor(_ reference: UnsafeMutableRawPointer?) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.closeData() }
}

/// Writes a whole descriptor of a type from bytes.
@_cdecl("AEStreamWriteDesc")
public func streamWriteDescriptor(_ reference: UnsafeMutableRawPointer?, _ type: UInt32, _ data: UnsafeRawPointer?, _ length: Int) -> Int32 {
    guard let bytes = Desc.bytes(data, length) else { return Int32(Failure.parameter.rawValue) }
    return write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.write(try Flattening.descriptor(type: type, bytes: bytes)) }
}

/// Writes a copy of a descriptor.
@_cdecl("AEStreamWriteAEDesc")
public func streamWriteWholeDescriptor(_ reference: UnsafeMutableRawPointer?, _ descriptor: UnsafeRawPointer?) -> Int32 {
    guard let value = Desc.read(descriptor) else { return Int32(Failure.parameter.rawValue) }
    return write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.write(value) }
}

/// Opens a list.
@_cdecl("AEStreamOpenList")
public func streamOpenList(_ reference: UnsafeMutableRawPointer?) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.openList() }
}

/// Closes the list that is open.
@_cdecl("AEStreamCloseList")
public func streamCloseList(_ reference: UnsafeMutableRawPointer?) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.closeList() }
}

/// Opens a record of a type.
@_cdecl("AEStreamOpenRecord")
public func streamOpenRecord(_ reference: UnsafeMutableRawPointer?, _ type: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.openRecord(type: type) }
}

/// Changes the type of the record that is open.
@_cdecl("AEStreamSetRecordType")
public func streamSetRecordType(_ reference: UnsafeMutableRawPointer?, _ type: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.setRecordType(type) }
}

/// Closes the record that is open.
@_cdecl("AEStreamCloseRecord")
public func streamCloseRecord(_ reference: UnsafeMutableRawPointer?) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in try stream.closeRecord() }
}

/// Names the keyword the next value goes under.
@_cdecl("AEStreamWriteKey")
public func streamWriteKey(_ reference: UnsafeMutableRawPointer?, _ key: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in stream.writeKey(key) }
}

/// Writes a whole descriptor under a keyword.
@_cdecl("AEStreamWriteKeyDesc")
public func streamWriteKeyDescriptor(_ reference: UnsafeMutableRawPointer?, _ key: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?, _ length: Int) -> Int32 {
    guard let bytes = Desc.bytes(data, length) else { return Int32(Failure.parameter.rawValue) }
    return write(reference) { (stream: inout DescriptorStream) throws(Failure) in
        stream.writeKey(key)
        try stream.write(try Flattening.descriptor(type: type, bytes: bytes))
    }
}

/// Opens a descriptor under a keyword, whose data is written in parts.
@_cdecl("AEStreamOpenKeyDesc")
public func streamOpenKeyDescriptor(_ reference: UnsafeMutableRawPointer?, _ key: UInt32, _ type: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in
        stream.writeKey(key)
        try stream.openData(type: type)
    }
}

/// Marks a parameter of the event being written as one a receiver may leave unread.
@_cdecl("AEStreamOptionalParam")
public func streamOptionalParameter(_ reference: UnsafeMutableRawPointer?, _ key: UInt32) -> Int32 {
    write(reference) { (stream: inout DescriptorStream) throws(Failure) in stream.markOptional(key) }
}
