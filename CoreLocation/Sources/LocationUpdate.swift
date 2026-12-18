import Foundation

// CLLocationUpdate: a live stream of location updates as an async
// sequence, over CLLocationUpdater.

/// One element of the live location stream: a location, or the reason there is none.
@available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *)
public struct CLLocationUpdate: Sendable {
    private let update: Update

    /// Core Location's update, which it doesn't change once delivered.
    private struct Update: @unchecked Sendable {
        let object: __CLUpdate?
    }

    init(_ update: __CLUpdate?) {
        self.update = Update(object: update)
    }

    /// The reported location, if the system had one.
    public var location: CLLocation? { update.object?.location }

    /// Whether the device was reported as not moving (older spelling).
    @available(*, deprecated, renamed: "stationary")
    public var isStationary: Bool { update.object?.isStationary ?? false }

    /// Whether the device was reported as not moving.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var stationary: Bool { update.object?.stationary ?? false }

    /// Set when the person has denied location access to the app.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var authorizationDenied: Bool { update.object?.authorizationDenied ?? false }

    /// Set when location services are switched off for the whole device.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var authorizationDeniedGlobally: Bool { update.object?.authorizationDeniedGlobally ?? false }

    /// Set when a restriction such as parental controls blocks location access.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var authorizationRestricted: Bool { update.object?.authorizationRestricted ?? false }

    /// Set when the app is not in use enough to receive updates.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var insufficientlyInUse: Bool { update.object?.insufficientlyInUse ?? false }

    /// Set when no location could be determined; true for an empty update.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var locationUnavailable: Bool { update.object?.locationUnavailable ?? (update.object == nil) }

    /// Set when the person allows only approximate locations.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var accuracyLimited: Bool { update.object?.accuracyLimited ?? false }

    /// Set when updates need an active service session that is missing.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var serviceSessionRequired: Bool { update.object?.serviceSessionRequired ?? false }

    /// Set while the authorization prompt is still being answered.
    @available(macOS 15.0, iOS 18.0, watchOS 11.0, tvOS 18.0, *)
    public var authorizationRequestInProgress: Bool { update.object?.authorizationRequestInProgress ?? false }

    /// The kind of movement the updates are tuned for.
    public enum LiveConfiguration {
        /// General-purpose updates.
        case `default`
        /// Updates tuned for driving navigation.
        case automotiveNavigation
        /// Updates tuned for navigation by other means.
        case otherNavigation
        /// Updates tuned for exercise tracking.
        case fitness
        /// Updates tuned for flight.
        case airborne
        /// Updates tuned for travel on water.
        @available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
        case maritime

        /// Compares two configurations by their underlying value.
        public static func == (a: CLLocationUpdate.LiveConfiguration, b: CLLocationUpdate.LiveConfiguration) -> Bool {
            a.rawConfiguration == b.rawConfiguration
        }

        /// Feeds the underlying value to the hasher.
        public func hash(into hasher: inout Hasher) {
            hasher.combine(rawConfiguration)
        }

        /// A hash computed from the underlying value.
        public var hashValue: Int {
            var hasher = Hasher()
            hash(into: &hasher)
            return hasher.finalize()
        }

        /// CLLiveUpdateConfiguration's value.
        var rawConfiguration: Int {
            switch self {
            case .default: return 0
            case .automotiveNavigation: return 1
            case .otherNavigation: return 2
            case .fitness: return 3
            case .airborne: return 4
            case .maritime: return 5
            }
        }
    }

    /// A stream of location updates for the configuration, running until iteration stops.
    public static func liveUpdates(_ configuration: CLLocationUpdate.LiveConfiguration = .default) -> CLLocationUpdate.Updates {
        Updates(rawConfiguration: configuration.rawConfiguration)
    }

    /// The asynchronous sequence of live updates.
    public struct Updates: AsyncSequence, Sendable {
        /// Each element is a `CLLocationUpdate`.
        public typealias Element = CLLocationUpdate

        /// The configuration's CLLiveUpdateConfiguration value.
        let rawConfiguration: Int

        /// Iterator over the live updates; owns one updater.
        public struct Iterator: AsyncIteratorProtocol {
            let updater: Updater

            /// Waits for the next update, throwing if the task is cancelled.
            public mutating func next() async throws -> CLLocationUpdate.Updates.Element? {
                try Task.checkCancellation()
                return await updater.iterator.next()
            }

            /// The element type the iterator yields.
            @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
            public typealias Element = CLLocationUpdate.Updates.Element
        }

        /// Starts a new updater and returns an iterator over its updates.
        public func makeAsyncIterator() -> CLLocationUpdate.Updates.Iterator {
            Iterator(updater: Updater(rawConfiguration: rawConfiguration))
        }

        /// The iterator type of the sequence.
        @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, *)
        public typealias AsyncIterator = CLLocationUpdate.Updates.Iterator
    }
}

@available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *)
extension CLLocationUpdate.LiveConfiguration: Equatable {}
@available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *)
extension CLLocationUpdate.LiveConfiguration: Hashable {}

@available(*, unavailable)
extension CLLocationUpdate.Updates.Iterator: Sendable {}

/// One iteration's live updater: Core Location's updater delivering into a
/// stream, invalidated when the iteration ends.
@available(macOS 14.0, iOS 17.0, watchOS 10.0, tvOS 17.0, *)
final class Updater {
    private var updater: __CLLocationUpdater?
    var iterator: AsyncStream<CLLocationUpdate>.Iterator

    init(rawConfiguration: Int) {
        let (stream, continuation) = AsyncStream<CLLocationUpdate>.makeStream()
        iterator = stream.makeAsyncIterator()
        let queue = DispatchQueue(label: "CLLocationUpdate.liveUpdates")
        let rawConfiguration = __CLLiveUpdateConfiguration(rawValue: rawConfiguration) ?? .default
        updater = __CLLocationUpdater.__live(with: rawConfiguration, queue: queue) { update in
            continuation.yield(CLLocationUpdate(update))
        }
        if updater == nil {
            continuation.finish()
        }
    }

    deinit {
        updater?.invalidate()
    }
}
