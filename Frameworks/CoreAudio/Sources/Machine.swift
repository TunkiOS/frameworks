import CoreAudioPrivate
import Foundation

/// Who hears of a change: one of the kinds of functions and blocks that the headers have for it.
enum ChangeListener: @unchecked Sendable {
    case object(AudioObjectPropertyListenerProc, UnsafeMutableRawPointer?)
    case block(AudioObjectPropertyListenerBlock, DispatchQueue?)
    /// The older ones are told of one property at a time, and in their own words.
    case each((PropertyAddress) -> Void)

    func tell(_ object: UInt32, _ addresses: [PropertyAddress]) {
        let list = addresses.map { AudioObjectPropertyAddress(mSelector: $0.selector.rawValue, mScope: $0.scope.rawValue, mElement: $0.element) }
        switch self {
        case .object(let function, let context): _ = list.withUnsafeBufferPointer { function(object, UInt32(list.count), $0.baseAddress!, context) }
        case .block(let block, let queue):
            let run = { list.withUnsafeBufferPointer { block(UInt32(list.count), $0.baseAddress!) } }
            if let queue { queue.async(execute: run) } else { run() }
        case .each(let body): addresses.forEach(body)
        }
    }
}

/// The audio objects of this process, their listeners and the engines of the devices.
final class Machine: @unchecked Sendable {
    static let shared = Machine()

    private let lock = NSLock()
    private var hardware: Hardware, listeners = ListenerList<ChangeListener>()
    private let engines: [UInt32: DeviceEngine]
    /// Listeners without a queue are called here, one after the other.
    private let notifications = DispatchQueue(label: "org.tunki.CoreAudio.notifications")

    private init() {
        let formats = PlatformAudio.findFormats()
        hardware = Hardware(output: formats.output ?? SoundFormat(rate: 48000, channels: 2), input: formats.input, pid: getpid(), bundle: Bundle.main.bundleIdentifier)
        engines = hardware.devices.mapValues { DeviceEngine(device: $0.id, isInput: $0.isInput) }
    }

    /// The objects as they are now.
    var objects: Hardware { lock.withLock { hardware } }
    func state(_ device: UInt32) -> DeviceState { objects.devices[device]! }
    func engine(_ device: UInt32) throws -> DeviceEngine {
        guard let engine = engines[device] else { throw HardwareError.badDevice }
        return engine
    }

    func set(_ object: UInt32, _ address: PropertyAddress, to data: [UInt8]) throws {
        let (changes, reopened) = try lock.withLock { () -> ([PropertyChange], [UInt32]) in
            let old = hardware.devices
            let changes = try hardware.set(object, address, to: data)
            let changed = hardware.devices.values.filter { $0.format != old[$0.id]!.format || $0.frames != old[$0.id]!.frames }
            return (changes, changed.map(\.id))
        }
        for device in reopened { engines[device]!.reopen() }
        tell(changes)
    }
    func setRunning(_ device: UInt32, _ isRunning: Bool) { tell(lock.withLock { hardware.setRunning(device, isRunning) }) }

    private func tell(_ changes: [PropertyChange]) {
        guard !changes.isEmpty else { return }
        let hearing = lock.withLock { listeners.hearing(changes) }
        notifications.async { for (listener, object, addresses) in hearing { listener.tell(object, addresses) } }
    }

    func listen(_ listener: ChangeListener, key: [UInt], to object: UInt32, _ address: PropertyAddress) throws {
        try lock.withLock {
            guard hardware.kind(object) != nil else { throw HardwareError.badObject }
            try listeners.add(listener, key: key, to: object, address)
        }
    }
    func stopListening(key: [UInt], to object: UInt32, _ address: PropertyAddress) throws {
        try lock.withLock {
            guard hardware.kind(object) != nil else { throw HardwareError.badObject }
            listeners.remove(key: key, from: object, address)
        }
    }
}

/// Runs what a C function does, and gives back how it went.
func status(_ body: () throws -> Void) -> OSStatus {
    do {
        try body()
        return noErr
    } catch { return (error as? HardwareError ?? .illegalOperation).status }
}
