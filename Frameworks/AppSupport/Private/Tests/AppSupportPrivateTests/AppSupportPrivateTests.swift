import Foundation
import Testing
@testable import AppSupportPrivate

private let table = """
# A comment
GB\t+513030-0000731\tEurope/London
DE\t+5230+01322\tEurope/Berlin\tmost of Germany
AR\t-3436-05827\tAmerica/Argentina/Buenos_Aires\tBuenos Aires (BA, CF)
SJ\t+7800+01600\tArctic/Longyearbyen
JP\t+353916+1394441\tAsia/Tokyo
FR\t+4852+00220\tEurope/Paris
CR\t+0956-08405\tAmerica/Costa_Rica
BR\t-2332-04637\tAmerica/Sao_Paulo
broken line
XX\t+12\tNo/Place
"""
private let catalog = PlaceCatalog(zoneTable: table) { ["DE": ["Germany", "Deutschland"], "JP": ["Japan"], "GB": ["United Kingdom"], "US": ["United States"]][$0] ?? [$0] }
private func names(_ places: [Place]) -> [String] { places.map(\.name) }

@Suite struct PlaceTests {
    @Test func lines() {
        let place = Place(line: "AR\t-3436-05827\tAmerica/Argentina/Buenos_Aires\tBuenos Aires (BA, CF)")
        #expect(place == Place("Buenos Aires", "AR", "America/Argentina/Buenos_Aires", -34.6, -58.45))
        let tokyo = Place(line: "JP\t+353916+1394441\tAsia/Tokyo")
        #expect(tokyo.map { abs($0.latitude - 35.6544) < 0.001 && abs($0.longitude - 139.7447) < 0.001 } == true)
        for line in ["", "#GB\t+5130-00007\tA/B", "GB\t+5130\tA/B", "GB\t+51x0-00007\tA/B", "GB\t+5130-00007"] { #expect(Place(line: line[...]) == nil) }
    }
    @Test func numbers() {
        // They are kept by programs, so they never change.
        #expect(Place("London", "GB", "Europe/London", 0, 0).number == 2065531453)
        #expect(Set(catalog.places.map(\.number)).count == catalog.places.count && catalog.places.allSatisfy { $0.number > 0 })
        let london = catalog.places.first { $0.name == "London" }!
        #expect(catalog.numbered([Int(london.number), 5]) == [london])
    }
}

@Suite struct PlaceCatalogTests {
    @Test func places() {
        #expect(catalog.places.filter { $0.name == "London" }.count == 1 && !catalog.places.contains { $0.name == "Sao Paulo" })
        #expect(names(catalog.places).prefix(3) == ["Abu Dhabi", "Alexandria", "Ankara"])
        #expect(names(catalog.onTheMap) == ["San Francisco", "New York", "London", "Paris", "Moscow", "Beijing", "Tokyo", "Sydney"])
    }
    @Test func matches() {
        #expect(names(catalog.matching("lon")) == ["London", "Longyearbyen"] && names(catalog.matching("LOND")) == ["London"])
        #expect(names(catalog.matching("francisco")) == ["San Francisco"] && names(catalog.matching("york new")) == ["New York"])
        #expect(names(catalog.matching("germ")) == ["Berlin", "Frankfurt", "Hamburg", "Munich"] && names(catalog.matching("deutsch")) == names(catalog.matching("germ")))
        #expect(names(catalog.matching("são")) == ["São Paulo"] && names(catalog.matching("SAO")) == ["São Paulo"])
        for text in ["", " ", "zzzz", "many", "tokyo japan"] { #expect(catalog.matching(text).isEmpty) }
    }
    @Test func zones() {
        #expect(names(catalog.inZone("Asia/Tokyo")) == ["Kyoto", "Osaka", "Tokyo"] && names(catalog.inZone("Japan")) == ["Kyoto", "Osaka", "Tokyo"])
        #expect(catalog.main(zone: "America/Los_Angeles")?.name == "Cupertino" && catalog.main(zone: "US/Pacific")?.name == "Cupertino")
        #expect(catalog.main(zone: "Asia/Calcutta")?.name == "Mumbai" && catalog.main(zone: "Asia/Tokyo")?.name == "Tokyo")
        #expect(catalog.main(zone: "Europe/Berlin", country: "DE")?.name == "Berlin" && catalog.main(zone: "Europe/Berlin", country: "JP")?.name == "Berlin")
        #expect(catalog.main(zone: "GMT") == nil)
    }
    @Test func countries() {
        #expect(names(catalog.main(country: "US")) == ["Cupertino", "New York"] && names(catalog.main(country: "JP")) == ["Tokyo"])
        #expect(names(catalog.main(country: "FR")) == ["Paris"] && catalog.main(country: "XX").isEmpty)
    }
    @Test func machine() {
        guard FileManager.default.fileExists(atPath: "/usr/share/zoneinfo/zone.tab") else { return }
        let places = PlaceCatalog { [$0] }.places
        #expect(places.count > 400 && places.contains { $0.name == "Reykjavik" })
    }
}
