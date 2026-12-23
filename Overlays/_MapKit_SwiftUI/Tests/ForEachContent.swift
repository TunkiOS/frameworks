// ForEach over map content, as a program built against the SDK uses it:
// each initializer keeps the collection it was given as its data, which
// DynamicMapContent reads, and makes each element's content with the
// closure. Run by Scripts/test-mapkit-swiftui.sh against the system's
// _MapKit_SwiftUI and against this repository's.

import CoreLocation
import MapKit
import SwiftUI

struct Place: Identifiable {
    let id: Int
    let name: String
}

var failures = 0
func check(_ condition: Bool, _ message: String) {
    if !condition {
        print("FAIL: \(message)")
        failures += 1
    }
}

@MainActor
func pin(_ title: String) -> Annotation<Text, EmptyView> {
    Annotation(title, coordinate: CLLocationCoordinate2D(latitude: 0, longitude: 0)) { EmptyView() }
}

func count<C: DynamicMapContent>(_ content: C) -> Int { content.data.count }

@MainActor
func run() {
    let places = [Place(id: 1, name: "a"), Place(id: 2, name: "b"), Place(id: 3, name: "c")]
    var made: [String] = []

    let byID = ForEach(places) { place in
        pin(place.name)
    }
    check(byID.data.map(\.id) == [1, 2, 3], "init(_:content:) keeps the data")
    check(count(byID) == 3, "init(_:content:) is DynamicMapContent over the data")
    _ = byID.content(places[1])

    let byKeyPath = ForEach(places, id: \.name) { place -> Annotation<Text, EmptyView> in
        made.append(place.name)
        return pin(place.name)
    }
    check(byKeyPath.data.map(\.name) == ["a", "b", "c"], "init(_:id:content:) keeps the data")
    _ = byKeyPath.content(places[2])
    check(made == ["c"], "init(_:id:content:) makes content with its closure")

    let byRange = ForEach(0..<4) { index in
        pin("\(index)")
    }
    check(byRange.data == 0..<4, "init(_:content:) over a range keeps the range")
    check(count(byRange) == 4, "the range form is DynamicMapContent over the range")
}

MainActor.assumeIsolated { run() }
print(failures == 0 ? "PASS" : "\(failures) failed")
exit(failures == 0 ? 0 : 1)
