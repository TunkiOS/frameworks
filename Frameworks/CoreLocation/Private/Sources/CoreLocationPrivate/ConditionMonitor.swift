/// Whether the location is in a place, numbered as CLRegionState is.
public enum Containment: Int, Sendable {
    case unknown, inside, outside
}

/// A place that is monitored.
public enum MonitoredPlace: Equatable, Sendable {
    /// The places at most the radius, in meters, from a center.
    case circle(latitude: Double, longitude: Double, radius: Double)
    /// Near a beacon, which can't be told here.
    case beacon
}

/// Something that happened to a monitored place.
public struct MonitorEvent: Equatable, Sendable {
    public var identifier: String
    public var containment: Containment
    /// Whether the location went in or out, and was known to be on the other side before.
    public var isCrossing: Bool
    /// Why there is no answer, or none that is new.
    public var diagnostics: Diagnostics

    public init(identifier: String, containment: Containment, isCrossing: Bool, diagnostics: Diagnostics) {
        (self.identifier, self.containment, self.isCrossing, self.diagnostics) = (identifier, containment, isCrossing, diagnostics)
    }
}

/// Follows the location, and tells when it goes into or out of places.
public final class ConditionMonitor: @unchecked Sendable {
    /// The distance from a position to a latitude and longitude, in meters.
    public typealias Measure = (Fix, Double, Double) -> Double

    /// The most places followed at a time.
    public static let limit = 20

    private let service: LocationService
    private let measure: Measure
    private let handler: (MonitorEvent) -> Void
    private var number = 0

    // Only used on the service's queue.
    private var places: [(identifier: String, place: MonitoredPlace, containment: Containment)] = []

    /// Makes a monitor whose handler is called on the service's queue.
    public init(service: LocationService, measure: @escaping Measure, handler: @escaping (MonitorEvent) -> Void) {
        (self.service, self.measure, self.handler) = (service, measure, handler)
        number = service.addObserver { [weak self] event in
            if case .fix(let fix) = event { self?.follow(fix) }
        }
    }

    deinit { service.removeObserver(number) }

    /// The names of the places, in the order they were added.
    public var identifiers: [String] { service.sync { places.map(\.identifier) } }

    /// Where the location was last known to be.
    public func containment(of identifier: String) -> Containment? {
        service.sync { places.first { $0.identifier == identifier }?.containment }
    }

    /// Follows a place, in place of the one that has its name. An event follows if the location is not where it is
    /// assumed to be, or can't be told.
    public func add(_ place: MonitoredPlace, identifier: String, assuming assumed: Containment = .unknown) {
        service.sync {
            places.removeAll { $0.identifier == identifier }
            func fail(_ diagnostics: Diagnostics) {
                handler(MonitorEvent(identifier: identifier, containment: assumed, isCrossing: false, diagnostics: diagnostics))
            }
            guard places.count < ConditionMonitor.limit else { return fail(.conditionLimitExceeded) }
            places.append((identifier, place, assumed))
            guard place != .beacon else { return fail(.conditionUnsupported) }
            // Where a region's edge is to be noticed, the best accuracy is worth asking for.
            service.startUpdates(for: number, accuracy: 0)
            if let fix = service.lastFix {
                follow(fix, only: identifier)
            } else {
                fail(service.diagnostics.union(.locationUnavailable))
            }
        }
    }

    public func remove(_ identifier: String) {
        service.sync {
            places.removeAll { $0.identifier == identifier }
            if !places.contains(where: { $0.place != .beacon }) { service.stopUpdates(for: number) }
        }
    }

    private func follow(_ fix: Fix, only identifier: String? = nil) {
        var events: [MonitorEvent] = []
        for index in places.indices where identifier == nil || places[index].identifier == identifier {
            guard case .circle(let latitude, let longitude, let radius) = places[index].place else { continue }
            let previous = places[index].containment
            let now: Containment = measure(fix, latitude, longitude) <= radius ? .inside : .outside
            guard now != previous else { continue }
            places[index].containment = now
            events.append(MonitorEvent(identifier: places[index].identifier, containment: now, isCrossing: previous != .unknown,
                                       diagnostics: []))
        }
        for event in events { handler(event) }
    }
}
