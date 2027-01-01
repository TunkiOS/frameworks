import Testing
@testable import UIKitPrivate

@Test func stopsGoOnFromTheStartOrFromTheLast() {
    let fromStart = TabStops(locations: [40], interval: 30, measuresFromLast: false)
    #expect([0, 39, 40, 60, 89].map { fromStart.next(after: $0) } == [40, 40, 60, 90, 90])
    let fromLast = TabStops(locations: [40], interval: 30, measuresFromLast: true)
    #expect([0, 39, 40, 60, 70].map { fromLast.next(after: $0) } == [40, 40, 70, 70, 100])
}

@Test func stopsAreTakenInTheirOrder() {
    let stops = TabStops(locations: [60, 40], interval: 0, measuresFromLast: false)
    #expect(stops.next(after: 10) == 60)
    #expect(stops.next(after: 60) == nil)
    #expect(stops.firstMade == nil)
}

@Test func anIntervalBelowNothingMakesNoStop() {
    #expect(TabStops(locations: [], interval: -5, measuresFromLast: true).next(after: 0) == nil)
    #expect(TabStops(locations: [], interval: 28, measuresFromLast: true).firstMade == 28)
}
