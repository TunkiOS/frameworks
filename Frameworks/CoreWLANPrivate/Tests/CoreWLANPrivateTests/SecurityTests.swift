import Testing
@testable import CoreWLANPrivate

@Suite struct SecurityTests {
    @Test func platformLevelsMapToSecurities() {
        #expect(NetworkSecurity(level: .open) == .none)
        #expect(NetworkSecurity(level: .wep) == .wep)
        #expect(NetworkSecurity(level: .wpa2Personal) == .wpa2Personal)
        #expect(NetworkSecurity(level: .wpa3Personal) == .wpa3Personal)
        #expect(NetworkSecurity(level: .enterprise) == .enterprise)
        #expect(NetworkSecurity(level: .unknown) == .unknown)
        #expect(WiFiSecurityLevel(platform: 99) == .unknown)
    }

    @Test func rawValuesAreTheFrameworksNumbers() {
        #expect(NetworkSecurity.wpa3Personal.rawValue == 11)
        #expect(NetworkSecurity.oweTransition.rawValue == 15)
        #expect(NetworkSecurity.unknown.rawValue == Int.max)
        #expect(PHYMode.mode11be.rawValue == 7)
    }

    @Test func legacyModes() {
        #expect(NetworkSecurity.none.legacyMode == 0)
        #expect(NetworkSecurity.wep.legacyMode == 1)
        #expect(NetworkSecurity.wpaPersonalMixed.legacyMode == 2)
        #expect(NetworkSecurity.wpa2Personal.legacyMode == 3)
        #expect(NetworkSecurity.dynamicWEP.legacyMode == 4)
        #expect(NetworkSecurity.wpaEnterprise.legacyMode == 5)
        #expect(NetworkSecurity.enterprise.legacyMode == 6)
    }

    @Test func generalNamesMatchTheirKinds() {
        #expect(NetworkSecurity.wpa2Personal.supports(.personal))
        #expect(NetworkSecurity.wpa3Personal.supports(.personal))
        #expect(NetworkSecurity.enterprise.supports(.wpa2Enterprise))
        #expect(!NetworkSecurity.wep.supports(.personal))
        #expect(NetworkSecurity.wep.supports(.wep))
    }

    @Test func phyModesFollowTheBand() {
        #expect(PHYMode(band: .band2GHz) == .mode11g)
        #expect(PHYMode(band: .band5GHz) == .mode11a)
        #expect(PHYMode(band: .band6GHz) == .mode11ax)
        #expect(PHYMode(band: .unknown) == .mode11n)
        #expect(PHYMode.mode11ac.isPossible(on: .band5GHz))
        #expect(!PHYMode.mode11ac.isPossible(on: .band2GHz))
        #expect(PHYMode.mode11be.isPossible(on: .band6GHz))
        #expect(!PHYMode.mode11n.isPossible(on: .unknown))
        #expect(PHYMode.legacyNumber(band: .band2GHz) == 2 && PHYMode.legacyNumber(band: .band5GHz) == 0 && PHYMode.legacyNumber(band: .unknown) == 3)
    }

    @Test func statusesMapToErrorCodes() {
        #expect(WiFiStatus.unsupported.errorCode() == -3903)
        #expect(WiFiStatus.invalid.errorCode() == -3900)
        #expect(WiFiStatus.noMemory.errorCode() == -3901)
        #expect(WiFiStatus.unavailable.errorCode() == -3928)
        #expect(WiFiStatus.failure.errorCode() == -3902)
        #expect(WiFiStatus.failure.errorCode(failure: CoreWLANErrorCode.associationDenied) == -3909)
    }

    @Test func addressesAndHex() {
        #expect(AddressFormat.hex([0, 15, 255, 16]) == "000fff10")
        #expect(AddressFormat.bytes(of: "00:11:22:aa:BB:ff") == [0, 0x11, 0x22, 0xaa, 0xbb, 0xff])
        #expect(AddressFormat.bytes(of: "00:11:22") == nil)
        #expect(AddressFormat.bytes(of: "00:11:22:33:44:5g") == nil)
        #expect(AddressFormat.bytes(of: "000:11:22:33:44:55") == nil)
    }
}
