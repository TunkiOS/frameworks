import CoreAudioPrivate
import Foundation

// The functions that a device calls are known by an ID. The older way to add one makes the function's address its ID; the newer one makes an ID
// of its own each time, so that a function can be there more than once, with other contexts.

/// Memory whose address is an ID that nothing else has, until it is freed.
private func makeID() -> UnsafeMutableRawPointer { .allocate(byteCount: 16, alignment: 16) }
/// The IDs that were made here, whose memory is to be freed.
private let madeIDs = MadeIDs()
private final class MadeIDs: @unchecked Sendable {
    private let lock = NSLock()
    private var all: Set<UInt> = []
    func insert(_ id: UnsafeMutableRawPointer) { lock.withLock { _ = all.insert(UInt(bitPattern: id)) } }
    func free(_ id: UnsafeMutableRawPointer) { if lock.withLock({ all.remove(UInt(bitPattern: id)) }) != nil { id.deallocate() } }
}

private func create(_ device: AudioObjectID, _ action: CycleClient.Action, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) throws {
    let engine = try Machine.shared.engine(device)
    guard let result else { throw HardwareError.illegalOperation }
    let id = makeID()
    madeIDs.insert(id)
    do { try engine.add(CycleClient(id: UInt(bitPattern: id), action)) } catch {
        madeIDs.free(id)
        throw error
    }
    result.pointee = id
}
@_cdecl("AudioDeviceCreateIOProcID")
public func createCycleFunction(_ device: AudioObjectID, _ function: AudioDeviceIOProc?, _ context: UnsafeMutableRawPointer?,
                                _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> OSStatus {
    status {
        guard let function else { throw HardwareError.illegalOperation }
        try create(device, .function(function, context), result)
    }
}
@_cdecl("AudioDeviceCreateIOProcIDWithBlock")
public func createCycleBlock(_ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ device: AudioObjectID, _ queue: DispatchQueue?, _ block: AudioDeviceIOBlock?) -> OSStatus {
    status {
        guard let block else { throw HardwareError.illegalOperation }
        try create(device, .block(block, queue), result)
    }
}
/// QUIRK: it is no error if the device doesn't know the ID, any more than it is to stop one it doesn't know. Seen with the system's library on
/// macOS 27.0; `Tests/main.m` does both.
@_cdecl("AudioDeviceDestroyIOProcID")
public func destroyCycleFunction(_ device: AudioObjectID, _ id: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let engine = try Machine.shared.engine(device)
        guard let id else { return }
        engine.remove(UInt(bitPattern: id))
        madeIDs.free(id)
    }
}
@_cdecl("AudioDeviceAddIOProc")
public func addCycleFunction(_ device: AudioDeviceID, _ function: AudioDeviceIOProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let engine = try Machine.shared.engine(device)
        guard let function else { throw HardwareError.illegalOperation }
        try engine.add(CycleClient(id: unsafeBitCast(function, to: UInt.self), .function(function, context)))
    }
}
@_cdecl("AudioDeviceRemoveIOProc")
public func removeCycleFunction(_ device: AudioDeviceID, _ function: AudioDeviceIOProc?) -> OSStatus {
    status { try Machine.shared.engine(device).remove(function.map { unsafeBitCast($0, to: UInt.self) } ?? 0) }
}

@_cdecl("AudioDeviceStart") public func startDevice(_ device: AudioObjectID, _ id: UnsafeMutableRawPointer?) -> OSStatus {
    status { try Machine.shared.engine(device).start(UInt(bitPattern: id)) }
}
@_cdecl("AudioDeviceStop") public func stopDevice(_ device: AudioObjectID, _ id: UnsafeMutableRawPointer?) -> OSStatus {
    status { try Machine.shared.engine(device).stop(UInt(bitPattern: id)) }
}

// MARK: - Time

/// The moment that a time stamp names, by its samples if it has them and else by the host's clock.
private func moment(_ time: AudioTimeStamp, _ timeline: Timeline) throws -> Moment {
    if time.mFlags.contains(.sampleTimeValid) { return timeline.moment(sample: time.mSampleTime) }
    guard time.mFlags.contains(.hostTimeValid) else { throw HardwareError.illegalOperation }
    return timeline.moment(host: time.mHostTime)
}
/// The first moment a client can start at that is no sooner than the one asked for.
private func nearestStart(_ time: UnsafeMutablePointer<AudioTimeStamp>?, _ timeline: Timeline) throws -> Moment {
    guard let time else { throw HardwareError.illegalOperation }
    return timeline.start(try moment(time.pointee, timeline), now: HostClock.now)
}

@_cdecl("AudioDeviceGetCurrentTime") public func currentDeviceTime(_ device: AudioObjectID, _ time: UnsafeMutablePointer<AudioTimeStamp>?) -> OSStatus {
    status {
        let timeline = try Machine.shared.engine(device).running()
        time?.pointee = AudioTimeStamp(timeline.moment(host: HostClock.now))
    }
}
/// Fills in what the flags of the result ask for: the samples, the host's time or the rate. All of them, if they ask for nothing.
@_cdecl("AudioDeviceTranslateTime")
public func translateDeviceTime(_ device: AudioObjectID, _ time: UnsafePointer<AudioTimeStamp>?, _ result: UnsafeMutablePointer<AudioTimeStamp>?) -> OSStatus {
    status {
        let timeline = try Machine.shared.engine(device).running()
        guard let time, let result else { throw HardwareError.illegalOperation }
        var translated = AudioTimeStamp(try moment(time.pointee, timeline))
        let wanted = result.pointee.mFlags.intersection(translated.mFlags)
        if !wanted.isEmpty { translated.mFlags = wanted }
        result.pointee = translated
    }
}
@_cdecl("AudioDeviceGetNearestStartTime")
public func nearestDeviceStart(_ device: AudioObjectID, _ time: UnsafeMutablePointer<AudioTimeStamp>?, _ flags: UInt32) -> OSStatus {
    status {
        let timeline = try Machine.shared.engine(device).running()
        let start = try nearestStart(time, timeline)
        time?.pointee = AudioTimeStamp(start)
    }
}
/// The device has to run, as nothing says before when its samples are. The client starts with the cycle that has the moment in it.
@_cdecl("AudioDeviceStartAtTime")
public func startDevice(_ device: AudioObjectID, _ id: UnsafeMutableRawPointer?, at time: UnsafeMutablePointer<AudioTimeStamp>?, _ flags: UInt32) -> OSStatus {
    status {
        let engine = try Machine.shared.engine(device), start = try nearestStart(time, engine.running())
        try engine.start(UInt(bitPattern: id), at: start)
        time?.pointee = AudioTimeStamp(start)
    }
}

// MARK: - What the devices here can't do

/// QUIRK: reading from a device without a function for its cycles is unsupported. Seen with the system's library on macOS 27.0; `Tests/main.m`
/// tries it.
@_cdecl("AudioDeviceRead") public func readDevice(_ device: AudioDeviceID, _ time: UnsafePointer<AudioTimeStamp>?, _ data: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    status {
        _ = try Machine.shared.engine(device)
        throw HardwareError.unsupportedOperation
    }
}
/// There is no more than one device of a kind to put together.
@_cdecl("AudioHardwareCreateAggregateDevice") public func createAggregateDevice(_ description: CFDictionary?, _ device: UnsafeMutablePointer<AudioObjectID>?) -> OSStatus {
    guard description != nil, let device else { return HardwareError.illegalOperation.status }
    device.pointee = 0
    return HardwareError.unsupportedOperation.status
}
/// QUIRK: it is no error if there is no such device, and neither if there is no such tap below. Seen with the system's library on macOS 27.0;
/// `Tests/main.m` tries both.
@_cdecl("AudioHardwareDestroyAggregateDevice") public func destroyAggregateDevice(_ device: AudioObjectID) -> OSStatus { noErr }
/// There is no way to hear what other processes play.
@_cdecl("AudioHardwareCreateProcessTap") public func createProcessTap(_ description: AnyObject?, _ tap: UnsafeMutablePointer<AudioObjectID>?) -> OSStatus {
    guard description != nil, let tap else { return HardwareError.illegalOperation.status }
    tap.pointee = 0
    return HardwareError.unsupportedOperation.status
}
@_cdecl("AudioHardwareDestroyProcessTap") public func destroyProcessTap(_ tap: AudioObjectID) -> OSStatus { noErr }

/// Listeners have a queue of their own, and need no run loop.
@_cdecl("AudioHardwareAddRunLoopSource") public func addHardwareSource(_ source: CFRunLoopSource?) -> OSStatus { noErr }
@_cdecl("AudioHardwareRemoveRunLoopSource") public func removeHardwareSource(_ source: CFRunLoopSource?) -> OSStatus { noErr }
/// There is nothing to unload: a device that nobody uses is closed already.
@_cdecl("AudioHardwareUnload") public func unloadHardware() -> OSStatus { noErr }

// MARK: - Plug-ins of drivers
//
// QUIRK: every one of these is unsupported, whatever it is called with. Seen with the system's library on macOS 27.0; `Tests/main.m` calls them.

private var unsupported: OSStatus { HardwareError.unsupportedOperation.status }
@_cdecl("AudioDriverPlugInOpen") public func openDriver(_ host: UnsafeMutableRawPointer?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInClose") public func closeDriver(_ device: AudioDeviceID) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInDeviceGetPropertyInfo")
public func driverPropertyInfo(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                               _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInDeviceGetProperty")
public func driverProperty(_ device: AudioDeviceID, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                           _ data: UnsafeMutableRawPointer?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInDeviceSetProperty")
public func setDriverProperty(_ device: AudioDeviceID, _ time: UnsafePointer<AudioTimeStamp>?, _ channel: UInt32, _ isInput: DarwinBoolean, _ property: UInt32,
                              _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInStreamGetPropertyInfo")
public func driverStreamPropertyInfo(_ device: AudioDeviceID, _ stream: UInt32, _ channel: UInt32, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                                     _ isSettable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInStreamGetProperty")
public func driverStreamProperty(_ device: AudioDeviceID, _ stream: UInt32, _ channel: UInt32, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?,
                                 _ data: UnsafeMutableRawPointer?) -> OSStatus { unsupported }
@_cdecl("AudioDriverPlugInStreamSetProperty")
public func setDriverStreamProperty(_ device: AudioDeviceID, _ stream: UInt32, _ time: UnsafePointer<AudioTimeStamp>?, _ channel: UInt32, _ property: UInt32,
                                    _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus { unsupported }
