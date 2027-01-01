import Testing
@testable import CarbonCorePrivate

/// The 'thng' resource, by Components.h and Technical Note TN2012.
struct ComponentResourceTests {

    private func long(_ value: UInt32) -> [UInt8] { (0 ..< 4).map { UInt8(truncatingIfNeeded: value >> (24 - 8 * $0)) } }
    private func short(_ value: Int) -> [UInt8] { [UInt8(value >> 8), UInt8(value & 0xFF)] }

    private var start: [UInt8] {
        [1, 2, 3, 4, 5].flatMap(long) + long(0x646C_6C65) + short(256) + long(0x5354_5220) + short(128) + long(0x5354_5220) + short(129) + long(0) + short(0)
    }

    private var extended: [UInt8] {
        start + long(0x10001) + long(8) + short(0) + long(2) + long(7) + long(0x646C_6C65) + short(300) + short(5) + long(9) + long(0x646C_6C65) + short(301) + short(6)
    }

    @Test func plain() throws {
        let read = try #require(ComponentResource(start, isBigEndian: true)), found = try #require(read.component(on: 6))
        #expect(found.descriptor == ComponentDescriptor(type: 1, subtype: 2, manufacturer: 3, flags: 4, mask: 5))
        #expect(found.code == .init(type: ComponentResource.functionType, id: 256) && read.name.id == 128 && read.info.id == 129 && read.icon.type == 0)
    }

    @Test func platforms() throws {
        let read = try #require(ComponentResource(extended, isBigEndian: true))
        #expect(read.version == 0x10001 && read.platforms.count == 2)
        #expect(read.component(on: 5)?.code.id == 300 && read.component(on: 6)?.code.id == 301 && read.component(on: 6)?.descriptor.flags == 9)
        #expect(read.component(on: 2) == nil)
    }

    @Test func orderOfBytes() {
        for bytes in [start, extended] {
            let swapped = ComponentResource.swapped(bytes)
            #expect(swapped != bytes && ComponentResource.swapped(swapped) == bytes)
            #expect(ComponentResource(swapped, isBigEndian: false) == ComponentResource(bytes, isBigEndian: true))
        }
    }

    @Test func tooShort() {
        #expect(ComponentResource(Array(start.dropLast()), isBigEndian: true) == nil)
        // It says it has more processors than there are bytes for.
        #expect(ComponentResource(Array(extended.dropLast()), isBigEndian: true)?.platforms.count == 1)
    }
}
