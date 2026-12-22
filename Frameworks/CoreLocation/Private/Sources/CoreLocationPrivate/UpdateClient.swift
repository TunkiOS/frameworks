/// What one location manager tells its delegate about updates.
public enum UpdateEvent: Equatable, Sendable {
    case authorization(Authorization)
    case location(Fix)
    /// The person doesn't let the program know its location.
    case denied
    /// No location could be found.
    case unknown
}

/// One location manager's updates: when to begin and end them, and which positions to pass on.
public final class UpdateClient: @unchecked Sendable {
    /// The distance between two positions, in meters.
    public typealias Measure = (Fix, Fix) -> Double

    private let service: LocationService
    private let measure: Measure
    private let handler: (UpdateEvent) -> Void
    private var number = 0

    // Only used on the service's queue.
    private var standard: Reporter?
    private var significant: Reporter?
    private var isRequested = false
    private var filter = -1.0
    private var accuracy = -1.0

    /// How far a program that asked for significant changes only has to move, in meters.
    public static let significantDistance = 500.0

    /// Passes on positions that are far enough from the last one passed on.
    private struct Reporter {
        var last: Fix?

        mutating func accepts(_ fix: Fix, filter: Double, measure: Measure) -> Bool {
            if let last, filter > 0, measure(last, fix) < filter { return false }
            last = fix
            return true
        }
    }

    /// Makes a client whose handler is called on the service's queue.
    public init(service: LocationService, measure: @escaping Measure, handler: @escaping (UpdateEvent) -> Void) {
        (self.service, self.measure, self.handler) = (service, measure, handler)
        number = service.addObserver { [weak self] in self?.receive($0) }
    }

    deinit { service.removeObserver(number) }

    /// How far to move before the next update, in meters; not above 0 for every movement.
    public var distanceFilter: Double {
        get { service.sync { filter } }
        set { service.sync { filter = newValue } }
    }

    /// The accuracy asked for, in meters; below 0 for the best.
    public var desiredAccuracy: Double {
        get { service.sync { accuracy } }
        set {
            service.sync {
                accuracy = newValue
                apply()
            }
        }
    }

    /// Begins updates. A pending request for one location ends.
    public func start() {
        service.sync {
            isRequested = false
            guard standard == nil else { return }
            standard = Reporter()
            begin()
        }
    }

    /// Ends updates and any request for one location.
    public func stop() {
        service.sync {
            (standard, isRequested) = (nil, false)
            apply()
        }
    }

    /// Asks for one location. While updates are being made this does nothing.
    public func requestOne() {
        service.sync {
            guard standard == nil, !isRequested else { return }
            isRequested = true
            begin()
        }
    }

    /// Begins updates for significant changes only.
    public func startSignificantChanges() {
        service.sync {
            guard significant == nil else { return }
            significant = Reporter()
            begin()
        }
    }

    public func stopSignificantChanges() {
        service.sync {
            significant = nil
            apply()
        }
    }

    private func begin() {
        switch service.authorization {
        case .denied, .restricted: deny()
        // Programs of iOS 7 and before, and of the Mac, begin updates without asking first.
        case .notDetermined: service.requestAuthorization(always: false)
        case .always, .whenInUse:
            apply()
            // The last position known comes first.
            if let fix = service.lastFix { pass(fix) }
        }
    }

    private func apply() {
        if standard != nil || isRequested {
            service.startUpdates(for: number, accuracy: accuracy)
        } else if significant != nil {
            service.startUpdates(for: number, accuracy: UpdateClient.significantDistance)
        } else {
            service.stopUpdates(for: number)
        }
    }

    private func deny() {
        guard standard != nil || significant != nil || isRequested else { return }
        (standard, significant, isRequested) = (nil, nil, false)
        apply()
        handler(.denied)
    }

    private func receive(_ event: LocationEvent) {
        switch event {
        case .authorization(let authorization):
            handler(.authorization(authorization))
            if authorization.isAllowed { apply() } else if authorization != .notDetermined { deny() }
        case .fix(let fix):
            pass(fix)
        case .failure:
            guard standard != nil || significant != nil || isRequested else { return }
            if isRequested {
                isRequested = false
                apply()
            }
            handler(.unknown)
        }
    }

    private func pass(_ fix: Fix) {
        var isWanted = isRequested
        if standard?.accepts(fix, filter: filter, measure: measure) == true { isWanted = true }
        if significant?.accepts(fix, filter: UpdateClient.significantDistance, measure: measure) == true { isWanted = true }
        if isRequested {
            isRequested = false
            apply()
        }
        if isWanted { handler(.location(fix)) }
    }
}
