import CoreAudioPrivate
import Foundation

typealias Address = UnsafePointer<AudioObjectPropertyAddress>
typealias Size = UnsafeMutablePointer<UInt32>
typealias Flag = UnsafeMutablePointer<DarwinBoolean>

extension PropertyAddress {
    init(_ address: Address?) throws {
        guard let address = address?.pointee else { throw HardwareError.illegalOperation }
        self.init(FourCharacterCode(rawValue: address.mSelector), scope: FourCharacterCode(rawValue: address.mScope), element: address.mElement)
    }
}
private func bytes(_ data: UnsafeRawPointer?, _ size: UInt32) -> [UInt8] { data.map { Array(UnsafeRawBufferPointer(start: $0, count: Int(size))) } ?? [] }
/// The string object that memory has a reference to.
private func text(at reference: UnsafeRawPointer) -> String {
    reference.loadUnaligned(as: UnsafeRawPointer?.self).map { Unmanaged<CFString>.fromOpaque($0).takeUnretainedValue() as String } ?? ""
}

/// Writes the value of a property where the caller wants it.
func read(_ object: UInt32, _ address: PropertyAddress, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?, _ size: Size?, _ data: UnsafeMutableRawPointer?) throws {
    guard let size, let data else { throw HardwareError.illegalOperation }
    let room = Int(size.pointee)
    // An error leaves nothing for the caller to read.
    size.pointee = 0
    let machine = Machine.shared.objects, selector = address.selector
    var value = try machine.property(object, address, qualifier: bytes(qualifier, qualifierSize)).value
    let count = try value.fitting(room, exactly: object == Hardware.system)
    if object == Hardware.system {
        switch selector {
        case "uidd", "bidp", "tmbi", "uidb", "uidc", "uidt":
            guard qualifierSize == 8, let qualifier else { throw HardwareError.badSize }
            value = .word(machine.find(selector, text(at: qualifier)))
        case "id2p":
            guard qualifierSize == 4, let qualifier else { throw HardwareError.badSize }
            value = .word(machine.find(process: qualifier.loadUnaligned(as: Int32.self)))
        case "duid", "pibi":
            let translation = data.loadUnaligned(as: AudioValueTranslation.self)
            guard translation.mInputDataSize == 8, translation.mOutputDataSize == 4 else { throw HardwareError.badSize }
            translation.mOutputData.storeBytes(of: machine.find(selector, text(at: translation.mInputData)), as: UInt32.self)
            size.pointee = UInt32(count)
            return
        default: break
        }
    } else if ["sfm?", "sfmm", "pft?", "pftm"].contains(selector) {
        value = .format(try machine.match(object, selector, bytes(data, 40)))
    }
    if case .text(let text) = value {
        data.storeBytes(of: Unmanaged.passRetained(text as CFString).toOpaque(), as: UnsafeMutableRawPointer.self)
    } else {
        value.bytes.withUnsafeBytes { if count > 0 { data.copyMemory(from: $0.baseAddress!, byteCount: count) } }
    }
    size.pointee = UInt32(count)
}

/// How much room a property needs, and whether it can be set. Both are zero for one there isn't.
func describe(_ object: UInt32, _ address: PropertyAddress, _ size: Size?, _ isSettable: Flag?) throws {
    size?.pointee = 0
    isSettable?.pointee = false
    let property = try Machine.shared.objects.property(object, address)
    size?.pointee = UInt32(property.value.bytes.count)
    isSettable?.pointee = DarwinBoolean(property.isSettable)
}

@_cdecl("AudioObjectHasProperty")
public func objectHasProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?) -> DarwinBoolean {
    DarwinBoolean(status { try describe(object, PropertyAddress(address), nil, nil) } == noErr)
}
@_cdecl("AudioObjectIsPropertySettable")
public func objectIsPropertySettable(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status { try describe(object, PropertyAddress(address), nil, isSettable) }
}
@_cdecl("AudioObjectGetPropertyDataSize")
public func objectPropertySize(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?,
                               _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        size?.pointee = 0
        size?.pointee = UInt32(try Machine.shared.objects.property(object, PropertyAddress(address), qualifier: bytes(qualifier, qualifierSize)).value.bytes.count)
    }
}
@_cdecl("AudioObjectGetPropertyData")
public func objectProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?,
                           _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try read(object, PropertyAddress(address), qualifierSize, qualifier, size, data) }
}
@_cdecl("AudioObjectSetPropertyData")
public func setObjectProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?,
                              _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status { try Machine.shared.set(object, PropertyAddress(address), to: bytes(data, size)) }
}

/// Prints what an object is, for someone who debugs. There is nothing to print of one that doesn't exist.
@_cdecl("AudioObjectShow") public func showObject(_ object: AudioObjectID) {
    let machine = Machine.shared.objects
    guard case .word(let code)? = try? machine.property(object, PropertyAddress("clas")).value,
          case .word(let owner)? = try? machine.property(object, PropertyAddress("stdv")).value else { return }
    let name = String(decoding: (0..<4).map { UInt8(truncatingIfNeeded: code >> (24 - 8 * $0)) }, as: UTF8.self)
    print("AudioObjectID \(object): class '\(name)', owned by \(owner)")
}

// MARK: - Listeners

/// What tells the kinds of listeners apart, whose functions could have the same address.
private enum ListenerKind: UInt { case object, block, hardware, device, stream }

@_cdecl("AudioObjectAddPropertyListener")
public func addObjectListener(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ listener: AudioObjectPropertyListenerProc?,
                              _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.listen(.object(listener, context), key: objectKey(listener, context), to: object, PropertyAddress(address))
    }
}
@_cdecl("AudioObjectRemovePropertyListener")
public func removeObjectListener(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ listener: AudioObjectPropertyListenerProc?,
                                 _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.stopListening(key: objectKey(listener, context), to: object, PropertyAddress(address))
    }
}
private func objectKey(_ listener: AudioObjectPropertyListenerProc, _ context: UnsafeMutableRawPointer?) -> [UInt] {
    [ListenerKind.object.rawValue, unsafeBitCast(listener, to: UInt.self), UInt(bitPattern: context)]
}

@_cdecl("AudioObjectAddPropertyListenerBlock")
public func addObjectListenerBlock(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ queue: DispatchQueue?,
                                   _ listener: AudioObjectPropertyListenerBlock?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.listen(.block(listener, queue), key: blockKey(listener, queue), to: object, PropertyAddress(address))
    }
}
@_cdecl("AudioObjectRemovePropertyListenerBlock")
public func removeObjectListenerBlock(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>?, _ queue: DispatchQueue?,
                                      _ listener: AudioObjectPropertyListenerBlock?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.stopListening(key: blockKey(listener, queue), to: object, PropertyAddress(address))
    }
}
/// A block is known by its address, once it is off the stack.
private func blockKey(_ listener: @escaping AudioObjectPropertyListenerBlock, _ queue: DispatchQueue?) -> [UInt] {
    [ListenerKind.block.rawValue, UInt(bitPattern: ObjectIdentifier(listener as AnyObject)), queue.map { UInt(bitPattern: ObjectIdentifier($0)) } ?? 0]
}

// MARK: - The functions of the hardware, of devices and of streams, from before there were objects

private func deviceAddress(_ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32) -> PropertyAddress {
    PropertyAddress(FourCharacterCode(rawValue: property), scope: isInput.boolValue ? "inpt" : "outp", element: channel)
}
private func streamAddress(_ channel: UInt32, _ property: UInt32) -> PropertyAddress { PropertyAddress(FourCharacterCode(rawValue: property), element: channel) }
/// Makes sure that an object is a device or a stream, whichever the function is for.
private func check(_ object: UInt32, is kind: Hardware.Kind) throws {
    guard Machine.shared.objects.kind(object) == kind else { throw kind == .device ? HardwareError.badDevice : HardwareError.badStream }
}

@_cdecl("AudioHardwareGetPropertyInfo")
public func hardwarePropertyInfo(_ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status { try describe(Hardware.system, streamAddress(0, property), size, isSettable) }
}
@_cdecl("AudioHardwareGetProperty")
public func hardwareProperty(_ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try read(Hardware.system, streamAddress(0, property), 0, nil, size, data) }
}
@_cdecl("AudioHardwareSetProperty")
public func setHardwareProperty(_ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status { try Machine.shared.set(Hardware.system, streamAddress(0, property), to: bytes(data, size)) }
}
@_cdecl("AudioHardwareAddPropertyListener")
public func addHardwareListener(_ property: UInt32, _ listener: AudioHardwarePropertyListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.listen(.each { _ = listener($0.selector.rawValue, context) }, key: [ListenerKind.hardware.rawValue, unsafeBitCast(listener, to: UInt.self)],
                                  to: Hardware.system, streamAddress(0, property))
    }
}
@_cdecl("AudioHardwareRemovePropertyListener")
public func removeHardwareListener(_ property: UInt32, _ listener: AudioHardwarePropertyListenerProc?) -> OSStatus {
    status {
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.stopListening(key: [ListenerKind.hardware.rawValue, unsafeBitCast(listener, to: UInt.self)], to: Hardware.system, streamAddress(0, property))
    }
}

@_cdecl("AudioDeviceGetPropertyInfo")
public func devicePropertyInfo(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                               _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        try check(device, is: .device)
        try describe(device, deviceAddress(channel, isInput, property), size, isSettable)
    }
}
@_cdecl("AudioDeviceGetProperty")
public func deviceProperty(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                           _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        try check(device, is: .device)
        try read(device, deviceAddress(channel, isInput, property), 0, nil, size, data)
    }
}
/// The time to do it at is not kept to: it is done now.
@_cdecl("AudioDeviceSetProperty")
public func setDeviceProperty(_ device: AudioDeviceID, _ time: UnsafePointer<AudioTimeStamp>?, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32,
                              _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        try check(device, is: .device)
        try Machine.shared.set(device, deviceAddress(channel, isInput, property), to: bytes(data, size))
    }
}
@_cdecl("AudioDeviceAddPropertyListener")
public func addDeviceListener(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32, _ listener: AudioDevicePropertyListenerProc?,
                              _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        try check(device, is: .device)
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.listen(.each { _ = listener(device, channel, isInput, $0.selector.rawValue, context) },
                                  key: [ListenerKind.device.rawValue, unsafeBitCast(listener, to: UInt.self)], to: device, deviceAddress(channel, isInput, property))
    }
}
@_cdecl("AudioDeviceRemovePropertyListener")
public func removeDeviceListener(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32,
                                 _ listener: AudioDevicePropertyListenerProc?) -> OSStatus {
    status {
        try check(device, is: .device)
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.stopListening(key: [ListenerKind.device.rawValue, unsafeBitCast(listener, to: UInt.self)], to: device, deviceAddress(channel, isInput, property))
    }
}

@_cdecl("AudioStreamGetPropertyInfo")
public func streamPropertyInfo(_ stream: AudioStreamID, _ channel: UInt32, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                               _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        try check(stream, is: .stream)
        try describe(stream, streamAddress(channel, property), size, isSettable)
    }
}
@_cdecl("AudioStreamGetProperty")
public func streamProperty(_ stream: AudioStreamID, _ channel: UInt32, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        try check(stream, is: .stream)
        try read(stream, streamAddress(channel, property), 0, nil, size, data)
    }
}
/// The time to do it at is not kept to: it is done now.
@_cdecl("AudioStreamSetProperty")
public func setStreamProperty(_ stream: AudioStreamID, _ time: UnsafePointer<AudioTimeStamp>?, _ channel: UInt32, _ property: UInt32, _ size: UInt32,
                              _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        try check(stream, is: .stream)
        try Machine.shared.set(stream, streamAddress(channel, property), to: bytes(data, size))
    }
}
@_cdecl("AudioStreamAddPropertyListener")
public func addStreamListener(_ stream: AudioStreamID, _ channel: UInt32, _ property: UInt32, _ listener: AudioStreamPropertyListenerProc?,
                              _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        try check(stream, is: .stream)
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.listen(.each { _ = listener(stream, channel, $0.selector.rawValue, context) },
                                  key: [ListenerKind.stream.rawValue, unsafeBitCast(listener, to: UInt.self)], to: stream, streamAddress(channel, property))
    }
}
@_cdecl("AudioStreamRemovePropertyListener")
public func removeStreamListener(_ stream: AudioStreamID, _ channel: UInt32, _ property: UInt32, _ listener: AudioStreamPropertyListenerProc?) -> OSStatus {
    status {
        try check(stream, is: .stream)
        guard let listener else { throw HardwareError.illegalOperation }
        try Machine.shared.stopListening(key: [ListenerKind.stream.rawValue, unsafeBitCast(listener, to: UInt.self)], to: stream, streamAddress(channel, property))
    }
}
