import Foundation

/// A stay at a place. Nothing here notices visits, so these come from archives only.
@objc @implementation
extension CLVisit {
    let coordinate: CLLocationCoordinate2D
    let horizontalAccuracy: CLLocationAccuracy
    @nonobjc private final let arrival: NSDate?
    @nonobjc private final let departure: NSDate?

    /// The distant past when the arrival is not known.
    var arrivalDate: Date { arrival.map { $0 as Date } ?? .distantPast }
    /// The distant future while the visit lasts.
    var departureDate: Date { departure.map { $0 as Date } ?? .distantFuture }

    public override init() {
        coordinate = CLLocationCoordinate2D(latitude: 0, longitude: 0)
        horizontalAccuracy = 0
        (arrival, departure) = (nil, nil)
        super.init()
    }

    /// A visit doesn't change, so it is its own copy.
    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any { self }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        coder.encode(coordinate.latitude, forKey: Key.latitude)
        coder.encode(coordinate.longitude, forKey: Key.longitude)
        coder.encode(horizontalAccuracy, forKey: Key.accuracy)
        coder.encode(arrival, forKey: Key.arrival)
        coder.encode(departure, forKey: Key.departure)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        coordinate = CLLocationCoordinate2D(latitude: coder.decodeDouble(forKey: Key.latitude), longitude: coder.decodeDouble(forKey: Key.longitude))
        horizontalAccuracy = coder.decodeDouble(forKey: Key.accuracy)
        arrival = coder.decodeObject(of: NSDate.self, forKey: Key.arrival)
        departure = coder.decodeObject(of: NSDate.self, forKey: Key.departure)
        super.init()
    }

    public override var description: String {
        String(format: "<%+.8f,%+.8f> +/- %.2fm (%@ to %@)", coordinate.latitude, coordinate.longitude, horizontalAccuracy,
               arrival?.description ?? "(null)", departure?.description ?? "(null)")
    }
}

/// As the system's library writes them.
private enum Key {
    static let latitude = "kCLVisitCodingKeyLatitude"
    static let longitude = "kCLVisitCodingKeyLongitude"
    static let accuracy = "kCLVisitCodingKeyHorizontalAccuracy"
    static let arrival = "kCLVisitCodingKeyArrivalDate"
    static let departure = "kCLVisitCodingKeyDepartureDate"
}
