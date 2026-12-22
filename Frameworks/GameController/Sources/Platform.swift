internal import CTKP
import Foundation
import GameControllerPrivate

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The gamepads of the platform library's input extension. The library is called on the main thread, where window systems
/// want their events handled, and calls back there.
@MainActor final class PlatformGamepads {
    static let shared = PlatformGamepads()

    private var core: UnsafePointer<TKPInterface>?
    private var timer: (any DispatchSourceTimer)?
    private var isUpdating = false
    private var connected: (UInt64, String, Bool) -> Void = { _, _, _ in }
    private var changed: (UInt64, GamepadReading) -> Void = { _, _ in }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default. Without gamepads there is nothing to do.
    func start(connected: @escaping (UInt64, String, Bool) -> Void, changed: @escaping (UInt64, GamepadReading) -> Void) {
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard core == nil, let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let found = table.pointee.extension?(kTKPInputExtension, UInt32(kTKPInputVersion)) else { return }
        self.connected = connected
        self.changed = changed
        var handler = TKPInputHandler()
        handler.size = UInt32(MemoryLayout<TKPInputHandler>.size)
        handler.gamepadConnected = { _, identifier, name, isConnected in
            let name = name.map { String(cString: $0) } ?? "Gamepad"
            MainActor.assumeIsolated { PlatformGamepads.shared.connected(identifier, name, isConnected) }
        }
        handler.gamepadChanged = { _, identifier, state in
            guard let state = state?.pointee else { return }
            let reading = GamepadReading(
                buttons: .init(rawValue: UInt32(state.buttons.rawValue)), leftStick: (state.leftX, state.leftY),
                rightStick: (state.rightX, state.rightY), triggers: (state.leftTrigger, state.rightTrigger))
            MainActor.assumeIsolated { PlatformGamepads.shared.changed(identifier, reading) }
        }
        guard found.assumingMemoryBound(to: TKPInputInterface.self).pointee.start(kept(handler)) == .success else { return }
        core = table
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: .milliseconds(8), leeway: .milliseconds(1))
        timer.setEventHandler { MainActor.assumeIsolated { PlatformGamepads.shared.update() } }
        self.timer = timer
        timer.resume()
    }

    /// Lets the platform report what is new. A handler may ask for the controllers while that goes on.
    func update() {
        guard !isUpdating, let core else { return }
        isUpdating = true
        _ = core.pointee.pumpEvents(0)
        isUpdating = false
    }
}
