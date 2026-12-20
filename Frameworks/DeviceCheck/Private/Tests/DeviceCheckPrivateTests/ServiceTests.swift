import Testing
@testable import DeviceCheckPrivate


@Test func unavailableAttestation() {
    #expect(!DeviceAttestation.isSupported)
    DeviceAttestation.completeUnavailable { (value: String?, error) in
        #expect(value == nil)
        #expect(error?.domain == "com.apple.devicecheck.error")
        #expect(error?.code == 1)
    }
}
