// The File Manager's notifications: who wants to hear that a folder changed.
// A program says so itself, and only its own subscriptions hear it here.
import GraphiteCore

/// The subscriptions of a program to its folders.
public struct FolderSubscriptions: Sendable {

    public struct Subscription: Equatable, Sendable {
        public var number: UInt
        public var folder: FileReference
        /// The program's function and what it is called with, as addresses.
        public var function, context: UInt
        public var options: UInt32
    }

    /// kFNDirectoryModifiedMessage, the only message there is.
    public static let folderModified: UInt32 = 1
    /// kFNNoImplicitAllSubscription: not to hear what is said of all folders.
    private static let notOfAll: UInt32 = 1

    private var subscriptions: [UInt: Subscription] = [:]
    private var last: UInt = 0

    public init() {}

    public var isEmpty: Bool { subscriptions.isEmpty }

    public subscript(number: UInt) -> Subscription? { subscriptions[number] }

    /// A new subscription's number.
    public mutating func add(_ folder: FileReference, function: UInt, context: UInt, options: UInt32) throws(MacError) -> UInt {
        guard folder.isDirectory else { throw .notAFolder }
        // Aligned as the addresses that programs take them for.
        last += 16
        subscriptions[last] = Subscription(number: last, folder: folder, function: function, context: context, options: options)
        return last
    }

    public mutating func remove(_ number: UInt) throws(MacError) {
        guard subscriptions.removeValue(forKey: number) != nil else { throw .parameter }
    }

    /// The numbers of those that hear a message, of one folder or of all, in
    /// the order they were made.
    // QUIRK: there is no message but that a folder changed. Observed on macOS 27.0; pinned by subscriptions in ItemOperationsTests.
    public func listeners(_ message: UInt32, of folder: FileReference?) throws(MacError) -> [UInt] {
        guard message == Self.folderModified else { throw .parameter }
        return subscriptions.values.filter { subscription in
            guard let folder else { return subscription.options & Self.notOfAll == 0 }
            return subscription.folder.volume == folder.volume && subscription.folder.node == folder.node && subscription.folder.link == folder.link
        }.map(\.number).sorted()
    }
}
