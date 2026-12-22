import CoreLocationPrivate
import Foundation

/// What the classes share: the connection to the platform, and values in the framework's types.
enum Shared {
    /// Where the program's defaults keep that it may know its location always, which the platform doesn't say.
    private static let alwaysKey = "CoreLocationAuthorizedAlways"

    #if os(macOS)
    // A Mac's programs are only ever authorized for always.
    static let service = LocationService(backend: PlatformLocation.shared, hasWhenInUse: false)
    #else
    static let service = LocationService(backend: PlatformLocation.shared, isAlways: UserDefaults.standard.bool(forKey: alwaysKey)) {
        UserDefaults.standard.set($0, forKey: alwaysKey)
    }
    #endif

    static func error(_ code: CLError.Code) -> NSError { NSError(domain: kCLErrorDomain, code: code.rawValue) }

    static func distance(_ from: CLLocationCoordinate2D, _ to: CLLocationCoordinate2D) -> CLLocationDistance {
        CLLocation(latitude: from.latitude, longitude: from.longitude).distance(from: CLLocation(latitude: to.latitude, longitude: to.longitude))
    }

    /// The distance from a position to a place.
    static func distance(_ fix: Fix, _ latitude: Double, _ longitude: Double) -> CLLocationDistance {
        distance(fix.coordinate, CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
    }
}

extension Fix {
    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }

    /// The position as a location. One whose error is not known is taken to be right to a kilometer.
    var location: CLLocation {
        let error = accuracy ?? kCLLocationAccuracyKilometer
        return CLLocation(coordinate: coordinate, altitude: altitude ?? 0, horizontalAccuracy: error,
                          verticalAccuracy: altitude == nil ? -1 : error, course: course ?? -1, speed: speed ?? -1,
                          timestamp: Date(timeIntervalSince1970: time))
    }
}

/// Makes an object of a class whose initializer programs can't use.
func make<Object: NSObject>(_ type: Object.Type) -> Object { unsafeDowncast((type as NSObject.Type).init(), to: type) }
