import DiskArbitrationPrivate
import Testing

@Suite struct DescriptionTests {
    func value(_ entries: [(key: String, value: DescriptionValue)]?, _ key: String) -> DescriptionValue? {
        entries?.first { $0.key == key }?.value
    }

    @Test func mountedSlice() {
        let entries = sample.description(of: .named(DiskName("disk3s1s1")), numbers: DeviceNumbers(major: 1, minor: 7))
        #expect(value(entries, DescriptionKey.volumeKind) == .string("apfs"))
        #expect(value(entries, DescriptionKey.volumeMountable) == .flag(true))
        #expect(value(entries, DescriptionKey.volumeName) == .string("System"))
        #expect(value(entries, DescriptionKey.volumeNetwork) == .flag(false))
        #expect(value(entries, DescriptionKey.volumePath) == .directory("/"))
        #expect(value(entries, DescriptionKey.mediaBSDName) == .string("disk3s1s1"))
        #expect(value(entries, DescriptionKey.mediaBSDUnit) == .number(3))
        #expect(value(entries, DescriptionKey.mediaBSDMajor) == .number(1))
        #expect(value(entries, DescriptionKey.mediaBSDMinor) == .number(7))
        #expect(value(entries, DescriptionKey.mediaKind) == .string("IOMedia"))
        #expect(value(entries, DescriptionKey.mediaLeaf) == .flag(true))
        #expect(value(entries, DescriptionKey.mediaWhole) == .flag(false))
        #expect(value(entries, DescriptionKey.mediaWritable) == .flag(false))
        #expect(value(entries, DescriptionKey.mediaSize) == .number(1000))
        #expect(value(entries, DescriptionKey.mediaBlockSize) == .number(4096))
        #expect(value(entries, DescriptionKey.deviceInternal) == .flag(true))
    }

    @Test func wholeDisk() {
        let entries = sample.description(of: .named(DiskName("disk4")))
        #expect(value(entries, DescriptionKey.volumeMountable) == .flag(false))
        #expect(value(entries, DescriptionKey.volumeNetwork) == .flag(false))
        #expect(value(entries, DescriptionKey.volumeKind) == nil)
        #expect(value(entries, DescriptionKey.volumePath) == nil)
        #expect(value(entries, DescriptionKey.mediaBSDName) == .string("disk4"))
        #expect(value(entries, DescriptionKey.mediaLeaf) == .flag(false))
        #expect(value(entries, DescriptionKey.mediaWhole) == .flag(true))
        #expect(value(entries, DescriptionKey.mediaWritable) == .flag(true))
        #expect(value(entries, DescriptionKey.mediaBlockSize) == .number(512))
        #expect(value(entries, DescriptionKey.mediaSize) == .number(64))
        #expect(value(entries, DescriptionKey.mediaBSDMajor) == nil)
    }

    @Test func disksThatAreNotThere() {
        #expect(sample.description(of: .named(DiskName("disk99s9"))) == nil)
        #expect(sample.description(of: .named(DiskName("hello"))) == nil)
        #expect(sample.description(of: .mounted(path: "/dev")) == nil)
        #expect(sample.description(of: .mounted(path: "/nowhere")) == nil)
    }

    @Test func networkVolume() {
        let entries = sample.description(of: .mounted(path: "/Volumes/share"))
        #expect(value(entries, DescriptionKey.volumeKind) == .string("smbfs"))
        #expect(value(entries, DescriptionKey.volumeNetwork) == .flag(true))
        #expect(value(entries, DescriptionKey.volumeName) == .string("share"))
        #expect(value(entries, DescriptionKey.mediaBSDName) == nil)
    }

    @Test func patterns() {
        let slice = sample.description(of: .named(DiskName("disk4s1"))), whole = sample.description(of: .named(DiskName("disk4")))
        #expect(matches(slice, nil))
        #expect(matches(nil, nil))
        #expect(matches(slice, [:]))
        #expect(matches(whole, [DescriptionKey.mediaWhole: .flag(true)]))
        #expect(!matches(slice, [DescriptionKey.mediaWhole: .flag(true)]))
        #expect(matches(slice, [DescriptionKey.volumeMountable: .flag(true), DescriptionKey.volumeKind: .string("msdos")]))
        #expect(!matches(slice, [DescriptionKey.volumeMountable: .flag(true), DescriptionKey.volumeKind: .string("apfs")]))
        #expect(!matches(slice, ["DAUnknown": .flag(true)]))
        #expect(!matches(nil, [DescriptionKey.mediaWhole: .flag(true)]))
    }

    @Test func statusNumbers() {
        #expect(Status.success.rawValue == 0)
        #expect(UInt32(bitPattern: Status.error.rawValue) == 0xF8DA_0001)
        #expect(UInt32(bitPattern: Status.busy.rawValue) == 0xF8DA_0002)
        #expect(UInt32(bitPattern: Status.notPermitted.rawValue) == 0xF8DA_0008)
        #expect(UInt32(bitPattern: Status.unsupported.rawValue) == 0xF8DA_000C)
        #expect(Status.allCases.count == 13)
    }
}
