import CoreRoutine
import Foundation

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

func testPlaces() {
    let date = Date(timeIntervalSince1970: 1000), location = RTLocation(latitude: 1, longitude: 2, horizontalUncertainty: 3, date: date)
    check(location.latitude == 1 && location.longitude == 2 && location.uncertainty == 3 && location.date == date, "a location")
    check((location.copy() as! RTLocation).isEqual(location), "a copy")
    let visit = RTLocationOfInterestVisit(identifier: UUID(), entry: date, exit: date + 60, location: location, locationOfInterestConfidence: 0.5, locationOfInterestSource: 3)
    check(visit.entryDate == date && visit.exitDate == date + 60 && visit.locationOfInterestConfidence == 0.5 && visit.locationOfInterestSource == 3, "a visit")
    let identifier = UUID()
    let place = RTLocationOfInterest(location: location, confidence: 0.75, identifier: identifier, type: 1, typeSource: 2, visits: [visit], customLabel: "Shop", mapItem: nil)!
    check(place.latitude == 1 && place.longitude == 2 && place.uncertainty == 3 && place.confidence == 0.75 && place.identifier == identifier, "a place")
    check(place.type == 1 && place.typeSource == 2 && place.visits?.count == 1 && place.customLabel == "Shop" && place.preferredName == "Shop", "a place")
    check(RTLocationOfInterest(location: location, confidence: 1, identifier: nil, type: 0, typeSource: 0, visits: nil, customLabel: nil, mapItem: nil) == nil, "no identifier")
}

/// Nobody asks Apple's, which would answer with where the user has been.
func testManager() {
    let manager = RTRoutineManager.default(), done = DispatchSemaphore(value: 0)
    check(manager === RTRoutineManager.default(), "one manager")
    var counts: [Int?] = []
    let handler: ([RTLocationOfInterest]?, Error?) -> Void = { places, error in
        check(error == nil, "no error")
        counts.append(places?.count)
        done.signal()
    }
    manager.fetchLocationsOfInterest(ofType: 0, withHandler: handler)
    check(done.wait(timeout: .now() + 5) == .success, "an answer")
    manager.fetchLocationsOfInterestVisited(since: Date(), withHandler: handler)
    check(done.wait(timeout: .now() + 5) == .success && counts == [0, 0], "no places")
}

testPlaces()
if !Bundle(for: RTRoutineManager.self).bundlePath.hasPrefix("/System/") { testManager() }
print("CoreRoutine tests passed")
