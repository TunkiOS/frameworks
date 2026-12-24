import DiskArbitrationPrivate
import Testing

@Suite struct DiskNameTests {
    @Test(arguments: [("disk3", 3, true), ("disk3s1", 3, false), ("disk3s1s1", 3, false), ("/dev/disk12s4", 12, false), ("disk0", 0, true)])
    func names(text: String, unit: Int, whole: Bool) {
        let name = DiskName(text)
        #expect(name.unit == unit)
        #expect(name.isWhole == whole)
        #expect(!name.text.hasPrefix("/dev/"))
        #expect(name.whole?.text == "disk\(unit)")
        #expect(name.devicePath == "/dev/" + name.text)
    }

    @Test(arguments: ["hello", "disk", "diskx", "disk3x", "disk3s", "disk3sx", "rdisk3", "devfs", ""])
    func otherNames(text: String) {
        let name = DiskName(text)
        #expect(name.unit == nil)
        #expect(!name.isWhole)
        #expect(name.whole == nil)
        #expect(name.text == text)
    }

    @Test func sameDiskWithAndWithoutDevice() {
        #expect(DiskName("/dev/disk3s1") == DiskName("disk3s1"))
        #expect(DiskName("disk3s1") != DiskName("disk3"))
    }
}
