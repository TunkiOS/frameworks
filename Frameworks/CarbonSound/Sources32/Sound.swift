// Sound.h's Sound Manager in the 32-bit CarbonSound on Linux: sound channels,
// their commands and status, playing 'snd ' resources, and the volumes.
// What they do is Graphite's (SoundSystem, SoundChannel, SampledSound); here
// are the program's records. A channel is found by where its SndChannel is in
// the program's memory, and there is no sound hardware until a host attaches
// its device to Graphite's SoundSystem.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import Synchronization
import GraphiteCore
import GraphiteSound

private let noError: Int16 = 0
private let parameterError: Int16 = -50
private let resourceProblem: Int16 = -204
private let badChannel: Int16 = -205
private let queueFull: Int16 = -203

// CarbonCore's Memory Manager.
@_silgen_name("GetHandleSize")
private func handleSize(_ handle: UnsafeMutableRawPointer?) -> Int

/// SndChannel, packed to 2 bytes: nextChan 0, firstMod 4, callBack 8, userInfo
/// 12, wait 16, cmdInProgress 20, flags 28, qLength 30, qHead 32, qTail 34 and
/// a queue of 128 commands of 8 bytes at 36.
private enum ChannelRecord {
    static let size = 1060
    static let callBack = 8
    static let queueLength = 30
    static let standardQueueLength: Int16 = 128
}

/// A channel's callback: the channel and the callBackCmd it is called for.
private typealias CallBack = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

/// The channel records made here, for a program that gave none, which
/// SndDisposeChannel frees.
private let ownedRecords = Mutex<Set<UInt>>([])

/// The threads that are in a channel's callback, which the device calls as it
/// plays: a call that would wait for sound to play can't wait there, since
/// nothing plays until the callback returns.
private let callingThreads = Mutex<Set<ObjectIdentifier>>([])

private var isInCallBack: Bool {
    let thread = ObjectIdentifier(Thread.current)
    return callingThreads.withLock { $0.contains(thread) }
}

private func channel(_ record: UnsafeMutableRawPointer?) -> SoundChannel? {
    record.flatMap { SoundSystem.shared.channel(at: UInt(bitPattern: $0)) }
}

private func code(_ error: MacError) -> Int16 { Int16(truncatingIfNeeded: error.code) }

/// Waits while a channel has sound to play or commands to run, and is still
/// its record's channel, which it isn't once the device has gone.
private func waitUntilIdle(_ playing: SoundChannel, _ record: UnsafeMutableRawPointer) {
    guard !isInCallBack else { return }
    while playing.status.isBusy, channel(record) === playing { Thread.sleep(forTimeInterval: 0.002) }
}

/// A SndCommand (cmd 0, param1 2, param2 4) as Graphite has commands. A
/// bufferCmd's and a soundCmd's param2 is the address of a sound header. Nil
/// for a command that isn't known, which is passed over.
private func command(_ pointer: UnsafeRawPointer) throws(MacError) -> SoundCommand? {
    let word = pointer.loadUnaligned(as: UInt16.self)
    let param1 = pointer.loadUnaligned(fromByteOffset: 2, as: Int16.self)
    let param2 = pointer.loadUnaligned(fromByteOffset: 4, as: Int32.self)
    switch word & 0x7FFF {
    case 80, 81:
        guard let header = UnsafeRawPointer(bitPattern: UInt(UInt32(bitPattern: param2))) else { throw .badFormat }
        return .buffer(try SampledSound(recordAt: header))
    default:
        return SoundCommand(code: word, param1: param1, param2: param2)
    }
}

// MARK: Channels

/// SndNewChannel: a channel for the record `chan` points at, or for one made
/// here when it points at nil. notEnoughHardwareErr while no device is
/// attached; the record made here is freed then, and `chan` left nil.
@c(SndNewChannel)
public func sndNewChannel(_ chan: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ synth: Int16, _ initBits: Int,
                          _ userRoutine: UnsafeMutableRawPointer?) -> Int16 {
    guard let chan else { return badChannel }
    let given = chan.pointee
    guard let record = given ?? calloc(1, ChannelRecord.size) else { return -108 }
    let address = UInt(bitPattern: record)
    let callBack = userRoutine.map { unsafeBitCast($0, to: CallBack.self) }
    do {
        try SoundSystem.shared.newChannel(at: address, synth: synth, initBits: UInt32(truncatingIfNeeded: initBits)) { command in
            guard let callBack, case .callBack(let param1, let param2) = command,
                  let record = UnsafeMutableRawPointer(bitPattern: address) else { return }
            var words = [UInt8](repeating: 0, count: 8)
            words.withUnsafeMutableBytes { raw in
                raw.storeBytes(of: UInt16(13), as: UInt16.self)
                raw.storeBytes(of: param1, toByteOffset: 2, as: Int16.self)
                raw.storeBytes(of: param2, toByteOffset: 4, as: Int32.self)
                let thread = ObjectIdentifier(Thread.current)
                let entered = callingThreads.withLock { $0.insert(thread).inserted }
                callBack(record, raw.baseAddress)
                if entered { callingThreads.withLock { _ = $0.remove(thread) } }
            }
        }
    } catch {
        if given == nil { free(record) }
        return code(error)
    }
    if given == nil {
        record.storeBytes(of: ChannelRecord.standardQueueLength, toByteOffset: ChannelRecord.queueLength, as: Int16.self)
        ownedRecords.withLock { _ = $0.insert(address) }
    }
    record.storeBytes(of: UInt(bitPattern: userRoutine), toByteOffset: ChannelRecord.callBack, as: UInt.self)
    chan.pointee = record
    return noError
}

/// SndDisposeChannel: the channel is gone, at once with `quietNow`, and
/// otherwise when it has played what it was given. A record made here is freed.
@c(SndDisposeChannel)
public func sndDisposeChannel(_ chan: UnsafeMutableRawPointer?, _ quietNow: UInt8) -> Int16 {
    guard let chan, let playing = channel(chan) else { return badChannel }
    if quietNow == 0 { waitUntilIdle(playing, chan) }
    let address = UInt(bitPattern: chan)
    try? SoundSystem.shared.disposeChannel(at: address, quietNow: true)
    if ownedRecords.withLock({ $0.remove(address) != nil }) { free(chan) }
    return noError
}

/// SndDoCommand: a command at the end of the channel's queue. With the queue
/// full it waits for room, or with `noWait` answers queueFull.
@c(SndDoCommand)
public func sndDoCommand(_ chan: UnsafeMutableRawPointer?, _ cmd: UnsafeRawPointer?, _ noWait: UInt8) -> Int16 {
    guard let chan, let playing = channel(chan) else { return badChannel }
    guard let cmd else { return parameterError }
    do {
        guard let command = try command(cmd) else { return noError }
        while true {
            do {
                try playing.doCommand(command)
                return noError
            } catch {
                guard error == .queueFull, noWait == 0, !isInCallBack, channel(chan) === playing else { return code(error) }
                Thread.sleep(forTimeInterval: 0.001)
            }
        }
    } catch {
        return code(error)
    }
}

/// SndDoImmediate: a command run at once, ahead of the channel's queue.
@c(SndDoImmediate)
public func sndDoImmediate(_ chan: UnsafeMutableRawPointer?, _ cmd: UnsafeRawPointer?) -> Int16 {
    guard let playing = channel(chan) else { return badChannel }
    guard let cmd else { return parameterError }
    do {
        if let command = try command(cmd) { try playing.doImmediate(command) }
        return noError
    } catch {
        return code(error)
    }
}

/// SndPlay: the first sampled sound of a 'snd ' resource in a handle, put in
/// the channel's queue. It returns when the sound has played unless `async`.
/// With no channel one is made for the sound and disposed of after it.
@c(SndPlay)
public func sndPlay(_ chan: UnsafeMutableRawPointer?, _ sndHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ async: UInt8) -> Int16 {
    guard let sndHandle, let bytes = sndHandle.pointee else { return resourceProblem }
    let sound: SampledSound
    do {
        sound = try SampledSound(snd: Data(bytes: bytes, count: max(0, handleSize(sndHandle))))
    } catch {
        return code(error)
    }
    var record = chan
    if chan == nil {
        let made = sndNewChannel(&record, 0, 0, nil)
        guard made == noError else { return made }
    }
    guard let record, let playing = channel(record) else { return badChannel }
    var result = noError
    do {
        try playing.doCommand(.buffer(sound))
        if chan == nil || async == 0 { waitUntilIdle(playing, record) }
    } catch {
        result = code(error)
    }
    if chan == nil { _ = sndDisposeChannel(record, 1) }
    return result
}

/// SndChannelStatus: an SCStatus (24 bytes: scChannelBusy at 12 and
/// scChannelPaused at 14), as much of it as `theLength` has room for. The
/// times of a play from disk, the attributes and the load are 0.
@c(SndChannelStatus)
public func sndChannelStatus(_ chan: UnsafeMutableRawPointer?, _ theLength: Int16, _ theStatus: UnsafeMutableRawPointer?) -> Int16 {
    guard let playing = channel(chan) else { return badChannel }
    guard let theStatus, theLength >= 0 else { return parameterError }
    let status = playing.status
    var record = [UInt8](repeating: 0, count: 24)
    record[12] = status.isBusy ? 1 : 0
    record[14] = status.isPaused ? 1 : 0
    theStatus.copyMemory(from: record, byteCount: min(Int(theLength), record.count))
    return noError
}

/// SndManagerStatus: an SMStatus (smMaxCPULoad, smNumChannels, smCurCPULoad,
/// shorts), as much of it as `theLength` has room for: a most load of 100,
/// the channels there are, and no load.
@c(SndManagerStatus)
public func sndManagerStatus(_ theLength: Int16, _ theStatus: UnsafeMutableRawPointer?) -> Int16 {
    guard let theStatus, theLength >= 0 else { return parameterError }
    let record: [Int16] = [100, Int16(clamping: SoundSystem.shared.channelCount), 0]
    record.withUnsafeBytes { theStatus.copyMemory(from: $0.baseAddress!, byteCount: min(Int(theLength), $0.count)) }
    return noError
}

/// SndSoundManagerVersion: Graphite's Sound Manager version, as a NumVersion.
@c(SndSoundManagerVersion)
public func sndSoundManagerVersion() -> UInt32 {
    let version = SoundMixer.version
    return UInt32(version.major) << 24 | UInt32(version.minorAndBugFix) << 16 | UInt32(version.stage) << 8 | UInt32(version.nonRelease)
}

// MARK: 'snd ' resources

/// GetSoundHeaderOffset: where a 'snd ' resource's sampled sound header is,
/// from the resource's start.
@c(GetSoundHeaderOffset)
public func getSoundHeaderOffset(_ sndHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ offset: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let sndHandle, let bytes = sndHandle.pointee, let offset else { return parameterError }
    do {
        offset.pointee = try SoundResource.headerOffset(in: Data(bytes: bytes, count: max(0, handleSize(sndHandle))))
        return noError
    } catch {
        return code(error)
    }
}

// MARK: Arithmetic

/// UnsignedFixedMulDiv: `value` times `multiplier` over `divisor`, worked in
/// 64 bits, rounded to the nearest and held at the largest UnsignedFixed; that
/// largest for a divisor of 0.
@c(UnsignedFixedMulDiv)
public func unsignedFixedMulDiv(_ value: UInt32, _ multiplier: UInt32, _ divisor: UInt32) -> UInt32 {
    guard divisor != 0 else { return .max }
    let quotient = (UInt64(value) * UInt64(multiplier) + UInt64(divisor) / 2) / UInt64(divisor)
    return UInt32(clamping: quotient)
}

// MARK: The alert sound and the volumes

/// SysBeep: nothing: there is no alert sound here to play.
@c(SysBeep)
public func sysBeep(_ duration: Int16) {}

/// SndGetSysBeepState: sysBeepEnable (1) or sysBeepDisable (0).
@c(SndGetSysBeepState)
public func sndGetSysBeepState(_ sysBeepState: UnsafeMutablePointer<Int16>?) {
    sysBeepState?.pointee = SoundSystem.shared.isSystemBeepEnabled ? 1 : 0
}

/// SndSetSysBeepState: enables or disables the alert sound; paramErr for a state that is neither.
@c(SndSetSysBeepState)
public func sndSetSysBeepState(_ sysBeepState: Int16) -> Int16 {
    guard sysBeepState == 0 || sysBeepState == 1 else { return parameterError }
    SoundSystem.shared.isSystemBeepEnabled = sysBeepState == 1
    return noError
}

/// GetSysBeepVolume: the alert sound's volume, the left in the low word and the right in the high, 0x100 for full.
@c(GetSysBeepVolume)
public func getSysBeepVolume(_ level: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let level else { return parameterError }
    level.pointee = Int(Int32(bitPattern: SoundSystem.shared.systemBeepVolume))
    return noError
}

/// SetSysBeepVolume: sets it.
@c(SetSysBeepVolume)
public func setSysBeepVolume(_ level: Int) -> Int16 {
    SoundSystem.shared.systemBeepVolume = UInt32(truncatingIfNeeded: level)
    return noError
}

/// GetDefaultOutputVolume: the output's volume, as GetSysBeepVolume gives one.
@c(GetDefaultOutputVolume)
public func getDefaultOutputVolume(_ level: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let level else { return parameterError }
    level.pointee = Int(Int32(bitPattern: SoundSystem.shared.defaultOutputVolume))
    return noError
}

/// SetDefaultOutputVolume: sets it, for the device there is or the one that comes.
@c(SetDefaultOutputVolume)
public func setDefaultOutputVolume(_ level: Int) -> Int16 {
    SoundSystem.shared.defaultOutputVolume = UInt32(truncatingIfNeeded: level)
    return noError
}

// MARK: Universal procedure pointers, each of which is its procedure

/// NewSndCallBackUPP: the procedure itself.
@c(NewSndCallBackUPP)
public func newSndCallBackUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeSndCallBackUPP: nothing to free.
@c(DisposeSndCallBackUPP)
public func disposeSndCallBackUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeSndCallBackUPP: calls the procedure with a channel and a command.
@c(InvokeSndCallBackUPP)
public func invokeSndCallBackUPP(_ chan: UnsafeMutableRawPointer?, _ cmd: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: CallBack.self)(chan, cmd) }
}
#endif
