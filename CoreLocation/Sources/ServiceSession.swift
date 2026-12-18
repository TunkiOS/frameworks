import Foundation

// CLServiceSession and CLBackgroundActivitySession, which Core Location
// has for iOS, watchOS and tvOS only: unavailable on macOS, as in the SDK,
// so a Mac app can't call them, but present for the symbols the SDK's stub
// lists for the zippered library.

/// Declares how much location access the app needs while it exists (not available on macOS).
@_hasMissingDesignatedInitializers
@available(iOS 18.0, watchOS 11.0, tvOS 18.0, *)
@available(macOS, unavailable)
public final class CLServiceSession: Sendable {
    /// Creates a session with the given authorization requirement.
    public init(authorization: CLServiceSession.AuthorizationRequirement) {
        fatalError("CLServiceSession is unavailable on macOS")
    }

    /// Creates a session that also asks for full accuracy, using the purpose key.
    public init(authorization: CLServiceSession.AuthorizationRequirement, fullAccuracyPurposeKey: String) {
        fatalError("CLServiceSession is unavailable on macOS")
    }

    /// Ends the session.
    public final func invalidate() {}

    /// A sequence reporting why the session is not getting what it needs.
    public final var diagnostics: CLServiceSession.Diagnostics {
        fatalError("CLServiceSession is unavailable on macOS")
    }
}

@available(iOS 18.0, watchOS 11.0, tvOS 18.0, *)
@available(macOS, unavailable)
extension CLServiceSession {
    /// A snapshot of why location access is limited.
    public struct Diagnostic {
        /// Access was denied by the person.
        public var authorizationDenied: Bool { false }
        /// Location services are off for the device.
        public var authorizationDeniedGlobally: Bool { false }
        /// A restriction blocks location access.
        public var authorizationRestricted: Bool { false }
        /// The app is not in use enough.
        public var insufficientlyInUse: Bool { false }
        /// Full accuracy was refused.
        public var fullAccuracyDenied: Bool { false }
        /// Always-on access was refused.
        public var alwaysAuthorizationDenied: Bool { false }
        /// A service session is required but missing.
        public var serviceSessionRequired: Bool { false }
        /// An authorization prompt is pending.
        public var authorizationRequestInProgress: Bool { false }
    }

    /// The asynchronous sequence of diagnostics.
    @_hasMissingDesignatedInitializers
    public final class Diagnostics: AsyncSequence {
        /// Each element is a diagnostic snapshot.
        public typealias Element = CLServiceSession.Diagnostic

        /// Iterator over diagnostics; here it ends immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// The next diagnostic; nil, as none is produced.
            public mutating func next() async throws -> CLServiceSession.Diagnostics.Element? { nil }

            /// The element type the iterator yields.
            @available(iOS 18.0, tvOS 18.0, watchOS 11.0, *)
            @available(macOS, unavailable)
            public typealias Element = CLServiceSession.Diagnostics.Element
        }

        /// Returns an iterator over the diagnostics.
        public final func makeAsyncIterator() -> CLServiceSession.Diagnostics.Iterator { Iterator() }

        /// The iterator type of the sequence.
        @available(iOS 18.0, tvOS 18.0, watchOS 11.0, *)
        @available(macOS, unavailable)
        public typealias AsyncIterator = CLServiceSession.Diagnostics.Iterator
    }

    /// How much authorization a session needs.
    public enum AuthorizationRequirement {
        /// No authorization is needed.
        case none
        /// Access while the app is in use.
        case whenInUse
        /// Access at all times, including in the background.
        @available(tvOS, unavailable)
        case always

        /// Compares two requirements.
        public static func == (a: CLServiceSession.AuthorizationRequirement, b: CLServiceSession.AuthorizationRequirement) -> Bool {
            a.index == b.index
        }

        /// Feeds the requirement to the hasher.
        public func hash(into hasher: inout Hasher) {
            hasher.combine(index)
        }

        /// A hash of the requirement.
        public var hashValue: Int {
            var hasher = Hasher()
            hash(into: &hasher)
            return hasher.finalize()
        }

        private var index: Int {
            switch self {
            case .none: return 0
            case .whenInUse: return 1
            case .always: return 2
            }
        }
    }
}

@available(iOS 18.0, watchOS 11.0, tvOS 18.0, *)
@available(macOS, unavailable)
extension CLServiceSession.AuthorizationRequirement: Equatable {}
@available(iOS 18.0, watchOS 11.0, tvOS 18.0, *)
@available(macOS, unavailable)
extension CLServiceSession.AuthorizationRequirement: Hashable {}

/// Lets the app keep receiving location updates in the background (not available on macOS).
@_hasMissingDesignatedInitializers
@available(iOS 17.0, watchOS 10.0, *)
@available(tvOS, unavailable)
@available(macOS, unavailable)
public final class CLBackgroundActivitySession: Sendable {
    /// Creates a background activity session.
    public init() {
        fatalError("CLBackgroundActivitySession is unavailable on macOS")
    }

    /// Ends the session.
    public final func invalidate() {}
}
