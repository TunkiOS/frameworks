/// A camera that is attached, or a card or folder that is read as one.
public struct Camera: Hashable, Sendable {
    public var model: String
    /// Where it is attached, such as "usb:001,004".
    public var port: String
    public var vendor: Int32, product: Int32
    public var canCapture: Bool, canDelete: Bool, canUpload: Bool
    /// Whether it speaks the Picture Transfer Protocol.
    public var isPTP: Bool
    /// Whether it is a volume of files.
    public var isStorage: Bool { mountPoint != nil }
    /// Where its files are, if they are in the file system.
    public var mountPoint: String?

    public init(model: String, port: String, vendor: Int32 = 0, product: Int32 = 0, canCapture: Bool = false, canDelete: Bool = false,
                canUpload: Bool = false, isPTP: Bool = false, mountPoint: String? = nil) {
        (self.model, self.port, self.vendor, self.product) = (model, port, vendor, product)
        (self.canCapture, self.canDelete, self.canUpload) = (canCapture, canDelete, canUpload)
        (self.isPTP, self.mountPoint) = (isPTP, mountPoint)
    }

    /// What tells it from the others attached.
    public var key: String { "\(model)@\(port)" }

    /// The USB bus in the high byte and the device's number in the next, or 0 for another port.
    public var usbLocation: Int32 {
        guard port.hasPrefix("usb:") else { return 0 }
        let numbers = port.dropFirst(4).split(separator: ",").compactMap { UInt8($0) }
        return numbers.count == 2 ? Int32(bitPattern: UInt32(numbers[0]) << 24 | UInt32(numbers[1]) << 16) : 0
    }

    /// An identifier in the form of a UUID, which is the same for as long as the camera is on its port.
    public var identifier: String {
        // Two runs of the FNV-1a hash, with different beginnings.
        func hash(_ basis: UInt64) -> [UInt8] {
            let value = key.utf8.reduce(basis) { ($0 ^ UInt64($1)) &* 0x100_0000_01B3 }
            return (0..<8).map { UInt8(truncatingIfNeeded: value >> (56 - 8 * UInt64($0))) }
        }
        var bytes = hash(0xCBF2_9CE4_8422_2325) + hash(0x8422_2325_CBF2_9CE4)
        // Version 8 is for identifiers made in a way of one's own.
        bytes[6] = bytes[6] & 0x0F | 0x80
        bytes[8] = bytes[8] & 0x3F | 0x80
        let digits = bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16, uppercase: true) }
        return [0..<4, 4..<6, 6..<8, 8..<10, 10..<16].map { digits[$0].joined() }.joined(separator: "-")
    }
}

/// A folder or a file, as a camera lists it.
public struct CameraEntry: Equatable, Sendable {
    /// The path of the folder it is in.
    public var folder: String
    public var name: String
    public var isFolder: Bool
    public var size: Int64
    /// The seconds since 1970.
    public var modified: Int64
    public var mime: String

    public init(folder: String, name: String, isFolder: Bool = false, size: Int64 = 0, modified: Int64 = 0, mime: String = "") {
        (self.folder, self.name, self.isFolder) = (folder, name, isFolder)
        (self.size, self.modified, self.mime) = (size, modified, mime)
    }
}

/// The part of the system that talks to cameras. Its calls wait for the camera, and are made one at a time.
public protocol CameraLibrary: Sendable {
    /// What stands for an open camera.
    associatedtype Handle

    func cameras() -> [Camera]
    func open(_ camera: Camera) -> Handle?
    func close(_ handle: Handle)
    /// Every folder and file, each after the folder it is in.
    func entries(_ handle: Handle) -> [CameraEntry]
    /// Writes a file to a descriptor, and answers whether all of it was.
    func download(_ handle: Handle, folder: String, name: String, to descriptor: Int32) -> Bool
    /// Part of a file, which is shorter at the file's end, or nil if it can't be read.
    func read(_ handle: Handle, folder: String, name: String, offset: Int64, length: Int) -> [UInt8]?
    func delete(_ handle: Handle, folder: String, name: String) -> Bool
    /// Lets the camera be taken away, after its handles are closed.
    func eject(_ camera: Camera) -> Bool
}
