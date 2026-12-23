import Foundation

/// Finds cities.
public struct PlaceCatalog: Sendable {
    /// By name.
    public let places: [Place]
    /// The names of a country: in English and in the person's language, say.
    private let countryNames: @Sendable (String) -> [String]

    /// `zoneTable` is the text of the time zone database's zone.tab. Each of its zones gives a city, if there isn't one with that name.
    public init(zoneTable: String, countryNames: @escaping @Sendable (String) -> [String]) {
        let known = Place.known, names = Set(known.map { $0.zone + "/" + Self.plain($0.name) })
        let named = zoneTable.split(whereSeparator: \.isNewline).compactMap(Place.init(line:)).filter { !names.contains($0.zone + "/" + Self.plain($0.name)) }
        places = (known + named).sorted { (Self.plain($0.name), $0.zone) < (Self.plain($1.name), $1.zone) }
        self.countryNames = countryNames
    }

    /// The cities of this machine's time zones.
    public init(countryNames: @escaping @Sendable (String) -> [String]) {
        self.init(zoneTable: (try? String(contentsOfFile: "/usr/share/zoneinfo/zone.tab", encoding: .utf8)) ?? "", countryNames: countryNames)
    }

    /// Those whose name or country has a word that begins with each word of the text.
    ///
    /// QUIRK: the words can be in any order, but not some of the name and some of the country. As Apple's on macOS 27.0; `matches` pins it.
    public func matching(_ text: String) -> [Place] {
        let wanted = Self.words(text)
        guard !wanted.isEmpty else { return [] }
        func fits(_ name: String) -> Bool {
            let words = Self.words(name)
            return wanted.allSatisfy { wanted in words.contains { $0.hasPrefix(wanted) } }
        }
        var countries: [String: Bool] = [:]
        return places.filter { place in
            if fits(place.name) { return true }
            if let known = countries[place.country] { return known }
            let fits = countryNames(place.country).contains(where: fits)
            countries[place.country] = fits
            return fits
        }
    }

    public func numbered(_ numbers: [Int]) -> [Place] { places.filter { numbers.contains(Int($0.number)) } }

    public func inZone(_ zone: String) -> [Place] {
        let zone = Place.formerZones[zone] ?? zone
        return places.filter { (Place.formerZones[$0.zone] ?? $0.zone) == zone }
    }

    /// The main ones of a country, or else one of its time zones' cities.
    public func main(country: String) -> [Place] {
        let all = places.filter { $0.country == country }, main = all.filter(\.isMain)
        guard main.isEmpty else { return main }
        return Array((all.filter(Self.namesItsZone) + all).prefix(1))
    }

    /// The main one of a time zone, in a country if there is one there.
    public func main(zone: String, country: String? = nil) -> Place? {
        let all = inZone(zone), local = all.filter { $0.country == country }, some = local.isEmpty ? all : local
        return some.first(where: \.isMain) ?? some.first(where: Self.namesItsZone) ?? some.first
    }

    public var onTheMap: [Place] { Place.onTheMap.compactMap { name in places.first { $0.name == name } } }

    private static func namesItsZone(_ place: Place) -> Bool {
        place.zone.split(separator: "/").last.map { plain($0.replacingOccurrences(of: "_", with: " ")) } == plain(place.name)
    }
    private static func plain(_ name: String) -> String { name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }
    private static func words(_ name: String) -> [String] { plain(name).split { !$0.isLetter && !$0.isNumber }.map(String.init) }
}
