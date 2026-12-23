import AppSupport
import Foundation

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
let manager = ALCityManager.shared()
func names(_ cities: [ALCity]) -> [String?] { cities.map(\.unlocalizedName) }
let isEnglish = Locale.current.language.languageCode?.identifier == "en"

func testCities() {
    let city = ALCity(properties: ["name": "Town", "timeZone": "Europe/London", "identifier": 2_000_000_001, "countryName": "Land", "unlocalizedName": "Town",
                                   "unlocalizedCountryName": "Land", "localeCode": "GB", "latitude": 1.5, "longitude": -2.5, "yahooCode": ""])
    check(city.identifier == 2_000_000_001 && city.timeZone == "Europe/London" && city.localeCode == "GB" && city.latitude == 1.5 && city.longitude == -2.5, "values")
    check(city.classicIdentifier == "Town, Land" && !city.displayNameIncludingCountryShowsOnlyCountry, "identifier")
    let copy = ALCity(properties: city.properties)
    check(copy.isEqual(city) && copy.hash == city.hash && copy.longitude == -2.5, "properties")
    copy.unlocalizedName = "Other"
    check(copy.isEqual(city), "the same number")
    copy.identifier = 5
    check(!copy.isEqual(city), "another number")
    check(Set(city.properties.keys).isSuperset(of: ["name", "timeZone", "identifier", "displayNameIncludingCountryUsesOnlyCountry"]), "keys")
}

func testDisplayNames() {
    let city = manager.defaultCity(for: TimeZone(identifier: "Asia/Tokyo"))!
    guard isEnglish else { return }
    check(city.displayName(includingCountry: true) == "Tokyo, Japan" && city.displayName(includingCountry: false) == "Tokyo", "names")
    check(city.displayName(includingCountry: true, withFormat: "%@ -- %@") == "Tokyo -- Japan", "format")
    city.countryOverride = "Place"
    check(city.displayName(includingCountry: true) == "Tokyo, Place", "override")
    city.displayNameIncludingCountryShowsOnlyCountry = true
    check(city.displayName(includingCountry: true) == "Place" && city.displayName(includingCountry: false) == "Tokyo", "only the country")
}

func testSearch() {
    let all = manager.allCities()
    check(all.count > 400 && Set(all.map(\.identifier)).count == all.count, "all cities")
    check(names(manager.cities(matchingName: "lond")) == ["London"] && names(manager.cities(matchingName: "francisco")) == ["San Francisco"], "names")
    check(names(manager.cities(matchingName: "york new")) == ["New York"] && Set(names(manager.cities(matchingName: "Lon"))) == ["London", "Longyearbyen"], "words")
    check(Set(names(manager.cities(matchingName: "germ"))).isSuperset(of: ["Berlin", "Frankfurt", "Hamburg", "Munich"]) || !isEnglish, "a country")
    for text in ["", "zzzz", "tokyo japan", nil] { check(manager.cities(matchingName: text).isEmpty, "nothing") }
    let london = manager.cities(matchingName: "london")[0]
    check(names(manager.cities(withIdentifiers: ["\(london.identifier)", "999999999"])) == ["London"], "numbers")
    check(names(manager.cities(with: TimeZone(identifier: "Europe/London"))).contains("Edinburgh"), "time zone")
}

func testDefaults() {
    func main(_ zone: String) -> String? { manager.defaultCity(for: TimeZone(identifier: zone))?.unlocalizedName }
    check(main("America/Los_Angeles") == "Cupertino" && main("Europe/London") == "London" && main("Asia/Tokyo") == "Tokyo", "zones")
    check(main("Asia/Kolkata") == "Mumbai" && main("Asia/Calcutta") == "Mumbai" && main("GMT") == nil && manager.defaultCity(for: nil) == nil, "other zones")
    check(manager.defaultCity(for: TimeZone(identifier: "Europe/Berlin"), localeCode: "DE")?.unlocalizedName == "Berlin", "zone and country")
    for code in ["US", "en_US"] { check(names(manager.defaultCities(forLocaleCode: code)) == ["Cupertino", "New York"], "United States") }
    check(names(manager.defaultCities(forLocaleCode: "JP")) == ["Tokyo"], "Japan")
    for code in ["XX", "", nil] { check(manager.defaultCities(forLocaleCode: code).isEmpty, "no country") }
    check(names(manager.defaultCitiesShownInWorldClock()) == ["San Francisco", "New York", "London", "Paris", "Moscow", "Beijing", "Tokyo", "Sydney"], "map")
}

testCities()
testDisplayNames()
testSearch()
testDefaults()
print("AppSupport tests passed")
