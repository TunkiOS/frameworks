import Foundation

@objc @implementation
extension ALCity {
    var identifier: Int32 = 0
    var name: String?
    var unlocalizedName: String?
    var countryName: String?
    var unlocalizedCountryName: String?
    var countryOverride: String?
    var unlocalizedCountryOverride: String?
    var localeCode: String?
    var timeZone: String?
    var latitude: Float = 0
    var longitude: Float = 0
    var yahooCode: String?
    var displayNameIncludingCountryShowsOnlyCountry = false

    public override init() { super.init() }
    @objc(initWithProperties:)
    convenience init(properties: [String: Any]?) {
        self.init()
        func text(_ key: String) -> String? { properties?[key] as? String }
        func number(_ key: String) -> NSNumber? { properties?[key] as? NSNumber }
        (name, unlocalizedName) = (text("name") ?? text("unlocalizedName"), text("unlocalizedName") ?? text("name"))
        (countryName, unlocalizedCountryName) = (text("countryName") ?? text("unlocalizedCountryName"), text("unlocalizedCountryName") ?? text("countryName"))
        (countryOverride, unlocalizedCountryOverride) = (text("countryOverride"), text("unlocalizedCountryOverride"))
        (localeCode, timeZone, yahooCode) = (text("localeCode"), text("timeZone"), text("yahooCode"))
        (latitude, longitude) = (number("latitude")?.floatValue ?? 0, number("longitude")?.floatValue ?? 0)
        identifier = number("identifier")?.int32Value ?? 0
        displayNameIncludingCountryShowsOnlyCountry = number("displayNameIncludingCountryUsesOnlyCountry")?.boolValue ?? false
    }

    var properties: [String: Any] {
        let texts = [
            "name": name, "unlocalizedName": unlocalizedName, "countryName": countryName, "unlocalizedCountryName": unlocalizedCountryName, "localeCode": localeCode,
            "countryOverride": countryOverride, "unlocalizedCountryOverride": unlocalizedCountryOverride, "timeZone": timeZone, "yahooCode": yahooCode,
        ]
        let numbers: [String: Any] = [
            "identifier": identifier, "latitude": latitude, "longitude": longitude, "displayNameIncludingCountryUsesOnlyCountry": displayNameIncludingCountryShowsOnlyCountry,
        ]
        return numbers.merging(texts.compactMapValues { $0 }) { $1 }
    }
    var classicIdentifier: String? { unlocalizedName.map { name in unlocalizedCountryName.map { name + ", " + $0 } ?? name } }

    @objc(displayNameIncludingCountry:)
    func displayName(includingCountry: Bool) -> String? { displayName(includingCountry: includingCountry, withFormat: nil) }
    @objc(displayNameIncludingCountry:withFormat:)
    func displayName(includingCountry: Bool, withFormat format: String?) -> String? {
        guard includingCountry, let country = countryOverride ?? countryName else { return name }
        guard !displayNameIncludingCountryShowsOnlyCountry, let name else { return country }
        return String(format: format ?? "%@, %@", name, country)
    }

    public override func isEqual(_ object: Any?) -> Bool { (object as? ALCity)?.identifier == identifier }
    public override var hash: Int { Int(identifier) }
    public override var description: String { "<ALCity: \(displayName(includingCountry: true) ?? "") [id \(identifier)], \(timeZone ?? "")>" }
}
