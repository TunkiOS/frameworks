/// What a Wi-Fi platform offers, as the service uses it. Every method is called on the service's queue, as a platform layer requires, and the platform reports its results back through the delegate on that queue.
public protocol WiFiBackend: AnyObject {
    /// Whether the platform has Wi-Fi at all. May open the platform the first time it is asked.
    var available: Bool { get }
    /// Where the platform reports requests that finish and links that change.
    var delegate: WiFiBackendDelegate? { get set }
    /// The names of the Wi-Fi interfaces.
    func interfaceNames() -> [String]
    /// The interface's hardware address, if the platform knows it.
    func hardwareAddress(_ interface: String) -> String?
    /// Whether the interface is powered.
    func power(_ interface: String) -> Bool
    /// Turns the interface on or off.
    func setPower(_ interface: String, on: Bool) -> WiFiStatus
    /// Leaves the current network.
    func leave(_ interface: String)
    /// The network the interface is on, or nil when it is on none.
    func currentNetwork(_ interface: String) -> ScanRecord?
    /// Starts a scan; the delegate hears of its end under `request`.
    func startScan(request: UInt64, interface: String) -> WiFiStatus
    /// Starts a join (a nil passphrase for an open network); the delegate hears of its end under `request`.
    func startJoin(request: UInt64, interface: String, ssid: String, passphrase: String?) -> WiFiStatus
    /// Lets the platform run its event loop for a moment.
    func pump()
}

/// What a backend calls when the platform reports something. Called on the service's queue.
public protocol WiFiBackendDelegate: AnyObject {
    /// A scan finished.
    func scanFinished(request: UInt64, interface: String, records: [ScanRecord], status: WiFiStatus)
    /// A join finished.
    func joinFinished(request: UInt64, status: WiFiStatus)
    /// Something about an interface changed.
    func linkChanged(_ interface: String)
}
