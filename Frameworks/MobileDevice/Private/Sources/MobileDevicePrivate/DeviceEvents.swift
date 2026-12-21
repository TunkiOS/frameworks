import Foundation

/// How the multiplexer's events and the installed-application list become MobileDevice's.
public enum DeviceEvents {
    /// The message numbers of a device notification.
    public enum Message {
        public static let connected: UInt32 = 1
        public static let disconnected: UInt32 = 2
    }

    /// The notification message for a multiplexer event (1 added, 2 removed); nil for the others.
    public static func message(forEvent event: Int32) -> UInt32? {
        switch event {
        case 1: return Message.connected
        case 2: return Message.disconnected
        default: return nil
        }
    }

    /// The interface type reported for a connection type: 2 for the network, 1 otherwise.
    public static func interfaceType(forConnection connection: Int32) -> Int32 { connection == 2 ? 2 : 1 }

    /// The installed applications, which the service lists as an array, keyed by bundle identifier.
    public static func applicationTable(_ applications: [Any]) -> [String: Any] {
        var table: [String: Any] = [:]
        for case let application as [String: Any] in applications {
            if let identifier = application["CFBundleIdentifier"] as? String { table[identifier] = application }
        }
        return table
    }
}
