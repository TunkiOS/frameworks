import Testing
@testable import CoreWLANPrivate

@Suite struct ScanAndEventTests {
    private func record(_ ssid: String, _ bssid: String, rssi: Int, security: WiFiSecurityLevel = .wpa2Personal) -> ScanRecord {
        ScanRecord(ssid: ssid, bssid: bssid, rssi: rssi, channel: 6, band: .band2GHz, security: security)
    }

    @Test func nameFilter() {
        let all = [record("a", "1", rssi: -50), record("b", "2", rssi: -60)]
        #expect(ScanResults.matching(name: nil, in: all).count == 2)
        #expect(ScanResults.matching(name: "b", in: all).map(\.bssid) == ["2"])
        #expect(ScanResults.matching(name: "z", in: all).isEmpty)
    }

    @Test func legacyScanSortsByStrengthAndFilters() {
        let all = [record("a", "AA:BB", rssi: -70), record("a", "CC:DD", rssi: -40), record("b", "EE:FF", rssi: -60)]
        #expect(ScanResults.legacy(all, ssid: nil, bssid: nil).map(\.rssi) == [-40, -60, -70])
        #expect(ScanResults.legacy(all, ssid: "a", bssid: nil).count == 2)
        #expect(ScanResults.legacy(all, ssid: nil, bssid: "aa:bb").map(\.bssid) == ["AA:BB"])
    }

    @Test func mergingKeepsTheStrongestAccessPointOfEachNetwork() {
        let all = [record("a", "1", rssi: -70), record("a", "2", rssi: -40), record("a", "3", rssi: -50, security: .open), record("b", "4", rssi: -80)]
        let merged = ScanResults.merged(all) { $0 }
        #expect(merged.map(\.bssid) == ["2", "3", "4"])
    }

    @Test func snapshotsTurnIntoEvents() {
        let off = LinkSnapshot()
        let joined = LinkSnapshot(power: true, ssid: "home", bssid: "aa", rssi: -50)
        #expect(LinkEvent.events(from: off, to: off).isEmpty)
        #expect(LinkEvent.events(from: off, to: joined) == [.power, .ssid, .bssid, .link, .linkQuality(rssi: -50)])
        let louder = LinkSnapshot(power: true, ssid: "home", bssid: "aa", rssi: -40)
        #expect(LinkEvent.events(from: joined, to: louder) == [.linkQuality(rssi: -40)])
        #expect(LinkEvent.events(from: louder, to: LinkSnapshot(power: true, ssid: nil, bssid: nil, rssi: 0)) == [.ssid, .bssid, .link])
    }

    @Test func eventNamesAndTypes() {
        #expect(LinkEvent.power.eventTypeNumber == 1 && LinkEvent.scanCache.eventTypeNumber == 8)
        #expect(LinkEvent.link.notificationNames == ["CWLinkDidChangeNotification", "kCWLinkDidChangeNotification"])
        #expect(LinkEvent.linkQuality(rssi: 1).notificationNames == ["CWLinkQualityDidChangeNotification"])
    }
}
