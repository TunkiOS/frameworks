// Which disk a folder's file system is on, from the kernel's list of mounts.
import Foundation

public enum MountedDisks {

    /// The name of the disk mounted at a folder, such as "sda1", in the text of /proc/mounts; nil for a file system that isn't on
    /// a disk of its own, as a container's isn't. What was mounted last hides the others.
    public static func disk(at folder: String, in mounts: String) -> String? {
        let fields = mounts.split(separator: "\n").map { $0.split(separator: " ") }.last { $0.count > 1 && $0[1] == folder }
        guard let device = fields?[0], device.hasPrefix("/dev/") else { return nil }
        return String(device.dropFirst(5))
    }

    /// The disk of the one volume here.
    public static var startupDisk: String? {
        guard let data = FileManager.default.contents(atPath: "/proc/mounts"), let text = String(data: data, encoding: .utf8) else { return nil }
        return disk(at: "/", in: text)
    }
}
