import CoreLocationPrivate
import Foundation

@objc @implementation
extension __CLUpdate {
    @nonobjc private final var found: CLLocation?
    @nonobjc private final var reasons = 0

    public override init() { super.init() }

    @nonobjc fileprivate static func make(_ update: LiveUpdate) -> __CLUpdate {
        let object = CoreLocation.make(__CLUpdate.self)
        (object.found, object.reasons) = (update.fix?.location, update.diagnostics.rawValue)
        return object
    }

    @nonobjc private final func has(_ reason: Diagnostics) -> Bool { Diagnostics(rawValue: reasons).contains(reason) }

    var location: CLLocation? { found }
    /// Nothing here tells that the device rests.
    var isStationary: Bool { false }
    var stationary: Bool { false }
    var authorizationDenied: Bool { has(.authorizationDenied) }
    var authorizationDeniedGlobally: Bool { has(.authorizationDeniedGlobally) }
    var authorizationRestricted: Bool { has(.authorizationRestricted) }
    var authorizationRequestInProgress: Bool { has(.authorizationRequestInProgress) }
    var insufficientlyInUse: Bool { false }
    var locationUnavailable: Bool { has(.locationUnavailable) }
    var accuracyLimited: Bool { false }
    var serviceSessionRequired: Bool { false }
}

/// Gives each location found, from when it is made.
@objc @implementation
extension __CLLocationUpdater {
    @nonobjc private final var updates: LiveUpdates?

    public override init() { super.init() }

    @objc(liveUpdaterWithQueue:handler:)
    class func __live(with queue: DispatchQueue, handler: @escaping (__CLUpdate?) -> Void) -> Self? {
        let updater = CoreLocation.make(self)
        updater.updates = LiveUpdates(service: Shared.service) { update in
            let update = __CLUpdate.make(update)
            queue.async { handler(update) }
        }
        return updater
    }

    /// Every configuration follows the same location.
    @objc(liveUpdaterWithConfiguration:queue:handler:)
    class func __live(with configuration: __CLLiveUpdateConfiguration, queue: DispatchQueue,
                             handler: @escaping (__CLUpdate?) -> Void) -> Self? {
        __live(with: queue, handler: handler)
    }

    func resume() { updates?.resume() }
    func pause() { updates?.pause() }
    func invalidate() { updates?.invalidate() }
}

#if os(iOS)

// What Sessions.m calls.

/// Watches the authorization for a session, until it is released.
private final class SessionObservation: NSObject {
    private var number = 0

    init(_ handler: @escaping (Int) -> Void) {
        super.init()
        let service = Shared.service
        number = service.addObserver { if case .authorization = $0 { handler(service.diagnostics.rawValue) } }
        service.queue.async { handler(service.diagnostics.rawValue) }
    }

    deinit { Shared.service.removeObserver(number) }
}

@_cdecl("CLSessionObserve")
func observe(_ handler: @escaping @convention(block) (Int) -> Void) -> Unmanaged<AnyObject> {
    .passRetained(SessionObservation(handler))
}

/// Asks for what a session needs, numbered as CLServiceSessionAuthorizationRequirement is: 0 for nothing, 2 for always.
@_cdecl("CLSessionRequest")
func requestAuthorization(_ requirement: Int) {
    if requirement > 0 { Shared.service.requestAuthorization(always: requirement == 2) }
}

@_cdecl("CLSessionIsAlways")
func isAuthorizedAlways() -> Bool { Shared.service.authorization == .always }

#endif
