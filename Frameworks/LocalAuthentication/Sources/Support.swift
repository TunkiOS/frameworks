import Foundation
import LocalAuthenticationPrivate

/// The environment every environment-facing object reads.
let sharedEnvironment = EnvironmentModel()

/// Makes an instance of a class whose public initializer the header withholds.
func make<T: NSObject>(_ type: T.Type) -> T {
    (type as NSObject.Type).init() as! T
}

extension LAEnvironment.State {
    /// Builds the state object for a snapshot.
    @nonobjc static func make(from snapshot: EnvironmentSnapshot) -> LAEnvironment.State {
        let state = LocalAuthentication.make(LAEnvironment.State.self)
        state.fill(snapshot)
        return state
    }
}

extension Failure {
    /// This failure as a Foundation error.
    var nsError: NSError { NSError(domain: domain, code: code) }
}
