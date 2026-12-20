/// What is done with the results of a scan before they are handed on.
public enum ScanResults {
    /// The records with a given network name, or all of them when `name` is nil.
    public static func matching(name: String?, in records: [ScanRecord]) -> [ScanRecord] {
        guard let name else { return records }
        return records.filter { $0.ssid == name }
    }

    /// The records a first-generation scan's parameters select, strongest signal first.
    public static func legacy(_ records: [ScanRecord], ssid: String?, bssid: String?) -> [ScanRecord] {
        var kept = records
        if let ssid { kept = kept.filter { $0.ssid == ssid } }
        if let bssid { kept = kept.filter { $0.bssid.lowercased() == bssid.lowercased() } }
        return kept.sorted { $0.rssi > $1.rssi }
    }

    /// Folds items that name the same network (the same name and security) into one, keeping the strongest access point of each, in the order the networks first appear.
    public static func merged<Item>(_ items: [Item], record: (Item) -> ScanRecord) -> [Item] {
        var best: [String: Item] = [:]
        var order: [String] = []
        for item in items {
            let current = record(item)
            let key = "\(current.ssid)|\(current.security.rawValue)"
            if let held = best[key] {
                if current.rssi > record(held).rssi { best[key] = item }
            } else {
                best[key] = item
                order.append(key)
            }
        }
        return order.compactMap { best[$0] }
    }
}
