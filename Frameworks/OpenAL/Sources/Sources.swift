import Foundation
import OpenALPrivate

// The functions of al.h about sources.

private let engine = Engine.shared

private func change(_ name: UInt32, _ body: (Source) throws -> Void) { act { try body(try $0.scene.source(name)) } }

private func isVector(_ parameter: Int32) -> Bool { [Name.position, Name.velocity, Name.direction].contains(parameter) }

/// Makes sources.
@_cdecl("alGenSources") public func makeSources(_ count: Int32, _ out: UnsafeMutablePointer<UInt32>?) {
    act {
        guard out != nil || count == 0 else { throw SoundError.invalidValue }
        for (index, name) in try $0.scene.makeSources(count).enumerated() { out?[index] = name }
    }
}

/// Removes sources, all or none.
@_cdecl("alDeleteSources") public func removeSources(_ count: Int32, _ list: UnsafePointer<UInt32>?) {
    act { try $0.scene.remove(try names(count, list)) }
}

/// Whether a name is a source's.
///
/// QUIRK: asking about a name that isn't leaves the error for invalid names. Observed on macOS 27.0; pinned by
/// TestSources in Tests/main.m.
@_cdecl("alIsSource") public func isSource(_ name: UInt32) -> CChar {
    engine.runInContext(or: 0) { context in
        _ = try context.scene.source(name)
        return 1
    }
}

// MARK: Setting

private func setInteger(_ source: Source, _ parameter: Int32, _ value: Int32) throws {
    guard parameter == Name.buffer else { return try source.setInteger(parameter, value) }
    let name = UInt32(bitPattern: value)
    guard engine.library.contains(name) else { throw SoundError.invalidValue }
    try source.setBuffer(name == 0 ? nil : (name, try engine.library.sound(name)))
}

/// Sets one number of a source.
@_cdecl("alSourcef") public func setSource(_ name: UInt32, _ parameter: Int32, _ value: Float) {
    change(name) { try $0.setFloat(parameter, value) }
}

/// Sets a source's position, velocity or direction.
@_cdecl("alSource3f") public func setSource(_ name: UInt32, _ parameter: Int32, _ x: Float, _ y: Float, _ z: Float) {
    change(name) { try $0.setVector(parameter, Vector(x, y, z)) }
}

/// Sets any parameter of a source that is one or three numbers.
@_cdecl("alSourcefv") public func setSource(_ name: UInt32, _ parameter: Int32, floats values: UnsafePointer<Float>?) {
    change(name) {
        let list = try load(isVector(parameter) ? 3 : 1, values)
        if list.count == 3 { try $0.setVector(parameter, Vector(list[0], list[1], list[2])) } else { try $0.setFloat(parameter, list[0]) }
    }
}

/// Sets a source's buffer, whether it loops, or another whole number.
@_cdecl("alSourcei") public func setSource(_ name: UInt32, _ parameter: Int32, integer value: Int32) {
    change(name) { try setInteger($0, parameter, value) }
}

/// Sets a source's position, velocity or direction.
@_cdecl("alSource3i") public func setSource(_ name: UInt32, _ parameter: Int32, integers x: Int32, _ y: Int32, _ z: Int32) {
    change(name) { try $0.setVector(parameter, Vector(Float(x), Float(y), Float(z))) }
}

/// Sets any parameter of a source that is one or three whole numbers.
@_cdecl("alSourceiv") public func setSource(_ name: UInt32, _ parameter: Int32, integers values: UnsafePointer<Int32>?) {
    change(name) {
        let list = try load(isVector(parameter) ? 3 : 1, values)
        if list.count == 3 {
            try $0.setVector(parameter, Vector(Float(list[0]), Float(list[1]), Float(list[2])))
        } else {
            try setInteger($0, parameter, list[0])
        }
    }
}

// MARK: Reading

private func numbers(_ source: Source, _ parameter: Int32) throws(SoundError) -> [Float] {
    let vector = try source.vector(parameter)
    return [vector.x, vector.y, vector.z]
}

/// One number of a source.
@_cdecl("alGetSourcef") public func getSource(_ name: UInt32, _ parameter: Int32, _ out: UnsafeMutablePointer<Float>?) {
    change(name) { try store([try $0.float(parameter)], out) }
}

/// A source's position, velocity or direction.
@_cdecl("alGetSource3f")
public func getSource(
    _ name: UInt32, _ parameter: Int32, _ x: UnsafeMutablePointer<Float>?, _ y: UnsafeMutablePointer<Float>?,
    _ z: UnsafeMutablePointer<Float>?
) {
    change(name) { for (value, out) in zip(try numbers($0, parameter), [x, y, z]) { try store([value], out) } }
}

/// Any parameter of a source that is one or three numbers.
@_cdecl("alGetSourcefv") public func getSource(_ name: UInt32, _ parameter: Int32, floats out: UnsafeMutablePointer<Float>?) {
    change(name) { try store(isVector(parameter) ? try numbers($0, parameter) : [try $0.float(parameter)], out) }
}

/// One whole number of a source: its state, its queue, its buffer.
@_cdecl("alGetSourcei") public func getSource(_ name: UInt32, _ parameter: Int32, integer out: UnsafeMutablePointer<Int32>?) {
    change(name) { try store([try $0.integer(parameter)], out) }
}

/// A source's position, velocity or direction in whole numbers.
@_cdecl("alGetSource3i")
public func getSource(
    _ name: UInt32, _ parameter: Int32, _ x: UnsafeMutablePointer<Int32>?, _ y: UnsafeMutablePointer<Int32>?,
    _ z: UnsafeMutablePointer<Int32>?
) {
    change(name) { for (value, out) in zip(try numbers($0, parameter), [x, y, z]) { try store([whole(value)], out) } }
}

/// Any parameter of a source in whole numbers.
@_cdecl("alGetSourceiv") public func getSource(_ name: UInt32, _ parameter: Int32, integers out: UnsafeMutablePointer<Int32>?) {
    change(name) { try store(isVector(parameter) ? try numbers($0, parameter).map(whole) : [try $0.integer(parameter)], out) }
}

// MARK: Playing

private func control(_ count: Int32, _ list: UnsafePointer<UInt32>?, isStart: Bool = false, _ change: (Source) -> Void) {
    guard let names = engine.run(or: nil, { _ in try names(count, list) }) else { return }
    engine.control(names, isStart: isStart, change)
}

/// Starts sources from the beginning, or after a pause goes on.
@_cdecl("alSourcePlayv") public func play(_ count: Int32, _ list: UnsafePointer<UInt32>?) {
    control(count, list, isStart: true) { $0.play() }
}

/// Stops sources.
@_cdecl("alSourceStopv") public func stop(_ count: Int32, _ list: UnsafePointer<UInt32>?) { control(count, list) { $0.stop() } }

/// Puts sources back to before they started.
@_cdecl("alSourceRewindv") public func rewind(_ count: Int32, _ list: UnsafePointer<UInt32>?) { control(count, list) { $0.rewind() } }

/// Pauses the sources that play.
@_cdecl("alSourcePausev") public func pause(_ count: Int32, _ list: UnsafePointer<UInt32>?) { control(count, list) { $0.pause() } }

/// Starts a source from the beginning, or after a pause goes on.
@_cdecl("alSourcePlay") public func play(_ name: UInt32) { engine.control([name], isStart: true) { $0.play() } }

/// Stops a source.
@_cdecl("alSourceStop") public func stop(_ name: UInt32) { engine.control([name]) { $0.stop() } }

/// Puts a source back to before it started.
@_cdecl("alSourceRewind") public func rewind(_ name: UInt32) { engine.control([name]) { $0.rewind() } }

/// Pauses a source, if it plays.
@_cdecl("alSourcePause") public func pause(_ name: UInt32) { engine.control([name]) { $0.pause() } }

/// Adds buffers to the end of a source's queue.
@_cdecl("alSourceQueueBuffers") public func enqueue(_ name: UInt32, _ count: Int32, _ list: UnsafePointer<UInt32>?) {
    change(name) { source in
        try source.enqueue(try names(count, list).map { ($0, try engine.library.sound($0)) })
    }
}

/// Takes played buffers off the start of a source's queue.
@_cdecl("alSourceUnqueueBuffers") public func dequeue(_ name: UInt32, _ count: Int32, _ out: UnsafeMutablePointer<UInt32>?) {
    change(name) {
        guard count <= 0 || out != nil else { throw SoundError.invalidValue }
        let names = try $0.dequeue(count > 0 ? Int(count) : count == 0 ? 0 : -1)
        if !names.isEmpty { try store(names, out) }
    }
}
