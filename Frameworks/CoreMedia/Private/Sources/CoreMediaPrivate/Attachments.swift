import Foundation

/// Values a program puts on an object by name, each to be handed on to what is made from the object, or not.
public final class MediaAttachments<Value>: @unchecked Sendable {
    private let lock = NSLock()
    /// Those not handed on, and those that are.
    private var modes: [[String: Value]] = [[:], [:]]

    public init() {}

    /// Sets a value, in place of one the name has with either mode. Without a value, removes that. An unknown mode does nothing.
    public func set(_ value: Value?, for name: String, mode: Int) {
        guard modes.indices.contains(mode) else { return }
        lock.withLock {
            modes[1 - mode][name] = nil
            modes[mode][name] = value
        }
    }

    public func value(for name: String) -> (value: Value, mode: Int)? {
        lock.withLock {
            for (mode, values) in modes.enumerated() {
                if let value = values[name] { return (value, mode) }
            }
            return nil
        }
    }

    /// The values of a mode, or nil if there are none.
    public func values(mode: Int) -> [String: Value]? {
        guard modes.indices.contains(mode) else { return nil }
        let values = lock.withLock { modes[mode] }
        return values.isEmpty ? nil : values
    }

    public func removeAll() { lock.withLock { modes = [[:], [:]] } }
}
