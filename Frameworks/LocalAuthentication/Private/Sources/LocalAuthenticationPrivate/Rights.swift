#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSError
import class Foundation.NSLock
#else
import Foundation
#endif

/// What a right asks of the user.
public enum RightRequirement: Int, Sendable, Equatable {
    /// The standard requirement.
    case standard
    /// Biometry with the default fallback.
    case biometry
    /// Biometry limited to the identities enrolled now.
    case biometryCurrentSet
    /// Biometry with a passcode fallback.
    case biometryWithPasscodeFallback
    /// Biometry with the default fallback, stated explicitly.
    case biometryWithDefaultFallback
}

/// The state of a right, numbered as the interface numbers it.
public enum RightPhase: Int, Sendable {
    /// Not determined.
    case unknown = 0
    /// A request is in progress.
    case authorizing = 1
    /// Authorized.
    case authorized = 2
    /// Not authorized.
    case notAuthorized = 3
}

/// The authorization lifecycle of one right.
public final class RightModel {
    /// What the right asks of the user.
    public let requirement: RightRequirement
    /// The state of the right.
    public private(set) var phase = RightPhase.unknown
    /// A caller-chosen value.
    public var tag = 0

    /// Creates a right with a requirement.
    public init(requirement: RightRequirement = .standard) { self.requirement = requirement }

    /// Runs an authorization; with no credentials on this system it ends not authorized.
    public func authorize(reply: (NSError?) -> Void) {
        phase = .authorizing
        phase = .notAuthorized
        reply(AuthenticationFailure.passcodeNotSet.error)
    }
    /// Reports the failure authorization would meet, without changing state.
    public func checkCanAuthorize(reply: (NSError?) -> Void) {
        reply(AuthenticationFailure.passcodeNotSet.error)
    }
    /// Revokes authorization.
    public func deauthorize(reply: () -> Void) {
        phase = .notAuthorized
        reply()
    }
}

/// A right kept in the store, with the secret it guards.
public final class PersistedRightModel {
    /// The stored right.
    public let right: RightModel
    /// The identifier the right was saved under.
    public let identifier: String
    /// The guarded secret.
    public let secret: Data?

    init(right: RightModel, identifier: String, secret: Data?) {
        self.right = right
        self.identifier = identifier
        self.secret = secret
    }

    /// Reads the secret, which needs an authorized right.
    public func loadSecret(reply: (Data?, NSError?) -> Void) {
        reply(nil, right.phase == .authorized ? nil : AuthenticationFailure.authenticationFailed.error)
    }
}

/// Persistent right storage, kept in memory for the life of the process.
public final class RightStoreModel {
    private let lock = NSLock()
    private var rights: [String: PersistedRightModel] = [:]

    /// Creates an empty store.
    public init() {}

    /// The right saved under the identifier, if any.
    public func right(forIdentifier identifier: String) -> PersistedRightModel? {
        lock.lock(); defer { lock.unlock() }
        return rights[identifier]
    }
    /// Saves a copy of the right and returns it.
    public func save(_ right: RightModel, identifier: String, secret: Data? = nil) -> PersistedRightModel {
        let copy = RightModel(requirement: right.requirement)
        copy.tag = right.tag
        let saved = PersistedRightModel(right: copy, identifier: identifier, secret: secret)
        lock.lock(); defer { lock.unlock() }
        rights[identifier] = saved
        return saved
    }
    /// Removes the right saved under the identifier; reports whether one existed.
    @discardableResult
    public func remove(identifier: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return rights.removeValue(forKey: identifier) != nil
    }
    /// Removes every saved right.
    public func removeAll() {
        lock.lock(); defer { lock.unlock() }
        rights.removeAll()
    }
}
