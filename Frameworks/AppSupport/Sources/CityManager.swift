import AppSupportPrivate
import Foundation

private nonisolated(unsafe) let manager = ALCityManager()

private func countryName(_ code: String, _ locale: Locale) -> String { locale.localizedString(forRegionCode: code) ?? code }
private let english = Locale(identifier: "en_US")
private let catalog = PlaceCatalog { [countryName($0, english), countryName($0, .current)] }

private extension ALCity {
    convenience init(_ place: Place) {
        self.init()
        (name, unlocalizedName) = (place.name, place.name)
        (countryName, unlocalizedCountryName) = (AppSupport.countryName(place.country, .current), AppSupport.countryName(place.country, english))
        (localeCode, timeZone, identifier) = (place.country, place.zone, place.number)
        (latitude, longitude) = (Float(place.latitude), Float(place.longitude))
        // Singapore, say.
        displayNameIncludingCountryShowsOnlyCountry = unlocalizedName == unlocalizedCountryName
    }
}

@objc @implementation
extension ALCityManager {
    @objc(sharedManager)
    class func shared() -> Self { unsafeDowncast(manager, to: self) }

    func allCities() -> [ALCity] { catalog.places.map(ALCity.init) }
    @objc(citiesMatchingName:)
    func cities(matchingName name: String?) -> [ALCity] { catalog.matching(name ?? "").map(ALCity.init) }
    @objc(citiesWithIdentifiers:)
    func cities(withIdentifiers identifiers: [Any]) -> [ALCity] {
        catalog.numbered(identifiers.compactMap { ($0 as? NSNumber)?.intValue ?? ($0 as? String).flatMap { Int($0) } }).map(ALCity.init)
    }
    @objc(citiesWithTimeZone:)
    func cities(with timeZone: TimeZone?) -> [ALCity] { (timeZone.map { catalog.inZone($0.identifier) } ?? []).map(ALCity.init) }

    func defaultCitiesShownInWorldClock() -> [ALCity] { catalog.onTheMap.map(ALCity.init) }
    @objc(defaultCitiesForLocaleCode:)
    func defaultCities(forLocaleCode localeCode: String?) -> [ALCity] { (region(localeCode).map(catalog.main(country:)) ?? []).map(ALCity.init) }
    @objc(defaultCityForTimeZone:)
    func defaultCity(for timeZone: TimeZone?) -> ALCity? { defaultCity(for: timeZone, localeCode: nil) }
    @objc(defaultCityForTimeZone:localeCode:)
    func defaultCity(for timeZone: TimeZone?, localeCode: String?) -> ALCity? {
        timeZone.flatMap { catalog.main(zone: $0.identifier, country: region(localeCode)) }.map(ALCity.init)
    }

    /// "US" of both "US" and "en_US".
    private final func region(_ code: String?) -> String? {
        code.flatMap { $0.contains { $0 == "_" || $0 == "-" } ? Locale(identifier: $0).region?.identifier : $0 }
    }
}
