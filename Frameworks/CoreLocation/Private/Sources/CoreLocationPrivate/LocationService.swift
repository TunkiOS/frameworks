import Dispatch

/// What a program may know of its location, numbered as CLAuthorizationStatus is.
public enum Authorization: Int32, Sendable {
    case notDetermined, restricted, denied, always, whenInUse

    /// Whether the program may know its location.
    public var isAllowed: Bool { self == .always || self == .whenInUse }
}

/// What the service tells those that observe it.
public enum LocationEvent: Equatable, Sendable {
    case authorization(Authorization)
    case fix(Fix)
    /// Updates can't be made now.
    case failure
}

/// The program's one connection to the platform's location: its permission, and updates for all who want them.
///
/// Everything happens on the service's queue, where the platform is also asked for its news while someone waits for
/// some. Observers are called there.
public final class LocationService: LocationBackendDelegate, @unchecked Sendable {
    public let queue = DispatchQueue(label: "org.tunki.CoreLocation.platform")
    private let queueKey = DispatchSpecificKey<Bool>()
    private let backend: any LocationBackend
    private let interval: DispatchTimeInterval
    private let keepAlways: @Sendable (Bool) -> Void
    private let hasWhenInUse: Bool

    // Only used on the queue.
    private var isAlways: Bool
    private var isAsking = false
    private var isRefused = false
    private var announced: Authorization?
    private var latest: Fix?
    private var nextNumber = 0
    private var observers: [(number: Int, body: (LocationEvent) -> Void)] = []
    private var wanted: [Int: Double] = [:]
    private var running: Double?
    private var timer: (any DispatchSourceTimer)?

    /// Makes a service over a platform. The platform's permission doesn't say whether it is for always or only while
    /// the program is used, so the caller keeps that. On a Mac there is only always: `hasWhenInUse` is false.
    public init(backend: any LocationBackend, isAlways: Bool = false, hasWhenInUse: Bool = true, interval: DispatchTimeInterval = .milliseconds(50),
                keepAlways: @escaping @Sendable (Bool) -> Void = { _ in }) {
        (self.backend, self.interval, self.keepAlways) = (backend, interval, keepAlways)
        (self.isAlways, self.hasWhenInUse) = (isAlways || !hasWhenInUse, hasWhenInUse)
        queue.setSpecific(key: queueKey, value: true)
        backend.delegate = self
    }

    /// Runs the body on the queue and waits for it.
    public func sync<Result>(_ body: () -> Result) -> Result {
        DispatchQueue.getSpecific(key: queueKey) == true ? body() : queue.sync(execute: body)
    }

    // MARK: Permission

    /// Whether there is a location to be known at all.
    public var isEnabled: Bool { sync { backend.isAvailable() && backend.permission() != .unsupported } }

    public var authorization: Authorization { sync { readAuthorization() } }

    /// Whether the person is being asked now.
    public var isRequesting: Bool { sync { isAsking } }

    private func readAuthorization() -> Authorization {
        guard !isRefused else { return .denied }
        guard backend.isAvailable() else { return .notDetermined }
        return switch backend.permission() {
        case .notDetermined: .notDetermined
        case .denied, .unsupported: .denied
        case .allowed: isAlways ? .always : .whenInUse
        }
    }

    /// Asks the person, unless they have answered. With no location to know, that is the same as their refusal.
    public func requestAuthorization(always: Bool) {
        sync {
            let always = always || !hasWhenInUse
            let current = readAuthorization()
            guard current == .notDetermined || (always && current == .whenInUse) else { return }
            if always != isAlways {
                isAlways = always
                keepAlways(always)
            }
            if current == .whenInUse { return announceAuthorization() }
            guard !isAsking else { return }
            guard backend.isAvailable() else {
                isRefused = true
                return announceAuthorization()
            }
            isAsking = true
            if !backend.requestPermission() {
                isAsking = false
                isRefused = true
                announceAuthorization()
            }
            keepPumping()
        }
    }

    public func permissionChanged(_ permission: LocationPermission) {
        if permission != .notDetermined { isAsking = false }
        announceAuthorization()
    }

    private func announceAuthorization() {
        let authorization = readAuthorization()
        guard authorization != announced else { return }
        announced = authorization
        applyWanted()
        announce(.authorization(authorization))
    }

    // MARK: Updates

    /// The last position found, once allowed to know it.
    public var lastFix: Fix? { sync { readAuthorization().isAllowed ? latest : nil } }

    /// Calls the body with each event, on the queue, until the number it returns is given to `removeObserver`.
    public func addObserver(_ body: @escaping (LocationEvent) -> Void) -> Int {
        sync {
            nextNumber += 1
            observers.append((nextNumber, body))
            if announced == nil { announced = readAuthorization() }
            return nextNumber
        }
    }

    public func removeObserver(_ number: Int) {
        sync {
            observers.removeAll { $0.number == number }
            wanted[number] = nil
            applyWanted()
        }
    }

    /// Finds positions for an observer, once allowed, at an accuracy in meters. Accuracies below 0 mean the best.
    public func startUpdates(for number: Int, accuracy: Double) {
        sync {
            wanted[number] = max(accuracy, 0)
            applyWanted()
        }
    }

    public func stopUpdates(for number: Int) {
        sync {
            wanted[number] = nil
            applyWanted()
        }
    }

    /// Asks the platform for the best accuracy anyone wants, or for nothing.
    private func applyWanted() {
        let best = readAuthorization().isAllowed ? wanted.values.min() : nil
        guard best != running else { return }
        running = best
        guard let best else { return backend.stopUpdates() }
        if backend.startUpdates(accuracy: best) {
            keepPumping()
        } else {
            running = nil
            announce(.failure)
        }
    }

    public func positionFound(_ fix: Fix) {
        guard readAuthorization().isAllowed else { return }
        latest = fix
        announce(.fix(fix))
    }

    public func positionFailed() { announce(.failure) }

    private func announce(_ event: LocationEvent) {
        for observer in observers { observer.body(event) }
    }

    // MARK: The platform's news

    /// Asks the platform for its news from time to time, while there may be some.
    private func keepPumping() {
        guard timer == nil else { return }
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: interval, leeway: .milliseconds(5))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            backend.pump()
            if running == nil, !isAsking {
                self.timer?.cancel()
                self.timer = nil
            }
        }
        self.timer = timer
        timer.resume()
    }
}
