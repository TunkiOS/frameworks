import Foundation
import Testing
@testable import CoreMIDIPrivate


@Test func runningStatus() {
    #expect(splitMessages([0x90, 60, 100, 62, 64]) == [[0x90, 60, 100], [0x90, 62, 64]])
}
@Test func universalMIDIPacketRoundTrip() {
    let message: [UInt8] = [0x90, 60, 100]
    let packets = umpWords(for: message, protocolID: 1)
    var pending: [UInt8] = []
    #expect(midi1Messages(fromWords: packets.flatMap { $0 }, pending: &pending) == [message])
    #expect(pending.isEmpty)
}
