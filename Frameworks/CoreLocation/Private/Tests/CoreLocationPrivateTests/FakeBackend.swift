@testable import CoreLocationPrivate

/// A platform whose answers the test gives.
final class FakeBackend: LocationBackend, @unchecked Sendable {
    weak var delegate: (any LocationBackendDelegate)?
    var available = true
    var current = LocationPermission.notDetermined
    var canAsk = true
    var canStart = true
    var log: [String] = []

    func isAvailable() -> Bool { available }
    func permission() -> LocationPermission { current }
    func requestPermission() -> Bool { log.append("ask"); return canAsk }
    func startUpdates(accuracy: Double) -> Bool { log.append("start \(Int(accuracy))"); return canStart }
    func stopUpdates() { log.append("stop") }
    func pump() {}
}

/// A service over a fake platform, whose events the test sends.
struct Fixture {
    let backend = FakeBackend()
    let service: LocationService

    init(_ permission: LocationPermission = .notDetermined, available: Bool = true) {
        (backend.current, backend.available) = (permission, available)
        service = LocationService(backend: backend)
    }

    func answer(_ permission: LocationPermission) {
        service.sync {
            backend.current = permission
            service.permissionChanged(permission)
        }
    }

    func find(_ latitude: Double, _ longitude: Double = 0) {
        service.sync { service.positionFound(Fix(latitude: latitude, longitude: longitude)) }
    }
}

final class Log<Event>: @unchecked Sendable {
    var events: [Event] = []
    func take() -> [Event] {
        defer { events = [] }
        return events
    }
}

/// A flat world, where a degree of latitude is 1000 meters.
func flat(_ a: Fix, _ b: Fix) -> Double { abs(a.latitude - b.latitude) * 1000 }
func flat(_ fix: Fix, _ latitude: Double, _ longitude: Double) -> Double { abs(fix.latitude - latitude) * 1000 }
