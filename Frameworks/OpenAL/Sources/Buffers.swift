import Foundation
import OpenALPrivate

// The functions of al.h about buffers, which need no context.

private let engine = Engine.shared

/// Makes buffers, with nothing in them.
@_cdecl("alGenBuffers") public func makeBuffers(_ count: Int32, _ out: UnsafeMutablePointer<UInt32>?) {
    engine.run(or: ()) { engine in
        guard out != nil || count == 0 else { throw SoundError.invalidValue }
        for (index, name) in try engine.library.make(count).enumerated() { out?[index] = name }
    }
}

/// Removes buffers, all or none. None may be in use by a source.
@_cdecl("alDeleteBuffers") public func removeBuffers(_ count: Int32, _ list: UnsafePointer<UInt32>?) {
    engine.run(or: ()) { engine in
        let contexts = engine.contexts.values
        try engine.library.remove(try names(count, list)) { name in contexts.contains { $0.scene.isUsed(name) } }
    }
}

/// Whether a name is a buffer's. 0 is, as the buffer that holds nothing.
///
/// QUIRK: asking about a name that isn't leaves the error for invalid values. Observed on macOS 27.0; pinned by
/// TestBuffers in Tests/main.m.
@_cdecl("alIsBuffer") public func isBuffer(_ name: UInt32) -> CChar {
    engine.run(or: 0) { engine in
        guard engine.library.contains(name) else { throw SoundError.invalidValue }
        return 1
    }
}

/// Gives a buffer a copy of sound. Sources that use the buffer keep what it had.
@_cdecl("alBufferData")
public func fillBuffer(_ name: UInt32, _ format: Int32, _ data: UnsafeRawPointer?, _ size: Int32, _ rate: Int32) {
    engine.run(or: ()) { engine in
        guard size > 0 else { throw SoundError.invalidValue }
        try engine.library.fill(name, format, data.map { UnsafeRawBufferPointer(start: $0, count: Int(size)) }, rate: rate)
    }
}

/// Buffers have nothing to set: this checks the name and refuses the parameter.
private func refuse(_ name: UInt32) {
    engine.run(or: ()) { engine in
        _ = try engine.library.sound(name)
        throw SoundError.invalidEnum
    }
}

private func read(_ name: UInt32, _ body: (Sound) throws -> Void) { engine.run(or: ()) { try body(try $0.library.sound(name)) } }

/// Buffers have nothing to set.
@_cdecl("alBufferf") public func setBuffer(_ name: UInt32, _ parameter: Int32, _ value: Float) { refuse(name) }
/// Buffers have nothing to set.
@_cdecl("alBuffer3f") public func setBuffer(_ name: UInt32, _ parameter: Int32, _ x: Float, _ y: Float, _ z: Float) { refuse(name) }
/// Buffers have nothing to set.
@_cdecl("alBufferfv") public func setBuffer(_ name: UInt32, _ parameter: Int32, floats: UnsafePointer<Float>?) { refuse(name) }
/// Buffers have nothing to set.
@_cdecl("alBufferi") public func setBuffer(_ name: UInt32, _ parameter: Int32, integer: Int32) { refuse(name) }
/// Buffers have nothing to set.
@_cdecl("alBuffer3i") public func setBuffer(_ name: UInt32, _ parameter: Int32, integers x: Int32, _ y: Int32, _ z: Int32) { refuse(name) }
/// Buffers have nothing to set.
@_cdecl("alBufferiv") public func setBuffer(_ name: UInt32, _ parameter: Int32, integers: UnsafePointer<Int32>?) { refuse(name) }

/// A buffer's frequency, the only thing of it that is given as a float.
@_cdecl("alGetBufferf") public func getBuffer(_ name: UInt32, _ parameter: Int32, _ out: UnsafeMutablePointer<Float>?) {
    read(name) {
        guard parameter == Name.frequency else { throw SoundError.invalidEnum }
        try store([Float(try $0.integer(parameter))], out)
    }
}

/// A buffer's frequency.
@_cdecl("alGetBufferfv") public func getBuffer(_ name: UInt32, _ parameter: Int32, floats out: UnsafeMutablePointer<Float>?) {
    getBuffer(name, parameter, out)
}

/// A buffer's frequency, bits, channels or size.
@_cdecl("alGetBufferi") public func getBuffer(_ name: UInt32, _ parameter: Int32, integer out: UnsafeMutablePointer<Int32>?) {
    read(name) { try store([try $0.integer(parameter)], out) }
}

/// A buffer's frequency, bits, channels or size.
@_cdecl("alGetBufferiv") public func getBuffer(_ name: UInt32, _ parameter: Int32, integers out: UnsafeMutablePointer<Int32>?) {
    getBuffer(name, parameter, integer: out)
}

/// Nothing of a buffer is three numbers.
@_cdecl("alGetBuffer3f")
public func getBuffer(
    _ name: UInt32, _ parameter: Int32, _ x: UnsafeMutablePointer<Float>?, _ y: UnsafeMutablePointer<Float>?,
    _ z: UnsafeMutablePointer<Float>?
) { refuse(name) }

/// Nothing of a buffer is three numbers.
@_cdecl("alGetBuffer3i")
public func getBuffer(
    _ name: UInt32, _ parameter: Int32, _ x: UnsafeMutablePointer<Int32>?, _ y: UnsafeMutablePointer<Int32>?,
    _ z: UnsafeMutablePointer<Int32>?
) { refuse(name) }
