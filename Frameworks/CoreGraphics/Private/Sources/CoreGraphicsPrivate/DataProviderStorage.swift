#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSLock
#else
import Foundation
#endif

/// Data access and lifetime management shared by CoreGraphics providers.
public final class DataProviderStorage {
    private let lock = NSLock()
    private let read: () -> Data?
    private let release: () -> Void

    /// A provider whose bytes can be read through the supplied operation.
    public init(read: @escaping () -> Data?, release: @escaping () -> Void = {}) {
        self.read = read
        self.release = release
    }

    deinit { release() }

    /// Serializes reads from a provider that may have a shared cursor.
    public func data() -> Data? {
        lock.lock()
        defer { lock.unlock() }
        return read()
    }
}
