import AppSupport
import Foundation
import MobileTimerPrivate

@objc @implementation
extension WorldClockCity {
    let alCity: ALCity?
    /// The values of the person's own city.
    private final let own: [String: String]

    private enum Kind { static let own = 1, known = 2 }

    @objc(privateInitWithCity:values:)
    private init(city: ALCity?, values: [String: String]) {
        (alCity, own) = (city, values)
        super.init()
    }
    @objc(initWithALCity:)
    convenience init(alCity city: ALCity) { self.init(city: city, values: [:]) }
    @objc(initWithALCityIdentifier:)
    convenience init?(alCityIdentifier identifier: Int32) {
        guard let city = ALCityManager.shared().cities(withIdentifiers: [identifier]).first else { return nil }
        self.init(alCity: city)
    }
    @objc(initWithTimeZone:countryCode:name:countryName:unlocalizedName:unlocalizedCountryName:)
    convenience init(timeZone: String?, countryCode: String?, name: String?, countryName: String?, unlocalizedName: String?, unlocalizedCountryName: String?) {
        let values = [
            "timeZone": timeZone, "countryCode": countryCode, "name": name, "countryName": countryName, "unlocalizedName": unlocalizedName,
            "unlocalizedCountryName": unlocalizedCountryName,
        ]
        self.init(city: nil, values: values.compactMapValues { $0 })
    }
    @objc(initWithProperties:)
    convenience init?(properties: [String: Any]?) {
        guard let city = properties?["city"] as? [String: Any] else { return nil }
        switch properties?["type"] as? Int {
        case Kind.known: self.init(alCity: ALCity(properties: city))
        case Kind.own: self.init(city: nil, values: city.compactMapValues { $0 as? String })
        default: return nil
        }
    }
    @objc(isWorldClockCityProperties:)
    class func isWorldClockCityProperties(_ properties: [String: Any]?) -> Bool { properties?["city"] is [String: Any] && properties?["type"] is Int }

    var properties: [String: Any] {
        guard let alCity else { return ["type": Kind.own, "city": own] }
        return ["type": Kind.known, "city": alCity.properties, "languageCode": Locale.current.language.languageCode?.identifier ?? "en"]
    }
    var alCityId: NSNumber? { alCity.map { NSNumber(value: $0.identifier) } }
    var timeZone: String? { alCity.map(\.timeZone) ?? own["timeZone"] }
    var name: String? { alCity.map(\.name) ?? own["name"] }
    var countryName: String? { alCity.map(\.countryName) ?? own["countryName"] }
    var unlocalizedCityName: String? { alCity.map(\.unlocalizedName) ?? own["unlocalizedName"] }
    var unlocalizedCountryName: String? { alCity.map(\.unlocalizedCountryName) ?? own["unlocalizedCountryName"] }
    var countryCode: String? { alCity.map(\.localeCode) ?? own["countryCode"] }
    var idUrl: URL? {
        let query = alCityId.map { "alcid=\($0)" } ?? "ccid=" + [timeZone, countryCode, unlocalizedCityName].map { $0 ?? "" }.joined(separator: "$")
        return query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed).flatMap { URL(string: "x-apple-clock:world-clock?" + $0) }
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? WorldClockCity else { return false }
        return alCityId == other.alCityId && own == other.own
    }
    public override var hash: Int { alCity.hashValue ^ own.hashValue }
    public override var description: String { "<WorldClockCity: \(name ?? ""), \(timeZone ?? "")>" }
}

private nonisolated(unsafe) let manager = WorldClockManager()
private enum Key { static let cities = "cities", modified = "citiesLastModified", hasDefaults = "defaultCitiesAdded" }
/// Holds the list, because a class can't have a stored property of another module's type.
private final class CityBox { var list = ShortList<WorldClockCity>(limit: WorldClockMaximumCount) }

@objc @implementation
extension WorldClockManager {
    private final let box = CityBox()
    private final var modified: NSDate?
    var lastModified: Date? { get { modified as Date? } set { modified = newValue as NSDate? } }

    @objc(sharedManager)
    class func shared() -> Self { unsafeDowncast(manager, to: self) }

    var cities: [WorldClockCity] { box.list.items }
    func loadCities() {
        let defaults = UserDefaults.standard
        let saved = defaults.array(forKey: Key.cities) as? [[String: Any]] ?? []
        box.list = ShortList(saved.compactMap(WorldClockCity.init), limit: WorldClockMaximumCount)
        lastModified = defaults.object(forKey: Key.modified) as? Date
        guard !defaults.bool(forKey: Key.hasDefaults) else { return }
        // QUIRK: these are the first two, wherever the person is. Observed on macOS 27.0 with preferences that were empty; testCities in
        // Tests/main.swift pins it.
        for name in ["Cupertino", "New York"] {
            if let city = ALCityManager.shared().cities(matchingName: name).first(where: { $0.unlocalizedName == name }) { _ = addCity(WorldClockCity(alCity: city)) }
        }
        defaults.set(true, forKey: Key.hasDefaults)
        saveCities()
    }
    func saveCities() {
        let now = Date.now
        UserDefaults.standard.set(cities.map(\.properties), forKey: Key.cities)
        UserDefaults.standard.set(now, forKey: Key.modified)
        lastModified = now
    }
    func checkIfCitiesModified() -> Bool { UserDefaults.standard.object(forKey: Key.modified) as? Date != lastModified }

    func canAddCity() -> Bool { !box.list.isFull }
    @objc(addCity:)
    func addCity(_ city: WorldClockCity) -> UInt { UInt(box.list.add(city) ?? NSNotFound) }
    @objc(removeCity:)
    func removeCity(_ city: WorldClockCity) { box.list.remove(city) }
    @objc(removeCityAtIndex:)
    func removeCity(at index: UInt) { box.list.remove(at: Int(clamping: index)) }
    @objc(moveCityFromIndex:toIndex:)
    func moveCity(from source: UInt, to destination: UInt) { box.list.move(from: Int(clamping: source), to: Int(clamping: destination)) }
    func removeAllCities() { box.list.removeAll() }
    @objc(cityWithIdUrl:)
    func city(withIdUrl url: URL?) -> WorldClockCity? { url.flatMap { url in cities.first { $0.idUrl == url } } }

    func allCities() -> [WorldClockCity] { ALCityManager.shared().allCities().map(WorldClockCity.init) }
    @objc(citiesMatchingName:)
    func cities(matchingName name: String?) -> [WorldClockCity] { ALCityManager.shared().cities(matchingName: name).map(WorldClockCity.init) }
    @objc(citiesMatchingIdentifiers:)
    func cities(matchingIdentifiers identifiers: [Any]) -> [WorldClockCity] {
        ALCityManager.shared().cities(withIdentifiers: identifiers).map(WorldClockCity.init)
    }
}
