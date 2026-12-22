import Foundation
import GraphiteCore
import GraphiteEvents

/// A hot key an application registered: its key, modifiers, identifier and
/// the target its presses go to.
public final class HotKeyRegistration: @unchecked Sendable {
    public let keyCode: UInt32
    public let modifiers: UInt32
    public let signature: UInt32
    public let identifier: UInt32
    public let target: EventDispatchTarget

    init(keyCode: UInt32, modifiers: UInt32, signature: UInt32, identifier: UInt32, target: EventDispatchTarget) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.signature = signature
        self.identifier = identifier
        self.target = target
    }
}

/// The application's hot keys. Registering one takes nothing from other
/// programs here: a host that sees the key pressed reports it with
/// `deliver`, which sends the hot key event to the registered target.
public final class HotKeys: @unchecked Sendable {

    /// Why a registration was refused, with the Carbon result code.
    public enum Failure: Int32, Error {
        case parameter = -50
        case exists = -9878
    }

    /// kEventHotKeyExclusive, the one option there is.
    public static let exclusiveOption: UInt32 = 1

    /// The process's hot keys.
    public static let shared = HotKeys()

    private let lock = NSLock()
    private var registrations: [HotKeyRegistration] = []

    public init() {}

    /// Registers a key and modifier combination. A combination already
    /// registered, or an unknown option, is refused.
    public func register(keyCode: UInt32, modifiers: UInt32, signature: UInt32, identifier: UInt32,
                         target: EventDispatchTarget, options: UInt32) -> Result<HotKeyRegistration, Failure> {
        guard options & ~Self.exclusiveOption == 0 else { return .failure(.parameter) }
        lock.lock()
        defer { lock.unlock() }
        guard !registrations.contains(where: { $0.keyCode == keyCode && $0.modifiers == modifiers }) else {
            return .failure(.exists)
        }
        let registration = HotKeyRegistration(keyCode: keyCode, modifiers: modifiers, signature: signature,
                                              identifier: identifier, target: target)
        registrations.append(registration)
        return .success(registration)
    }

    /// The registration at an address handed out earlier, if it is still registered.
    public func registration(at address: UnsafeRawPointer) -> HotKeyRegistration? {
        lock.lock()
        defer { lock.unlock() }
        return registrations.first { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) == address }
    }

    /// Removes a registration; false if it was not registered.
    public func unregister(_ registration: HotKeyRegistration) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let index = registrations.firstIndex(where: { $0 === registration }) else { return false }
        registrations.remove(at: index)
        return true
    }

    /// Sends a hot key pressed (kind 5) or released (kind 6) event, whose
    /// direct object is the hot key's identifier as an EventHotKeyID, to the
    /// target registered for the combination.
    @discardableResult
    public func deliver(keyCode: UInt32, modifiers: UInt32, pressed: Bool, time: Double) -> EventHandlingResult {
        lock.lock()
        let registration = registrations.first { $0.keyCode == keyCode && $0.modifiers == modifiers }
        lock.unlock()
        guard let registration else { return .notHandled }
        var event = CarbonEvent(type: EventType(eventClass: "keyb", kind: pressed ? 5 : 6), time: time)
        let identifier = withUnsafeBytes(of: registration.signature) { Array($0) }
            + withUnsafeBytes(of: registration.identifier) { Array($0) }
        event.setParameter("----", type: "hkid", bytes: identifier)
        return registration.target.send(EventReference(event))
    }
}

/// The stack of symbolic hot key modes the application asked for. The mode
/// in force is the latest request still on the stack, or 0, all enabled.
public final class SymbolicHotKeyModes: @unchecked Sendable {
    public static let shared = SymbolicHotKeyModes()

    private let lock = NSLock()
    private var requests: [(token: UInt, options: UInt32)] = []
    private var lastToken: UInt = 0x2140_2324

    public init() {}

    /// The options of the newest request, or 0.
    public var mode: UInt32 {
        lock.lock()
        defer { lock.unlock() }
        return requests.last?.options ?? 0
    }

    /// Pushes a request and returns its token, never 0.
    public func push(_ options: UInt32) -> UInt {
        lock.lock()
        defer { lock.unlock() }
        lastToken &+= 1
        if lastToken == 0 { lastToken = 1 }
        requests.append((lastToken, options))
        return lastToken
    }

    /// Removes a request wherever it is in the stack; an unknown token does nothing.
    public func pop(_ token: UInt) {
        lock.lock()
        defer { lock.unlock() }
        requests.removeAll { $0.token == token }
    }
}
