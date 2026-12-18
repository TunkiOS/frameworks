import Foundation

// CLMonitor: conditions monitored under a name, their events as an async
// sequence, over the Objective-C CLMonitor the headers refine for Swift.

/// A condition that a `CLMonitor` can watch for; it must be encodable and sendable.
@available(macOS 14.0, iOS 17.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
public protocol CLCondition: Decodable, Encodable, Sendable {}

/// An Objective-C condition carried across a Sendable boundary; conditions
/// are immutable.
private struct SendableObject<Object: AnyObject>: @unchecked Sendable {
    let object: Object
}

/// Watches named conditions and reports when each one's state changes.
@available(macOS 14.0, iOS 17.0, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
public actor CLMonitor {
    private let monitor: SendableObject<__CLMonitor>

    /// The names of the conditions being monitored.
    public var identifiers: [String] {
        monitor.object.monitoredIdentifiers
    }

    /// The sequence of events for this monitor's conditions.
    public final let events: CLMonitor.Events

    /// A monitored condition together with the last event seen for it.
    public struct Record: Sendable {
        /// The most recent event for the condition.
        public let lastEvent: CLMonitor.Event
        /// The condition being monitored.
        public let condition: any CLCondition

        init(_ record: __CLMonitoringRecord) {
            lastEvent = Event(record.lastEvent)
            condition = swiftCondition(record.condition)
        }
    }

    /// A change in the state of a monitored condition.
    public struct Event: Sendable {
        /// The state a condition can be in (satisfied, unsatisfied, unknown).
        public typealias State = __CLMonitoringState

        private let event: SendableObject<__CLMonitoringEvent>
        /// A more specific condition reported with the event, if any.
        public let refinement: (any CLCondition)?

        init(_ event: __CLMonitoringEvent) {
            self.event = SendableObject(object: event)
            refinement = event.refinement.map(swiftCondition)
        }

        /// The name of the condition the event is about.
        public var identifier: String { event.object.identifier }
        /// The condition's state after the change.
        public var state: CLMonitor.Event.State { event.object.state }
        /// When the change happened.
        public var date: Date { event.object.date }

        /// Set when location access is denied to the app.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var authorizationDenied: Bool { event.object.authorizationDenied }

        /// Set when location services are off for the device.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var authorizationDeniedGlobally: Bool { event.object.authorizationDeniedGlobally }

        /// Set when a restriction blocks location access.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var authorizationRestricted: Bool { event.object.authorizationRestricted }

        /// Set when the app is not in use enough to monitor.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var insufficientlyInUse: Bool { event.object.insufficientlyInUse }

        /// Set when only approximate location is allowed.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var accuracyLimited: Bool { event.object.accuracyLimited }

        /// Set when the condition is not supported on this device.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var conditionUnsupported: Bool { event.object.conditionUnsupported }

        /// Set when too many conditions are being monitored.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var conditionLimitExceeded: Bool { event.object.conditionLimitExceeded }

        /// Set when monitoring state cannot be stored.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var persistenceUnavailable: Bool { event.object.persistenceUnavailable }

        /// Set when a service session is needed but missing.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var serviceSessionRequired: Bool { event.object.serviceSessionRequired }

        /// Set while an authorization prompt is pending.
        @available(macOS 15.0, iOS 18.0, *)
        @available(watchOS, unavailable)
        @available(tvOS, unavailable)
        public var authorizationRequestInProgress: Bool { event.object.authorizationRequestInProgress }
    }

    /// The asynchronous sequence of a monitor's events.
    public struct Events: AsyncSequence, Sendable {
        /// Each element is a `CLMonitor.Event`.
        public typealias Element = CLMonitor.Event

        let stream: AsyncStream<CLMonitor.Event>

        /// Iterator over the events.
        public struct Iterator: AsyncIteratorProtocol {
            var iterator: AsyncStream<CLMonitor.Event>.Iterator

            /// Waits for the next event; nil once the stream ends.
            public mutating func next() async throws -> CLMonitor.Events.Element? {
                await iterator.next()
            }

            /// The element type the iterator yields.
            @available(macOS 14.0, iOS 17.0, *)
            @available(tvOS, unavailable)
            @available(watchOS, unavailable)
            @available(visionOS, unavailable)
            public typealias Element = CLMonitor.Events.Element
        }

        /// Returns an iterator over the events.
        public func makeAsyncIterator() -> CLMonitor.Events.Iterator {
            Iterator(iterator: stream.makeAsyncIterator())
        }

        /// The iterator type of the sequence.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        @available(watchOS, unavailable)
        @available(visionOS, unavailable)
        public typealias AsyncIterator = CLMonitor.Events.Iterator
    }

    /// A circle on the map, given by its center and radius.
    public struct CircularGeographicCondition: CLCondition, Sendable {
        /// The middle of the circle.
        public let center: CLLocationCoordinate2D
        /// The circle's radius in meters.
        public let radius: CLLocationDistance

        /// Creates a circular condition.
        public init(center: CLLocationCoordinate2D, radius: CLLocationDistance) {
            self.center = center
            self.radius = radius
        }

        private enum CodingKeys: String, CodingKey {
            case latitude, longitude, radius
        }

        /// Decodes a circular condition from its latitude, longitude and radius.
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            center = CLLocationCoordinate2D(latitude: try container.decode(Double.self, forKey: .latitude),
                                            longitude: try container.decode(Double.self, forKey: .longitude))
            radius = try container.decode(CLLocationDistance.self, forKey: .radius)
        }

        /// Encodes the condition as latitude, longitude and radius.
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(center.latitude, forKey: .latitude)
            try container.encode(center.longitude, forKey: .longitude)
            try container.encode(radius, forKey: .radius)
        }
    }

    /// Starts monitoring a condition under a name.
    public func add(_ Condition: any CLCondition, identifier: String) {
        guard let condition = objectiveCCondition(Condition) else { return }
        monitor.object.addCondition(forMonitoring: condition, identifier: identifier)
    }

    /// Starts monitoring a condition, taking the given state as its initial one.
    public func add(_ condition: any CLCondition, identifier: String, assuming state: CLMonitor.Event.State) {
        guard let condition = objectiveCCondition(condition) else { return }
        monitor.object.addCondition(forMonitoring: condition, identifier: identifier, assumedState: state)
    }

    /// Stops monitoring the named condition.
    public func remove(_ identifier: String) {
        monitor.object.removeConditionFromMonitoring(withIdentifier: identifier)
    }

    /// The condition and last event for a name, or nil if unknown.
    public func record(for identifier: String) -> CLMonitor.Record? {
        monitor.object.monitoringRecord(forIdentifier: identifier).map(Record.init)
    }

    /// Opens the monitor of the given name, creating it if needed; its
    /// events arrive on a queue of its own.
    public init(_ name: String) async {
        let (stream, continuation) = AsyncStream<CLMonitor.Event>.makeStream()
        let queue = DispatchQueue(label: "CLMonitor.\(name)")
        let configuration = __CLMonitorConfiguration.config(withMonitorName: name, queue: queue) { _, event in
            continuation.yield(Event(event))
        }
        let monitor = await withCheckedContinuation { (result: CheckedContinuation<SendableObject<__CLMonitor>, Never>) in
            __CLMonitor.__request(with: configuration) { monitor in
                result.resume(returning: SendableObject(object: monitor))
            }
        }.object
        self.monitor = SendableObject(object: monitor)
        events = Events(stream: stream)
    }
}

@available(iOS 17.0, macOS 14.0, *)
@available(macCatalyst, unavailable)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension CLMonitor {
    /// Matches beacons by UUID and optionally major and minor values.
    public struct BeaconIdentityCondition: CLCondition, Sendable {
        /// The beacon UUID to match.
        public let uuid: UUID
        /// The major value to match, or nil for any.
        public let major: UInt16?
        /// The minor value to match, or nil for any.
        public let minor: UInt16?

        /// Creates a condition matching every beacon with the UUID.
        public init(uuid: UUID) {
            self.uuid = uuid
            major = nil
            minor = nil
        }

        /// Creates a condition matching beacons with the UUID and major value.
        public init(uuid: UUID, major: UInt16) {
            self.uuid = uuid
            self.major = major
            minor = nil
        }

        /// Creates a condition matching beacons with the UUID, major and minor values.
        public init(uuid: UUID, major: UInt16, minor: UInt16) {
            self.uuid = uuid
            self.major = major
            self.minor = minor
        }

        private enum CodingKeys: String, CodingKey {
            case uuid, major, minor
        }

        /// Decodes a beacon condition.
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            uuid = try container.decode(UUID.self, forKey: .uuid)
            major = try container.decodeIfPresent(UInt16.self, forKey: .major)
            minor = try container.decodeIfPresent(UInt16.self, forKey: .minor)
        }

        /// Encodes the beacon condition.
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(uuid, forKey: .uuid)
            try container.encodeIfPresent(major, forKey: .major)
            try container.encodeIfPresent(minor, forKey: .minor)
        }
    }
}

/// A condition of a kind this overlay doesn't know, kept as the Objective-C
/// object's keyed archive so that it can be handed back.
@available(macOS 14.0, iOS 17.0, *)
private struct ArchivedCondition: CLCondition {
    let archive: Data

    var object: __CLCondition? {
        try? NSKeyedUnarchiver.unarchivedObject(ofClass: __CLCondition.self, from: archive)
    }
}

/// An Objective-C condition as the Swift condition of its kind.
@available(macOS 14.0, iOS 17.0, *)
private func swiftCondition(_ condition: __CLCondition) -> any CLCondition {
    if let circle = condition as? __CLCircularGeographicCondition {
        return CLMonitor.CircularGeographicCondition(center: circle.center, radius: circle.radius)
    }
    #if !targetEnvironment(macCatalyst)
    if let beacon = condition as? __CLBeaconIdentityCondition {
        switch (beacon.__major, beacon.__minor) {
        case let (major?, minor?):
            return CLMonitor.BeaconIdentityCondition(uuid: beacon.uuid, major: major.uint16Value, minor: minor.uint16Value)
        case let (major?, nil):
            return CLMonitor.BeaconIdentityCondition(uuid: beacon.uuid, major: major.uint16Value)
        default:
            return CLMonitor.BeaconIdentityCondition(uuid: beacon.uuid)
        }
    }
    #endif
    let archive = (try? NSKeyedArchiver.archivedData(withRootObject: condition, requiringSecureCoding: true)) ?? Data()
    return ArchivedCondition(archive: archive)
}

/// A Swift condition as Core Location's object; nil for one of a kind
/// Core Location can't monitor.
@available(macOS 14.0, iOS 17.0, *)
private func objectiveCCondition(_ condition: any CLCondition) -> __CLCondition? {
    if let circle = condition as? CLMonitor.CircularGeographicCondition {
        return __CLCircularGeographicCondition(center: circle.center, radius: circle.radius)
    }
    #if !targetEnvironment(macCatalyst)
    if let beacon = condition as? CLMonitor.BeaconIdentityCondition {
        switch (beacon.major, beacon.minor) {
        case let (major?, minor?):
            return __CLBeaconIdentityCondition(uuid: beacon.uuid, major: major, minor: minor)
        case let (major?, nil):
            return __CLBeaconIdentityCondition(uuid: beacon.uuid, major: major)
        default:
            return __CLBeaconIdentityCondition(uuid: beacon.uuid)
        }
    }
    #endif
    if let archived = condition as? ArchivedCondition {
        return archived.object
    }
    return nil
}
