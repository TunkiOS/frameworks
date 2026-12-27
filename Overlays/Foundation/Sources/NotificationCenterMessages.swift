// What swift-foundation's typed messages (NotificationCenter.AsyncMessage and
// MainActorMessage) need of the Objective-C notification center they are
// posted to.

import ObjectiveC
internal import os

/// An observer the center keeps until it is removed.
struct _NSNotificationObserverToken: Hashable, @unchecked Sendable {
    fileprivate let observer: NSObjectProtocol

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.observer === rhs.observer }

    func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(observer)) }
}

extension NotificationCenter {
    /// Calls the block with each notification of the name, on the thread it is
    /// posted on.
    func _addObserver(_ name: Notification.Name, object: Any?,
                      using block: @escaping @Sendable (Notification) -> Void) -> _NSNotificationObserverToken {
        _NSNotificationObserverToken(observer: addObserver(forName: name, object: object, queue: nil, using: block))
    }

    func _removeObserver(_ token: _NSNotificationObserverToken) {
        removeObserver(token.observer)
    }

    /// The queue the center's asynchronous observers run from, made when it is
    /// first asked for.
    func _getActorQueueManager() -> _NotificationCenterActorQueueManager {
        Self.queueKey.withLock { key in
            if let queue = objc_getAssociatedObject(self, key) as? _NotificationCenterActorQueueManager { return queue }
            let queue = _NotificationCenterActorQueueManager()
            objc_setAssociatedObject(self, key, queue, .OBJC_ASSOCIATION_RETAIN)
            return queue
        }
    }

    /// The address the queue is kept under, behind the lock it is made in.
    private static let queueKey = LockedState(initialState: UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)))
}

/// The log of what a program does wrong with messages.
func _NSRuntimeIssuesLog() -> OSLog {
    OSLog(subsystem: "com.apple.foundation", category: "notification-center")
}
