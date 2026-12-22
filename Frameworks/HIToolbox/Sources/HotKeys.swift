// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import CoreFoundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

private let parameterError: Int32 = -50

/// RegisterEventHotKey: registers a key combination whose presses go to a
/// target. It is the application's own: no other program loses the key.
@c(RegisterEventHotKey)
public func registerEventHotKey(_ keyCode: UInt32, _ modifiers: UInt32, _ identifier: EventHotKeyID,
                                _ targetRef: OpaquePointer?, _ options: UInt32,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let targetRef, let output else { return parameterError }
    let target = Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer(targetRef)).takeUnretainedValue()
    switch HotKeys.shared.register(keyCode: keyCode, modifiers: modifiers, signature: identifier.signature,
                                   identifier: identifier.id, target: target, options: options) {
    case .success(let registration):
        output.pointee = OpaquePointer(Unmanaged.passUnretained(registration).toOpaque())
        return 0
    case .failure(let failure):
        return failure.rawValue
    }
}

/// UnregisterEventHotKey: removes a registration; one not registered is a parameter error.
@c(UnregisterEventHotKey)
public func unregisterEventHotKey(_ hotKey: OpaquePointer?) -> Int32 {
    guard let hotKey, let registration = HotKeys.shared.registration(at: UnsafeRawPointer(hotKey)),
          HotKeys.shared.unregister(registration) else { return parameterError }
    return 0
}

/// CopySymbolicHotKeys: the desktop's symbolic hot keys, none here.
@c(CopySymbolicHotKeys)
public func copySymbolicHotKeys(_ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = Unmanaged.passRetained(CFArrayCreate(nil, nil, 0, nil) as AnyObject).toOpaque()
    return 0
}

/// GetSymbolicHotKeyMode: the mode the newest request on the stack asks for.
@c(GetSymbolicHotKeyMode)
public func symbolicHotKeyMode() -> UInt32 { SymbolicHotKeyModes.shared.mode }

/// PushSymbolicHotKeyMode: asks for a mode and returns the request's token.
@c(PushSymbolicHotKeyMode)
public func pushSymbolicHotKeyMode(_ options: UInt32) -> UnsafeMutableRawPointer? {
    UnsafeMutableRawPointer(bitPattern: SymbolicHotKeyModes.shared.push(options))
}

/// PopSymbolicHotKeyMode: withdraws a request; an unknown token does nothing.
@c(PopSymbolicHotKeyMode)
public func popSymbolicHotKeyMode(_ token: UnsafeMutableRawPointer?) {
    SymbolicHotKeyModes.shared.pop(UInt(bitPattern: token))
}
#endif
