import CoreLocationPrivate
import Foundation

/// What a manager keeps.
final class ManagerContents {
    let delivery = Delivery()
    var client: UpdateClient?
    var purpose: String?
    var activityType = CLActivityType.other
    #if os(macOS)
    var pauses = false
    #else
    var pauses = true
    #endif
    var allowsBackground = false
    var headingFilter = 1.0
    var headingOrientation = CLDeviceOrientation.portrait
    /// The location passed on before, for delegates that are told of both.
    var previous: CLLocation?
}

@objc @implementation
extension CLLocationManager {
    @nonobjc final var contents = ManagerContents()
    @nonobjc private final weak var receiver: (any CLLocationManagerDelegate)?

    public override init() {
        super.init()
        contents.client = UpdateClient(service: Shared.service, measure: { Shared.distance($0.coordinate, $1.coordinate) }) { [weak self] event in
            self?.receive(event)
        }
        Managers.add(self)
    }

    @nonobjc private final var client: UpdateClient { contents.client! }

    // MARK: What there is

    class func locationServicesEnabled() -> Bool { Shared.service.isEnabled }
    class func headingAvailable() -> Bool { false }
    class func significantLocationChangeMonitoringAvailable() -> Bool { Shared.service.isEnabled }
    @objc(isMonitoringAvailableForClass:) class func isMonitoringAvailable(for regionClass: AnyClass) -> Bool {
        // Any region is taken for a circle, as before iOS 7.
        (regionClass == CLCircularRegion.self || regionClass == CLRegion.self) && Shared.service.isEnabled
    }
    class func isRangingAvailable() -> Bool { false }

    @objc(authorizationStatus) class func authorizationStatus() -> CLAuthorizationStatus {
        CLAuthorizationStatus(rawValue: Shared.service.authorization.rawValue) ?? .notDetermined
    }

    var authorizationStatus: CLAuthorizationStatus { CLLocationManager.authorizationStatus() }
    var accuracyAuthorization: CLAccuracyAuthorization { .fullAccuracy }
    @objc(authorizedForWidgetUpdates) var isAuthorizedForWidgetUpdates: Bool { @objc(isAuthorizedForWidgetUpdates) get { false } }

    // MARK: Settings

    /// A delegate hears the authorization when it is set.
    weak var delegate: (any CLLocationManagerDelegate)? {
        get { receiver }
        set {
            receiver = newValue
            if newValue != nil { contents.delivery.perform { [weak self] in self?.tellAuthorization() } }
        }
    }

    var activityType: CLActivityType {
        get { contents.activityType }
        set { contents.activityType = newValue }
    }

    var distanceFilter: CLLocationDistance {
        get { client.distanceFilter }
        set { client.distanceFilter = newValue }
    }

    var desiredAccuracy: CLLocationAccuracy {
        get { client.desiredAccuracy }
        set { client.desiredAccuracy = newValue }
    }

    var pausesLocationUpdatesAutomatically: Bool {
        get { contents.pauses }
        set { contents.pauses = newValue }
    }

    var allowsBackgroundLocationUpdates: Bool {
        get { contents.allowsBackground }
        set { contents.allowsBackground = newValue }
    }

    var headingFilter: CLLocationDegrees {
        get { contents.headingFilter }
        set { contents.headingFilter = newValue }
    }

    var headingOrientation: CLDeviceOrientation {
        get { contents.headingOrientation }
        set { contents.headingOrientation = newValue }
    }

    /// The last location found, once the program may know it.
    var location: CLLocation? { Shared.service.lastFix?.location }
    var heading: CLHeading? { nil }

    /// QUIRK: the system's library on macOS 27 answers this for every manager. Pinned by Tests/main.swift.
    var maximumRegionMonitoringDistance: CLLocationDistance { 2_128_000 }

    var monitoredRegions: Set<CLRegion> { SharedRegions.shared.all }
    var rangedRegions: Set<CLRegion> { [] }
    var rangedBeaconConstraints: Set<CLBeaconIdentityConstraint> { [] }

    // MARK: Authorization

    func requestWhenInUseAuthorization() { Shared.service.requestAuthorization(always: false) }
    func requestAlwaysAuthorization() { Shared.service.requestAuthorization(always: true) }

    /// Programs that may know the location know it exactly, so there is nothing more to ask for.
    @objc(requestTemporaryFullAccuracyAuthorizationWithPurposeKey:completion:)
    func requestTemporaryFullAccuracyAuthorization(withPurposeKey purposeKey: String, completion: (((any Error)?) -> Void)?) {
        guard let completion else { return }
        let failure = authorizationStatus == .notDetermined || authorizationStatus == .denied ? Shared.error(.denied) : nil
        contents.delivery.perform { completion(failure) }
    }

    @objc(requestTemporaryFullAccuracyAuthorizationWithPurposeKey:)
    func requestTemporaryFullAccuracyAuthorization(withPurposeKey purposeKey: String) {}

    // MARK: Updates

    func startUpdatingLocation() { client.start() }
    func stopUpdatingLocation() { client.stop() }
    func requestLocation() { client.requestOne() }
    func startMonitoringSignificantLocationChanges() { client.startSignificantChanges() }
    func stopMonitoringSignificantLocationChanges() { client.stopSignificantChanges() }

    /// There is no compass.
    func startUpdatingHeading() { tell { $0.locationManager?($1, didFailWithError: Shared.error(.headingFailure)) } }
    func dismissHeadingCalibrationDisplay() {}

    @objc(allowDeferredLocationUpdatesUntilTraveled:timeout:)
    func allowDeferredLocationUpdates(untilTraveled distance: CLLocationDistance, timeout: TimeInterval) {
        tell { $0.locationManager?($1, didFinishDeferredUpdatesWithError: Shared.error(.deferredFailed)) }
    }

    func disallowDeferredLocationUpdates() {}
    class func deferredLocationUpdatesAvailable() -> Bool { false }

    // MARK: Regions and beacons

    @objc(startMonitoringForRegion:) func startMonitoring(for region: CLRegion) {
        if let failure = SharedRegions.shared.add(region) {
            tell { $0.locationManager?($1, monitoringDidFailFor: region, withError: Shared.error(failure)) }
        } else {
            tell { $0.locationManager?($1, didStartMonitoringFor: region) }
        }
    }

    @objc(stopMonitoringForRegion:) func stopMonitoring(for region: CLRegion) { SharedRegions.shared.remove(region) }

    @objc(requestStateForRegion:) func requestState(for region: CLRegion) {
        tell { $0.locationManager?($1, didDetermineState: SharedRegions.shared.state(of: region), for: region) }
    }

    @objc(startRangingBeaconsInRegion:) func startRangingBeacons(in region: CLBeaconRegion) {
        tell { $0.locationManager?($1, rangingBeaconsDidFailFor: region, withError: Shared.error(.rangingUnavailable)) }
    }

    @objc(stopRangingBeaconsInRegion:) func stopRangingBeacons(in region: CLBeaconRegion) {}

    @objc(startRangingBeaconsSatisfyingConstraint:) func startRangingBeacons(satisfying constraint: CLBeaconIdentityConstraint) {
        tell { $0.locationManager?($1, didFailRangingFor: constraint, error: Shared.error(.rangingUnavailable)) }
    }

    @objc(stopRangingBeaconsSatisfyingConstraint:) func stopRangingBeacons(satisfying constraint: CLBeaconIdentityConstraint) {}
}

/// Nothing here notices visits: no delegate hears of any.
@objc(CLVisitExtensions) @implementation
extension CLLocationManager {
    func startMonitoringVisits() {}
    func stopMonitoringVisits() {}
}

extension CLLocationManager {
    /// Calls the delegate there is then, where the manager was made.
    fileprivate func tell(_ message: @escaping (any CLLocationManagerDelegate, CLLocationManager) -> Void) {
        contents.delivery.perform { [weak self] in
            if let self, let delegate { message(delegate, self) }
        }
    }

    /// Tells of a region the location went into or out of.
    func tell(_ region: CLRegion, entered: Bool) {
        tell { delegate, manager in
            delegate.locationManager?(manager, didDetermineState: entered ? .inside : .outside, for: region)
            if entered, region.notifyOnEntry { delegate.locationManager?(manager, didEnterRegion: region) }
            if !entered, region.notifyOnExit { delegate.locationManager?(manager, didExitRegion: region) }
        }
    }

    /// By the message of iOS 14, or else the one before it.
    fileprivate func tellAuthorization() {
        guard let delegate else { return }
        if delegate.responds(to: #selector(CLLocationManagerDelegate.locationManagerDidChangeAuthorization(_:))) {
            delegate.locationManagerDidChangeAuthorization?(self)
        } else {
            delegate.locationManager?(self, didChangeAuthorization: authorizationStatus)
        }
    }

    /// Called on the service's queue.
    fileprivate func receive(_ event: UpdateEvent) {
        switch event {
        case .authorization: contents.delivery.perform { [weak self] in self?.tellAuthorization() }
        case .denied: tell { $0.locationManager?($1, didFailWithError: Shared.error(.denied)) }
        case .unknown: tell { $0.locationManager?($1, didFailWithError: Shared.error(.locationUnknown)) }
        case .location(let fix): tell { $1.pass(fix.location, to: $0) }
        }
    }

    /// Passes a location on by iOS 6's message, or else by the first one, which Swift can't see on iOS.
    private func pass(_ location: CLLocation, to delegate: any CLLocationManagerDelegate) {
        let previous = contents.previous
        contents.previous = location
        let first = NSSelectorFromString("locationManager:didUpdateToLocation:fromLocation:")
        if delegate.responds(to: #selector(CLLocationManagerDelegate.locationManager(_:didUpdateLocations:))) {
            delegate.locationManager?(self, didUpdateLocations: [location])
        } else if delegate.responds(to: first), let method = (delegate as AnyObject).method(for: first) {
            typealias Tell = @convention(c) (AnyObject, Selector, CLLocationManager, CLLocation, CLLocation?) -> Void
            unsafeBitCast(method, to: Tell.self)(delegate, first, self, location, previous)
        }
    }
}

// What CLLocationManagerEarlier.m calls.

@_cdecl("CLLocationManagerIsEnabled")
func isEnabled() -> Bool { Shared.service.isEnabled }

@_cdecl("CLLocationManagerPurpose")
func purpose(of manager: CLLocationManager) -> NSString? { manager.contents.purpose as NSString? }

@_cdecl("CLLocationManagerSetPurpose")
func setPurpose(of manager: CLLocationManager, _ purpose: NSString?) { manager.contents.purpose = purpose as String? }
