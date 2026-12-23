import AudioToolboxPrivate
import Foundation

private enum SoundError {
    static let property = AudioError("pty?"), size = AudioError("!siz"), specifier = AudioError("!spc"), sound = AudioError(-1500)
}

/// A short sound that a program has ready, and what it wants to know when it was played.
private final class SystemSound {
    struct Completion { let function: AudioServicesSystemSoundCompletionProc, context: UnsafeMutableRawPointer?, loop: CFRunLoop, mode: CFRunLoopMode }
    let samples: [[Double]], sampleRate: Double
    var completion: Completion?
    /// Whether the user can turn it off with the sounds of the interface, and whether it is played to its end after the program ends.
    var flags: [UInt32: UInt32] = [code("isui"): 1, code("ifdi"): 0]

    init(_ bytes: [UInt8]) throws {
        let file = try SoundFile(opening: MemoryStore(bytes)), sampleRate = file.format.sampleRate, channels = file.format.channels
        let converted = ConvertedFile(file, isWriting: false)
        try converted.setClient(.standard(sampleRate, channels: channels))
        var samples = silence(Int(channels), 0)
        // A system sound is no longer than half a minute.
        while samples[0].count < Int(sampleRate * 30), case .samples(let more) = try converted.read(4096, bytes: .max), more.first?.isEmpty == false {
            for channel in samples.indices { samples[channel] += more[channel] }
        }
        (self.samples, self.sampleRate) = (samples, sampleRate)
    }
}

/// The sounds that a program has ready, and those that are being played.
private final class SystemSounds: @unchecked Sendable {
    static let shared = SystemSounds()
    private let lock = NSLock()
    private var sounds: [UInt32: SystemSound] = [:], next: UInt32 = 4097, links: [Int: DeviceLink] = [:], nextLink = 0
    private let ends = DispatchQueue(label: "AudioServices")

    func add(_ sound: SystemSound) -> UInt32 {
        lock.withLock {
            defer { next += 1 }
            sounds[next] = sound
            return next
        }
    }
    func remove(_ id: UInt32) throws { try lock.withLock { guard sounds.removeValue(forKey: id) != nil else { throw SoundError.sound } } }
    func use<Result>(_ id: UInt32, _ body: (SystemSound) throws -> Result) throws -> Result {
        try lock.withLock {
            guard let sound = sounds[id] else { throw SoundError.sound }
            return try body(sound)
        }
    }

    /// Plays a sound on the device for alerts. One that there isn't has ended at once.
    func play(_ id: UInt32, _ done: (() -> Void)?) {
        let sound = lock.withLock { sounds[id] }
        let end = { [self] in
            done?()
            guard let completion = lock.withLock({ sounds[id]?.completion }) else { return }

            let function = completion.function
            CFRunLoopPerformBlock(completion.loop, completion.mode.rawValue) { function(id, completion.context) }
            CFRunLoopWakeUp(completion.loop)
        }
        guard let sound, let device = SoundDevice.usual(isInput: false, isAlert: true), let format = device.format(isInput: false) else { return ends.async(execute: end) }
        let queue = SoundQueue(channels: Int(format.channels), sampleRate: format.sampleRate), channels = sound.samples.count
        let ready = Resampler.convert(sound.samples, step: sound.sampleRate / format.sampleRate)
        // One channel is heard on every loudspeaker.
        _ = queue.add((0..<Int(format.channels)).map { $0 < channels ? ready[$0] : channels == 1 ? ready[0] : [Double](repeating: 0, count: ready[0].count) }, token: 0)
        let key = lock.withLock { () -> Int in
            nextLink += 1
            return nextLink
        }
        var hasEnded = false
        // The device can only be let go of on another thread than its own.
        let finish = { [self] in
            ends.async { [self] in
                lock.withLock { links.removeValue(forKey: key) }?.stop()
                end()
            }
        }
        let link = try? DeviceLink(device, isInput: false, format) { list, _ in
            let buffers = Buffers(list)
            buffers.write(queue.render(buffers.frames(of: format), isLive: true), format)
            guard queue.isEmpty, !hasEnded else { return }
            hasEnded = true
            finish()
        }
        guard let link else { return ends.async(execute: end) }
        lock.withLock { links[key] = link }
    }
}

@_cdecl("AudioServicesCreateSystemSoundID")
public func createSystemSound(_ url: CFURL?, _ id: UnsafeMutablePointer<SystemSoundID>?) -> OSStatus {
    status {
        guard let url = url as URL?, let id else { throw AudioError.parameter }
        guard let data = try? Data(contentsOf: url) else { throw SoundError.sound }
        id.pointee = SystemSounds.shared.add(try SystemSound(Array(data)))
    }
}
@_cdecl("AudioServicesDisposeSystemSoundID") public func disposeSystemSound(_ id: SystemSoundID) -> OSStatus { status { try SystemSounds.shared.remove(id) } }
@_cdecl("AudioServicesPlaySystemSound") public func playSystemSound(_ id: SystemSoundID) { SystemSounds.shared.play(id, nil) }
/// An alert sounds like any other sound. There is nothing here to shake or to flash.
@_cdecl("AudioServicesPlayAlertSound") public func playAlertSound(_ id: SystemSoundID) { SystemSounds.shared.play(id, nil) }
@_cdecl("AudioServicesPlaySystemSoundWithCompletion")
public func playSystemSound(_ id: SystemSoundID, _ done: (@convention(block) () -> Void)?) { SystemSounds.shared.play(id, done) }
@_cdecl("AudioServicesPlayAlertSoundWithCompletion")
public func playAlertSound(_ id: SystemSoundID, _ done: (@convention(block) () -> Void)?) { SystemSounds.shared.play(id, done) }
@_cdecl("AudioServicesAddSystemSoundCompletion")
public func addCompletion(_ id: SystemSoundID, _ loop: CFRunLoop?, _ mode: CFString?, _ function: AudioServicesSystemSoundCompletionProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        let completion = SystemSound.Completion(function: function, context: context, loop: loop ?? CFRunLoopGetMain(), mode: mode.map(CFRunLoopMode.init(rawValue:)) ?? .defaultMode)
        try SystemSounds.shared.use(id) { $0.completion = completion }
    }
}
@_cdecl("AudioServicesRemoveSystemSoundCompletion") public func removeCompletion(_ id: SystemSoundID) { try? SystemSounds.shared.use(id) { $0.completion = nil } }

private func sound(_ size: UInt32, _ specifier: UnsafeRawPointer?) throws -> UInt32 {
    guard size == 4, let specifier else { throw SoundError.specifier }
    return specifier.loadUnaligned(as: UInt32.self)
}
private func isKnown(_ property: UInt32) -> Bool { property == code("isui") || property == code("ifdi") }
@_cdecl("AudioServicesGetPropertyInfo")
public func servicesPropertyInfo(_ property: AudioServicesPropertyID, _ specifierSize: UInt32, _ specifier: UnsafeRawPointer?, _ size: UnsafeMutablePointer<UInt32>?,
                                 _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    size?.pointee = isKnown(property) ? 4 : 0
    isWritable?.pointee = DarwinBoolean(isKnown(property))
    return isKnown(property) ? noErr : SoundError.property.status
}
@_cdecl("AudioServicesGetProperty")
public func servicesProperty(_ property: AudioServicesPropertyID, _ specifierSize: UInt32, _ specifier: UnsafeRawPointer?, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let id = try sound(specifierSize, specifier)
        // QUIRK: a property that there isn't is reported like a sound that there isn't, but not when it is set. Seen in what both functions give
        // back on macOS 27.0. Pinned by testSystemSounds.
        guard let value = try SystemSounds.shared.use(id, { $0.flags[property] }) else { throw SoundError.sound }
        try PropertyValue.word(value).give(size, data, error: SoundError.size)
    }
}
@_cdecl("AudioServicesSetProperty")
public func setServicesProperty(_ property: AudioServicesPropertyID, _ specifierSize: UInt32, _ specifier: UnsafeRawPointer?, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard isKnown(property) else { throw SoundError.property }
        let id = try sound(specifierSize, specifier), value: UInt32 = try plain(bytes(data, size), or: SoundError.size)
        try SystemSounds.shared.use(id) { $0.flags[property] = value }
    }
}
