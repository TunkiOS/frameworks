import CoreLocation
import Foundation

// The device of MockPlatform.c.
let platform = dlopen(ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"]!, RTLD_NOW)!
func hook<Function>(_ name: String, _ type: Function.Type) -> Function { unsafeBitCast(dlsym(platform, name)!, to: type) }
let move = hook("mockMove", (@convention(c) (Double, Double) -> Void).self)
let fail = hook("mockFail", (@convention(c) () -> Void).self)
let changePermission = hook("mockChangePermission", (@convention(c) (Int32) -> Void).self)
let accuracy = hook("mockAccuracy", (@convention(c) () -> Double).self)

/// What the authorization is once the person agrees: a Mac only has the one for always.
#if os(macOS)
let allowed = 3
#else
let allowed = 4
#endif

/// Runs the main run loop until something is true.
func wait(_ line: UInt = #line, for condition: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 5)
    while !condition() {
        precondition(Date() < end, "nothing happened", line: line)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
    }
}
func settle() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2)) }

func archived<T: NSObject & NSSecureCoding>(_ object: T) -> (T, [String: Any]) {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let objects = (try! PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any])["$objects"] as! [Any]
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: data)
    // The system's classes of the same names may be loaded too.
    for type in [type(of: object), CLLocation.self, CLLocationSourceInformation.self] as [AnyClass] { unarchiver.setClass(type, forClassName: NSStringFromClass(type)) }
    return (unarchiver.decodeObject(of: T.self, forKey: NSKeyedArchiveRootObjectKey)!, objects[1] as! [String: Any])
}

func testRegions() {
    let center = CLLocationCoordinate2D(latitude: 37.3, longitude: -122)
    let region = CLCircularRegion(center: center, radius: 100, identifier: "r")
    precondition(region.description == "CLCircularRegion (identifier:'r', center:<+37.30000000,-122.00000000>, radius:100.00m)")
    precondition(region.center.latitude == 37.3 && region.radius == 100 && region.notifyOnEntry && region.notifyOnExit)
    precondition(region.contains(CLLocationCoordinate2D(latitude: 37.3005, longitude: -122)))
    precondition(!region.contains(CLLocationCoordinate2D(latitude: 37.302, longitude: -122)))
    precondition(!CLCircularRegion(center: center, radius: -1, identifier: "n").contains(center))
    let same = CLCircularRegion(center: center, radius: 5, identifier: "r")
    precondition(region == same && region.hash == same.hash)
    region.notifyOnExit = false
    let copy = region.copy() as! CLCircularRegion
    precondition(copy !== region && copy.radius == 100 && !copy.notifyOnExit)
    let (back, keys) = archived(region)
    precondition(back.radius == 100 && back.identifier == "r" && !back.notifyOnExit && back.notifyOnEntry)
    precondition(keys["kCLCircularRegionCodingKeyRadius"] as? Double == 100 && keys["kCLRegionCodingKeyRegionType"] as? Int == 1)

    let uuid = UUID(uuidString: "E2C56DB5-DFFB-48D2-B060-D0F5A71096E0")!
    let beacons = CLBeaconRegion(uuid: uuid, major: 1, minor: 2, identifier: "b")
    precondition(beacons.description == "CLBeaconRegion (identifier:'b', uuid:\(uuid.uuidString), major:1, minor:2)")
    precondition(beacons.uuid == uuid && beacons.major == 1 && beacons.minor == 2 && !beacons.notifyEntryStateOnDisplay)
    precondition(CLBeaconRegion(uuid: uuid, identifier: "c").major == nil)
    let constraint = beacons.beaconIdentityConstraint
    precondition(NSStringFromClass(type(of: constraint)) == "CLBeaconIdentityConstraint")
    precondition(constraint.description == "CLBeaconIdentityCondition (uuid:\(uuid.uuidString), major:1, minor:2)")
    precondition(CLBeaconRegion(beaconIdentityConstraint: constraint, identifier: "d").minor == 2)
    precondition(archived(beacons).0.minor == 2 && archived(constraint).0 == constraint)
}

func testConditions() {
    let circle = __CLCircularGeographicCondition(center: CLLocationCoordinate2D(latitude: 1, longitude: 2), radius: 10)
    precondition(circle.description == "CLCircularGeographicCondition(center:<+1.00000000, +2.00000000>, radius: 10.00m)")
    let (back, keys) = archived(circle)
    precondition(back == circle && back.hash == circle.hash && keys["kCircularGeographicConditionCodingKeyRadius"] as? Double == 10)
    precondition(circle != __CLCircularGeographicCondition(center: circle.center, radius: 11))
    precondition(circle.copy() as! NSObject == circle)
}

/// Stands for the region around a map item of GeoServices.
final class MapItemRegion: NSObject {
    @objc let hasNorthLat: Bool, hasSouthLat = true, hasEastLng = true, hasWestLng = true
    @objc let northLat: Double, southLat: Double, eastLng: Double, westLng: Double
    init(_ north: Double, _ south: Double, _ east: Double, _ west: Double, whole: Bool = true) {
        (northLat, southLat, eastLng, westLng, hasNorthLat) = (north, south, east, west, whole)
    }
}

/// Stands for a map item of GeoServices.
final class MapItem: NSObject {
    @objc let isValid: Bool
    @objc let coordinate: CLLocationCoordinate2D
    @objc let addressDictionary: NSDictionary? = ["City": "Lima", "CountryCode": "PE", "Name": "Mine"]
    @objc let areasOfInterest: [String]? = ["A", "B"]
    @objc let timezone = NSTimeZone(name: "Asia/Tokyo")
    @objc let geoFenceMapRegion: MapItemRegion?
    init(_ latitude: Double, valid: Bool = true, region: MapItemRegion? = nil) {
        (coordinate, isValid, geoFenceMapRegion) = (CLLocationCoordinate2D(latitude: latitude, longitude: 139), valid, region)
    }
}

/// What a visit, heading and placemark are when made with nothing.
func testValues() {
    let visit = (CLVisit.self as NSObject.Type).init() as! CLVisit
    precondition(visit.description == "<+0.00000000,+0.00000000> +/- 0.00m ((null) to (null))")
    precondition(visit.arrivalDate == .distantPast && visit.departureDate == .distantFuture)
    precondition(archived(visit).1["kCLVisitCodingKeyLatitude"] as? Double == 0)

    let make = NSSelectorFromString("initWithLocation:addressDictionary:region:areasOfInterest:")
    typealias Make = @convention(c) (AnyObject, Selector, CLLocation?, NSDictionary?, CLRegion?, NSArray?) -> Unmanaged<CLPlacemark>
    let empty = (CLPlacemark.self as AnyObject).perform(NSSelectorFromString("alloc")).takeUnretainedValue()
    let place = CLLocation(latitude: 1, longitude: 2)
    let address: NSDictionary = ["City": "Lima", "CountryCode": "PE", "Country": "Perú"]
    let placemark = unsafeBitCast(empty.method(for: make), to: Make.self)(empty, make, place, address, nil, ["Plaza"]).takeUnretainedValue()
    precondition(placemark.locality == "Lima" && placemark.isoCountryCode == "PE" && placemark.country == "Perú" && placemark.thoroughfare == nil)
    precondition(placemark.location == place && placemark.areasOfInterest == ["Plaza"])
    precondition(CLPlacemark(placemark: placemark).locality == "Lima")
    func mappedPlacemark(of item: MapItem?) -> CLPlacemark? {
        (CLPlacemark.self as AnyObject).perform(NSSelectorFromString("placemarkWithGEOMapItem:"), with: item)?.takeUnretainedValue() as? CLPlacemark
    }
    precondition(mappedPlacemark(of: nil) == nil && mappedPlacemark(of: MapItem(35, valid: false)) == nil && mappedPlacemark(of: MapItem(100)) == nil)
    let mapped = mappedPlacemark(of: MapItem(35))!
    precondition(mapped.location?.coordinate.latitude == 35 && mapped.location?.coordinate.longitude == 139 && mapped.location?.horizontalAccuracy == 100)
    precondition(mapped.location?.verticalAccuracy == -1 && mapped.name == "Mine" && mapped.locality == "Lima" && mapped.isoCountryCode == "PE")
    precondition(mapped.areasOfInterest == ["A", "B"] && mapped.timeZone?.identifier == "Asia/Tokyo" && mapped.region == nil)
    precondition(mappedPlacemark(of: MapItem(35, region: MapItemRegion(36, 34, 140, 138, whole: false)))?.region == nil)
    // The regions the system gives for the same edges.
    for (edges, latitude, longitude, radius) in [((35.0, 35.0, 139.0, 139.0), 35.0, 139.0, 0.0), ((36, 34, 140, 138), 35, 139, 144015.1679),
                                                 ((36, 35, 139, 139), 35.5, 139, 55472.5798), ((35, 35, 140, 139), 35, 139.5, 45644.0848),
                                                 ((40, 30, -170, 170), 35, 180, 1090283.3378)] {
        let circle = mappedPlacemark(of: MapItem(35, region: MapItemRegion(edges.0, edges.1, edges.2, edges.3)))?.region as! CLCircularRegion
        precondition(circle.center.latitude == latitude && circle.center.longitude == longitude, "\(circle)")
        precondition(abs(circle.radius - radius) < 0.01, "\(circle.radius) is not \(radius)")
        precondition(circle.identifier == String(format: "<%+.8f,%+.8f> radius %.2f", latitude, longitude, radius), circle.identifier)
    }
    precondition(archived(placemark).0.country == "Perú")
}

func testGeocoder() {
    let geocoder = CLGeocoder()
    var failures: [Int] = []
    func note(_ placemarks: [CLPlacemark]?, _ error: (any Error)?) {
        precondition(placemarks == nil && (error as NSError?)?.domain == kCLErrorDomain)
        failures.append((error as NSError?)!.code)
    }
    geocoder.geocodeAddressString("1 Infinite Loop", completionHandler: note)
    precondition(geocoder.isGeocoding && failures.isEmpty)
    wait { failures == [2] }
    precondition(!geocoder.isGeocoding)
    geocoder.geocodeAddressString("", completionHandler: note)
    wait { failures == [2, 8] }
    geocoder.reverseGeocodeLocation(CLLocation(latitude: 1, longitude: 2), completionHandler: note)
    geocoder.cancelGeocode()
    wait { failures == [2, 8, 10] }
}

final class Listener: NSObject, CLLocationManagerDelegate {
    var log: [String] = []
    var locations: [CLLocation] = []
    func take() -> [String] {
        defer { log = [] }
        return log
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        precondition(Thread.isMainThread)
        log.append("authorization \(manager.authorizationStatus.rawValue)")
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        self.locations += locations
        log.append("location \(locations[0].coordinate.latitude)")
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) { log.append("error \((error as NSError).code)") }
    func locationManager(_ manager: CLLocationManager, didStartMonitoringFor region: CLRegion) { log.append("monitoring \(region.identifier)") }
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) { log.append("enter \(region.identifier)") }
    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) { log.append("exit \(region.identifier)") }
    func locationManager(_ manager: CLLocationManager, didDetermineState state: CLRegionState, for region: CLRegion) {
        log.append("state \(state.rawValue)")
    }
    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: any Error) {
        log.append("monitoring error \((error as NSError).code)")
    }
    func locationManager(_ manager: CLLocationManager, didFailRangingFor constraint: CLBeaconIdentityConstraint, error: any Error) {
        log.append("ranging error \((error as NSError).code)")
    }
}

func testManager() {
    let manager = CLLocationManager(), listener = Listener()
    // As the system's library answers on macOS 27.
    precondition(manager.desiredAccuracy == -1 && manager.distanceFilter == -1 && manager.headingFilter == 1)
    precondition(manager.headingOrientation == .portrait && manager.activityType == .other && !manager.allowsBackgroundLocationUpdates)
    precondition(manager.maximumRegionMonitoringDistance == 2_128_000 && manager.monitoredRegions.isEmpty && manager.location == nil)
    precondition(manager.accuracyAuthorization == .fullAccuracy && manager.heading == nil)
    precondition(CLLocationManager.locationServicesEnabled() && !CLLocationManager.headingAvailable() && !CLLocationManager.isRangingAvailable())
    precondition(CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) && CLLocationManager.isMonitoringAvailable(for: CLRegion.self))
    precondition(!CLLocationManager.isMonitoringAvailable(for: CLBeaconRegion.self) && !CLLocationManager.isMonitoringAvailable(for: NSString.self))

    // A delegate hears the authorization, though nothing changed.
    precondition(manager.authorizationStatus == .notDetermined)
    manager.delegate = listener
    precondition(manager.delegate === listener && listener.log.isEmpty)
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["authorization 0"])
    let home = CLCircularRegion(center: CLLocationCoordinate2D(latitude: 10, longitude: 20), radius: 1000, identifier: "home")
    manager.startMonitoring(for: home)
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["monitoring error 4"])

    // Updates ask the person, and begin when they agree.
    move(10, 20)
    manager.startUpdatingLocation()
    wait { listener.log.count == 2 }
    precondition(listener.take() == ["authorization \(allowed)", "location 10.0"] && accuracy() == 0)
    let found = listener.locations[0]
    precondition(found.coordinate.longitude == 20 && found.altitude == 20 && found.horizontalAccuracy == 5 && found.course == 90 && found.speed == -1)
    precondition(found.timestamp == Date(timeIntervalSince1970: 1000) && manager.location?.coordinate.latitude == 10)

    // Only movements beyond the filter.
    manager.distanceFilter = 500
    move(10.001, 20)
    settle()
    move(10.01, 20)
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["location 10.01"])
    fail()
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["error 0"])
    manager.stopUpdatingLocation()
    precondition(accuracy() == -1)

    // One location.
    manager.requestLocation()
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["location 10.01"] && accuracy() == -1)

    // Regions tell of crossings only.
    manager.startMonitoring(for: home)
    settle()
    precondition(listener.take() == ["monitoring home"] && manager.monitoredRegions == [home] && CLLocationManager().monitoredRegions == [home])
    move(10, 20)
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["state 1", "enter home"])
    manager.requestState(for: home)
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["state 1"])
    move(11, 20)
    wait { listener.log.count == 2 }
    precondition(listener.take() == ["state 2", "exit home"])
    manager.stopMonitoring(for: home)
    precondition(manager.monitoredRegions.isEmpty && accuracy() == -1)

    manager.startRangingBeacons(satisfying: CLBeaconIdentityConstraint(uuid: UUID()))
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["ranging error 16"])
}

func testMonitor() {
    var events: [__CLMonitoringEvent] = [], monitor: __CLMonitor?
    let configuration = __CLMonitorConfiguration.config(withMonitorName: "Places", queue: .main) { events.append($1) }
    __CLMonitor.__request(with: configuration) { monitor = $0 }
    wait { monitor != nil }
    precondition(monitor!.name == "Places" && monitor!.monitoredIdentifiers.isEmpty)
    // The device is at 11, 20.
    monitor!.addCondition(forMonitoring: __CLCircularGeographicCondition(center: CLLocationCoordinate2D(latitude: 11, longitude: 20), radius: 50), identifier: "here")
    wait { events.count == 1 }
    precondition(events[0].identifier == "here" && events[0].state.rawValue == 1 && abs(events[0].date.timeIntervalSinceNow) < 60)
    precondition(monitor!.monitoredIdentifiers == ["here"] && monitor!.monitoringRecord(forIdentifier: "here")?.lastEvent.state.rawValue == 1)
    move(12, 20)
    wait { events.count == 2 }
    precondition(events[1].state.rawValue == 2 && archived(events[1]).0.identifier == "here")
    monitor!.addCondition(forMonitoring: __CLBeaconIdentityCondition(uuid: UUID()), identifier: "beacon")
    wait { events.count == 3 }
    precondition(events[2].conditionUnsupported && events[2].state.rawValue == 0)
    monitor!.removeConditionFromMonitoring(withIdentifier: "here")
    precondition(monitor!.monitoredIdentifiers == ["beacon"] && monitor!.monitoringRecord(forIdentifier: "here") == nil)
}

func testUpdaterAndRefusal() {
    var updates: [__CLUpdate] = []
    let updater = __CLLocationUpdater.__live(with: .main) { updates.append($0!) }!
    wait { !updates.isEmpty }
    precondition(updates[0].location?.coordinate.latitude == 12 && !updates[0].authorizationDenied)
    let manager = CLLocationManager(), listener = Listener()
    manager.delegate = listener
    manager.startUpdatingLocation()
    wait { listener.log.count == 2 }
    precondition(Set(listener.take()) == ["authorization \(allowed)", "location 12.0"])
    // The person changes their mind.
    changePermission(1)
    wait { listener.log.count == 2 && updates.count == 2 }
    precondition(listener.take() == ["authorization 2", "error 1"] && manager.location == nil && accuracy() == -1)
    precondition(updates[1].authorizationDenied && updates[1].locationUnavailable && updates[1].location == nil)
    updater.invalidate()
    manager.startUpdatingLocation()
    wait { !listener.log.isEmpty }
    precondition(listener.take() == ["error 1"])
}

/// Members no header declares, as macOS 27.0 has them.
func testHiddenMembers() {
    typealias Status = @convention(c) (AnyClass, Selector, NSString?) -> Int32
    let selector = NSSelectorFromString("authorizationStatusForBundleIdentifier:")
    let status = unsafeBitCast((CLLocationManager.self as AnyObject).method(for: selector), to: Status.self)
    precondition(status(CLLocationManager.self, selector, "com.example.none") == 0 && status(CLLocationManager.self, selector, nil) == 0)
    precondition(CLLocationManager.instancesRespond(to: NSSelectorFromString("initWithEffectiveBundleIdentifier:delegate:onQueue:")))
    precondition(CLLocationManager().value(forKey: "_limitsPrecision") as? Bool == false)
}

testHiddenMembers()
testRegions()
testConditions()
testValues()
testGeocoder()
testManager()
testMonitor()
testUpdaterAndRefusal()
print("CoreLocation tests passed")
