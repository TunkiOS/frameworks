#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// A snapshot of the authentication mechanisms of a device with none configured.
public struct EnvironmentSnapshot: Sendable, Equatable {
    /// Whether a passcode is set.
    public var passcodeIsSet = false
    /// The biometry kind, as a raw biometry value; zero means none.
    public var biometryType = 0
    /// Whether any biometric identity is enrolled.
    public var biometryEnrolled = false
    /// Whether biometry is locked out.
    public var biometryLockedOut = false
    /// The companion kinds present, as raw companion values.
    public var companionTypes: [Int] = []

    /// Creates the snapshot of a device with no credentials.
    public init() {}
    /// A hash of the biometric state; nil when there is no sensor.
    public var biometryStateHash: Data? { biometryType == 0 ? nil : Data([UInt8(truncatingIfNeeded: biometryEnrolled ? 1 : 0)]) }
}

/// Holds the current environment and the observers to tell when it changes.
public final class EnvironmentModel {
    /// Creates a model holding a device with no credentials.
    public init() {}
    /// The current snapshot.
    public private(set) var snapshot = EnvironmentSnapshot()
    private var observers: [Int: (EnvironmentSnapshot) -> Void] = [:]
    private var nextToken = 0

    /// Replaces the snapshot and tells every observer the previous one, if it changed.
    public func update(_ newValue: EnvironmentSnapshot) {
        let old = snapshot
        guard old != newValue else { return }
        snapshot = newValue
        for observer in observers.values { observer(old) }
    }
    /// Registers an observer and returns the token that removes it.
    public func addObserver(_ observer: @escaping (EnvironmentSnapshot) -> Void) -> Int {
        nextToken += 1
        observers[nextToken] = observer
        return nextToken
    }
    /// Removes the observer registered under the token.
    public func removeObserver(_ token: Int) { observers[token] = nil }
}
