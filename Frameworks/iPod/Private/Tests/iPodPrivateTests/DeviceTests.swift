import Testing
import iPodPrivate

@Test func disks() {
    #expect(DeviceIdentity.isPod(vendor: "Apple", model: "iPod") && DeviceIdentity.isPod(vendor: "Apple   ", model: "iPod            "))
    #expect(!DeviceIdentity.isPod(vendor: "Apple", model: "iPod touch") && !DeviceIdentity.isPod(vendor: "Other", model: "iPod") && !DeviceIdentity.isPod(vendor: nil, model: "iPod"))
}

@Test func numbers() {
    #expect(DeviceIdentity.number(serial: "000A27001A2B3C4D") == 0x000A_2700_1A2B_3C4D && DeviceIdentity.number(serial: "000a27001a2b3c4d ") == 0x000A_2700_1A2B_3C4D)
    // The published values of FNV-1a.
    #expect(DeviceIdentity.number(serial: "") == 0xCBF2_9CE4_8422_2325 && DeviceIdentity.number(serial: "foobar") == 0x8594_4171_F739_67E8)
    #expect(DeviceIdentity.number(serial: "0") != 0 && DeviceIdentity.number(serial: "+1") != 1)
}

@Test func preferences() {
    var store = PreferenceStore(), preferences = store[1]
    preferences[1] = 7
    preferences[3] = 9
    preferences[4] = 1
    #expect(preferences[1] == 7 && preferences[2] == 0 && preferences[3] == 9 && preferences[0] == nil && preferences[4] == nil)
    #expect(store[1] == PodPreferences())
    store[1] = preferences
    #expect(store[1] == preferences && store[2] == PodPreferences())
}
