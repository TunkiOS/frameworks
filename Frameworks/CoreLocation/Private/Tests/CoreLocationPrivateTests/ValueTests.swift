import Testing
@testable import CoreLocationPrivate

@Test func beaconsDescribeTheirIdentity() {
    #expect(BeaconIdentity(uuid: "U", major: 3).description == "uuid:U, major:3, minor:(null)")
    #expect(BeaconIdentity(uuid: "U", major: 3) != BeaconIdentity(uuid: "U"))
}

@Test func monitorNames() {
    #expect(MonitorName.isValid("Monitor1"))
    #expect(!MonitorName.isValid("a b!") && !MonitorName.isValid(""))
}

@Test func addressParts() {
    let dictionary = ["Street": "1 Main St", "City": "Town", "ZIP": "", "CountryCode": "US"]
    var address = PostalAddress { dictionary[$0] }
    #expect(address[.street] == "1 Main St" && address[.locality] == "Town" && address[.postalCode] == nil && address[.countryCode] == "US")
    #expect(address.name == "1 Main St")
    address[.name] = "Home"
    #expect(address.name == "Home" && PostalAddress().name == nil)
}
