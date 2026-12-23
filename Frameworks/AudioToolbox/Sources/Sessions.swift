#if os(iOS)
import AudioToolboxPrivate
import Foundation

/// The one session of the program. What it is set to is kept and told, but changes nothing about the devices, and nothing interrupts it.
private final class Session: @unchecked Sendable {
    struct Listener { let function: AudioSessionPropertyListener, context: UnsafeMutableRawPointer? }
    static let shared = Session()
    private let lock = NSLock()
    private var state = SessionState(), listeners: [UInt32: [Listener]] = [:]

    private static var devices: SessionState.Devices {
        let output = SoundDevice.usual(isInput: false), format = output?.format(isInput: false), rate = format?.sampleRate ?? 44100
        return .init(sampleRate: rate, outputs: format?.channels ?? 0, inputs: SoundDevice.usual(isInput: true)?.format(isInput: true)?.channels ?? 0,
                     buffer: Float(Double(output?.bufferFrames ?? 1024) / rate))
    }
    func change<Result>(_ body: (inout SessionState) throws -> Result) rethrows -> Result { try lock.withLock { try body(&state) } }
    func value(_ property: UInt32) throws -> PropertyValue {
        if property == code("rout") { return .object((Self.devices.outputs > 0 ? "Speaker" : "") as CFString) }
        if property == code("crar") {
            let devices = Self.devices
            func ports(_ name: String, _ count: UInt32) -> [[String: String]] { count > 0 ? [["RouteDetailedDescription_PortType": name]] : [] }
            return .object(["RouteDetailedDescription_Inputs": ports("MicrophoneBuiltIn", devices.inputs),
                            "RouteDetailedDescription_Outputs": ports("Speaker", devices.outputs)] as CFDictionary)
        }
        let devices = Self.devices
        return .bytes(try lock.withLock { try state.value(property, devices) })
    }
    func set(_ property: UInt32, _ bytes: [UInt8]) throws {
        let devices = Self.devices
        let told = try lock.withLock { try state.set(property, bytes, devices) ? listeners[property] ?? [] : [] }
        // A listener may ask for more, so nothing is held meanwhile.
        typealias Function = @convention(c) (UnsafeMutableRawPointer?, UInt32, UInt32, UnsafeRawPointer?) -> Void
        for listener in told { bytes.withUnsafeBytes { unsafeBitCast(listener.function, to: Function.self)(listener.context, property, UInt32(bytes.count), $0.baseAddress) } }
    }
    func add(_ property: UInt32, _ listener: Listener) { lock.withLock { listeners[property, default: []].append(listener) } }
    func remove(_ property: UInt32, _ function: AudioSessionPropertyListener? = nil, _ context: UnsafeMutableRawPointer? = nil) {
        lock.withLock {
            listeners[property]?.removeAll { function == nil || $0.context == context && unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(function!, to: Int.self) }
        }
    }
}

@_cdecl("AudioSessionInitialize")
public func initializeSession(_ loop: CFRunLoop?, _ mode: CFString?, _ interruption: AudioSessionInterruptionListener?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status { try Session.shared.change { try $0.initialize() } }
}
@_cdecl("AudioSessionSetActive") public func setActive(_ isActive: DarwinBoolean) -> OSStatus { setActive(isActive, 0) }
@_cdecl("AudioSessionSetActiveWithFlags") public func setActive(_ isActive: DarwinBoolean, _ flags: UInt32) -> OSStatus {
    Session.shared.change { $0.isActive = isActive.boolValue }
    return noErr
}
@_cdecl("AudioSessionGetPropertySize")
public func sessionPropertySize(_ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        guard let size else { throw AudioError.parameter }
        size.pointee = UInt32(try Session.shared.value(property).size)
    }
}
@_cdecl("AudioSessionGetProperty")
public func sessionProperty(_ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try Session.shared.value(property).give(size, data, error: SessionState.Failure.size) }
}
@_cdecl("AudioSessionSetProperty")
public func setSessionProperty(_ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus { status { try Session.shared.set(property, bytes(data, size)) } }
@_cdecl("AudioSessionAddPropertyListener")
public func addSessionListener(_ property: UInt32, _ function: AudioSessionPropertyListener?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        Session.shared.add(property, .init(function: function, context: context))
    }
}
@_cdecl("AudioSessionRemovePropertyListener") public func removeSessionListeners(_ property: UInt32) -> OSStatus {
    Session.shared.remove(property)
    return noErr
}
@_cdecl("AudioSessionRemovePropertyListenerWithUserData")
public func removeSessionListener(_ property: UInt32, _ function: AudioSessionPropertyListener?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        Session.shared.remove(property, function, context)
    }
}
#endif
