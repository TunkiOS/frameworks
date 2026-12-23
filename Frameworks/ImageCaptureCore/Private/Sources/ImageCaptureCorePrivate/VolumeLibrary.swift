import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The cards and cameras that are mounted as volumes: those with a DCIM folder at the top, where the Design rule for
/// Camera File system has cameras keep their pictures. What is outside that folder isn't listed.
public struct VolumeLibrary: CameraLibrary {
    private static let pictures = "DCIM"
    /// The folder that volumes are mounted in.
    private let volumes: String

    public init(volumes: String = "/Volumes") { self.volumes = volumes }

    /// The names in a folder that aren't hidden, in order.
    private func names(_ folder: String) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder)) ?? []).filter { !$0.hasPrefix(".") }.sorted()
    }

    private func status(_ path: String) -> stat? {
        var status = stat()
        return lstat(path, &status) == 0 ? status : nil
    }

    private func isFolder(_ status: stat?) -> Bool { status.map { $0.st_mode & S_IFMT == S_IFDIR } ?? false }

    public func cameras() -> [Camera] {
        names(volumes).compactMap { name in
            let path = volumes + "/" + name
            // A link here, as there is to the startup disk, isn't a volume.
            guard isFolder(status(path)), isFolder(status(path + "/" + Self.pictures)) else { return nil }
            return Camera(model: name, port: "disk:" + path, canDelete: access(path, W_OK) == 0, mountPoint: path)
        }
    }

    /// The handle is the volume's path.
    public func open(_ camera: Camera) -> String? { camera.mountPoint.flatMap { isFolder(status($0)) ? $0 : nil } }
    public func close(_ handle: String) {}

    public func entries(_ handle: String) -> [CameraEntry] {
        var entries: [CameraEntry] = []
        func add(_ name: String, in folder: String) {
            let path = (folder == "/" ? "" : folder) + "/" + name
            guard let status = status(handle + path) else { return }
            #if canImport(Darwin)
            let modified = Int64(status.st_mtimespec.tv_sec)
            #else
            let modified = Int64(status.st_mtim.tv_sec)
            #endif
            if isFolder(status) {
                entries.append(CameraEntry(folder: folder, name: name, isFolder: true, modified: modified))
                for inner in names(handle + path) { add(inner, in: path) }
            } else if status.st_mode & S_IFMT == S_IFREG {
                entries.append(CameraEntry(folder: folder, name: name, size: Int64(status.st_size), modified: modified))
            }
        }
        add(Self.pictures, in: "/")
        return entries
    }

    private func path(_ handle: String, _ folder: String, _ name: String) -> String { handle + (folder == "/" ? "" : folder) + "/" + name }

    /// Gives a file's bytes from an offset, a part at a time, until the body has enough. Answers whether all went well.
    private func read(_ path: String, from offset: Int64, _ body: (UnsafeRawBufferPointer) -> Bool?) -> Bool {
        let descriptor = Foundation.open(path, O_RDONLY)
        guard descriptor >= 0 else { return false }
        defer { Foundation.close(descriptor) }
        guard lseek(descriptor, off_t(offset), SEEK_SET) >= 0 else { return false }
        return withUnsafeTemporaryAllocation(byteCount: 1 << 16, alignment: 16) { buffer in
            while true {
                let count = Foundation.read(descriptor, buffer.baseAddress!, buffer.count)
                if count < 0, errno == EINTR { continue }
                if count <= 0 { return count == 0 }
                if let result = body(UnsafeRawBufferPointer(rebasing: buffer[..<count])) { return result }
            }
        }
    }

    public func download(_ handle: String, folder: String, name: String, to descriptor: Int32) -> Bool {
        read(path(handle, folder, name), from: 0) { bytes in
            var rest = bytes[...]
            while !rest.isEmpty {
                let count = write(descriptor, UnsafeRawBufferPointer(rebasing: rest).baseAddress!, rest.count)
                if count < 0, errno == EINTR { continue }
                guard count > 0 else { return false }
                rest = rest.dropFirst(count)
            }
            return nil
        }
    }

    public func read(_ handle: String, folder: String, name: String, offset: Int64, length: Int) -> [UInt8]? {
        var result: [UInt8] = []
        let isRead = length == 0 || read(path(handle, folder, name), from: offset) { bytes in
            result.append(contentsOf: bytes.prefix(length - result.count))
            return result.count == length ? true : nil
        }
        return isRead ? result : nil
    }

    public func delete(_ handle: String, folder: String, name: String) -> Bool { unlink(path(handle, folder, name)) == 0 }

    public func eject(_ camera: Camera) -> Bool {
        #if canImport(Darwin)
        camera.mountPoint.map { unmount($0, 0) == 0 } ?? false
        #else
        false
        #endif
    }
}
