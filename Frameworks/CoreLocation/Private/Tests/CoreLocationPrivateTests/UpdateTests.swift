import Testing
@testable import CoreLocationPrivate

private func client(_ fixture: Fixture, _ log: Log<UpdateEvent>) -> UpdateClient {
    UpdateClient(service: fixture.service, measure: flat) { log.events.append($0) }
}

private func latitudes(_ events: [UpdateEvent]) -> [Double] {
    events.compactMap { if case .location(let fix) = $0 { fix.latitude } else { nil } }
}

@Test func updatesBeginOnceAllowed() {
    let fixture = Fixture(), log = Log<UpdateEvent>()
    let client = client(fixture, log)
    client.start()
    #expect(fixture.backend.log == ["ask"])
    fixture.answer(.allowed)
    fixture.find(1)
    #expect(fixture.backend.log == ["ask", "start 0"])
    #expect(log.take() == [.authorization(.whenInUse), .location(Fix(latitude: 1, longitude: 0))])
    client.stop()
    fixture.find(2)
    #expect(log.take().isEmpty && fixture.backend.log.last == "stop")
}

@Test func filtersByDistanceFromTheLastUpdate() {
    let fixture = Fixture(.allowed), log = Log<UpdateEvent>()
    let client = client(fixture, log)
    client.distanceFilter = 100
    client.start()
    for latitude in [0, 0.05, 0.09, 0.1, 0.15, 0.21] { fixture.find(latitude) }
    #expect(latitudes(log.take()) == [0, 0.1, 0.21])
    // Beginning again changes nothing, but after an end the last position comes first.
    client.start()
    #expect(log.take().isEmpty)
    client.stop()
    client.start()
    #expect(latitudes(log.take()) == [0.21])
}

@Test func oneLocation() {
    let fixture = Fixture(.allowed), log = Log<UpdateEvent>()
    let client = client(fixture, log)
    client.requestOne()
    fixture.find(1)
    fixture.find(2)
    #expect(latitudes(log.take()) == [1] && fixture.backend.log == ["start 0", "stop"])
    // Ended before it came.
    fixture.answer(.notDetermined)
    client.requestOne()
    client.stop()
    fixture.answer(.allowed)
    fixture.find(3)
    #expect(latitudes(log.take()).isEmpty)
    // Failed.
    let other = Fixture(.allowed)
    let failing = UpdateClient(service: other.service, measure: flat) { log.events.append($0) }
    other.backend.canStart = false
    failing.requestOne()
    #expect(log.take() == [.unknown])
}

@Test func deniedUpdatesFail() {
    let fixture = Fixture(.denied), log = Log<UpdateEvent>()
    let client = client(fixture, log)
    client.start()
    #expect(log.take() == [.denied])
    fixture.answer(.allowed)
    client.start()
    fixture.answer(.denied)
    #expect(log.take() == [.authorization(.whenInUse), .authorization(.denied), .denied])
}

@Test func significantChanges() {
    let fixture = Fixture(.allowed), log = Log<UpdateEvent>()
    let client = client(fixture, log)
    client.startSignificantChanges()
    for latitude in [0, 0.1, 0.4, 0.5, 0.9, 1.1] { fixture.find(latitude) }
    #expect(latitudes(log.take()) == [0, 0.5, 1.1])
    #expect(fixture.backend.log == ["start 500"])
    client.stopSignificantChanges()
    #expect(fixture.backend.log.last == "stop")
}

@Test func liveUpdates() {
    let fixture = Fixture(), log = Log<LiveUpdate>()
    let updates = LiveUpdates(service: fixture.service) { log.events.append($0) }
    fixture.service.sync {}
    #expect(log.take() == [LiveUpdate(fix: nil, diagnostics: .locationUnavailable)])
    fixture.answer(.allowed)
    fixture.find(1)
    updates.pause()
    fixture.find(2)
    #expect(log.take().map(\.fix?.latitude) == [1])
    updates.resume()
    updates.resume()
    #expect(log.take().map(\.fix?.latitude) == [2])
    fixture.answer(.denied)
    #expect(log.take() == [LiveUpdate(fix: nil, diagnostics: [.authorizationDenied, .locationUnavailable])])
    updates.invalidate()
    fixture.answer(.allowed)
    fixture.find(3)
    #expect(log.take().isEmpty && fixture.backend.log.last == "stop")
}
