import AppKit
import CoreLocation
import MapKit

// The expected values were recorded from Apple's MapKit on macOS 27.0. Nothing here asks for the person's location or opens another program.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-6) -> Bool { abs(a - b) <= tolerance }
func place(_ latitude: Double, _ longitude: Double) -> CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
func area(_ latitude: Double, _ longitude: Double, _ height: Double, _ width: Double) -> MKCoordinateRegion {
    MKCoordinateRegion(center: place(latitude, longitude), span: MKCoordinateSpan(latitudeDelta: height, longitudeDelta: width))
}
func archived<T: NSObject & NSSecureCoding>(_ object: T) -> T {
    let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
}
func wait(until isDone: () -> Bool) {
    let end = Date(timeIntervalSinceNow: 5)
    while !isDone() && Date() < end { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }
}

func testGeometry() {
    let point = MKMapPoint(place(37.33182, -122.03118))
    check(near(point.x, 43224685.084671997) && near(point.y, 104172664.572347566), "points")
    check(near(point.coordinate.latitude, 37.33182) && near(MKMetersPerMapPointAtLatitude(80), 0.025981817045, 1e-11) && near(MKMapPointsPerMeterAtLatitude(0), 1 / 0.148289773338, 1e-6), "scales")
    check(near(MKMapPoint(place(0, 0)).distance(to: MKMapPoint(place(1, 0))), 111319.892219, 1e-3), "distance")
    let a = MKMapRect(x: 10, y: 20, width: 100, height: 50), b = MKMapRect(x: 60, y: 40, width: 100, height: 100)
    check(MKMapRectEqualToRect(a.union(b), MKMapRect(x: 10, y: 20, width: 150, height: 120)) && MKMapRectEqualToRect(a.intersection(b), MKMapRect(x: 60, y: 40, width: 50, height: 30)), "union")
    check(a.intersects(b) && a.contains(MKMapPoint(x: 110, y: 70)) && !a.contains(b) && a.insetBy(dx: 60, dy: 5).width == -20 && a.offsetBy(dx: 1, dy: 1).minX == 11 && a.maxX == 110 && a.midY == 45, "rectangles")
    check(MKMapRect.null.isNull && MKMapRect.null.isEmpty && !MKMapRect.world.isEmpty && !MKMapRect.world.spans180thMeridian, "null")
    let end = MKMapRect(x: MKMapSize.world.width - 10, y: 5, width: 30, height: 10)
    check(end.spans180thMeridian && MKMapRectEqualToRect(end.remainder, MKMapRect(x: 0, y: 5, width: 20, height: 10)), "remainder")
    var slice = MKMapRect(), rest = MKMapRect()
    MKMapRectDivide(a, &slice, &rest, 30, .maxXEdge)
    check(slice.minX == 80 && slice.width == 30 && rest.width == 70, "divide")
    check(near(MKCoordinateRegion(MKMapRect.world).span.latitudeDelta, 170.102257559613) && near(MKCoordinateRegion(center: place(45, 10), latitudinalMeters: 1000, longitudinalMeters: 2000).span.longitudeDelta, 0.025365643944, 1e-10), "regions")
    check(near(MKRoadWidthAtZoomScale(0.25) * 0.25, 15) && MKStringFromMapPoint(MKMapPoint(x: 1, y: 2)) == "{1.0, 2.0}" && MKStringFromMapRect(a) == "{{10.0, 20.0}, {100.0, 50.0}}", "texts")
    let value = NSValue(mkCoordinate: place(1, 2)), span = NSValue(mkCoordinateSpan: MKCoordinateSpan(latitudeDelta: 3, longitudeDelta: 4))
    check(value.mkCoordinateValue.longitude == 2 && span.mkCoordinateSpanValue.latitudeDelta == 3 && String(cString: value.objCType) == "{CLLocationCoordinate2D=dd}", "values")
}

func testShapes() {
    let line = MKPolyline(coordinates: [place(10, 10), place(20, 30), place(0, 40), place(-5, 5)], count: 4)
    check(line.pointCount == 4 && near(line.coordinate.latitude, 7.683182457) && near(line.boundingMapRect.width, 26097891.6, 0.1), "line")
    check(near(line.location(atPointIndex: 1), 0.279429084293) && line.__locations(atPointIndexes: [0, 3]) == [0, 1], "locations")
    var places = [CLLocationCoordinate2D](repeating: place(0, 0), count: 2)
    line.getCoordinates(&places, range: NSRange(location: 1, length: 2))
    check(near(places[0].longitude, 30) && near(places[1].longitude, 40), "coordinates")
    check(MKGeodesicPolyline(coordinates: [place(37, -122), place(51.5, 0)], count: 2).pointCount == 8699, "geodesic")
    let hole = MKPolygon(coordinates: [place(1, 1), place(2, 1), place(2, 2)], count: 3)
    let polygon = MKPolygon(coordinates: [place(0, 0), place(5, 0), place(5, 5), place(0, 5)], count: 4, interiorPolygons: [hole])
    check(polygon.interiorPolygons == [hole] && hole.interiorPolygons == nil && polygon.intersects(hole.boundingMapRect), "polygon")
    check(MKMapRectEqualToRect(MKMultiPolygon([polygon, hole]).boundingMapRect, polygon.boundingMapRect) && MKMultiPolyline([]).boundingMapRect.isNull, "several")
    let circle = MKCircle(center: place(37, 10), radius: 1000)
    check(circle.radius == 1000 && near(circle.boundingMapRect.width, 16826.552, 0.01) && near(MKCircle(mapRect: circle.boundingMapRect).radius, 1000, 2), "circle")
    let first = MKPointAnnotation(coordinate: place(1, 1), title: "a", subtitle: "s"), others = [MKPointAnnotation(coordinate: place(3, 5)), MKPointAnnotation()]
    let cluster = MKClusterAnnotation(memberAnnotations: [first] + others)
    check(first.title == "a" && near(cluster.coordinate.longitude, 2) && cluster.title == "a" && cluster.subtitle == "+2 more" && cluster.memberAnnotations.count == 3, "cluster")
}

func testGeoJSON() {
    let decoder = MKGeoJSONDecoder()
    func shapes(_ text: String) throws -> [any MKGeoJSONObject] { try decoder.decode(Data(text.utf8)) }
    let objects = try! shapes(#"{"type":"GeometryCollection","geometries":[{"type":"Point","coordinates":[10,20,30]},{"type":"LineString","coordinates":[[0,0],[1,1]]},{"type":"Polygon","coordinates":[[[0,0],[9,0],[9,9],[0,0]],[[1,1],[2,1],[2,2],[1,1]]]},{"type":"MultiPoint","coordinates":[[1,2],[3,4]]},{"type":"MultiPolygon","coordinates":[[[[0,0],[1,0],[0,0]]]]},{"type":"MultiLineString","coordinates":[[[0,0],[1,0]]]}]}"#)
    check((objects[0] as! MKPointAnnotation).coordinate.latitude == 20 && (objects[1] as! MKPolyline).pointCount == 2 && (objects[2] as! MKPolygon).interiorPolygons!.count == 1, "geometry")
    check(type(of: objects[3]) == MKMultiPoint.self && (objects[4] as! MKMultiPolygon).polygons.count == 1 && (objects[5] as! MKMultiPolyline).polylines.count == 1, "several")
    let feature = try! shapes(#"{"type":"Feature","id":7,"geometry":null,"properties":{"n":1}}"#)[0] as! MKGeoJSONFeature
    check(feature.identifier == "7" && feature.geometry.isEmpty && feature.properties == Data(#"{"n":1}"#.utf8), "feature")
    do {
        _ = try shapes(#"{"type":"Nope"}"#)
        check(false, "error")
    } catch { check((error as NSError).domain == MKErrorDomain && (error as NSError).code == 6, "error") }
}

func testFilters() {
    let all = MKPointOfInterestFilter.includingAll, some = MKPointOfInterestFilter(including: [.cafe, .park])
    check(all.includes(.zoo) && MKPointOfInterestFilter.excludingAll.excludes(.zoo) && some.includes(.cafe) && some.excludes(.zoo), "places")
    check(all == MKPointOfInterestFilter(excluding: []) && some == MKPointOfInterestFilter(including: [.park, .cafe]) && archived(some) == some, "equal")
    if #available(macOS 15, *) {
        let options = MKAddressFilter(excluding: [.country, .postalCode])
        check(!options.includes(.country) && options.includes(.locality) && archived(options).excludes(.postalCode) && MKAddressFilter.excludingAll.excludes(.locality), "addresses")
    }
}

func testConfigurations() {
    let standard = MKStandardMapConfiguration(elevationStyle: .realistic, emphasisStyle: .muted)
    standard.showsTraffic = true
    standard.pointOfInterestFilter = .excludingAll
    let copy = archived(standard), other = standard.copy() as! MKStandardMapConfiguration
    check(copy.elevationStyle == .realistic && copy.emphasisStyle == .muted && copy.showsTraffic && copy.pointOfInterestFilter == .excludingAll && copy == standard && other == standard, "archive")
    other.showsTraffic = false
    check(other != standard && MKImageryMapConfiguration() == MKImageryMapConfiguration() && MKHybridMapConfiguration() != MKImageryMapConfiguration(), "equal")
}

func testCameras() {
    let camera = MKMapCamera(lookingAtCenter: place(37, -122), fromEyeCoordinate: place(36.99, -122.01), eyeAltitude: 1000)
    check(near(camera.centerCoordinateDistance, 1738.96899, 1e-3) && near(camera.pitch, 54.8966293, 1e-3) && near(camera.heading, 38.6139431, 0.2), "eye")
    camera.pitch = 0
    check(near(camera.centerCoordinateDistance, 1000) && camera.altitude == 1000, "pitch")
    camera.centerCoordinateDistance = 500
    check(near(camera.altitude, 500) && archived(camera) == camera && camera.copy() as! MKMapCamera == camera && MKMapCamera() != camera, "copy")
    let range = MKMapView.CameraZoomRange(minCenterCoordinateDistance: 5)!
    check(range.maxCenterCoordinateDistance == MKMapCameraZoomDefault && archived(range).minCenterCoordinateDistance == 5 && MKMapView.CameraZoomRange(minCenterCoordinateDistance: 5, maxCenterCoordinateDistance: 1) == nil, "range")
    let boundary = MKMapView.CameraBoundary(coordinateRegion: area(10, 10, 1, 1))!
    check(near(archived(boundary).region.center.latitude, 10) && MKMapRectEqualToRect(archived(boundary).mapRect, boundary.mapRect) && MKMapView.CameraBoundary(mapRect: .null) == nil, "boundary")
}

func testDistances() {
    let formatter = MKDistanceFormatter()
    func text(_ meters: Double, _ locale: String, _ units: MKDistanceFormatter.Units = .default, _ style: MKDistanceFormatter.DistanceUnitStyle = .default) -> String {
        (formatter.locale, formatter.units, formatter.unitStyle) = (Locale(identifier: locale), units, style)
        return formatter.string(fromDistance: meters)
    }
    check(text(120, "en_US") == "400 feet" && text(1609.344, "en_US") == "1.0 miles" && text(5000, "de_DE") == "5 km" && text(120, "fr_FR") == "100\u{202F}m", "distance texts")
    check(text(1609.344, "en_US", .default, .abbreviated) == "1.0 mi" && text(5000, "en_US", .metric, .full) == "5.0 kilometers" && text(9, "en_GB") == "5 yards", "styles")
    check(near(formatter.distance(from: "5 mi"), 8046.72) && formatter.distance(from: "hello") == -1, "reading")
    formatter.locale = Locale(identifier: "de_DE")
    (formatter.units, formatter.unitStyle) = (.metric, .default)
    check(formatter.string(for: 5000) == "5 km", "formatter")
}

func picture(_ size: Int, _ draw: (CGContext) -> Void) -> NSBitmapImageRep {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: bitmap)!
    context.cgContext.translateBy(x: 0, y: CGFloat(size))
    context.cgContext.scaleBy(x: 1, y: -1)
    draw(context.cgContext)
    return bitmap
}

func testRenderers() {
    let points = [MKMapPoint(x: 1000, y: 2000), MKMapPoint(x: 1100, y: 2000), MKMapPoint(x: 1100, y: 2100), MKMapPoint(x: 1000, y: 2100)]
    let polygon = MKPolygon(points: points, count: 4), renderer = MKPolygonRenderer(polygon: polygon)
    check(renderer.alpha == 1 && renderer.fillColor == nil && renderer.lineWidth == 0 && renderer.lineJoin == .round && renderer.lineCap == .round && renderer.strokeEnd == 1, "defaults")
    check(renderer.point(for: points[2]) == CGPoint(x: 100, y: 100) && renderer.mapPoint(for: CGPoint(x: 5, y: 6)).y == 2006 && renderer.rect(for: polygon.boundingMapRect) == CGRect(x: 0, y: 0, width: 100, height: 100), "points")
    check(renderer.path.boundingBox == CGRect(x: 0, y: 0, width: 100, height: 100), "path")
    renderer.fillColor = .red
    let filled = picture(100) { renderer.draw(polygon.boundingMapRect, zoomScale: 1, in: $0) }
    check(filled.colorAt(x: 50, y: 50)!.redComponent > 0.9 && filled.colorAt(x: 50, y: 50)!.alphaComponent == 1, "fill")
    let line = MKPolyline(points: [MKMapPoint(x: 1000, y: 2000), MKMapPoint(x: 1100, y: 2100)], count: 2), stroke = MKPolylineRenderer(polyline: line)
    stroke.fillColor = .red
    let nothing = picture(100) { stroke.draw(line.boundingMapRect, zoomScale: 1, in: $0) }
    check(nothing.colorAt(x: 50, y: 50)!.alphaComponent == 0, "no stroke")
    stroke.strokeColor = .blue
    func width(_ image: NSBitmapImageRep) -> Int { (0..<100).filter { image.colorAt(x: $0, y: 50)!.alphaComponent > 0.5 }.count }
    check((28...31).contains(width(picture(100) { stroke.draw(line.boundingMapRect, zoomScale: 1, in: $0) })), "line widths")
    stroke.lineWidth = 5
    check((6...8).contains(width(picture(100) { stroke.draw(line.boundingMapRect, zoomScale: 1, in: $0) })), "width")
    stroke.strokeEnd = 0.25
    check(width(picture(100) { stroke.draw(line.boundingMapRect, zoomScale: 1, in: $0) }) == 0, "part")
    check(!stroke.canDraw(MKMapRect(x: 9000, y: 9000, width: 10, height: 10), zoomScale: 1), "elsewhere")
    let gradient = MKGradientPolylineRenderer(polyline: line)
    gradient.__setColors([.red, .blue], atLocations: [0, 1])
    gradient.lineWidth = 9
    let colored = picture(100) { gradient.draw(line.boundingMapRect, zoomScale: 1, in: $0) }
    check(colored.colorAt(x: 10, y: 10)!.redComponent > 0.6 && colored.colorAt(x: 90, y: 90)!.blueComponent > 0.6, "gradient")
}

final class SquareTiles: MKTileOverlay {
    var asked: [MKTileOverlayPath] = []
    override func loadTile(at path: MKTileOverlayPath, result: @escaping (Data?, (any Error)?) -> Void) {
        asked.append(path)
        let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 4, pixelsHigh: 4, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        // The top half is green.
        for x in 0..<4 { for y in 0..<4 { image.setColor(y < 2 ? NSColor(deviceRed: 0, green: 1, blue: 0, alpha: 1) : NSColor(deviceRed: 1, green: 0, blue: 0, alpha: 1), atX: x, y: y) } }
        result(image.representation(using: .png, properties: [:]), nil)
    }
}

func testTiles() {
    let overlay = MKTileOverlay(urlTemplate: "http://x/{z}/{x}/{y}@{scale}.png")
    check(overlay.url(forTilePath: MKTileOverlayPath(x: 3, y: 2, z: 4, contentScaleFactor: 1.5)).absoluteString == "http://x/4/3/2@2.png", "address")
    check(overlay.tileSize == CGSize(width: 256, height: 256) && overlay.minimumZ == 0 && overlay.maximumZ == 21 && !overlay.canReplaceMapContent && !overlay.isGeometryFlipped && overlay.boundingMapRect.width == MKMapSize.world.width, "defaults")
}

/// What only our renderer promises, because tiles can come at any time.
func testTilePictures() {
    let tiles = SquareTiles(urlTemplate: nil), renderer = MKTileOverlayRenderer(tileOverlay: tiles), scale = 256 / MKMapSize.world.width
    if !renderer.canDraw(.world, zoomScale: scale) { wait { renderer.canDraw(.world, zoomScale: scale) } }
    check(tiles.asked.first?.z == 0 && renderer.canDraw(.world, zoomScale: scale), "tiles")
    let image = picture(256) {
        $0.scaleBy(x: scale, y: scale)
        renderer.draw(.world, zoomScale: scale, in: $0)
    }
    check(image.colorAt(x: 128, y: 40)!.greenComponent > 0.8 && image.colorAt(x: 128, y: 220)!.redComponent > 0.8, "upright")
}

@MainActor final class Watcher: NSObject, @preconcurrency MKMapViewDelegate {
    var calls: [String] = []
    func take() -> [String] { defer { calls = [] }; return calls }
    func mapView(_ mapView: MKMapView, regionWillChangeAnimated animated: Bool) { calls.append("will") }
    func mapViewDidChangeVisibleRegion(_ mapView: MKMapView) { calls.append("visible") }
    func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) { calls.append("did") }
    func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? { calls.append("view \(annotation.title!!)"); return nil }
    func mapView(_ mapView: MKMapView, didAdd views: [MKAnnotationView]) { calls.append("added \(views.count)") }
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) { calls.append("select \(view.annotation!.title!!)") }
    func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) { calls.append("deselect \(view.annotation!.title!!)") }
    func mapView(_ mapView: MKMapView, rendererFor overlay: any MKOverlay) -> MKOverlayRenderer { calls.append("renderer"); return MKPolylineRenderer(overlay: overlay) }
    func mapView(_ mapView: MKMapView, didAdd renderers: [MKOverlayRenderer]) { calls.append("renderers \(renderers.count)") }
}

@MainActor func testMap() {
    let map = MKMapView(frame: NSRect(x: 0, y: 0, width: 400, height: 300)), watcher = Watcher()
    check(near(map.region.span.latitudeDelta, 50, 1e-3) && near(map.centerCoordinate.longitude, -100.562017) && map.isFlipped && map.isZoomEnabled && map.isPitchEnabled && !map.showsCompass && !map.showsScale && map.showsBuildings, "defaults")
    check(map.annotations.isEmpty && map.selectedAnnotations.isEmpty && map.mapType == .standard && map.cameraZoomRange.minCenterCoordinateDistance == -1 && map.cameraBoundary?.mapRect.width == MKMapSize.world.width, "defaults")
    map.delegate = watcher
    map.region = area(37, -122, 1, 1)
    check(watcher.take() == ["will", "visible", "did"] && near(map.region.span.latitudeDelta, 1) && near(map.region.span.longitudeDelta, 1.669523) && near(map.camera.centerCoordinateDistance, 207083, 5), "region")
    map.region = map.region
    check(watcher.take().isEmpty, "the same region")
    let padded = map.mapRectThatFits(MKMapRect(x: 1e8, y: 1e8, width: 1e6, height: 1e6), edgePadding: NSEdgeInsets(top: 10, left: 20, bottom: 30, right: 40))
    check(near(padded.minX, 99769230.8, 0.1) && near(padded.minY, 99961538.5, 0.1) && near(map.mapRectThatFits(MKMapRect(x: 1e8, y: 1e8, width: 1e6, height: 1e6)).minX, 99833333.3, 0.1), "fitting")
    map.setVisibleMapRect(MKMapRect(x: 1e8, y: 1e8, width: 1e6, height: 1e6), edgePadding: NSEdgeInsets(top: 10, left: 20, bottom: 30, right: 40), animated: false)
    map.centerCoordinate = place(10, 20)
    check(near(map.region.span.latitudeDelta, 1.170659, 1e-5) && near(map.convert(place(10, 20), toPointTo: map).x, 200, 1e-3) && near(map.convert(CGPoint(x: 0, y: 0), toCoordinateFrom: map).latitude, 10.584802, 1e-5), "conversions")
    let box = map.convert(area(10, 20, 0.1, 0.1), toRectTo: map)
    check(near(box.midX, 200, 1e-2) && near(map.convert(box, toRegionFrom: map).span.longitudeDelta, 0.1, 1e-5), "rectangles")
    map.camera = MKMapCamera(lookingAtCenter: place(0, 0), fromDistance: 100_000, pitch: 0, heading: 0)
    map.setFrameSize(NSSize(width: 800, height: 300))
    check(near(map.region.span.longitudeDelta, 1.292417, 1e-5) && near(map.camera.centerCoordinateDistance, 100_000, 1), "size")
    map.setFrameSize(NSSize(width: 400, height: 300))
    map.mapType = .hybrid
    check(map.preferredConfiguration is MKHybridMapConfiguration, "type")
    map.preferredConfiguration = MKStandardMapConfiguration(emphasisStyle: .muted)
    map.showsPointsOfInterest = false
    check(map.mapType == .mutedStandard && map.pointOfInterestFilter == .excludingAll, "configuration")
}

@MainActor func testAnnotations() {
    let map = MKMapView(frame: NSRect(x: 0, y: 0, width: 400, height: 300)), watcher = Watcher()
    map.region = area(0, 0, 10, 10)
    map.delegate = watcher
    let a = MKPointAnnotation(coordinate: place(1, 1), title: "a", subtitle: nil), b = MKPointAnnotation(coordinate: place(80, 1), title: "b", subtitle: nil)
    map.addAnnotations([a, b])
    map.addAnnotation(a)
    check(map.annotations.count == 2 && map.annotations(in: map.visibleMapRect) == [a] as NSSet as! Set && watcher.take().isEmpty, "annotations")
    map.selectAnnotation(a, animated: false)
    check(watcher.take() == ["view a", "added 1", "select a"], "select")
    map.selectAnnotation(b, animated: false)
    check(watcher.take() == ["deselect a", "view b", "added 1", "select b"] && map.selectedAnnotations.count == 1, "another")
    map.deselectAnnotation(nil, animated: false)
    check(watcher.take() == ["deselect b"] && map.selectedAnnotations.isEmpty && map.view(for: a) is MKMarkerAnnotationView, "deselect")
    map.showAnnotations([a], animated: false)
    check(near(map.centerCoordinate.latitude, 1, 0.01) && map.region.span.longitudeDelta < 0.1, "show")
    check(map.dequeueReusableAnnotationView(withIdentifier: "x") == nil && map.dequeueReusableAnnotationView(withIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier) is MKMarkerAnnotationView, "reuse")
    map.register(MKPinAnnotationView.self, forAnnotationViewWithReuseIdentifier: "x")
    let pin = map.dequeueReusableAnnotationView(withIdentifier: "x", for: a)
    check(pin is MKPinAnnotationView && pin.annotation === a && pin.reuseIdentifier == "x", "register")
    map.removeAnnotations(map.annotations)
    check(map.annotations.isEmpty && map.view(for: a) == nil, "remove")
}

@MainActor func testAnnotationViews() {
    let view = MKAnnotationView(annotation: MKPointAnnotation(), reuseIdentifier: nil)
    check(view.frame.size == .zero && view.isEnabled && !view.canShowCallout && view.displayPriority == .required && view.zPriority == .defaultUnselected && view.collisionMode == .rectangle, "view")
    view.image = NSImage(size: NSSize(width: 20, height: 30))
    check(view.frame.size == NSSize(width: 20, height: 30), "image")
    let pin = MKPinAnnotationView(annotation: nil, reuseIdentifier: nil)
    check(pin.frame.size == NSSize(width: 32, height: 39) && pin.centerOffset == CGPoint(x: 8, y: -15) && pin.calloutOffset == CGPoint(x: -8, y: 0) && pin.pinTintColor == .systemRed, "pin")
    pin.pinTintColor = MKPinAnnotationView.purplePinColor()
    check(pin.pinColor == .purple, "pin color")
    let marker = MKMarkerAnnotationView(annotation: nil, reuseIdentifier: nil)
    check(near(marker.frame.height, 36.800338745117188) && near(marker.centerOffset.y, -18.400169372558594) && marker.displayPriority == .defaultLow && marker.glyphText == nil && marker.collisionMode == .circle, "annotation views")
    let person = MKUserLocationView(annotation: nil, reuseIdentifier: nil)
    check(person.frame.size == NSSize(width: 42, height: 44) && person.canShowCallout && person.collisionMode == .none, "person")
}

@MainActor func testOverlays() {
    let map = MKMapView(frame: NSRect(x: 0, y: 0, width: 400, height: 300)), watcher = Watcher()
    map.delegate = watcher
    let lines = (0..<3).map { _ in MKPolyline(coordinates: [place(0, 0), place(1, 1)], count: 2) }
    var order: [Int] { map.overlays.map { overlay in lines.firstIndex { $0 === overlay }! } }
    map.addOverlay(lines[0])
    check(watcher.take() == ["renderer", "renderers 1"] && map.renderer(for: lines[0]) is MKPolylineRenderer, "renderer")
    map.addOverlay(lines[1])
    map.addOverlay(lines[0])
    check(order == [1, 0], "again")
    map.insertOverlay(lines[2], above: lines[1])
    check(order == [1, 2, 0], "above")
    map.exchangeOverlay(lines[0], with: lines[1])
    check(order == [0, 2, 1], "exchange")
    map.insertOverlay(lines[1], at: 0)
    check(order == [1, 0, 2], "insert")
    map.exchangeOverlay(at: 0, withOverlayAt: 1)
    map.insertOverlay(lines[2], at: 9)
    check(order == [0, 1, 2] && map.overlays(in: .aboveRoads).count == 3 && map.overlays(in: .aboveLabels).isEmpty, "indexes")
    map.removeOverlays([lines[0], lines[1]])
    check(order == [2] && map.renderer(for: lines[0]) == nil, "remove")
}

/// What our map draws: overlays over the color of land.
@MainActor func testMapPicture() {
    final class Red: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: any MKOverlay) -> MKOverlayRenderer {
            let renderer = MKPolygonRenderer(overlay: overlay)
            renderer.fillColor = NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
            return renderer
        }
    }
    let map = MKMapView(frame: NSRect(x: 0, y: 0, width: 200, height: 200)), delegate = Red()
    map.delegate = delegate
    map.region = area(0, 0, 10, 10)
    // The north west of the map.
    map.addOverlay(MKPolygon(coordinates: [place(0, 0), place(4, 0), place(4, -4), place(0, -4)], count: 4))
    let image = map.bitmapImageRepForCachingDisplay(in: map.bounds)!
    map.cacheDisplay(in: map.bounds, to: image)
    func green(_ x: Int, _ y: Int) -> Double { image.colorAt(x: x * image.pixelsWide / 200, y: y * image.pixelsHigh / 200)!.usingColorSpace(.sRGB)!.greenComponent }
    check(green(60, 60) < 0.3 && green(140, 60) > 0.8 && green(60, 140) > 0.8, "picture")
}

func testItems() {
    let plain = MKPlacemark(coordinate: place(1, 2))
    check(plain.coordinate.longitude == 2 && plain.countryCode == nil && plain.location?.coordinate.latitude == 1, "placemark")
    let mark = MKPlacemark(coordinate: place(1, 2), addressDictionary: ["Street": "1 Main St", "City": "Town", "State": "CA", "ZIP": "94000", "Country": "United States", "CountryCode": "US"])
    check(mark.title == "1 Main St Town CA 94000 United States" && mark.countryCode == "US" && mark.locality == "Town" && mark.postalCode == "94000" && mark.thoroughfare == "1 Main St" && mark.name == nil, "address")
    let item = MKMapItem(placemark: mark)
    check(item.name == "1 Main St" && !item.isCurrentLocation && item.phoneNumber == nil && MKMapItem(placemark: plain).name == "Unknown Location" && MKMapItem.forCurrentLocation().isCurrentLocation, "item")
    item.name = "Shop"
    item.phoneNumber = "123"
    item.url = URL(string: "http://x")
    item.pointOfInterestCategory = .cafe
    let copy = archived(item)
    check(copy.name == "Shop" && copy.phoneNumber != nil && copy.url == item.url && copy.pointOfInterestCategory == .cafe && copy.placemark.coordinate.latitude == 1, "archive")
    if #available(macOS 15, *) { check(MKMapItem.Identifier(rawValue: "hello") == nil && MKMapItem.Identifier(rawValue: "I7C250D2CDCB364A")?.rawValue == "I7C250D2CDCB364A", "identifier") }
}

func testRequests() {
    let directions = MKDirections.Request()
    check(directions.transportType == .any && !directions.requestsAlternateRoutes && directions.source == nil, "directions")
    let search = MKLocalSearch.Request(naturalLanguageQuery: "tea", region: area(1, 2, 3, 4)), copy = search.copy() as! MKLocalSearch.Request
    check(copy.naturalLanguageQuery == "tea" && copy.region.span.longitudeDelta == 4, "search")
    let completer = MKLocalSearchCompleter()
    check(completer.queryFragment == "" && completer.region.span.longitudeDelta == 360 && completer.results.isEmpty && !completer.isSearching, "completer")
    check(near(MKLocalPointsOfInterestRequest(center: place(37, -122), radius: 5000).region.span.latitudeDelta, 10000 / 110990.0, 1e-4), "places")
    let options = MKMapSnapshotter.Options()
    options.region = area(0, 0, 1, 1)
    check(options.size == NSSize(width: 256, height: 256) && options.showsBuildings && near(options.region.span.latitudeDelta, 1), "snapshot")
}

/// Ours: there is no service, and a picture has no map in it.
@MainActor func testAnswers() {
    var error: (any Error)?
    let search = MKLocalSearch(request: MKLocalSearch.Request(naturalLanguageQuery: "tea"))
    search.start { error = $1 }
    check(search.isSearching && error == nil, "later")
    wait { error != nil }
    check((error as? MKError)?.code == .serverFailure && !search.isSearching, "no service")
    let options = MKMapSnapshotter.Options()
    options.region = area(0, 0, 1, 1)
    var snapshot: MKMapSnapshotter.Snapshot?
    let snapshotter = MKMapSnapshotter(options: options)
    snapshotter.start { snapshot = $0; _ = $1 }
    wait { snapshot != nil }
    check(snapshot?.image.size == options.size && near(snapshot!.point(for: place(0, 0)).x, 128) && snapshot!.point(for: place(0.4, 0)).y > 200, "picture")
}

let isOurs = Bundle(for: MKMapView.self).bundlePath.hasPrefix("/System") == false
MainActor.assumeIsolated {
    _ = NSApplication.shared
    testGeometry()
    testShapes()
    testGeoJSON()
    testFilters()
    testConfigurations()
    testCameras()
    testDistances()
    testRenderers()
    testTiles()
    testMap()
    testAnnotations()
    testAnnotationViews()
    testOverlays()
    testItems()
    testRequests()
    if isOurs {
        testTilePictures()
        testMapPicture()
        testAnswers()
    }
}
