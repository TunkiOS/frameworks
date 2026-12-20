import CoreWLANPrivate
import Foundation

// Turning interface events into what callers see: the notifications the
// first generations posted, and the calls the client makes on its delegate.

/// Posts to the default notification center, for programs that observe notifications rather than monitoring through a client. The object of each notification is the interface's name.
final class WLPostman: LinkObserver, @unchecked Sendable {
    static let shared = WLPostman()
    private var started = false
    private let lock = NSLock()

    /// Begins observing the platform; harmless to call again.
    func start() {
        lock.lock()
        let first = !started
        started = true
        lock.unlock()
        if first { WL.service.observe(self) }
    }

    func interface(_ name: String, produced events: [LinkEvent]) {
        for event in events {
            var info: [AnyHashable: Any] = [:]
            if case .linkQuality(let rssi) = event {
                info[CWLinkQualityNotificationRSSIKey] = NSNumber(value: rssi)
                info[CWLinkQualityNotificationTransmitRateKey] = NSNumber(value: 0.0)
            }
            for notification in event.notificationNames {
                NotificationCenter.default.post(name: Notification.Name(notification), object: name as NSString, userInfo: info.isEmpty ? nil : info)
            }
        }
    }
}
