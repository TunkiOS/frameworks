import _LocationEssentials
import Foundation

func near(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 0.001 }

// Coordinates and constants.
precondition(CLLocationCoordinate2DIsValid(CLLocationCoordinate2DMake(90, -180)))
precondition(!CLLocationCoordinate2DIsValid(kCLLocationCoordinate2DInvalid))
precondition(kCLLocationCoordinate2DInvalid.latitude == -180 && kCLLocationCoordinate2DInvalid.longitude == -180)
precondition(kCLLocationAccuracyBest == -1 && kCLLocationAccuracyBestForNavigation == -2 && kCLLocationAccuracyKilometer == 1000)
precondition(kCLDistanceFilterNone == -1 && CLLocationDistanceMax == .greatestFiniteMagnitude)

// What a location says when only its coordinate is given.
let plain = CLLocation(latitude: 1.5, longitude: -2.25)
precondition(plain.coordinate.latitude == 1.5 && plain.coordinate.longitude == -2.25)
precondition(plain.altitude == 0 && plain.horizontalAccuracy == 0 && plain.verticalAccuracy == -1)
precondition(plain.course == -1 && plain.courseAccuracy == -1 && plain.speed == -1 && plain.speedAccuracy == -1)
precondition(plain.floor == nil && abs(plain.timestamp.timeIntervalSinceNow) < 60)
precondition(plain.sourceInformation?.isSimulatedBySoftware == false && plain.sourceInformation?.isProducedByAccessory == false)
precondition(CLLocation().coordinate.latitude == 0)

let time = Date(timeIntervalSince1970: 1000)
let place = CLLocationCoordinate2D(latitude: 37.3, longitude: -122)
let still = CLLocation(coordinate: place, altitude: 10, horizontalAccuracy: 5, verticalAccuracy: 6, timestamp: time)
precondition(still.altitude == 10 && still.horizontalAccuracy == 5 && still.verticalAccuracy == 6 && still.course == -1 && still.timestamp == time)
let moving = CLLocation(coordinate: place, altitude: 10, horizontalAccuracy: 5, verticalAccuracy: 6, course: 90, speed: 3, timestamp: time)
precondition(moving.course == 90 && moving.speed == 3 && moving.courseAccuracy == -1 && moving.speedAccuracy == -1)
let full = CLLocation(coordinate: place, altitude: 10, horizontalAccuracy: 5, verticalAccuracy: 6, course: 90, courseAccuracy: 1, speed: 3,
                      speedAccuracy: 0.5, timestamp: time,
                      sourceInfo: CLLocationSourceInformation(softwareSimulationState: true, andExternalAccessoryState: false))
precondition(full.courseAccuracy == 1 && full.speedAccuracy == 0.5 && full.sourceInformation?.isSimulatedBySoftware == true)
precondition(full.description.hasPrefix("<+37.30000000,-122.00000000> +/- 5.00m (speed 3.00 mps / course 90.00) @ "))

// Distances, in both directions and by the old name.
let near37 = CLLocation(latitude: 37.4, longitude: -122.1)
precondition(near(full.distance(from: near37), 14201.343) && near(near37.distance(from: full), 14201.343))
precondition(near(CLLocation(latitude: 51.5, longitude: -0.12).distance(from: CLLocation(latitude: 48.85, longitude: 2.35)), 343492.8152))

// Locations are equal only to themselves, and a copy is another.
let copy = full.copy() as! CLLocation
precondition(copy !== full && copy != full && copy.speedAccuracy == 0.5 && copy.timestamp == time)

// Archives.
func archived<T: NSObject & NSSecureCoding>(_ object: T) throws -> (T, [String: Any]) {
    let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    let objects = (try PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any])["$objects"] as! [Any]
    return (try NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!, objects[1] as! [String: Any])
}
let (back, keys) = try archived(full)
precondition(back.description == full.description && back.altitude == 10 && back.verticalAccuracy == 6 && back.courseAccuracy == 1)
precondition(back.timestamp == time && back.floor == nil && back.sourceInformation?.isSimulatedBySoftware == true)
precondition(keys["kCLLocationCodingKeyCoordinateLatitude"] as? Double == 37.3 && keys["kCLLocationCodingKeyFloor"] as? Int == 2147483647)
precondition(keys["kCLLocationCodingKeyTimestamp"] as? Double == -978306200 && keys["kCLLocationCodingKeySimulationParams"] != nil)

let archiver = NSKeyedArchiver(requiringSecureCoding: true)
archiver.encode(-2, forKey: "kCLLocationCodingKeyFloor")
let unarchiver = try NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
let basement = CLFloor(coder: unarchiver)!
precondition(basement.level == -2 && (basement.copy() as! CLFloor).level == -2)
precondition(CLLocation(coder: unarchiver)?.floor?.level == -2)
let (floorBack, _) = try archived(basement)
precondition(floorBack.level == -2)

print("_LocationEssentials: passed")
