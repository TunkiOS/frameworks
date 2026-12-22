// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import HIToolboxPrivate
#if os(macOS)
import CoreGraphics
#endif

/// The input devices' state now: the window server's on macOS, through Core
/// Graphics' event source state; elsewhere what a host reported, or nothing.
enum Hardware {
    #if os(macOS)
    private static let state = CGEventSourceStateID.combinedSessionState

    static var buttons: UInt32 {
        (0..<32).reduce(UInt32(0)) { buttons, number in
            guard let button = CGMouseButton(rawValue: UInt32(number)), CGEventSource.buttonState(state, button: button) else { return buttons }
            return buttons | 1 << UInt32(number)
        }
    }

    static var modifiers: UInt32 { InputEventConversion.modifiers(flags: CGEventSource.flagsState(state).rawValue) }

    static var keyMap: [UInt8] {
        var map = [UInt8](repeating: 0, count: 16)
        for code in 0..<128 where CGEventSource.keyState(state, key: CGKeyCode(code)) {
            map[code / 8] |= 1 << (code % 8)
        }
        return map
    }

    static var mouse: (x: Double, y: Double) {
        guard let location = CGEvent(source: nil)?.location else { return (0, 0) }
        return (Double(location.x), Double(location.y))
    }

    static var keyboardType: UInt8 {
        guard let source = CGEventSource(stateID: state) else { return KeyboardInput.defaultKeyboardType }
        return UInt8(truncatingIfNeeded: source.keyboardType)
    }
    #else
    private static var input: InputState { HardwareInput.state }
    static var buttons: UInt32 { input.buttons }
    static var modifiers: UInt32 { input.modifiers }
    static var keyMap: [UInt8] { input.keyMap }
    static var mouse: (x: Double, y: Double) { (Double(input.mouse.h), Double(input.mouse.v)) }
    static var keyboardType: UInt8 { KeyboardInput.defaultKeyboardType }
    #endif
}
#endif
