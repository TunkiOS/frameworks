import Foundation
import Testing
@testable import MobileWiFiPrivate

@Test func networkRecordState() {
    let network = WiFiNetworkState(record: ["SSID": Data("network".utf8), "CAPABILITIES": 0x10])
    #expect(network.name as String? == "network")
    #expect(network.requiresPassword)
    #expect(network.password == nil)
    network.password = "secret"
    #expect(network.password == "secret")
    network.password = nil
    #expect(network.password == nil)
    let date = NSDate(timeIntervalSince1970: 10)
    network.setDate(date, kind: 1)
    #expect(network.date(kind: 1) == date)
    network.setDate(nil, kind: 1)
    #expect(network.date(kind: 1) == nil)
}
