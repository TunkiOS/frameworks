internal import CTKP
import Foundation
import IOKitPrivate

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The gamepads and the power of the platform library. It is called on the main thread, where window systems want their events
/// handled, and calls back there.
@MainActor final class Platform {
    private static let shared = Platform()

    private var core: UnsafePointer<TKPInterface>?
    private var desktop: UnsafePointer<TKPDesktopInterface>?
    private var hasStarted = false, isUpdating = false, followsSleep = false
    private var timer: (any DispatchSourceTimer)?
    private var tokens: [UInt32: UInt64] = [:]
    private var sleepChanged: (Bool) -> Void = { _ in }

    /// Does something on the main thread, at once if this is the main thread.
    private nonisolated static func onMain(_ body: @escaping @MainActor (Platform) -> Void) {
        if Thread.isMainThread { return MainActor.assumeIsolated { body(shared) } }
        DispatchQueue.main.async { body(shared) }
    }

    /// Adds what the platform has to the registry and follows it. From another thread that happens a little later.
    nonisolated static func start() { onMain { $0.start() } }

    /// Keeps the machine from sleeping in some way for the sake of an assertion, until nothing is given for it.
    nonisolated static func inhibit(_ what: PowerInhibition, reason: String, for assertion: UInt32) {
        onMain { platform in
            platform.start()
            if let token = platform.tokens.removeValue(forKey: assertion) { platform.desktop?.pointee.uninhibit?(token) }
            guard !what.isEmpty, let desktop = platform.desktop else { return }
            var wanted: TKPInhibit = [], token: UInt64 = 0
            if what.contains(.idleSleep) { wanted.insert(.idle) }
            if what.contains(.systemSleep) { wanted.insert(.sleep) }
            if what.contains(.displaySleep) { wanted.insert(.screenSaver) }
            if desktop.pointee.inhibit?(wanted, reason, &token) == .success { platform.tokens[assertion] = token }
        }
    }

    /// Tells of the machine going to sleep and waking.
    ///
    /// The platform tells one framework of the program at a time, so this is only asked for when the program wants to know.
    nonisolated static func followSleep(_ changed: @escaping (Bool) -> Void) {
        onMain { platform in
            platform.start()
            platform.sleepChanged = changed
            guard !platform.followsSleep, let desktop = platform.desktop else { return }
            var handler = TKPDesktopHandler()
            handler.size = UInt32(MemoryLayout<TKPDesktopHandler>.size)
            handler.sleepChanged = { _, isSleeping in MainActor.assumeIsolated { Platform.shared.sleepChanged(isSleeping) } }
            platform.followsSleep = desktop.pointee.start?(kept(handler)) == .success
        }
    }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default.
    private func start() {
        guard !hasStarted else { return }
        hasStarted = true
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface"),
              let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success else { return }
        core = table
        desktop = table.pointee.extension?(kTKPDesktopExtension, UInt32(kTKPDesktopVersion))?.assumingMemoryBound(to: TKPDesktopInterface.self)
        updateBattery()
        let input = table.pointee.extension?(kTKPInputExtension, UInt32(kTKPInputVersion))?.assumingMemoryBound(to: TKPInputInterface.self)
        let hasInput = input.map { $0.pointee.start(makeInputHandler()) == .success } ?? false
        update()
        // The gamepads need asking often, and the battery now and then.
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: .milliseconds(hasInput ? 8 : 1000), leeway: .milliseconds(1))
        let steps = hasInput ? 125 : 1
        var step = 0
        timer.setEventHandler {
            MainActor.assumeIsolated {
                Platform.shared.update()
                step += 1
                if step % steps == 0 { Platform.shared.updateBattery() }
            }
        }
        self.timer = timer
        timer.resume()
    }

    private func makeInputHandler() -> UnsafePointer<TKPInputHandler> {
        var handler = TKPInputHandler()
        handler.size = UInt32(MemoryLayout<TKPInputHandler>.size)
        handler.gamepadConnected = { _, identifier, _, isConnected in
            isConnected ? Gamepads.add(identifier) : Gamepads.remove(identifier)
        }
        handler.gamepadChanged = { _, identifier, state in
            guard let state = state?.pointee else { return }
            var pad = GamepadState()
            // The platform's buttons in the order the elements have theirs.
            let order: [TKPGamepadButtons] = [.south, .east, .west, .north, .leftShoulder, .rightShoulder, .leftStick, .rightStick, .start, .back,
                                              [], .dPadUp, .dPadDown, .dPadLeft, .dPadRight]
            for (index, button) in order.enumerated() where !button.isEmpty && state.buttons.contains(button) { pad.buttons |= 1 << UInt32(index) }
            pad.leftStick = (Float(state.leftX), Float(state.leftY))
            pad.rightStick = (Float(state.rightX), Float(state.rightY))
            pad.triggers = (Float(state.leftTrigger), Float(state.rightTrigger))
            Gamepads.change(identifier, to: pad)
        }
        return kept(handler)
    }

    /// Lets the platform report what is new. A handler may come back here while that goes on.
    private func update() {
        guard !isUpdating, let core else { return }
        isUpdating = true
        _ = core.pointee.pumpEvents(0)
        isUpdating = false
    }

    private func updateBattery() {
        guard let desktop, let level = desktop.pointee.batteryLevel?() else { return }
        PowerSources.update(Battery(level: level, isDischarging: desktop.pointee.onBattery?() ?? false))
    }
}
