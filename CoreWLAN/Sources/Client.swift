import CoreWLANPrivate
import Foundation

// CWWiFiClient: the entry point of the current API. It hands out
// interfaces and tells its delegate about the events it was asked to watch.

@objc @implementation
extension CWWiFiClient {
    fileprivate weak var eventDelegate: NSObject?
    @nonobjc fileprivate var watched = Set<Int>()
    @nonobjc fileprivate var watcher: ClientWatcher? = nil

    public override init() { super.init() }

    var delegate: CWEventDelegate? {
        get { eventDelegate as? CWEventDelegate }
        set { eventDelegate = newValue as? NSObject }
    }

    @objc(sharedWiFiClient)
    class func shared() -> CWWiFiClient { sharedClient }

    func interface() -> CWInterface? {
        WL.service.interfaceNames().isEmpty ? nil : CWInterface(interfaceName: nil)
    }

    @objc(interfaceNames)
    func interfaceNames() -> [String]? { WL.service.interfaceNames() }

    @objc(interfaceNames)
    class func interfaceNames() -> [String]? { WL.service.interfaceNames() }

    @objc(interfaceWithName:)
    func interface(withName interfaceName: String?) -> CWInterface? {
        guard let interfaceName else { return interface() }
        return WL.service.interfaceNames().contains(interfaceName) ? CWInterface(interfaceName: interfaceName) : nil
    }

    func interfaces() -> [CWInterface]? {
        WL.service.interfaceNames().map { CWInterface(interfaceName: $0) }
    }

    @objc(startMonitoringEventWithType:error:)
    func startMonitoringEvent(with type: CWEventType) throws {
        guard type != .none, type != .unknown else { throw makeError(CoreWLANErrorCode.invalidParameter) }
        guard type != .btCoexStats, WL.service.available else { throw makeError(CoreWLANErrorCode.notSupported) }
        if watcher == nil {
            let created = ClientWatcher(client: self)
            watcher = created
            WL.service.observe(created)
        }
        watched.insert(type.rawValue)
        watcher?.setTypes(watched)
    }

    @objc(stopMonitoringEventWithType:error:)
    func stopMonitoringEvent(with type: CWEventType) throws {
        watched.remove(type.rawValue)
        watcher?.setTypes(watched)
    }

    @objc(stopMonitoringAllEventsAndReturnError:)
    func stopMonitoringAllEvents() throws {
        watched.removeAll()
        watcher?.setTypes(watched)
    }
}

/// The one client everyone shares.
private let sharedClient = CWWiFiClient()

/// Receives interface events for a client and calls its delegate on the main queue.
final class ClientWatcher: LinkObserver, @unchecked Sendable {
    private weak var client: CWWiFiClient?
    private var types = Set<Int>()
    private let lock = NSLock()

    init(client: CWWiFiClient) { self.client = client }

    func setTypes(_ value: Set<Int>) {
        lock.lock()
        types = value
        lock.unlock()
    }

    func interface(_ name: String, produced events: [LinkEvent]) {
        lock.lock()
        let wanted = types
        lock.unlock()
        for event in events {
            guard wanted.contains(event.eventTypeNumber) else { continue }
            DispatchQueue.main.async { [weak self] in
                guard let delegate = self?.client?.delegate else { return }
                switch event {
                case .power: delegate.powerStateDidChangeForWiFiInterface?(withName: name)
                case .ssid: delegate.ssidDidChangeForWiFiInterface?(withName: name)
                case .bssid: delegate.bssidDidChangeForWiFiInterface?(withName: name)
                case .link: delegate.linkDidChangeForWiFiInterface?(withName: name)
                case .linkQuality(let rssi): delegate.linkQualityDidChangeForWiFiInterface?(withName: name, rssi: rssi, transmitRate: 0)
                case .scanCache: delegate.scanCacheUpdatedForWiFiInterface?(withName: name)
                }
            }
        }
    }
}
