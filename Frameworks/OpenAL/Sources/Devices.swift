import Foundation
import OpenALPrivate

// The functions of alc.h. Devices and contexts are numbers that a program sees as pointers, so a wrong one is
// noticed and not followed.

private let engine = Engine.shared
private let invalidDevice: Int32 = 0xA001, invalidContext: Int32 = 0xA002, invalidEnum: Int32 = 0xA003
private let invalidValue: Int32 = 0xA004

private let deviceExtensions: StaticString = "ALC_ENUMERATION_EXT ALC_EXT_MAC_OSX"
/// The only device there is to name. A list of names ends with an empty one.
private let deviceNames: StaticString = "Default Output\0"

private func handle(_ pointer: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: pointer) }

private func fail(_ engine: Engine, _ error: Int32) {
    if engine.deviceError == 0 { engine.deviceError = error }
}

/// Opens the usual output device, whatever name is given.
@_cdecl("alcOpenDevice") public func openDevice(_ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer? {
    engine.locked { engine in
        let device = engine.newHandle()
        engine.devices.insert(device)
        return UnsafeMutableRawPointer(bitPattern: device)
    }
}

/// Closes a device. Its contexts fall silent.
@_cdecl("alcCloseDevice") public func closeDevice(_ device: UnsafeMutableRawPointer?) -> CChar {
    let outputs = engine.locked { engine -> [Output]? in
        guard engine.devices.remove(handle(device)) != nil else {
            fail(engine, invalidDevice)
            return nil
        }
        return engine.contexts.values.filter { $0.device == handle(device) }.compactMap { context in
            defer { context.output = nil }
            return context.output
        }
    }
    outputs?.forEach { $0.end() }
    return outputs == nil ? 0 : 1
}

/// The attributes in a list of pairs that ends with a zero.
private func attributes(_ list: UnsafePointer<Int32>?) -> [Int32] {
    var result: [Int32] = []
    guard var list else { return result }
    while list.pointee != 0 {
        result += [list[0], list[1]]
        list += 2
    }
    return result
}

/// Makes a context on a device. Of the attributes only the frequency matters; the others are kept to be read.
@_cdecl("alcCreateContext")
public func createContext(_ device: UnsafeMutableRawPointer?, _ list: UnsafePointer<Int32>?) -> UnsafeMutableRawPointer? {
    engine.locked { engine in
        guard engine.devices.contains(handle(device)) else {
            fail(engine, invalidDevice)
            return nil
        }
        let attributes = attributes(list)
        let wanted = stride(from: 0, to: attributes.count, by: 2).first { attributes[$0] == 0x1007 }.map { attributes[$0 + 1] }
        let rate = wanted.flatMap { (8000...192_000).contains($0) ? Double($0) : nil } ?? engine.rate
        let first = engine.contexts.values.map(\.scene.nextName).max() ?? 1
        let context = engine.newHandle()
        engine.contexts[context] = Context(
            scene: Scene(rate: rate, firstName: first), device: handle(device), attributes: attributes)
        return UnsafeMutableRawPointer(bitPattern: context)
    }
}

/// Has the functions of al.h work on a context, or on none.
@_cdecl("alcMakeContextCurrent") public func setCurrent(_ context: UnsafeMutableRawPointer?) -> CChar {
    engine.locked { engine in
        guard context == nil || engine.contexts[handle(context)] != nil else {
            fail(engine, invalidContext)
            return 0
        }
        engine.currentContext = context.map { UInt(bitPattern: $0) }
        return 1
    }
}

/// A context is always processed: changes are heard at once.
@_cdecl("alcProcessContext") public func processContext(_ context: UnsafeMutableRawPointer?) {}

/// A context can't be held back: changes are heard at once.
@_cdecl("alcSuspendContext") public func suspendContext(_ context: UnsafeMutableRawPointer?) {}

/// Removes a context and its sources.
@_cdecl("alcDestroyContext") public func destroyContext(_ context: UnsafeMutableRawPointer?) {
    let output = engine.locked { engine -> Output? in
        guard let old = engine.contexts.removeValue(forKey: handle(context)) else {
            fail(engine, invalidContext)
            return nil
        }
        if engine.currentContext == handle(context) { engine.currentContext = nil }
        return old.output
    }
    output?.end()
}

/// The context that the functions of al.h work on.
@_cdecl("alcGetCurrentContext") public func getCurrent() -> UnsafeMutableRawPointer? {
    engine.locked { $0.currentContext.flatMap { UnsafeMutableRawPointer(bitPattern: $0) } }
}

/// The device a context is on.
@_cdecl("alcGetContextsDevice") public func getDevice(_ context: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    engine.locked { engine in
        guard let found = engine.contexts[handle(context)] else {
            fail(engine, invalidContext)
            return nil
        }
        return UnsafeMutableRawPointer(bitPattern: found.device)
    }
}

/// The first error of these functions since the last call, which this clears.
@_cdecl("alcGetError") public func getError(_ device: UnsafeMutableRawPointer?) -> Int32 {
    engine.locked { engine in
        guard device == nil || engine.devices.contains(handle(device)) else { return invalidDevice }
        defer { engine.deviceError = 0 }
        return engine.deviceError
    }
}

/// Whether there is an extension of these functions.
@_cdecl("alcIsExtensionPresent") public func hasExtension(_ device: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> CChar {
    has(deviceExtensions, name) ? 1 : 0
}

/// A function by its name, those of extensions included.
@_cdecl("alcGetProcAddress")
public func getFunction(_ device: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer? {
    getFunction(name)
}

/// The number of a constant by its name, or -1.
@_cdecl("alcGetEnumValue") public func getNumber(_ device: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> Int32 {
    getNumber(name)
}

/// The names of devices, the extensions, or an error's name.
@_cdecl("alcGetString") public func getString(_ device: UnsafeMutableRawPointer?, _ parameter: Int32) -> UnsafePointer<CChar>? {
    let text: StaticString
    switch parameter {
    case 0x1004, 0x1005, 0x1012, 0x1013: text = deviceNames
    case 0x1006: text = deviceExtensions
    // There is nothing to record from.
    case 0x310, 0x311: text = "\0"
    case 0: text = "No Error"
    case invalidDevice: text = "ALC Invalid Device"
    case invalidContext: text = "ALC Invalid Context"
    case invalidEnum: text = "Invalid Enum"
    case invalidValue: text = "Invalid Value"
    default:
        engine.locked { fail($0, invalidEnum) }
        return nil
    }
    return UnsafeRawPointer(text.utf8Start).assumingMemoryBound(to: CChar.self)
}

/// Numbers of a device and of the current context: the version, the attributes, the frequency.
@_cdecl("alcGetIntegerv")
public func getIntegers(_ device: UnsafeMutableRawPointer?, _ parameter: Int32, _ size: Int32, _ out: UnsafeMutablePointer<Int32>?) {
    engine.locked { engine in
        guard let out, size > 0 else { return fail(engine, invalidValue) }
        let context = engine.context
        let list = context.map { $0.attributes.isEmpty ? [] : $0.attributes + [0] } ?? []
        let values: [Int32]
        switch parameter {
        case 0x1000, 0x1001: values = [1]
        case 0x1002: values = [Int32(list.count)]
        case 0x1003: values = list
        case 0x1007: values = [Int32(context?.scene.rate ?? engine.rate)]
        case 0x312: values = [0]
        case 0x1008...0x1011:
            // What the context was made with, if it was told.
            values = stride(from: 0, to: list.count - 1, by: 2).first { list[$0] == parameter }.map { [list[$0 + 1]] } ?? []
        default: return fail(engine, invalidEnum)
        }
        guard values.count <= Int(size) else { return fail(engine, invalidValue) }
        for (index, value) in values.enumerated() { out[index] = value }
    }
}

// MARK: Recording

private func refuseRecording() { engine.locked { fail($0, invalidDevice) } }

/// Recording isn't there: this opens nothing, and leaves the error for invalid values.
@_cdecl("alcCaptureOpenDevice")
public func openRecorder(_ name: UnsafePointer<CChar>?, _ rate: UInt32, _ format: Int32, _ size: Int32) -> UnsafeMutableRawPointer? {
    engine.locked { fail($0, invalidValue) }
    return nil
}

/// Recording isn't there, so no device can be closed.
@_cdecl("alcCaptureCloseDevice") public func closeRecorder(_ device: UnsafeMutableRawPointer?) -> CChar {
    refuseRecording()
    return 0
}

/// Recording isn't there.
@_cdecl("alcCaptureStart") public func startRecorder(_ device: UnsafeMutableRawPointer?) { refuseRecording() }

/// Recording isn't there.
@_cdecl("alcCaptureStop") public func stopRecorder(_ device: UnsafeMutableRawPointer?) { refuseRecording() }

/// Recording isn't there.
@_cdecl("alcCaptureSamples")
public func getRecording(_ device: UnsafeMutableRawPointer?, _ out: UnsafeMutableRawPointer?, _ count: Int32) { refuseRecording() }
