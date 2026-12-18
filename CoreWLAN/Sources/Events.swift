import Foundation

// Turning interface events into what callers see: the notifications the
// first generations posted, and the calls the client makes on its delegate.

/// The notification names for each kind of event, in the current and the first generation's spelling.
private func notificationNames(for event: LinkEvent) -> [Notification.Name] {
    switch event {
    case .power: return [Notification.Name("CWPowerDidChangeNotification"), Notification.Name("kCWPowerDidChangeNotification")]
    case .ssid: return [Notification.Name("CWSSIDDidChangeNotification"), Notification.Name("kCWSSIDDidChangeNotification")]
    case .bssid: return [Notification.Name("CWBSSIDDidChangeNotification"), Notification.Name("kCWBSSIDDidChangeNotification")]
    case .link: return [Notification.Name("CWLinkDidChangeNotification"), Notification.Name("kCWLinkDidChangeNotification")]
    case .linkQuality: return [Notification.Name("CWLinkQualityDidChangeNotification")]
    case .scanCache: return [Notification.Name("CWScanCacheDidUpdateNotification")]
    }
}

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
        if first { WLPlatform.shared.observe(self) }
    }

    func interface(_ name: String, produced events: [LinkEvent]) {
        for event in events {
            var info: [AnyHashable: Any] = [:]
            if case .linkQuality(let rssi) = event {
                info[CWLinkQualityNotificationRSSIKey] = NSNumber(value: rssi)
                info[CWLinkQualityNotificationTransmitRateKey] = NSNumber(value: 0.0)
            }
            for notification in notificationNames(for: event) {
                NotificationCenter.default.post(name: notification, object: name as NSString, userInfo: info.isEmpty ? nil : info)
            }
        }
    }
}
