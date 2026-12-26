import Foundation
import OpenALPrivate

// The functions of al.h about the library and the current context.

private let engine = Engine.shared

/// A constant string of C's.
private func constant(_ string: StaticString) -> UnsafePointer<CChar> {
    UnsafeRawPointer(string.utf8Start).assumingMemoryBound(to: CChar.self)
}

let extensionNames: StaticString =
    "AL_EXT_OFFSET AL_EXT_LINEAR_DISTANCE AL_EXT_EXPONENT_DISTANCE AL_EXT_float32 AL_EXT_STATIC_BUFFER AL_EXT_SOURCE_NOTIFICATIONS AL_EXT_SOURCE_SPATIALIZATION"

/// Whether a list with spaces has a name, in capitals or not. The empty name is in every list, as on the system.
func has(_ list: StaticString, _ name: UnsafePointer<CChar>?) -> Bool {
    guard let name else { return false }
    let wanted = String(cString: name).uppercased()
    return wanted.isEmpty || list.description.uppercased().split(separator: " ").contains { $0 == wanted }
}

/// There is nothing to enable: every capability is an invalid value.
@_cdecl("alEnable") public func enable(_ capability: Int32) { act { _ in throw SoundError.invalidValue } }

/// There is nothing to disable: every capability is an invalid value.
@_cdecl("alDisable") public func disable(_ capability: Int32) { act { _ in throw SoundError.invalidValue } }

/// Whether a capability is on. None is.
@_cdecl("alIsEnabled") public func isEnabled(_ capability: Int32) -> CChar { 0 }

/// The first error since the last call, which this clears.
@_cdecl("alGetError") public func getError() -> Int32 {
    engine.locked { engine in
        defer { engine.error = 0 }
        return engine.error
    }
}

/// What the library calls itself, or an error's name.
@_cdecl("alGetString") public func getString(_ parameter: Int32) -> UnsafePointer<CChar>? {
    switch parameter {
    case 0xB001: return constant("TunkiOS")
    case 0xB002: return constant("1.1")
    case 0xB003: return constant("Software")
    case 0xB004: return constant(extensionNames)
    case 0: return constant("No Error")
    case 0xA001: return constant("Invalid Name")
    case 0xA002: return constant("Invalid Enum")
    case 0xA003: return constant("Invalid Value")
    case 0xA004: return constant("Invalid Operation")
    case 0xA005: return constant("Out of Memory")
    default: return engine.run(or: nil) { _ in throw SoundError.invalidEnum }
    }
}

/// Whether the library has an extension.
@_cdecl("alIsExtensionPresent") public func hasExtension(_ name: UnsafePointer<CChar>?) -> CChar { has(extensionNames, name) ? 1 : 0 }

/// The number of a constant by its name, or -1.
@_cdecl("alGetEnumValue") public func getNumber(_ name: UnsafePointer<CChar>?) -> Int32 {
    name.flatMap { Name.numbers[String(cString: $0)] } ?? -1
}

/// A function by its name, those of extensions included.
@_cdecl("alGetProcAddress") public func getFunction(_ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer? {
    name.flatMap { function(String(cString: $0)) }
}

// MARK: Numbers of the context

/// One of the context's numbers: a factor or speed, or the number of the distance model.
private func number(_ parameter: Int32) -> Double {
    engine.runInContext(or: 0) { context in
        if parameter == Name.distanceModel { return Double(context.scene.space.distanceModel.rawValue) }
        guard let value = context.scene.space.float(parameter) else { throw SoundError.invalidEnum }
        return Double(value)
    }
}

/// One of the context's numbers.
@_cdecl("alGetFloat") public func getFloat(_ parameter: Int32) -> Float { Float(number(parameter)) }

/// One of the context's numbers.
@_cdecl("alGetDouble") public func getDouble(_ parameter: Int32) -> Double { number(parameter) }

/// The distance model, which is the context's only whole number.
@_cdecl("alGetInteger") public func getInteger(_ parameter: Int32) -> Int32 {
    engine.runInContext(or: 0) { context in
        guard parameter == Name.distanceModel else { throw SoundError.invalidValue }
        return context.scene.space.distanceModel.rawValue
    }
}

/// Whether one of the context's numbers isn't zero.
@_cdecl("alGetBoolean") public func getBoolean(_ parameter: Int32) -> CChar { number(parameter) != 0 ? 1 : 0 }

/// One of the context's numbers.
@_cdecl("alGetFloatv") public func getFloats(_ parameter: Int32, _ out: UnsafeMutablePointer<Float>?) { out?.pointee = getFloat(parameter) }

/// One of the context's numbers.
@_cdecl("alGetDoublev") public func getDoubles(_ parameter: Int32, _ out: UnsafeMutablePointer<Double>?) { out?.pointee = getDouble(parameter) }

/// The distance model.
@_cdecl("alGetIntegerv") public func getIntegers(_ parameter: Int32, _ out: UnsafeMutablePointer<Int32>?) { out?.pointee = getInteger(parameter) }

/// Whether one of the context's numbers isn't zero.
@_cdecl("alGetBooleanv") public func getBooleans(_ parameter: Int32, _ out: UnsafeMutablePointer<CChar>?) { out?.pointee = getBoolean(parameter) }

/// Sets how strongly movement changes pitch.
@_cdecl("alDopplerFactor") public func setDopplerFactor(_ value: Float) {
    act { try $0.scene.space.setFloat(Name.dopplerFactor, value) }
}

/// Sets a factor on the speed of sound, from before there was `alSpeedOfSound`.
@_cdecl("alDopplerVelocity") public func setDopplerVelocity(_ value: Float) {
    act { try $0.scene.space.setFloat(Name.dopplerVelocity, value) }
}

/// Sets the speed of sound, in the units of positions a second.
@_cdecl("alSpeedOfSound") public func setSpeedOfSound(_ value: Float) {
    act { try $0.scene.space.setFloat(Name.speedOfSound, value) }
}

/// Sets how sound fades with distance.
@_cdecl("alDistanceModel") public func setDistanceModel(_ model: Int32) { act { try $0.scene.space.setDistanceModel(model) } }

// MARK: The listener

private func setListener(_ parameter: Int32, _ values: [Float]) { act { try $0.scene.space.listener.set(parameter, values) } }

/// Gives a listener's numbers, if the parameter has as many as asked for.
private func listener(_ parameter: Int32, _ count: Int? = nil) throws(SoundError) -> [Float] {
    guard let context = engine.context else { throw .invalidOperation }
    let values = try context.scene.space.listener.values(parameter)
    guard count == nil || values.count == count else { throw .invalidEnum }
    return values
}

/// Sets the listener's gain.
@_cdecl("alListenerf") public func setListener(_ parameter: Int32, _ value: Float) { setListener(parameter, [value]) }

/// Sets the listener's position or velocity.
@_cdecl("alListener3f") public func setListener(_ parameter: Int32, _ x: Float, _ y: Float, _ z: Float) { setListener(parameter, [x, y, z]) }

/// Sets any of the listener's parameters. The orientation has six numbers: where it looks, and up.
@_cdecl("alListenerfv") public func setListener(_ parameter: Int32, floats values: UnsafePointer<Float>?) {
    act { try $0.scene.space.listener.set(parameter, try load(Listener.count(parameter), values)) }
}

/// The listener has no parameter that is one whole number.
@_cdecl("alListeneri") public func setListener(_ parameter: Int32, integer value: Int32) { act { _ in throw SoundError.invalidEnum } }

/// Sets the listener's position or velocity.
@_cdecl("alListener3i") public func setListener(_ parameter: Int32, integers x: Int32, _ y: Int32, _ z: Int32) {
    setListener(parameter, [Float(x), Float(y), Float(z)])
}

/// Sets the listener's position, velocity or orientation.
@_cdecl("alListeneriv") public func setListener(_ parameter: Int32, integers values: UnsafePointer<Int32>?) {
    act {
        guard parameter != Name.gain else { throw SoundError.invalidEnum }
        try $0.scene.space.listener.set(parameter, try load(Listener.count(parameter), values).map { Float($0) })
    }
}

/// The listener's gain.
@_cdecl("alGetListenerf") public func getListener(_ parameter: Int32, _ out: UnsafeMutablePointer<Float>?) {
    act { _ in try store(try listener(parameter, 1), out) }
}

/// The listener's position or velocity.
@_cdecl("alGetListener3f")
public func getListener(
    _ parameter: Int32, _ x: UnsafeMutablePointer<Float>?, _ y: UnsafeMutablePointer<Float>?, _ z: UnsafeMutablePointer<Float>?
) {
    act { _ in for (value, out) in zip(try listener(parameter, 3), [x, y, z]) { try store([value], out) } }
}

/// Any of the listener's parameters.
@_cdecl("alGetListenerfv") public func getListener(_ parameter: Int32, floats out: UnsafeMutablePointer<Float>?) {
    act { _ in try store(try listener(parameter), out) }
}

/// The listener has no parameter that is one whole number.
@_cdecl("alGetListeneri") public func getListener(_ parameter: Int32, integer out: UnsafeMutablePointer<Int32>?) {
    act { _ in throw SoundError.invalidValue }
}

/// The listener's position or velocity in whole numbers.
@_cdecl("alGetListener3i")
public func getListener(
    _ parameter: Int32, _ x: UnsafeMutablePointer<Int32>?, _ y: UnsafeMutablePointer<Int32>?, _ z: UnsafeMutablePointer<Int32>?
) {
    act { _ in for (value, out) in zip(try listener(parameter, 3), [x, y, z]) { try store([whole(value)], out) } }
}

/// The listener's position, velocity or orientation in whole numbers.
@_cdecl("alGetListeneriv") public func getListener(_ parameter: Int32, integers out: UnsafeMutablePointer<Int32>?) {
    act { _ in
        guard parameter != Name.gain else { throw SoundError.invalidEnum }
        try store(try listener(parameter).map(whole), out)
    }
}
