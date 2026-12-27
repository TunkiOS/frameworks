import Foundation

/// Tells an initializer whether UIKit itself is calling it, for the classes whose `init` raises an exception when a
/// program calls it and which UIKit makes with that same initializer.
enum InitGate {
    private static let key = "UIKit.InitGate" as NSString

    /// Whether the current thread is in `make`.
    static var isOpen: Bool { Thread.current.threadDictionary[key] != nil }

    /// Runs the work with the initializers allowed on this thread.
    static func make<Made>(_ work: () -> Made) -> Made {
        let values = Thread.current.threadDictionary
        guard values[key] == nil else { return work() }
        values[key] = true
        defer { values.removeObject(forKey: key) }
        return work()
    }
}
