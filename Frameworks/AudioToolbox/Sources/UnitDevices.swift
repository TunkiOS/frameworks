import AudioToolboxPrivate
import Foundation
#if os(macOS) || targetEnvironment(macCatalyst)
import CoreAudio
#endif

/// Memory for some frames in a format, with the list of buffers that says where they are.
final class SoundBuffers {
    let buffers: Buffers, format: StreamFormat, capacity: Int
    private let memory: UnsafeMutableRawPointer, step: Int
    init(_ format: StreamFormat, frames: Int) {
        step = (frames * Int(format.bytesPerFrame) + 15) & ~15
        (self.format, capacity) = (format, frames)
        memory = .allocate(byteCount: max(16, step * format.blocks), alignment: 16)
        memory.initializeMemory(as: UInt8.self, repeating: 0, count: max(16, step * format.blocks))
        buffers = .allocate(format.blocks)
        restore(frames)
    }
    deinit { buffers.free(); memory.deallocate() }
    /// Makes the list say again where the memory is, whatever a callback did to it, and that there are so many frames.
    func restore(_ frames: Int) {
        buffers.list.pointee.mNumberBuffers = UInt32(format.blocks)
        for block in 0..<format.blocks {
            buffers[block] = AudioBuffer(mNumberChannels: format.isInterleaved ? format.channels : 1, mDataByteSize: UInt32(frames * Int(format.bytesPerFrame)), mData: memory + block * step)
        }
    }
}

/// Takes the buffers of a device that plays or that recorded something, and their time.
typealias DeviceExchange = (_ buffers: UnsafeMutablePointer<AudioBufferList>, _ time: UnsafePointer<AudioTimeStamp>) -> Void

#if os(macOS) || targetEnvironment(macCatalyst)
/// A device that plays or records.
struct SoundDevice: Equatable {
    var id: AudioObjectID

    /// The device that the user chose. Nil without one.
    static func usual(isInput: Bool, isAlert: Bool = false) -> SoundDevice? {
        find(SoundDevice(id: AudioObjectID(kAudioObjectSystemObject)).value(isInput ? "dIn " : isAlert ? "sOut" : "dOut", or: AudioObjectID(0)))
    }
    static func find(_ id: UInt32) -> SoundDevice? { id == 0 ? nil : SoundDevice(id: id) }
    /// The device with a certain identifier of its own.
    static func named(_ name: CFString) -> SoundDevice? {
        let ids = (try? SoundDevice(id: AudioObjectID(kAudioObjectSystemObject)).bytes(code("dev#"), isInput: nil)) ?? []
        return stride(from: 0, to: ids.count, by: 4).lazy.compactMap { try? plain(Array(ids[$0...])) as UInt32 }.map { SoundDevice(id: $0) }.first { device in
            let own: Unmanaged<CFString>? = device.value("uid ", or: nil)
            return own.map { CFEqual($0.takeRetainedValue(), name) } ?? false
        }
    }
    private static func address(_ property: UInt32, isInput: Bool?) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: property, mScope: code(isInput == nil ? "glob" : isInput! ? "inpt" : "outp"), mElement: 0)
    }
    func value<Value: BitwiseCopyable>(_ name: String, isInput: Bool? = nil, or other: Value) -> Value {
        var address = Self.address(code(name), isInput: isInput), value = other, size = UInt32(MemoryLayout<Value>.size)
        return AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr ? value : other
    }
    /// The bytes of any property.
    func bytes(_ property: UInt32, isInput: Bool?) throws -> [UInt8] {
        var address = Self.address(property, isInput: isInput), size: UInt32 = 0
        try check(AudioObjectGetPropertyDataSize(id, &address, 0, nil, &size))
        var bytes = [UInt8](repeating: 0, count: Int(size))
        try check(AudioObjectGetPropertyData(id, &address, 0, nil, &size, &bytes))
        return Array(bytes.prefix(Int(size)))
    }
    func set(_ property: UInt32, isInput: Bool?, _ bytes: [UInt8]) throws {
        var address = Self.address(property, isInput: isInput)
        try check(AudioObjectSetPropertyData(id, &address, 0, nil, UInt32(bytes.count), bytes))
    }
    /// The format of what it plays or records. Nil if it doesn't.
    func format(isInput: Bool) -> StreamFormat? {
        let format = StreamFormat(value("sfmt", isInput: isInput, or: AudioStreamBasicDescription()))
        return format.channels > 0 && SampleLayout(format) != nil ? format : nil
    }
    var bufferFrames: UInt32 { value("fsiz", or: 512) }
}

/// The use of a device by a unit or a queue, from a start to a stop.
final class DeviceLink {
    private let device: SoundDevice
    private var function: AudioDeviceIOProcID?
    init(_ device: SoundDevice, isInput: Bool, _ format: StreamFormat, _ exchange: @escaping DeviceExchange) throws {
        self.device = device
        try check(AudioDeviceCreateIOProcIDWithBlock(&function, device.id, nil) { _, input, inputTime, output, outputTime in
            if isInput { exchange(UnsafeMutablePointer(mutating: input), inputTime) } else { exchange(output, outputTime) }
        })
        let status = AudioDeviceStart(device.id, function)
        guard status == noErr else {
            stop()
            throw AudioError(status)
        }
    }
    func stop() {
        guard let function else { return }
        self.function = nil
        AudioDeviceStop(device.id, function)
        AudioDeviceDestroyIOProcID(device.id, function)
    }
    deinit { stop() }
}
#endif
