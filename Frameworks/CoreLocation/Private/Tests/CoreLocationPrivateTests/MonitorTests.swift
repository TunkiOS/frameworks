import Testing
@testable import CoreLocationPrivate

private func event(_ identifier: String, _ containment: Containment, crossing: Bool = false, _ diagnostics: Diagnostics = []) -> MonitorEvent {
    MonitorEvent(identifier: identifier, containment: containment, isCrossing: crossing, diagnostics: diagnostics)
}

private let circle = MonitoredPlace.circle(latitude: 10, longitude: 0, radius: 500)

@Test func tellsWhenTheLocationCrossesAnEdge() {
    let fixture = Fixture(.allowed), log = Log<MonitorEvent>()
    let monitor = ConditionMonitor(service: fixture.service, measure: flat) { log.events.append($0) }
    monitor.add(circle, identifier: "a")
    #expect(log.take() == [event("a", .unknown, .locationUnavailable)])
    for latitude in [9, 9.4, 9.6, 10.5, 10.6] { fixture.find(latitude) }
    #expect(log.take() == [event("a", .outside), event("a", .inside, crossing: true), event("a", .outside, crossing: true)])
    #expect(monitor.containment(of: "a") == .outside && monitor.containment(of: "b") == nil)
    monitor.remove("a")
    fixture.find(10)
    #expect(log.take().isEmpty && monitor.identifiers.isEmpty && fixture.backend.log == ["start 0", "stop"])
}

@Test func assumedStates() {
    let fixture = Fixture(.allowed), log = Log<MonitorEvent>()
    let monitor = ConditionMonitor(service: fixture.service, measure: flat) { log.events.append($0) }
    fixture.find(10)
    monitor.add(circle, identifier: "a", assuming: .inside)
    #expect(log.take().isEmpty)
    // In place of the first.
    monitor.add(circle, identifier: "a", assuming: .outside)
    #expect(log.take() == [event("a", .inside, crossing: true)] && monitor.identifiers == ["a"])
}

@Test func whatCannotBeMonitored() {
    let fixture = Fixture(.denied), log = Log<MonitorEvent>()
    let monitor = ConditionMonitor(service: fixture.service, measure: flat) { log.events.append($0) }
    monitor.add(.beacon, identifier: "b")
    monitor.add(circle, identifier: "a")
    #expect(log.take() == [event("b", .unknown, .conditionUnsupported), event("a", .unknown, [.authorizationDenied, .locationUnavailable])])
    for number in 2..<ConditionMonitor.limit { monitor.add(.beacon, identifier: "\(number)") }
    _ = log.take()
    monitor.add(circle, identifier: "one more")
    #expect(log.take() == [event("one more", .unknown, .conditionLimitExceeded)] && monitor.identifiers.count == 20)
}
