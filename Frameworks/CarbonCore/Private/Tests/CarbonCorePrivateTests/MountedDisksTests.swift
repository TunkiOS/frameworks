import Testing
@testable import CarbonCorePrivate

/// The disk of the startup volume, by the format of proc(5)'s mounts.
struct MountedDisksTests {

    @Test func disk() {
        let mounts = "proc /proc proc rw 0 0\n/dev/sda2 / ext4 rw,relatime 0 0\n/dev/sda1 /boot vfat rw 0 0\n"
        #expect(MountedDisks.disk(at: "/", in: mounts) == "sda2" && MountedDisks.disk(at: "/boot", in: mounts) == "sda1")
        #expect(MountedDisks.disk(at: "/home", in: mounts) == nil)
    }

    @Test func noDisk() {
        #expect(MountedDisks.disk(at: "/", in: "overlay / overlay rw 0 0\n") == nil)
        #expect(MountedDisks.disk(at: "/", in: "/dev/sda2 / ext4 rw 0 0\noverlay / overlay rw 0 0\n") == nil)
        #expect(MountedDisks.disk(at: "/", in: "") == nil)
    }
}
