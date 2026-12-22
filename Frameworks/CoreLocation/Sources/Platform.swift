internal import CTKP
import CoreLocationPrivate
import Foundation

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The framework's one link to the platform layer's C interface: it opens the platform library, and adapts the
/// location and permissions extensions to the backend the private module drives. Every call is made on the service's
/// queue, and every callback arrives on it.
final class PlatformLocation: LocationBackend, @unchecked Sendable {
    static let shared = PlatformLocation()

    weak var delegate: (any LocationBackendDelegate)?

    private var core: UnsafePointer<TKPInterface>?
    private var location: UnsafePointer<TKPLocationInterface>?
    private var permissions: UnsafePointer<TKPPermissionsInterface>?
    private var isLoaded = false

    /// Opens the platform library the first time it is needed: the one TKP_PLATFORM_LIBRARY names, or the default.
    private func load() {
        guard !isLoaded else { return }
        isLoaded = true
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let lookup = table.pointee.extension else { return }
        core = table
        if let found = lookup(kTKPLocationExtension, UInt32(kTKPLocationVersion)) {
            let interface = found.assumingMemoryBound(to: TKPLocationInterface.self)
            let handler = kept(TKPLocationHandler(size: UInt32(MemoryLayout<TKPLocationHandler>.size), context: nil, fixUpdated: { _, fix in
                guard let fix = fix?.pointee else { return }
                PlatformLocation.shared.delegate?.positionFound(Fix(fix))
            }, failed: { _, _ in PlatformLocation.shared.delegate?.positionFailed() }))
            if interface.pointee.start(handler) == .success { location = interface }
        }
        if let found = lookup(kTKPPermissionsExtension, UInt32(kTKPPermissionsVersion)) {
            let interface = found.assumingMemoryBound(to: TKPPermissionsInterface.self)
            let handler = kept(TKPPermissionsHandler(size: UInt32(MemoryLayout<TKPPermissionsHandler>.size), context: nil, statusChanged: { _, permission, status in
                if permission == .location { PlatformLocation.shared.delegate?.permissionChanged(LocationPermission(status)) }
            }))
            if interface.pointee.start(handler) == .success { permissions = interface }
        }
    }

    func isAvailable() -> Bool {
        load()
        return location != nil
    }

    /// A platform that keeps no permissions lets every program know.
    func permission() -> LocationPermission {
        load()
        return permissions.map { LocationPermission($0.pointee.status(.location)) } ?? .allowed
    }

    func requestPermission() -> Bool { permissions?.pointee.request(.location) == .success }
    func startUpdates(accuracy: Double) -> Bool { location?.pointee.startUpdates(accuracy) == .success }
    func stopUpdates() { location?.pointee.stopUpdates() }
    func pump() { _ = core?.pointee.pumpEvents(0) }
}

extension LocationPermission {
    init(_ status: TKPPermissionStatus) {
        self = switch status {
        case .denied: .denied
        case .allowed: .allowed
        case .unsupported: .unsupported
        default: .notDetermined
        }
    }
}

extension Fix {
    /// The platform's position, whose values below 0 are not known.
    init(_ fix: TKPLocationFix) {
        func known(_ value: Double) -> Double? { value < 0 ? nil : value }
        self.init(latitude: fix.latitude, longitude: fix.longitude, altitude: known(fix.altitude), accuracy: known(fix.accuracy),
                  speed: known(fix.speed), course: known(fix.course), time: fix.timestamp)
    }
}
