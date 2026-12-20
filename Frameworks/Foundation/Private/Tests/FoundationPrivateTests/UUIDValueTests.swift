import Testing
@testable import FoundationPrivate

@Test func uuidValueConversion() {
    let text = "00112233-4455-6677-8899-AABBCCDDEEFF"
    let uuid = UUIDValue(string: text)!
    #expect(uuid.string == text)
    #expect(UUIDValue(string: text.lowercased()) == uuid)
    #expect(uuid.bytes == [0, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF])
    #expect(UUIDValue(string: text + "0") == nil)
    #expect(UUIDValue(string: "00112233_4455-6677-8899-AABBCCDDEEFF") == nil)
    #expect(uuid.compare(UUIDValue(bytes: Array(repeating: 0, count: 16))!) == 1)
    let generated = UUIDValue()
    #expect(generated.bytes[6] >> 4 == 4)
    #expect(generated.bytes[8] >> 6 == 2)
}
