// What a disk's description says: keys and values, as a list a caller turns into a dictionary of its own kind.

/// A value of a description.
@frozen public enum DescriptionValue: Sendable, Equatable {
    case string(String)
    case flag(Bool)
    case number(Int64)
    /// A directory, by its path.
    case directory(String)
}

/// The keys of a description, with the text the public constants hold.
public enum DescriptionKey {
    public static let volumeKind = "DAVolumeKind", volumeMountable = "DAVolumeMountable", volumeName = "DAVolumeName"
    public static let volumeNetwork = "DAVolumeNetwork", volumePath = "DAVolumePath"
    public static let mediaBSDName = "DAMediaBSDName", mediaBSDUnit = "DAMediaBSDUnit", mediaBlockSize = "DAMediaBlockSize"
    public static let mediaEjectable = "DAMediaEjectable", mediaKind = "DAMediaKind", mediaLeaf = "DAMediaLeaf"
    public static let mediaName = "DAMediaName", mediaRemovable = "DAMediaRemovable", mediaSize = "DAMediaSize"
    public static let mediaWhole = "DAMediaWhole", mediaWritable = "DAMediaWritable", deviceInternal = "DADeviceInternal"
    public static let mediaBSDMajor = "DAMediaBSDMajor", mediaBSDMinor = "DAMediaBSDMinor"
}

/// The numbers of a device file.
public struct DeviceNumbers: Sendable, Equatable {
    public var major: Int64, minor: Int64

    /// A device's two numbers.
    public init(major: Int64, minor: Int64) {
        self.major = major
        self.minor = minor
    }
}

extension MountTable {
    /// The description of a disk, or nil for one that isn't there.
    ///
    /// A slice that is mounted has the volume's keys and the media's; a whole disk has the media's and says that
    /// it holds no volume to mount; a file system with no disk has the volume's alone.
    public func description(of identity: DiskIdentity, numbers: DeviceNumbers? = nil) -> [(key: String, value: DescriptionValue)]? {
        typealias Key = DescriptionKey
        var entries: [(key: String, value: DescriptionValue)] = []
        func volume(_ mount: Mount) {
            entries.append((Key.volumeKind, .string(mount.kind)))
            entries.append((Key.volumeMountable, .flag(true)))
            entries.append((Key.volumeName, .string(mount.volumeName)))
            entries.append((Key.volumeNetwork, .flag(!mount.isLocal)))
            entries.append((Key.volumePath, .directory(mount.path)))
        }
        switch identity {
        case .mounted(let path):
            // A file system of the system's own, such as the one of device files, is no disk and has no description.
            guard let mount = mount(at: path), !mount.isLocal else { return nil }
            volume(mount)
        case .named(let disk):
            guard exists(disk), let unit = disk.unit else { return nil }
            let mounted = mount(of: disk)
            let onDisk = mounts.filter { $0.disk?.whole == disk.whole }
            if let mounted {
                volume(mounted)
            } else {
                entries.append((Key.volumeMountable, .flag(false)))
                entries.append((Key.volumeNetwork, .flag(false)))
            }
            entries.append((Key.mediaBSDName, .string(disk.text)))
            entries.append((Key.mediaBSDUnit, .number(Int64(unit))))
            if let numbers {
                entries.append((Key.mediaBSDMajor, .number(numbers.major)))
                entries.append((Key.mediaBSDMinor, .number(numbers.minor)))
            }
            entries.append((Key.mediaBlockSize, .number(mounted?.blockSize ?? onDisk.first?.blockSize ?? 512)))
            entries.append((Key.mediaEjectable, .flag(false)))
            entries.append((Key.mediaKind, .string("IOMedia")))
            entries.append((Key.mediaLeaf, .flag(!disk.isWhole)))
            entries.append((Key.mediaName, .string(mounted?.volumeName ?? "Media")))
            entries.append((Key.mediaRemovable, .flag(false)))
            entries.append((Key.mediaSize, .number(mounted?.size ?? onDisk.map(\.size).max() ?? 0)))
            entries.append((Key.mediaWhole, .flag(disk.isWhole)))
            entries.append((Key.mediaWritable, .flag(mounted.map { !$0.isReadOnly } ?? true)))
            entries.append((Key.deviceInternal, .flag(true)))
        }
        return entries
    }
}

/// Whether a description has every key of a pattern with the pattern's value. No pattern matches every disk, and
/// a disk with no description matches only that.
public func matches(_ description: [(key: String, value: DescriptionValue)]?, _ pattern: [String: DescriptionValue]?) -> Bool {
    guard let pattern, !pattern.isEmpty else { return true }
    guard let description else { return false }
    return pattern.allSatisfy { wanted in description.contains { $0.key == wanted.key && $0.value == wanted.value } }
}
