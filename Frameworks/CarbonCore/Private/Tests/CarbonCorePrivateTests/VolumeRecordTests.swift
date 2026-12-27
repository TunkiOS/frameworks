import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// What FSGetVolumeInfo and FSSetVolumeInfo do, from the File Manager
// Reference.

@Suite struct VolumeRecordTests {

    private let referenced = ReferencedFiles.shared

    @Test func findingTheVolume() throws {
        let number = referenced.files.volume.reference
        #expect(try referenced.volume(number, index: 0).number == number)
        let first = try referenced.volume(0, index: 1)
        #expect(first.number == number && String(decoding: first.name, as: UTF16.self) == "Macintosh HD")
        #expect(try referenced.path(of: first.top) == "/")
        // The end of the volumes, and no volume.
        #expect(throws: MacError.noSuchVolume) { try referenced.volume(0, index: 2) }
        #expect(throws: MacError.noSuchVolume) { try referenced.volume(0, index: 0) }
    }

    @Test func onlyWhatWasAskedForIsStored() throws {
        let record = UnsafeMutableRawBufferPointer.allocate(byteCount: VolumeRecord.size + 2, alignment: 8)
        defer { record.deallocate() }
        record.initializeMemory(as: UInt8.self, repeating: 0xEE)
        try referenced.volumeInformation([.sizes, .fileSystem], in: record.baseAddress!)
        #expect(record[..<40].allSatisfy { $0 == 0xEE } && record[56..<118].allSatisfy { $0 == 0xEE } && record[122...].allSatisfy { $0 == 0xEE })
        let total = record.loadUnaligned(fromByteOffset: 40, as: UInt64.self), free = record.loadUnaligned(fromByteOffset: 48, as: UInt64.self)
        #expect(total > 0 && free <= total)

        try referenced.volumeInformation(VolumeFields(rawValue: 0xFFFF), in: record.baseAddress!)
        let size = record.loadUnaligned(fromByteOffset: 56, as: UInt32.self), blocks = record.loadUnaligned(fromByteOffset: 60, as: UInt32.self)
        #expect(size > 0 && UInt64(size) * UInt64(blocks) <= total)
        #expect(record[84..<116].allSatisfy { $0 == 0 } && record[126...].allSatisfy { $0 == 0xEE })
        #expect(record.loadUnaligned(fromByteOffset: 116, as: UInt16.self) & 0x20 != 0)
    }

    @Test func whatCanBeSet() throws {
        let number = referenced.files.volume.reference
        try referenced.setVolumeInformation(number, .settable)
        #expect(throws: MacError.badInformation) { try referenced.setVolumeInformation(number, [.flags, .created]) }
        #expect(throws: MacError.noSuchVolume) { try referenced.setVolumeInformation(7, .flags) }
    }
}
