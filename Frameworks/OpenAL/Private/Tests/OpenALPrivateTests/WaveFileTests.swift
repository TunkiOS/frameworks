import Testing
import OpenALPrivate

@Suite struct WaveFileTests {
    private func number(_ value: Int, _ size: Int) -> [UInt8] { (0..<size).map { UInt8(truncatingIfNeeded: value >> (8 * $0)) } }

    private func file(kind: Int = 1, channels: Int, bits: Int, extra: [UInt8] = [], data: [UInt8], size: Int? = nil) -> [UInt8] {
        let format = number(kind, 2) + number(channels, 2) + number(22050, 4) + number(22050 * channels * bits / 8, 4)
            + number(channels * bits / 8, 2) + number(bits, 2)
        let body = Array("WAVE".utf8) + Array("fmt ".utf8) + number(16, 4) + format + extra
            + Array("data".utf8) + number(size ?? data.count, 4) + data
        return Array("RIFF".utf8) + number(body.count, 4) + body
    }

    private func read(_ bytes: [UInt8]) -> WaveFile? { bytes.withUnsafeBytes { WaveFile($0) } }

    @Test(arguments: [(1, 8, 0x1100), (1, 16, 0x1101), (2, 8, 0x1102), (2, 16, 0x1103)] as [(Int, Int, Int32)])
    func `plain sound is found`(channels: Int, bits: Int, format: Int32) throws {
        let found = try #require(read(file(channels: channels, bits: bits, data: [1, 2, 3, 4])))
        #expect(found.format == format)
        #expect(found.rate == 22050)
        #expect(found.samples == 44..<48)
    }

    @Test func `chunks that aren't known are passed over`() throws {
        // Three bytes, and one more that evens them.
        let extra = Array("LIST".utf8) + number(3, 4) + [1, 2, 3, 0]
        let found = try #require(read(file(channels: 1, bits: 8, extra: extra, data: [7, 8])))
        #expect(found.samples == 56..<58)
    }

    @Test func `a data size past the end stops there`() throws {
        let found = try #require(read(file(channels: 1, bits: 8, data: [7, 8], size: 1000)))
        #expect(found.samples.count == 2)
    }

    @Test func `what can't be played isn't read`() {
        #expect(read([]) == nil)
        #expect(read(Array("RIFF1234WAVE".utf8)) == nil)
        #expect(read(file(channels: 3, bits: 16, data: [0])) == nil)
        #expect(read(file(kind: 2, channels: 1, bits: 16, data: [0])) == nil)
        #expect(read(file(channels: 1, bits: 24, data: [0])) == nil)
    }
}
