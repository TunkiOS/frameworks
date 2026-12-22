import Foundation
import MapKitPrivate
import Testing

// The numbers were recorded from Apple's MapKit on macOS 27.0, except where a comment says otherwise.

private func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-6) -> Bool { abs(a - b) <= tolerance }
private let world = MapPoint.world

@Test func projection() {
    let point = MapPoint(Coordinate(37.33182, -122.03118))
    #expect(near(point.x, 43224685.084671997) && near(point.y, 104172664.572347566))
    #expect(near(MapPoint(Coordinate(90, 0)).y, 439674.402483538) && MapPoint(Coordinate(51.5, 190)) == MapPoint(-1, -1))
    #expect(near(MapPoint(1e8, 5e7).coordinate.latitude, 74.141538103337) && near(MapPoint(3e8, 5e7).coordinate.longitude, -137.668647766113))
    #expect(near(MapPoint(-1e7, -1e7).coordinate.longitude, 166.588954925537) && MapPoint(world, 0).coordinate.longitude == 180)
}

@Test func scales() {
    for (latitude, meters) in [(0.0, 0.148289773338), (37.33182, 0.118345659125), (80, 0.025981817045), (85.05112878, 0.030365852118), (90, 0.254037220798)] {
        #expect(near(Geodesy.metersPerMapPoint(at: latitude), meters, 1e-11))
    }
    let region = Geodesy.region(center: Coordinate(45, 10), latitudinalMeters: 1000, longitudinalMeters: 2000)
    #expect(near(region.latitudeDelta, 0.008998328965, 1e-11) && near(region.longitudeDelta, 0.025365643944, 1e-11))
    #expect(near(Geodesy.sphericalDistance(Coordinate(0, 0), Coordinate(1, 0)), 111319.892219, 1e-5))
}

@Test func rectangles() {
    let a = MapRect(10, 20, 100, 50), b = MapRect(60, 40, 100, 100)
    #expect(a.union(b) == MapRect(10, 20, 150, 120) && a.union(.null) == a && MapRect.null.union(a) == a)
    #expect(a.intersection(b) == MapRect(60, 40, 50, 30) && a.intersection(MapRect(500, 500, 1, 1)).isNull && a.intersection(MapRect(110, 20, 5, 5)) == MapRect(110, 20, 0, 5))
    #expect(a.intersects(b) && !a.intersects(MapRect(110, 20, 5, 5)) && !a.intersects(.null))
    #expect(a.inset(60, 5) == MapRect(70, 25, -20, 40) && MapRect.null.inset(5, 5).isNull && a.offset(3, -4) == MapRect(13, 16, 100, 50))
    #expect(a.contains(MapPoint(110, 70)) && !a.contains(MapPoint(9, 50)) && a.contains(a) && !a.contains(b) && a.contains(MapRect.null) && !MapRect.null.contains(a))
    #expect(a.divided(30, from: .maxX) == (slice: MapRect(80, 20, 30, 50), remainder: MapRect(10, 20, 70, 50)))
    #expect(a.divided(30, from: .minY) == (slice: MapRect(10, 20, 100, 30), remainder: MapRect(10, 50, 100, 20)))
    #expect(a.divided(300, from: .minX) == (slice: a, remainder: MapRect(110, 20, 0, 50)) && a.divided(-3, from: .minX).slice == MapRect(10, 20, 0, 50))
}

@Test func remainders() {
    #expect(!MapRect(10, 20, 100, 50).spans180thMeridian && MapRect(world - 10, 5, 30, 10).spans180thMeridian && MapRect(-10, 5, 30, 10).spans180thMeridian && !MapRect(world + 5, 5, 30, 10).spans180thMeridian && !MapRect.world.spans180thMeridian)
    #expect(MapRect(10, 20, 100, 50).remainder.isNull && MapRect(world - 10, 5, 30, 10).remainder == MapRect(0, 5, 20, 10))
    #expect(MapRect(-10, 5, 30, 10).remainder == MapRect(world - 10, 5, 10, 10) && MapRect(world + 5, 5, 30, 10).remainder == MapRect(0, 5, 35, 10))
}

@Test func regions() {
    let region = Region(MapRect(1e8, 8e7, 1e7, 2e7))
    #expect(near(region.center.latitude, 50.886899948612) && near(region.center.longitude, -39.18402671814) && near(region.latitudeDelta, 16.951001400307) && near(region.longitudeDelta, 13.411045074463))
    let rect = MapRect(Region(center: Coordinate(37, -122), latitudeDelta: 1, longitudeDelta: 2))
    #expect(near(rect.x, 42502280.5, 0.1) && near(rect.y, 104016319, 1) && near(rect.width, 1491308.09, 0.01) && near(rect.height, 933665.139, 0.001))
    #expect(Region(.null) == Region(center: Coordinate(-180, -180), latitudeDelta: 0, longitudeDelta: 0))
    #expect(!Region(center: Coordinate(100, 0), latitudeDelta: 1, longitudeDelta: 1).isValid && !Region(center: Coordinate(1, 0), latitudeDelta: -1, longitudeDelta: 1).isValid)
}

@Test func roads() {
    let widths: [(Double, Double)] = [(1.0 / 1048576, 2), (1.0 / 8192, 3), (1.0 / 1024, 4), (1.0 / 256, 6), (1.0 / 32, 9), (0.25, 15), (0.5, 16), (1, 21), (4, 21)]
    for (scale, width) in widths { #expect(Roads.width(zoomScale: scale) * scale == width) }
}

@Test func shapes() {
    let line = PointList(coordinates: [Coordinate(10, 10), Coordinate(20, 30), Coordinate(0, 40), Coordinate(-5, 5)])
    #expect(near(line.bounds.x, 137945998.2, 0.1) && near(line.bounds.width, 26097891.6, 0.1) && near(line.bounds.middle.coordinate.latitude, 7.683182457))
    #expect(near(line.locations[1], 0.279429084293) && near(line.locations[2], 0.561445918273) && line.locations[0] == 0 && line.locations[3] == 1)
    let crossing = PointList(coordinates: [Coordinate(10, 170), Coordinate(20, -170), Coordinate(30, -160)])
    #expect(near(crossing.points[1].x, 275891996.444444) && near(crossing.bounds.middle.coordinate.longitude, -175))
    #expect(PointList(coordinates: []).bounds.isNull && PointList(coordinates: [Coordinate(1, 1)]).locations[0].isNaN)
    #expect(near(Circles.bounds(center: Coordinate(37, 10), radius: 1000).width, 16826.552, 0.001) && near(Circles.bounds(center: Coordinate(60, 10), radius: 1e6).height, 26773370.8, 0.1))
    #expect(near(Circles.radius(in: MapRect(1e8, 1e8, 1e6, 2e6)), 113038.7, 40))
}

@Test func geodesics() {
    let path = Geodesy.path(through: [Coordinate(37, -122), Coordinate(51.5, 0)])
    #expect(path.count == 8699 && Geodesy.path(through: [Coordinate(35, 140), Coordinate(37, -122)]).count == 8391 && Geodesy.path(through: [Coordinate(37, -122), Coordinate(37.01, -122)]).count == 3)
    #expect(near(path[1088].latitude, 45.027862586, 1e-3) && near(path[4352].latitude, 63.037056714, 1e-3) && near(path[4352].longitude, -73.511809367, 1e-3))
    let line = Geodesy.line(from: Coordinate(10, 20), to: Coordinate(30, 60)), end = Geodesy.place(from: Coordinate(10, 20), meters: line.meters, heading: line.heading)
    #expect(near(end.latitude, 30, 1e-9) && near(end.longitude, 60, 1e-9))
    #expect(Geodesy.line(from: Coordinate(0, 0), to: Coordinate(0, 180)).meters > 2e7 && Geodesy.path(through: []).isEmpty)
}

@Test func options() {
    let some = OptionFilter.including(3), others = OptionFilter.excluding(3)
    #expect(some.includes(1) && !some.includes(5) && !others.includes(1) && others.includes(4) && others.includes(5))
    #expect(OptionFilter.excluding(0).includes(63) && !OptionFilter.including(0).includes(1))
}

@Test func views() {
    var view = Viewport(width: 400, height: 300)
    #expect(near(view.region.latitudeDelta, 50) && near(view.region.longitudeDelta, 82.486372, 1e-5) && near(view.cameraDistance, 1.05414e7, 100))
    view.show(Region(center: Coordinate(37, -122), latitudeDelta: 1, longitudeDelta: 1))
    #expect(near(view.region.latitudeDelta, 1) && near(view.region.longitudeDelta, 1.669523) && near(view.cameraDistance, 207083, 1))
    #expect(view.fitting(MapRect(1e8, 1e8, 1e6, 1e6)).y == 1e8 && near(view.fitting(MapRect(1e8, 1e8, 1e6, 1e6)).x, 99833333.3, 0.1))
    let padded = view.fitting(MapRect(1e8, 1e8, 1e6, 1e6), padding: Padding(top: 10, left: 20, bottom: 30, right: 40))
    #expect(near(padded.x, 99769230.8, 0.1) && near(padded.y, 99961538.5, 0.1) && near(padded.width, 1538461.54, 0.01))
    view.show(MapRect(1e8, 1e8, 1e6, 1e6), padding: Padding(top: 10, left: 20, bottom: 30, right: 40))
    view.move(to: Coordinate(10, 20))
    #expect(near(view.region.latitudeDelta, 1.170659) && near(view.region.longitudeDelta, 1.584984))
    let place = view.position(of: MapPoint(Coordinate(10.2, 20.1))), corner = view.point(at: 0, 0).coordinate
    #expect(near(place.x, 225.236845) && near(300 - place.y, 201.268211, 1e-3) && near(corner.latitude, 10.584802) && near(corner.longitude, 19.207508))
    view.look(at: Coordinate(0, 0), distance: 100000)
    #expect(near(view.region.latitudeDelta, 0.484655) && near(view.cameraDistance, 100000, 1e-3))
    view.resize(800, 300)
    #expect(near(view.region.longitudeDelta, 1.292417) && near(view.cameraDistance, 100000, 1e-3))
    view.resize(400, 600)
    #expect(near(view.cameraDistance, 200000, 1))
}

@Test func limits() {
    var view = Viewport(width: 400, height: 300)
    view.show(Region(center: Coordinate(37, -122), latitudeDelta: 0, longitudeDelta: 0))
    #expect(near(view.visibleRect.height, 150) && near(view.cameraDistance, 33.2693, 1e-3))
    view.show(MapRect.world)
    #expect(near(view.region.longitudeDelta, 140.625) && near(view.region.latitudeDelta, 93.117721))
    view.resize(2000, 1000)
    #expect(near(view.region.longitudeDelta, 180))
    // Ours: the ends of the world, the camera's range and its boundary.
    view.resize(400, 300)
    view.show(Region(center: Coordinate(89, 0), latitudeDelta: 1, longitudeDelta: 1))
    #expect(near(view.visibleRect.y, 439674.402483538, 1e-3))
    view.show(Region(center: Coordinate(0, 0), latitudeDelta: 1, longitudeDelta: 1))
    view.distances = 1000...50000
    #expect(near(view.cameraDistance, 50000, 1e-3))
    view.distances = nil
    view.boundary = MapRect(Region(center: Coordinate(10, 10), latitudeDelta: 1, longitudeDelta: 1))
    #expect(near(view.region.center.longitude, 9.5) && near(view.region.center.latitude, 9.5, 1e-3))
}

@Test func waiting() {
    var view = Viewport(width: 0, height: 0)
    view.show(Region(center: Coordinate(37, -122), latitudeDelta: 1, longitudeDelta: 1))
    #expect(near(view.region.longitudeDelta, 1))
    view.move(to: Coordinate(10, 20))
    view.resize(400, 300)
    #expect(near(view.region.center.longitude, 20) && near(view.region.center.latitude, 10))
}

@Test func dragging() {
    var view = Viewport(width: 400, height: 300)
    view.show(Region(center: Coordinate(10, 20), latitudeDelta: 5, longitudeDelta: 5))
    let held = view.point(at: 100, 50)
    view.drag(fromX: 100, 50, toX: 150, 80, zoom: 2)
    let place = view.position(of: held)
    #expect(near(place.x, 150) && near(place.y, 80))
    let rect = Viewport.rect(showing: [Coordinate(1, 1), Coordinate(2, 3)])
    #expect(rect.contains(MapPoint(Coordinate(1, 1))) && rect.contains(MapPoint(Coordinate(2, 3))) && !Viewport.rect(showing: [Coordinate(1, 1)]).isEmpty && Viewport.rect(showing: []).isNull)
}

@Test func cameras() {
    var pose = CameraPose(altitude: 500, pitch: 60, heading: -30)
    #expect(near(pose.distance, 1000))
    pose.altitude = 800
    #expect(near(pose.distance, 1600))
    pose.distance = 1000
    #expect(near(pose.altitude, 500))
    pose = CameraPose(center: Coordinate(37, -122), eye: Coordinate(36.99, -122.01), altitude: 1000)
    #expect(near(pose.distance, 1738.96899, 1e-3) && near(pose.pitch, 54.8966293, 1e-4) && near(pose.heading, 38.6139431, 0.2))
    #expect(CameraPose(center: Coordinate(1, 1), eye: Coordinate(1, 1), altitude: 500) == CameraPose(altitude: 500))
}

private func text(_ meters: Double, _ system: SpokenDistance.System) -> String {
    let distance = SpokenDistance(meters: meters, system: system)
    return "\(distance.value) \(distance.unit)"
}

@Test func distances() {
    let metric: [(Double, String)] = [(0.5, "0.0 meters"), (4, "4.0 meters"), (9, "10.0 meters"), (23, "25.0 meters"), (45, "50.0 meters"), (120, "100.0 meters"), (740, "700.0 meters"), (950, "1.0 kilometers"), (1050, "1.1 kilometers"), (9950, "10.0 kilometers"), (15500, "16.0 kilometers"), (-1500, "-1500.0 meters")]
    for (meters, words) in metric { #expect(text(meters, .metric) == words) }
    let feet: [(Double, String)] = [(1, "0.0 feet"), (9, "25.0 feet"), (14, "50.0 feet"), (23, "80.0 feet"), (99, "300.0 feet"), (100, "350.0 feet"), (170, "600.0 feet"), (300, "0.2 miles"), (16093, "10.0 miles"), (-5, "-20.0 feet"), (-1500, "-4925.0 feet")]
    for (meters, words) in feet { #expect(text(meters, .feet) == words) }
    let yards: [(Double, String)] = [(4, "0.0 yards"), (9, "5.0 yards"), (14, "20.0 yards"), (304, "330.0 yards"), (305, "0.2 miles"), (-1500, "-1645.0 yards")]
    for (meters, words) in yards { #expect(text(meters, .yards) == words) }
    #expect(SpokenDistance(meters: 5000, system: .metric).isFractional && !SpokenDistance(meters: 9950, system: .metric).isFractional)
}

@Test func reading() {
    #expect(SpokenDistance.meters(in: "5 mi") == 8046.72 && SpokenDistance.meters(in: "5mi") == 8046.72 && SpokenDistance.meters(in: "3 kilometers") == 3000 && SpokenDistance.meters(in: "1,000 ft") == 0.3048)
    #expect(SpokenDistance.meters(in: "hello") == nil && SpokenDistance.meters(in: "") == nil && SpokenDistance.meters(in: "7") == nil)
}

private func parse(_ json: String) throws -> [GeoJSONObject] { try GeoJSONObject.objects(in: Data(json.utf8)) }

@Test func documents() throws {
    #expect(try parse(#"{"type":"Point","coordinates":[10,20,30]}"#) == [.point(Coordinate(20, 10))])
    #expect(try parse(#"{"type":"GeometryCollection","geometries":[{"type":"Point","coordinates":[10,20]},{"type":"MultiPoint","coordinates":[[1,2],[3,4]]}]}"#) == [.point(Coordinate(20, 10)), .points([Coordinate(2, 1), Coordinate(4, 3)])])
    #expect(try parse(#"{"type":"MultiLineString","coordinates":[[[1,2],[3,4]]]}"#) == [.lines([[Coordinate(2, 1), Coordinate(4, 3)]])])
    #expect(try parse(#"{"type":"MultiPolygon","coordinates":[[[[0,0],[1,0],[0,0]]]]}"#) == [.polygons([[[Coordinate(0, 0), Coordinate(0, 1), Coordinate(0, 0)]]])])
    let features = try parse(#"{"type":"FeatureCollection","features":[{"type":"Feature","id":7,"geometry":{"type":"Point","coordinates":[10,20]},"properties":{"n":1}},{"type":"Feature","id":"q","geometry":null,"properties":null}]}"#)
    #expect(features == [.feature(identifier: "7", properties: Data(#"{"n":1}"#.utf8), geometry: [.point(Coordinate(20, 10))]), .feature(identifier: "q", properties: nil, geometry: [])])
    #expect(try parse(#"{"type":"FeatureCollection","features":[]}"#).isEmpty)
    for bad in [#"{"type":"Nope"}"#, "{}", "[]", #"{"type":"Point"}"#, #"{"type":"Point","coordinates":[10]}"#, #"{"type":"Point","coordinates":[10,200]}"#, #"{"type":"Point","coordinates":["a",2]}"#, #"{"type":"Polygon","coordinates":[]}"#, #"{"type":"Feature","properties":{}}"#] {
        #expect(throws: GeoJSONObject.Problem.self) { try parse(bad) }
    }
    #expect(throws: (any Error).self) { try parse("garbage") }
}

@Test func tiles() {
    #expect(Tile.address("http://x/{z}/{x}/{y}@{scale}.png?{q}", x: 3, y: 2, z: 4, scale: 1.5) == "http://x/4/3/2@2.png?{q}")
    #expect(Tile.level(zoomScale: 1.0 / 4096, tileSize: 256, levels: 0...21) == 8 && Tile.level(zoomScale: 1, tileSize: 256, levels: 0...10) == 10 && Tile.level(zoomScale: 1.0 / 4096, tileSize: 256, levels: 9...21) == nil)
    #expect(Tile.tiles(in: .world, z: 1).count == 4 && Tile.tiles(in: MapRect(0, 0, 1, 1), z: 20) == [Tile(x: 0, y: 0, z: 20)] && Tile.tiles(in: MapRect(-5, -5, 1, 1), z: 3).isEmpty)
    #expect(Tile(x: 1, y: 0, z: 1).rect == MapRect(world / 2, 0, world / 2, world / 2) && Tile(x: 3, y: 2, z: 4).flippedY == 13)
}

@Test func links() {
    let shop = MapLink.Place(name: "A & B", coordinate: Coordinate(1, 2)), here = MapLink.Place(name: nil, coordinate: nil)
    #expect(MapLink(places: [shop], mapType: 1).url?.absoluteString == "maps:///?ll=1.0,2.0&q=A%20%26%20B&t=k")
    #expect(MapLink(places: [here, shop], way: .walking).url?.absoluteString == "maps:///?daddr=1.0,2.0&dirflg=w" && MapLink(places: [shop, here], way: .any).url?.absoluteString == "maps:///?saddr=1.0,2.0&daddr=Current%20Location")
    #expect(MapLink(places: []).url == nil && MapLink(places: [here]).url == nil)
    #expect(AddressText.line(["1 Main St", nil, "", "Town"]) == "1 Main St Town" && AddressText.line([nil]) == nil)
    #expect(AddressText.isIdentifier("I7C250D2CDCB364A") && !AddressText.isIdentifier("I") && !AddressText.isIdentifier("hello"))
}
