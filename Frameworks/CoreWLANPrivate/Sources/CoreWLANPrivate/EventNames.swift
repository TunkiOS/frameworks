extension LinkEvent {
    /// The names of the notifications an event is posted under, in the current and the first generation's spelling.
    public var notificationNames: [String] {
        switch self {
        case .power: return ["CWPowerDidChangeNotification", "kCWPowerDidChangeNotification"]
        case .ssid: return ["CWSSIDDidChangeNotification", "kCWSSIDDidChangeNotification"]
        case .bssid: return ["CWBSSIDDidChangeNotification", "kCWBSSIDDidChangeNotification"]
        case .link: return ["CWLinkDidChangeNotification", "kCWLinkDidChangeNotification"]
        case .linkQuality: return ["CWLinkQualityDidChangeNotification"]
        case .scanCache: return ["CWScanCacheDidUpdateNotification"]
        }
    }

    /// The number of the `CWEventType` that stands for this event.
    public var eventTypeNumber: Int {
        switch self {
        case .power: return 1
        case .ssid: return 2
        case .bssid: return 3
        case .link: return 5
        case .linkQuality: return 6
        case .scanCache: return 8
        }
    }
}
