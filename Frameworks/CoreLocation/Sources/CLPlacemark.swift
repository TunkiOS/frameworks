import CoreLocationPrivate
import Foundation

/// What a placemark says about a place.
final class PlacemarkContents {
    var location: CLLocation?
    var region: CLRegion?
    var timeZone: NSTimeZone?
    var addressDictionary: NSDictionary?
    var areasOfInterest: [String]?
    /// Contacts' form of the address.
    var postalAddress: NSObject?

    /// The dictionary's parts.
    var address: PostalAddress { PostalAddress { addressDictionary?[$0] as? String } }
}

@objc @implementation
extension CLPlacemark {
    @nonobjc final var contents = PlacemarkContents()

    public override init() { super.init() }

    @objc(initWithPlacemark:)
    public init(placemark: CLPlacemark) {
        super.init()
        contents = placemark.contents
    }

    var location: CLLocation? { contents.location }
    var region: CLRegion? { contents.region }
    var timeZone: TimeZone? { contents.timeZone as TimeZone? }
    var name: String? { contents.address.name }
    var thoroughfare: String? { contents.address[.thoroughfare] }
    var subThoroughfare: String? { contents.address[.subThoroughfare] }
    var locality: String? { contents.address[.locality] }
    var subLocality: String? { contents.address[.subLocality] }
    var administrativeArea: String? { contents.address[.administrativeArea] }
    var subAdministrativeArea: String? { contents.address[.subAdministrativeArea] }
    var postalCode: String? { contents.address[.postalCode] }
    @objc(ISOcountryCode) var isoCountryCode: String? { contents.address[.countryCode] }
    var country: String? { contents.address[.country] }
    var inlandWater: String? { contents.address[.inlandWater] }
    var ocean: String? { contents.address[.ocean] }
    var areasOfInterest: [String]? { contents.areasOfInterest }
    var addressDictionary: [AnyHashable: Any]? { contents.addressDictionary as? [AnyHashable: Any] }

    /// A placemark doesn't change, so it is its own copy.
    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any { self }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(contents.location, forKey: "location")
        coder.encode(contents.region, forKey: "region")
        coder.encode(contents.timeZone, forKey: "timeZone")
        coder.encode(contents.addressDictionary, forKey: "addressDictionary")
        coder.encode(contents.areasOfInterest.map { $0 as NSArray }, forKey: "areasOfInterest")
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        contents.location = coder.decodeObject(of: CLLocation.self, forKey: "location")
        contents.region = coder.decodeObject(of: CLRegion.self, forKey: "region")
        contents.timeZone = coder.decodeObject(of: NSTimeZone.self, forKey: "timeZone")
        contents.addressDictionary = coder.decodeObject(of: [NSDictionary.self, NSArray.self, NSString.self], forKey: "addressDictionary") as? NSDictionary
        contents.areasOfInterest = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: "areasOfInterest") as? [String]
    }

    public override var description: String {
        [contents.address.name, contents.location?.description].compactMap { $0 }.joined(separator: " @ ")
    }
}

// What CLPlacemarkAdditions.m calls.

@_cdecl("CLPlacemarkFill")
func fill(_ placemark: CLPlacemark, _ location: CLLocation?, _ address: NSDictionary?, _ region: CLRegion?, _ areas: NSArray?,
          _ timeZone: NSTimeZone?) {
    let contents = PlacemarkContents()
    (contents.location, contents.addressDictionary, contents.region) = (location, address, region)
    contents.areasOfInterest = areas as? [String]
    contents.timeZone = timeZone
    placemark.contents = contents
}

@_cdecl("CLPlacemarkPostalAddress")
func postalAddress(of placemark: CLPlacemark) -> NSObject? { placemark.contents.postalAddress }
