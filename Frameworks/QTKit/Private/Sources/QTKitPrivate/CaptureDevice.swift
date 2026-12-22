import Foundation

/// What a device tells while it runs, on a thread of its own.
public enum CaptureEvent: Sendable {
    /// Something captured, from the stream with that number.
    case sample(CaptureSample, stream: Int)
    /// It can't go on.
    case failure(CaptureError)
}

/// What can change about a device, whether or not it is open.
public enum CaptureDeviceChange: Sendable, Equatable {
    case attribute(String)
    case streams
    case useByAnother
}

/// Hardware, or what stands in for it in tests. A session drives it only through this.
public protocol CaptureDriver: AnyObject {
    /// An identifier that is the same each time the device is connected to this computer.
    var uniqueID: String { get }
    /// One that every device of the model has.
    var modelID: String { get }
    var name: String { get }
    /// The types of media it says it has, by QuickTime's four characters.
    var mediaTypes: [String] { get }
    var isConnected: Bool { get }
    /// Whether another program keeps it to itself.
    var isInUseByAnother: Bool { get }
    /// What it gives, which it knows without being open.
    var streams: [CaptureFormat] { get }
    /// What else it says of itself, by the documented keys.
    var attributes: [String: Any] { get }
    /// Those that can be set. They must be among `attributes`.
    var editableAttributes: Set<String> { get }
    func setAttribute(_ value: Any?, for key: String)
    /// Told just before and just after each change, those made with `setAttribute` too.
    var watcher: ((CaptureDeviceChange, _ isDone: Bool) -> Void)? { get set }
    /// Takes the device for this program.
    func open() throws
    func close()
    func start(_ tell: @escaping @Sendable (CaptureEvent) -> Void) throws
    func stop()
}

/// A device as programs see it: found by its identifier, and opened before it is used.
public final class CaptureDevice: @unchecked Sendable {
    public let driver: any CaptureDriver
    private let lock = NSRecursiveLock()
    private var openings = 0
    /// The input that a session has it in.
    weak var input: CaptureInput?
    /// The framework's object for it, for errors.
    public weak var object: AnyObject?

    public init(_ driver: any CaptureDriver) { self.driver = driver }

    public var isOpen: Bool { lock.withLock { openings > 0 } }

    /// Opens it, or counts one more use if it is open. Each must be matched by a `close`.
    public func open() throws {
        try lock.withLock {
            guard driver.isConnected else { throw CaptureError(.deviceNotConnected, subject: object) }
            if openings == 0 {
                guard !driver.isInUseByAnother else { throw CaptureError(.deviceInUse, subject: object) }
                do { try driver.open() } catch {
                    if var error = error as? CaptureError {
                        error.subject = object
                        throw error
                    }
                    throw CaptureError(.unknown, cause: error, subject: object)
                }
            }
            openings += 1
        }
    }

    /// Ends one use, and with the last lets the device go. One too many does nothing.
    public func close() {
        lock.withLock {
            guard openings > 0 else { return }
            openings -= 1
            if openings == 0 { driver.close() }
        }
    }

    /// Closes it however often it was opened, as it is when it is unplugged, and ends what is
    /// being recorded from it.
    public func disconnect() {
        lock.withLock {
            if openings > 0 { driver.close() }
            openings = 0
        }
        input?.session?.inputWasLost(input!)
    }
}

/// Which attributes may be read and set: those there are, and those of them that aren't
/// read-only. Setting several at once sets all or none.
public enum CaptureAttributes {
    public enum Refusal: Error, Equatable {
        case unsupported(String)
        case readOnly(String)

        public var text: String {
            switch self {
            case .unsupported(let key): "There is no attribute \(key)"
            case .readOnly(let key): "The attribute \(key) is read-only"
            }
        }
    }

    /// What isn't there can't be set, so it counts as read-only.
    public static func isReadOnly(_ key: String, editable: Set<String>) -> Bool { !editable.contains(key) }

    public static func check(_ keys: some Sequence<String>, supported: some Collection<String>, editable: Set<String>) throws(Refusal) {
        for key in keys {
            guard supported.contains(key) else { throw .unsupported(key) }
            guard editable.contains(key) else { throw .readOnly(key) }
        }
    }
}
