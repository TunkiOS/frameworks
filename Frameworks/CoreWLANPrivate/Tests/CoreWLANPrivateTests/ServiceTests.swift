import Dispatch
import Testing
@testable import CoreWLANPrivate

/// A platform that answers from memory and finishes requests when pumped.
private final class FakeBackend: WiFiBackend, @unchecked Sendable {
    var available = true
    weak var delegate: WiFiBackendDelegate?
    var names = ["en1"]
    var powered = true
    var current: ScanRecord?
    var scanResult = [ScanRecord(ssid: "home", bssid: "aa:bb:cc:dd:ee:ff", rssi: -50, channel: 6, band: .band2GHz, security: .wpa2Personal)]
    var scanStatus = WiFiStatus.success
    var startStatus = WiFiStatus.success
    var finishes = true
    var pendingScans: [(UInt64, String)] = []
    var pendingJoins: [UInt64] = []
    var joinStatus = WiFiStatus.success
    var joined: (ssid: String, passphrase: String?)?

    func interfaceNames() -> [String] { names }
    func hardwareAddress(_ interface: String) -> String? { "00:11:22:33:44:55" }
    func power(_ interface: String) -> Bool { powered }
    func setPower(_ interface: String, on: Bool) -> WiFiStatus { powered = on; return .success }
    func leave(_ interface: String) { current = nil }
    func currentNetwork(_ interface: String) -> ScanRecord? { current }
    func startScan(request: UInt64, interface: String) -> WiFiStatus {
        guard startStatus == .success else { return startStatus }
        if finishes { pendingScans.append((request, interface)) }
        return .success
    }
    func startJoin(request: UInt64, interface: String, ssid: String, passphrase: String?) -> WiFiStatus {
        guard startStatus == .success else { return startStatus }
        joined = (ssid, passphrase)
        if finishes { pendingJoins.append(request) }
        return .success
    }
    func pump() {
        for (request, interface) in pendingScans { delegate?.scanFinished(request: request, interface: interface, records: scanResult, status: scanStatus) }
        pendingScans = []
        for request in pendingJoins { delegate?.joinFinished(request: request, status: joinStatus) }
        pendingJoins = []
    }
}

private final class Recorder: LinkObserver, @unchecked Sendable {
    private let lock = DispatchSemaphore(value: 1)
    private var seen: [(String, [LinkEvent])] = []
    func interface(_ name: String, produced events: [LinkEvent]) { lock.wait(); seen.append((name, events)); lock.signal() }
    var events: [LinkEvent] { lock.wait(); defer { lock.signal() }; return seen.flatMap { $0.1 } }
}

@Suite struct ServiceTests {
    @Test func readsTheBackend() {
        let backend = FakeBackend()
        let service = WiFiService(backend: backend)
        #expect(service.interfaceNames() == ["en1"])
        #expect(service.hardwareAddress("en1") == "00:11:22:33:44:55")
        #expect(service.power("en1"))
        #expect(service.setPower("en1", on: false) == .success && !backend.powered)
        #expect(service.currentNetwork("en1") == nil)
        backend.current = backend.scanResult[0]
        #expect(service.currentNetwork("en1")?.ssid == "home")
        service.leave("en1")
        #expect(service.currentNetwork("en1") == nil)
    }

    @Test func withoutWiFiNothingWorks() {
        let backend = FakeBackend()
        backend.available = false
        let service = WiFiService(backend: backend)
        #expect(service.interfaceNames().isEmpty && !service.power("en1") && service.hardwareAddress("en1") == nil)
        #expect(service.setPower("en1", on: true) == .unsupported)
        #expect(service.scan("en1").status == .unsupported)
        #expect(service.join("en1", ssid: "x", passphrase: nil).status == .unsupported)
    }

    @Test func aScanWaitsForTheBackendAndFillsTheCache() {
        let service = WiFiService(backend: FakeBackend())
        #expect(service.cachedScan("en1").isEmpty)
        let outcome = service.scan("en1", timeout: 5)
        #expect(outcome.status == .success && !outcome.timedOut)
        #expect(outcome.records.map(\.ssid) == ["home"])
        #expect(service.cachedScan("en1").map(\.ssid) == ["home"])
    }

    @Test func aScanThatNeverFinishesTimesOut() {
        let backend = FakeBackend()
        backend.finishes = false
        let outcome = WiFiService(backend: backend).scan("en1", timeout: 0.1)
        #expect(outcome.timedOut && outcome.status == .unavailable)
    }

    @Test func aRefusedStartIsReportedAtOnce() {
        let backend = FakeBackend()
        backend.startStatus = .unsupported
        let service = WiFiService(backend: backend)
        #expect(service.scan("en1").status == .unsupported)
        #expect(service.join("en1", ssid: "x", passphrase: nil).status == .unsupported)
    }

    @Test func aFailedScanLeavesTheCacheAlone() {
        let backend = FakeBackend()
        let service = WiFiService(backend: backend)
        _ = service.scan("en1", timeout: 5)
        backend.scanStatus = .failure
        backend.scanResult = []
        let outcome = service.scan("en1", timeout: 5)
        #expect(outcome.status == .failure)
        #expect(service.cachedScan("en1").count == 1)
    }

    @Test func joiningPassesTheNameAndPassphrase() {
        let backend = FakeBackend()
        let service = WiFiService(backend: backend)
        let result = service.join("en1", ssid: "home", passphrase: "secret", timeout: 5)
        #expect(result.status == .success && !result.timedOut)
        #expect(backend.joined?.ssid == "home" && backend.joined?.passphrase == "secret")
        backend.joinStatus = .failure
        #expect(service.join("en1", ssid: "home", passphrase: nil, timeout: 5).status == .failure)
    }

    @Test func observersHearScansAndChanges() async throws {
        let backend = FakeBackend()
        let service = WiFiService(backend: backend)
        let recorder = Recorder()
        service.observe(recorder)
        _ = service.scan("en1", timeout: 5)
        service.onQueue { backend.current = backend.scanResult[0]; service.linkChanged("en1") }
        try await Task.sleep(nanoseconds: 50_000_000)
        let events = recorder.events
        #expect(events.contains(.scanCache))
        #expect(events.contains(.ssid) && events.contains(.link))
    }
}
