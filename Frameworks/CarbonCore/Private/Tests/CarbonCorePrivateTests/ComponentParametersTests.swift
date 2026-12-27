import Testing
@testable import CarbonCorePrivate

// The parameters of calls to components, as the ProcInfo values and sizes of Components.h describe them.

@Suite struct ComponentParametersTests {

    @Test func sizesFromProcInfo() {
        // uppCallComponentGetPublicResourceProcInfo: the instance, a type, a short and a pointer.
        #expect(ComponentParameters.sizes(procInfo: 0x3BF0) == [4, 4, 2, 4])
        #expect(ComponentParameters.sizes(procInfo: 0x2F0) == [4, 2] && ComponentParameters.sizes(procInfo: 0xF0) == [4] && ComponentParameters.sizes(procInfo: 0) == [])
        #expect(ComponentParameters.sizes(byteCount: 10) == [4, 4, 2])
    }

    @Test func theLastComesFirst() {
        let values = [(value: 0x1234_5678, size: 4), (value: -2, size: 2), (value: 200, size: 1), (value: 7, size: 4)]
        let bytes = ComponentParameters.bytes(values)
        #expect(bytes.count == 12 && bytes[4] == 200 && withUnsafeBytes(of: Int32(7)) { Array($0) } == Array(bytes[..<4]))
        bytes.withUnsafeBytes { bytes in
            #expect(ComponentParameters.values(bytes, sizes: [4, 2, 1, 4]) == [0x1234_5678, -2, 200, 7])
            // Sizes of something else are passed over.
            #expect(ComponentParameters.values(bytes, sizes: [4]).count == 3)
        }
        #expect(ComponentParameters.bytes([(-1, 4)]) == [255, 255, 255, 255])
    }
}
