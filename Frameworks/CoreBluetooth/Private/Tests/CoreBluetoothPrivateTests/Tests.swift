import Foundation
import Testing
@testable import CoreBluetoothPrivate


@Test func shortRoundTrip() {
    let raw = hexBytes("0000180D00001000800000805F9B34FB")!
    let short = shortenedBluetoothUUID(raw)
    #expect(short == [0x18, 0x0D])
    #expect(bluetoothUUIDText(short) == "180D")
    #expect(expandedBluetoothUUID(short).uuidString == "0000180D-0000-1000-8000-00805F9B34FB")
    #expect(hexBytes("invalid") == nil)
}
@Test func deviceIdentityReversible() {
    let name = "AA:BB:CC:DD:EE:FF"
    let uuid = DeviceIdentity.uuid(for: name)
    #expect(DeviceIdentity.uuid(for: name) == uuid)
    #expect(DeviceIdentity.name(for: uuid) == name)
}
