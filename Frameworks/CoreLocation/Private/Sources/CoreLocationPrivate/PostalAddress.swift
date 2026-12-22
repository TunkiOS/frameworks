/// The parts of an address, by the keys an address dictionary has (Contacts' and Address Book's, and the ones Core
/// Location adds).
public struct PostalAddress: Equatable, Sendable {
    /// The parts, in the order they are listed here.
    public enum Part: String, CaseIterable, Sendable {
        case name = "Name"
        case thoroughfare = "Thoroughfare"
        case subThoroughfare = "SubThoroughfare"
        case street = "Street"
        case locality = "City"
        case subLocality = "SubLocality"
        case administrativeArea = "State"
        case subAdministrativeArea = "SubAdministrativeArea"
        case postalCode = "ZIP"
        case country = "Country"
        case countryCode = "CountryCode"
        case inlandWater = "InlandWater"
        case ocean = "Ocean"
    }

    public private(set) var parts: [Part: String] = [:]

    public init() {}

    /// The parts that a dictionary has text for.
    public init(value: (String) -> String?) {
        for part in Part.allCases { self[part] = value(part.rawValue) }
    }

    /// A part's text; nil when it has none, or an empty one.
    public subscript(part: Part) -> String? {
        get { parts[part] }
        set { parts[part] = newValue?.isEmpty == true ? nil : newValue }
    }

    /// The name, or else the street, city or country, whichever is the first there is.
    public var name: String? {
        self[.name] ?? self[.street] ?? self[.subLocality] ?? self[.locality] ?? self[.administrativeArea] ?? self[.country]
    }
}
