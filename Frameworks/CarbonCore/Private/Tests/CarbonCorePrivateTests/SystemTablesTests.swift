import Testing
@testable import CarbonCorePrivate

// Clocks, dates, Pascal strings, and the tables of Gestalt, error names, text encodings and locales.

@Suite struct SystemTablesTests {

    @Test func clocks() {
        let rate = ClockRate(numerator: 125, denominator: 3)
        #expect(rate.nanoseconds(ticks: 24) == 1000 && rate.ticks(nanoseconds: 1000) == 24)
        #expect(rate.nanoseconds(ticks: 24_000_000_000_000_000) == 1_000_000_000_000_000_000)
        #expect(DurationMath.nanoseconds(5) == 5_000_000 && DurationMath.nanoseconds(-5) == 5000)
        #expect(DurationMath.subtract(3, 5) == 0)
    }

    @Test func memory() {
        #expect(MachineMemory.bytes(pages: 0x40_0000, pageSize: 4096) == 0x4_0000_0000)
        #expect(MachineMemory.bytes(pages: -1, pageSize: 4096) == 0)
        #expect(MachineMemory.bytes > 1 << 26)
    }

    @Test func dates() {
        #expect(DateSeconds.time(3_061_152_000) == 0)
        #expect(UTCSeconds(0.5) == UTCSeconds(high: 0, low: 3_061_152_000, fraction: 32768))
        #expect(DateSeconds.time(UTCSeconds(1e9)) == 1e9)
    }

    @Test func pascalStringsAndBits() {
        #expect(PascalBytes.compare(Array("abc".utf8), Array("abf".utf8)) == -3 && PascalBytes.compare(Array("abc".utf8), Array("ab".utf8)) == 1)
        #expect(PascalBytes.find(Array("cd".utf8), in: Array("abcde".utf8)) == 2 && PascalBytes.find([9], in: [1]) == nil)
        #expect(BitNumber.byte(9) == 1 && BitNumber.mask(9) == 0x40)
        #expect(BitNumber.shift(1, by: 33) == 2 && BitNumber.shift(-16, by: -2) == -4)
    }

    @Test func processors() {
        func table(_ processor: GestaltTable.Processor) -> GestaltTable {
            GestaltTable(machine: .init(version: (10, 5, 8), memory: 1 << 30, pageSize: 4096, cacheLine: 64, processors: 1, processor: processor))
        }
        let power = table(.powerPC), intel = table(.intel), sysa = GestaltTable.code("sysa"), cput = GestaltTable.code("cput")
        #expect(power[sysa] == 2 && power[cput] == 0x10C)
        #expect(intel[sysa] == 10 && intel[cput] == 0x6978_7878)
        #expect(power[GestaltTable.code("sysv")] == 0x1058)
    }

    @Test func gestalt() {
        var table = GestaltTable(machine: .init(version: (15, 2, 1), memory: 8 << 30, pageSize: 16384, cacheLine: 128, processors: 8, processor: .arm))
        #expect(table[0x7379_7331] == 15)  // 'sys1'
        check(table.add(1, 5) == 0 && table.add(1, 6) == GestaltStatus.duplicate && table[1] == 5)
        check(table.replace(1, 7) == 0 && table.remove(1) == 0 && table.remove(1) == GestaltStatus.undefined)
    }

    @Test func statusNames() {
        #expect(StatusNames.names(of: -43) == "fnfErr" && StatusNames.names(of: 123_456) == nil)
    }

    @Test func encodings() {
        let encoding = EncodingNumber(base: 0x100, variant: 3, format: 2)
        #expect(encoding.rawValue == 0x0803_0100 && encoding.isUnicode && encoding.variant == 3 && encoding.format == 2)
        #expect(EncodingNumber(0xFFFE).resolved.rawValue == 0xFFFE)
        #expect(EncodingNumber(0xA01).nearestMac == 1)
        #expect(EncodingNumber(0xA01).internetName?.name == "Shift_JIS")
        #expect(EncodingNumber(internetName: "UTF-8")?.isUnicode == true && EncodingNumber(internetName: "none such") == nil)
        #expect(EncodingNumber.common(region: 14, inMail: false)?.first == 0xA01 && EncodingNumber.common(region: 100, inMail: false) == nil)
    }

    @Test func locales() throws {
        let locale = try #require(LocaleParts(tag: "zh-Hans", region: "CN"))
        #expect(locale.language == "zh" && locale.region == "CN" && locale.string(parts: 1) == "zh" && locale.string(parts: 17) == "zh_CN")
        #expect(LocaleParts(tag: "en", region: "US.UTF-8") == nil)
    }
}
