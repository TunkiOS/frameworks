import Testing
@testable import CoreLocationPrivate

@Test func asksOnceAndTellsTheAnswer() {
    let fixture = Fixture(), log = Log<LocationEvent>()
    _ = fixture.service.addObserver { log.events.append($0) }
    #expect(fixture.service.authorization == .notDetermined && fixture.service.isEnabled)
    fixture.service.requestAuthorization(always: false)
    fixture.service.requestAuthorization(always: false)
    #expect(fixture.backend.log == ["ask"] && fixture.service.isRequesting)
    #expect(fixture.service.diagnostics == .authorizationRequestInProgress)
    fixture.answer(.allowed)
    #expect(log.take() == [.authorization(.whenInUse)] && !fixture.service.isRequesting && fixture.service.diagnostics == [])
    // Told only when it changes.
    fixture.answer(.allowed)
    #expect(log.take().isEmpty)
    fixture.answer(.denied)
    #expect(log.take() == [.authorization(.denied)] && fixture.service.diagnostics == .authorizationDenied)
}

@Test func keepsWhetherItIsForAlways() {
    let backend = FakeBackend(), kept = Log<Bool>()
    backend.current = .allowed
    let service = LocationService(backend: backend, isAlways: true) { kept.events.append($0) }
    #expect(service.authorization == .always)
    service.requestAuthorization(always: false)
    #expect(service.authorization == .always && kept.events.isEmpty)

    let other = LocationService(backend: backend) { kept.events.append($0) }
    #expect(other.authorization == .whenInUse)
    other.requestAuthorization(always: true)
    #expect(other.authorization == .always && kept.events == [true])
}

@Test func withoutAPlatformARequestIsRefused() {
    let fixture = Fixture(available: false), log = Log<LocationEvent>()
    _ = fixture.service.addObserver { log.events.append($0) }
    #expect(!fixture.service.isEnabled && fixture.service.authorization == .notDetermined)
    fixture.service.requestAuthorization(always: true)
    #expect(log.events == [.authorization(.denied)])
    #expect(fixture.service.diagnostics == [.authorizationDenied, .authorizationDeniedGlobally])
}

@Test func asksThePlatformForTheBestAccuracyWanted() {
    let fixture = Fixture(.allowed)
    let first = fixture.service.addObserver { _ in }, second = fixture.service.addObserver { _ in }
    fixture.service.startUpdates(for: first, accuracy: 100)
    fixture.service.startUpdates(for: second, accuracy: -1)
    fixture.service.startUpdates(for: first, accuracy: 10)
    fixture.service.removeObserver(second)
    fixture.service.stopUpdates(for: first)
    #expect(fixture.backend.log == ["start 100", "start 0", "start 10", "stop"])
}

@Test func thePositionIsKnownOnlyWhenAllowed() {
    let fixture = Fixture(.allowed)
    fixture.find(1)
    #expect(fixture.service.lastFix?.latitude == 1)
    fixture.answer(.denied)
    fixture.find(2)
    #expect(fixture.service.lastFix == nil)
}

@Test func onlyAlways() {
    let backend = FakeBackend()
    let service = LocationService(backend: backend, hasWhenInUse: false)
    service.requestAuthorization(always: false)
    #expect(backend.log == ["ask"])
    service.sync {
        backend.current = .allowed
        service.permissionChanged(.allowed)
    }
    #expect(service.authorization == .always)
}
