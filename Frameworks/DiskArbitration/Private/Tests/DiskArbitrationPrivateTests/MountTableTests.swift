import DiskArbitrationPrivate
import Testing

let sample = MountTable([
    Mount(path: "/", kind: "apfs", source: "/dev/disk3s1s1", isReadOnly: true, size: 1000, name: "System"),
    Mount(path: "/dev", kind: "devfs", source: "devfs"),
    Mount(path: "/System/Volumes/Data", kind: "apfs", source: "/dev/disk3s5", size: 1000, name: "Data"),
    Mount(path: "/Volumes/Stick", kind: "msdos", source: "/dev/disk4s1", size: 64, blockSize: 512),
    Mount(path: "/Volumes/share", kind: "smbfs", source: "//server/share", isLocal: false),
])

@Suite struct MountTableTests {
    @Test func onlyMountPointsAreVolumes() {
        #expect(sample.identity(at: "/") == .named(DiskName("disk3s1s1")))
        #expect(sample.identity(at: "/System/Volumes/Data/") == .named(DiskName("disk3s5")))
        #expect(sample.identity(at: "/usr") == nil)
        #expect(sample.identity(at: "/Volumes/Stick/folder") == nil)
        #expect(sample.identity(at: "/dev") == .mounted(path: "/dev"))
        #expect(sample.identity(at: "/Volumes/share") == .mounted(path: "/Volumes/share"))
    }

    @Test func disksThatExist() {
        #expect(sample.exists(DiskName("disk3s5")))
        #expect(sample.exists(DiskName("disk3")))
        #expect(sample.exists(DiskName("disk4")))
        #expect(!sample.exists(DiskName("disk99s9")))
        #expect(!sample.exists(DiskName("disk3s9")))
        #expect(!sample.exists(DiskName("hello")))
        #expect(sample.disks.map(\.text) == ["disk3", "disk3s5", "disk3s1s1", "disk4", "disk4s1"])
    }

    @Test func volumeNames() {
        #expect(sample.mounts[0].volumeName == "System")
        #expect(sample.mounts[3].volumeName == "Stick")
        #expect(Mount(path: "/", kind: "apfs", source: "/dev/disk1s1").volumeName == "Macintosh HD")
        #expect(sample.mounts[1].disk == nil)
        #expect(sample.mounts[4].disk == nil)
    }

    @Test func theLastMountAtAPlaceCounts() {
        var table = sample
        table.mounts.append(Mount(path: "/Volumes/Stick", kind: "exfat", source: "/dev/disk5s1"))
        #expect(table.mount(at: "/Volumes/Stick")?.kind == "exfat")
        #expect(MountTable.trimmed("/a//") == "/a")
        #expect(MountTable.trimmed("/") == "/")
    }
}
