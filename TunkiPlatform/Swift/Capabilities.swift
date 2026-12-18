import CTKP
import Foundation

/// A radio the platform may have. Each is optional: a platform without one answers nil.
public enum PlatformCapability: String {
    case bluetooth
    case wifi
    case display
    case storage
    case network
}

/// Frame timing for a display, in step with its refresh.
public final class DisplayLink {
    fileprivate let table: UnsafePointer<TKPDisplayInterface>
    fileprivate var handle: OpaquePointer?
    fileprivate let handler: (_ timestamp: Double, _ targetTimestamp: Double) -> Void

    fileprivate init(table: UnsafePointer<TKPDisplayInterface>, handler: @escaping (Double, Double) -> Void) {
        self.table = table
        self.handler = handler
    }

    deinit { if let handle { table.pointee.linkDestroy(handle) } }

    /// Starts the callbacks, one per frame; a link that is running is left running.
    public func start() { table.pointee.linkStart(handle) }
    /// Stops the callbacks.
    public func stop() { table.pointee.linkStop(handle) }
    /// The seconds one frame lasts.
    public var frameDuration: Double { table.pointee.linkFrameDuration(handle) }
}

/// What a compositor takes from the platform: frame timing, and a way to show a frame.
public protocol DisplayProviding: AnyObject {
    /// Makes a stopped display link for a display; `handler` gets the time of the frame being shown and of the next.
    func makeDisplayLink(display: Int, handler: @escaping (_ timestamp: Double, _ targetTimestamp: Double) -> Void) -> DisplayLink?
    /// Shows a frame of premultiplied BGRA pixels in the window; false if the platform refuses it.
    func present(window: PlatformWindow, bgra pixels: UnsafeRawPointer, width: Int, height: Int, bytesPerRow: Int) -> Bool
}

extension CPlatform {
    /// Whether the platform provides a capability.
    public func supports(_ capability: PlatformCapability) -> Bool {
        let (name, version): (String, UInt32)
        switch capability {
        case .bluetooth: (name, version) = (kTKPBluetoothExtension, UInt32(kTKPBluetoothVersion))
        case .wifi: (name, version) = (kTKPWiFiExtension, UInt32(kTKPWiFiVersion))
        case .display: (name, version) = (kTKPDisplayExtension, UInt32(kTKPDisplayVersion))
        case .storage: (name, version) = (kTKPStorageExtension, UInt32(kTKPStorageVersion))
        case .network: (name, version) = (kTKPNetworkExtension, UInt32(kTKPNetworkVersion))
        }
        return extensionTable(name, version) != nil
    }

    internal func extensionTable(_ name: String, _ version: UInt32) -> UnsafeRawPointer? {
        guard let lookup = table.pointee.extension else { return nil }
        return name.withCString { lookup($0, version) }
    }

    fileprivate var displayTable: UnsafePointer<TKPDisplayInterface>? {
        extensionTable(kTKPDisplayExtension, UInt32(kTKPDisplayVersion))?.assumingMemoryBound(to: TKPDisplayInterface.self)
    }
}

extension CPlatform: DisplayProviding {
    public func makeDisplayLink(display: Int, handler: @escaping (Double, Double) -> Void) -> DisplayLink? {
        guard let table = displayTable else { return nil }
        let link = DisplayLink(table: table, handler: handler)
        var handle: OpaquePointer?
        let status = table.pointee.linkCreate(display, { context, timestamp, target in
            Unmanaged<DisplayLink>.fromOpaque(context!).takeUnretainedValue().handler(timestamp, target)
        }, Unmanaged.passUnretained(link).toOpaque(), &handle)
        guard status == kTKPStatusOK else { return nil }
        link.handle = handle
        return link
    }

    public func present(window: PlatformWindow, bgra pixels: UnsafeRawPointer, width: Int, height: Int, bytesPerRow: Int) -> Bool {
        guard let table = displayTable else { return false }
        var buffer = TKPPixelBuffer(size: UInt32(MemoryLayout<TKPPixelBuffer>.size), pixels: pixels,
                                      width: UInt32(width), height: UInt32(height), stride: bytesPerRow, format: kTKPPixelBgra8)
        return table.pointee.present(windowHandle(window), &buffer) == kTKPStatusOK
    }
}

/// The state of a Bluetooth radio.
public enum BluetoothState: Int {
    case unknown, unsupported, unauthorized, poweredOff, poweredOn
}

/// A device seen while scanning.
public struct BluetoothDiscovery {
    /// The device's address or platform identifier.
    public var device: String
    public var name: String?
    public var rssi: Int
    /// The raw advertising data.
    public var advertisement: [UInt8]

    public init(device: String, name: String?, rssi: Int, advertisement: [UInt8]) {
        (self.device, self.name, self.rssi, self.advertisement) = (device, name, rssi, advertisement)
    }
}

/// Bluetooth Low Energy as a central, which a Core Bluetooth framework builds on. Results come to the closures given, inside the platform's event loop.
public protocol BluetoothProviding: AnyObject {
    var state: BluetoothState { get }
    /// Called when the radio's state changes.
    var onStateChange: ((BluetoothState) -> Void)? { get set }
    /// Starts scanning for devices advertising one of `services` (any, if empty).
    func startScan(services: [String], allowDuplicates: Bool, onDiscovery: @escaping (BluetoothDiscovery) -> Void) -> Bool
    func stopScan()
    func connect(device: String, completion: @escaping (Bool) -> Void)
    func disconnect(device: String)
    func discoverServices(device: String, completion: @escaping ([String]?) -> Void)
    func discoverCharacteristics(device: String, service: String, completion: @escaping ([(uuid: String, properties: UInt8)]?) -> Void)
    func read(device: String, characteristic: String, completion: @escaping ([UInt8]?) -> Void)
    func write(device: String, characteristic: String, value: [UInt8], withResponse: Bool, completion: @escaping (Bool) -> Void)
    func setNotifications(device: String, characteristic: String, enabled: Bool, onValue: @escaping ([UInt8]) -> Void) -> Bool
}

/// A Wi-Fi network, as a scan or the current link reports it.
public struct WiFiNetwork: Equatable {
    public enum Security: Int { case open, wep, wpaPersonal, wpa2Personal, wpa3Personal, enterprise }
    public var ssid: String
    public var bssid: String
    public var rssi: Int
    public var channel: Int
    public var security: Security

    public init(ssid: String, bssid: String, rssi: Int, channel: Int, security: Security) {
        (self.ssid, self.bssid, self.rssi, self.channel, self.security) = (ssid, bssid, rssi, channel, security)
    }
}

/// Wi-Fi interfaces, as a Core WLAN framework builds on them. Results come to the closures given, inside the platform's event loop.
public protocol WiFiProviding: AnyObject {
    var interfaceNames: [String] { get }
    func hardwareAddress(of interface: String) -> String?
    func isPoweredOn(_ interface: String) -> Bool
    func setPower(_ on: Bool, for interface: String) -> Bool
    func scan(interface: String, completion: @escaping ([WiFiNetwork]?) -> Void)
    func join(interface: String, ssid: String, passphrase: String?, completion: @escaping (Bool) -> Void)
    func leave(interface: String)
    func currentNetwork(of interface: String) -> WiFiNetwork?
    /// Called when an interface's power or network changes.
    var onLinkChange: ((String) -> Void)? { get set }
}

/// Small persistent values by domain and key, which survive a restart.
public struct PlatformStorage {
    fileprivate let table: UnsafePointer<TKPStorageInterface>

    /// The value stored under the key, or nil if there is none.
    public func value(domain: String, key: String) -> [UInt8]? {
        var length = 0
        var found = false
        guard table.pointee.get(domain, key, nil, 0, &length, &found) == kTKPStatusOK, found else { return nil }
        var bytes = [UInt8](repeating: 0, count: length)
        guard table.pointee.get(domain, key, &bytes, length, &length, &found) == kTKPStatusOK, found else { return nil }
        return bytes
    }

    /// Stores a value, replacing any; false if the platform could not keep it.
    @discardableResult public func set(_ value: [UInt8], domain: String, key: String) -> Bool {
        table.pointee.set(domain, key, value, value.count) == kTKPStatusOK
    }

    /// Removes the key.
    @discardableResult public func remove(domain: String, key: String) -> Bool {
        table.pointee.remove(domain, key) == kTKPStatusOK
    }

    /// The keys of a domain, in no fixed order.
    public func keys(domain: String) -> [String] {
        var keys: [String] = []
        withUnsafeMutablePointer(to: &keys) { pointer in
            _ = table.pointee.enumerate(domain, { context, key in
                context!.assumingMemoryBound(to: [String].self).pointee.append(String(cString: key!))
                return true
            }, pointer)
        }
        return keys
    }

    /// Removes every key of a domain.
    @discardableResult public func purge(domain: String) -> Bool { table.pointee.purgeDomain(domain) == kTKPStatusOK }
}

extension CPlatform {
    /// The platform's persistent storage, if it has any.
    public var storage: PlatformStorage? {
        extensionTable(kTKPStorageExtension, UInt32(kTKPStorageVersion)).map {
            PlatformStorage(table: $0.assumingMemoryBound(to: TKPStorageInterface.self))
        }
    }

    /// `count` bytes from the system's source of entropy.
    public func randomBytes(count: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: count)
        return table.pointee.randomBytes(&bytes, count) == kTKPStatusOK ? bytes : nil
    }

    /// Writes a message to the platform's log.
    public func log(_ message: String, subsystem: String = "", level: Int = 1) {
        table.pointee.log(TKPLogLevel(UInt32(level)), subsystem, message)
    }
}
