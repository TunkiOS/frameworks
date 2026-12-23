import CoreGraphics
import CoreLocation
import Foundation
import MapKitPrivate
#if !os(macOS)
import UIKit

typealias EdgeInsets = UIEdgeInsets
#else
typealias EdgeInsets = NSEdgeInsets
#endif

private extension Coordinate {
    init(_ coordinate: CLLocationCoordinate2D) { self.init(coordinate.latitude, coordinate.longitude) }
    var value: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
}
private extension MapPoint {
    init(_ point: MKMapPoint) { self.init(point.x, point.y) }
    var value: MKMapPoint { MKMapPoint(x: x, y: y) }
}
private extension MapRect {
    init(_ rect: MKMapRect) { self.init(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height) }
    var value: MKMapRect { MKMapRect(origin: MKMapPoint(x: x, y: y), size: MKMapSize(width: width, height: height)) }
}
private extension Region {
    init(_ region: MKCoordinateRegion) { self.init(center: Coordinate(region.center), latitudeDelta: region.span.latitudeDelta, longitudeDelta: region.span.longitudeDelta) }
    var value: MKCoordinateRegion { MKCoordinateRegion(center: center.value, span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)) }
}

// MARK: What Geometry.m exports

@_cdecl("MKDoCoordinateRegionMakeWithDistance") func regionWithDistance(_ center: CLLocationCoordinate2D, _ latitudinal: Double, _ longitudinal: Double) -> MKCoordinateRegion {
    Geodesy.region(center: Coordinate(center), latitudinalMeters: latitudinal, longitudinalMeters: longitudinal).value
}
@_cdecl("MKDoMapPointForCoordinate") func mapPoint(for coordinate: CLLocationCoordinate2D) -> MKMapPoint { MapPoint(Coordinate(coordinate)).value }
@_cdecl("MKDoCoordinateForMapPoint") func coordinate(for point: MKMapPoint) -> CLLocationCoordinate2D { MapPoint(point).coordinate.value }
@_cdecl("MKDoMetersPerMapPointAtLatitude") func metersPerMapPoint(_ latitude: Double) -> Double { Geodesy.metersPerMapPoint(at: latitude) }
@_cdecl("MKDoMapPointsPerMeterAtLatitude") func mapPointsPerMeter(_ latitude: Double) -> Double { 1 / Geodesy.metersPerMapPoint(at: latitude) }
@_cdecl("MKDoMetersBetweenMapPoints") func metersBetween(_ a: MKMapPoint, _ b: MKMapPoint) -> Double { Geodesy.sphericalDistance(MapPoint(a).coordinate, MapPoint(b).coordinate) }
@_cdecl("MKDoMapRectUnion") func mapRectUnion(_ a: MKMapRect, _ b: MKMapRect) -> MKMapRect { MapRect(a).union(MapRect(b)).value }
@_cdecl("MKDoMapRectIntersection") func mapRectIntersection(_ a: MKMapRect, _ b: MKMapRect) -> MKMapRect { MapRect(a).intersection(MapRect(b)).value }
@_cdecl("MKDoMapRectInset") func mapRectInset(_ rect: MKMapRect, _ dx: Double, _ dy: Double) -> MKMapRect { MapRect(rect).inset(dx, dy).value }
@_cdecl("MKDoMapRectOffset") func mapRectOffset(_ rect: MKMapRect, _ dx: Double, _ dy: Double) -> MKMapRect { MapRect(rect).offset(dx, dy).value }
@_cdecl("MKDoMapRectDivide") func mapRectDivide(_ rect: MKMapRect, _ slice: UnsafeMutablePointer<MKMapRect>, _ remainder: UnsafeMutablePointer<MKMapRect>, _ amount: Double, _ edge: CGRectEdge) {
    let parts = MapRect(rect).divided(amount, from: MapRect.Edge(rawValue: Int(edge.rawValue)) ?? .minX)
    (slice.pointee, remainder.pointee) = (parts.slice.value, parts.remainder.value)
}
@_cdecl("MKDoMapRectContainsPoint") func mapRectContainsPoint(_ rect: MKMapRect, _ point: MKMapPoint) -> ObjCBool { ObjCBool(MapRect(rect).contains(MapPoint(point))) }
@_cdecl("MKDoMapRectContainsRect") func mapRectContainsRect(_ a: MKMapRect, _ b: MKMapRect) -> ObjCBool { ObjCBool(MapRect(a).contains(MapRect(b))) }
@_cdecl("MKDoMapRectIntersectsRect") func mapRectIntersectsRect(_ a: MKMapRect, _ b: MKMapRect) -> ObjCBool { ObjCBool(MapRect(a).intersects(MapRect(b))) }
@_cdecl("MKDoCoordinateRegionForMapRect") func region(for rect: MKMapRect) -> MKCoordinateRegion { Region(MapRect(rect)).value }
@_cdecl("MKDoMapRectSpans180thMeridian") func mapRectSpans(_ rect: MKMapRect) -> ObjCBool { ObjCBool(MapRect(rect).spans180thMeridian) }
@_cdecl("MKDoMapRectRemainder") func mapRectRemainder(_ rect: MKMapRect) -> MKMapRect { MapRect(rect).remainder.value }
@_cdecl("MKDoRoadWidthAtZoomScale") func roadWidth(_ scale: CGFloat) -> CGFloat { Roads.width(zoomScale: scale) }

// MARK: Shapes

private func list(_ points: UnsafePointer<MKMapPoint>?, _ count: Int) -> PointList { PointList(points: UnsafeBufferPointer(start: points, count: count).map { MapPoint($0) }) }
private func coordinates(_ coordinates: UnsafePointer<CLLocationCoordinate2D>?, _ count: Int) -> [Coordinate] { UnsafeBufferPointer(start: coordinates, count: count).map { Coordinate($0) } }
private func data<T>(_ values: [T]) -> Data { values.withUnsafeBytes { Data($0) } }

@_cdecl("MKPointsForCoordinates") func points(for places: UnsafePointer<CLLocationCoordinate2D>?, _ count: Int, _ points: UnsafeMutablePointer<MKMapPoint>) {
    for (index, point) in PointList(coordinates: coordinates(places, count)).points.enumerated() { points[index] = point.value }
}
@_cdecl("MKCopyGeodesicPoints") func geodesicPoints(_ places: UnsafePointer<CLLocationCoordinate2D>?, _ count: Int) -> Unmanaged<NSData> {
    .passRetained(data(PointList(coordinates: Geodesy.path(through: coordinates(places, count))).points.map(\.value)) as NSData)
}
@_cdecl("MKMapRectAroundPoints") func mapRect(around points: UnsafePointer<MKMapPoint>?, _ count: Int) -> MKMapRect { list(points, count).bounds.value }
@_cdecl("MKLocationOfPoint") func location(ofPoint points: UnsafePointer<MKMapPoint>?, _ count: Int, _ index: Int) -> Double { list(points, count).locations[index] }
@_cdecl("MKMapRectForCircle") func mapRect(forCircle center: CLLocationCoordinate2D, _ radius: Double) -> MKMapRect { Circles.bounds(center: Coordinate(center), radius: radius).value }
@_cdecl("MKRadiusOfCircleInMapRect") func radius(ofCircleIn rect: MKMapRect) -> Double { Circles.radius(in: MapRect(rect)) }
@_cdecl("MKMapRectForCoordinateRegion") func mapRect(for region: MKCoordinateRegion) -> MKMapRect { MapRect(Region(region)).value }
@_cdecl("MKCoordinateRegionIsValidForMap") func isValid(_ region: MKCoordinateRegion) -> ObjCBool { ObjCBool(Region(region).isValid) }

/// The first element is an MKGeoJSONKind of Internal.h.
private func array(_ object: GeoJSONObject) -> NSArray {
    func place(_ coordinates: [Coordinate]) -> Data { data(coordinates.map(\.value)) }
    switch object {
    case .point(let coordinate): return [0, place([coordinate])]
    case .points(let coordinates): return [1, place(coordinates)]
    case .line(let coordinates): return [2, place(coordinates)]
    case .lines(let lines): return [3, lines.map(place)]
    case .polygon(let rings): return [4, rings.map(place)]
    case .polygons(let polygons): return [5, polygons.map { $0.map(place) }]
    case .feature(let identifier, let properties, let geometry):
        return [6, identifier.map { $0 as Any } ?? NSNull(), properties.map { $0 as Any } ?? NSNull(), geometry.map(array)]
    }
}
private let errorDomain = "MKErrorDomain"
@_cdecl("MKCopyGeoJSONObjects") func geoJSONObjects(_ data: NSData, _ error: UnsafeMutablePointer<Unmanaged<NSError>?>?) -> Unmanaged<NSArray>? {
    do {
        return .passRetained(try GeoJSONObject.objects(in: data as Data).map(array) as NSArray)
    } catch let problem as GeoJSONObject.Problem {
        // MKErrorDecodingFailed.
        error?.pointee = Unmanaged.passRetained(NSError(domain: errorDomain, code: 6, userInfo: [NSDebugDescriptionErrorKey: problem.message])).autorelease()
    } catch let other { error?.pointee = Unmanaged.passRetained(other as NSError).autorelease() }
    return nil
}

// MARK: Values

@_cdecl("MKOptionFilterIncludes") func optionFilterIncludes(_ inclusions: UInt, _ exclusions: UInt, _ options: UInt) -> ObjCBool { ObjCBool(OptionFilter(inclusions: inclusions, exclusions: exclusions).includes(options)) }
@_cdecl("MKCameraDistance") func cameraDistance(_ altitude: Double, _ pitch: Double) -> Double { CameraPose(altitude: altitude, pitch: pitch).distance }
@_cdecl("MKCameraAltitude") func cameraAltitude(_ distance: Double, _ pitch: Double) -> Double {
    var pose = CameraPose(pitch: pitch)
    pose.distance = distance
    return pose.altitude
}
@_cdecl("MKCameraLook") func cameraLook(_ center: CLLocationCoordinate2D, _ eye: CLLocationCoordinate2D, _ altitude: Double, _ pitch: UnsafeMutablePointer<Double>, _ heading: UnsafeMutablePointer<Double>) {
    let pose = CameraPose(center: Coordinate(center), eye: Coordinate(eye), altitude: altitude)
    (pitch.pointee, heading.pointee) = (pose.pitch, pose.heading)
}

/// `units` are MKDistanceFormatterUnits, and `style` is an MKDistanceFormatterUnitStyle.
@_cdecl("MKCopyDistanceText") func distanceText(_ meters: Double, _ locale: NSLocale, _ units: Int, _ style: Int) -> Unmanaged<NSString> {
    let system: SpokenDistance.System
    // Britain has yards where America has feet.
    let isBritish = (locale as Locale).measurementSystem == .uk
    switch units {
    case 1: system = .metric
    case 2: system = isBritish ? .yards : .feet
    case 3: system = .yards
    default: system = isBritish ? .yards : (locale as Locale).measurementSystem == .us ? .feet : .metric
    }
    let distance = SpokenDistance(meters: meters, system: system), formatter = MeasurementFormatter()
    formatter.locale = locale as Locale
    formatter.unitOptions = .providedUnit
    // QUIRK: without a style, feet, yards and miles are written out and meters and kilometers aren't. Only for the locale en_US, a whole
    // number of large units has a zero after the point. Observed on macOS 27.0; pinned by the public tests ("distance texts").
    formatter.unitStyle = style == 1 || (style == 0 && system == .metric) ? .medium : .long
    formatter.numberFormatter.locale = locale as Locale
    formatter.numberFormatter.numberStyle = .decimal
    formatter.numberFormatter.maximumFractionDigits = distance.isFractional ? 1 : 0
    formatter.numberFormatter.minimumFractionDigits = distance.isFractional && locale.localeIdentifier.hasPrefix("en_US") ? 1 : 0
    let unit: UnitLength = switch distance.unit {
    case .meters: .meters
    case .kilometers: .kilometers
    case .feet: .feet
    case .yards: .yards
    case .miles: .miles
    }
    return .passRetained(formatter.string(from: Measurement(value: distance.value, unit: unit)) as NSString)
}
@_cdecl("MKDistanceInText") func distance(inText text: NSString) -> Double { SpokenDistance.meters(in: text as String) ?? -1 }

@_cdecl("MKCopyTileAddress") func tileAddress(_ template: NSString, _ path: MKTileOverlayPath) -> Unmanaged<NSString> {
    .passRetained(Tile.address(template as String, x: path.x, y: path.y, z: path.z, scale: path.contentScaleFactor) as NSString)
}
@_cdecl("MKTileLevel") func tileLevel(_ zoomScale: Double, _ tileSize: Double, _ least: Int, _ most: Int) -> Int {
    Tile.level(zoomScale: zoomScale, tileSize: tileSize, levels: max(least, 0)...max(most, least, 0)) ?? -1
}
@_cdecl("MKEnumerateTiles") func enumerateTiles(_ rect: MKMapRect, _ level: Int, _ block: @convention(block) (Int, Int, Int, MKMapRect) -> Void) {
    for tile in Tile.tiles(in: MapRect(rect), z: level) { block(tile.x, tile.y, tile.flippedY, tile.rect.value) }
}
@_cdecl("MKIsPlaceIdentifier") func isPlaceIdentifier(_ text: NSString) -> ObjCBool { ObjCBool(AddressText.isIdentifier(text as String)) }
@_cdecl("MKCopyAddressLine") func addressLine(_ parts: NSArray) -> Unmanaged<NSString>? { AddressText.line(parts.map { $0 as? String }).map { .passRetained($0 as NSString) } }

@_cdecl("MKCopyMapLink") func mapLink(_ items: NSArray, _ options: NSDictionary?) -> Unmanaged<NSURL>? {
    let places = items.compactMap { $0 as? MKMapItem }.map { MapLink.Place(name: $0.name, coordinate: $0.isCurrentLocation ? nil : Coordinate($0.placemark.coordinate)) }
    let ways: [String: MapLink.Way] = ["MKLaunchOptionsDirectionsModeDefault": .any, "MKLaunchOptionsDirectionsModeDriving": .driving, "MKLaunchOptionsDirectionsModeWalking": .walking,
                                       "MKLaunchOptionsDirectionsModeTransit": .transit, "MKLaunchOptionsDirectionsModeCycling": .cycling]
    var link = MapLink(places: places, way: (options?["MKLaunchOptionsDirectionsMode"] as? String).flatMap { ways[$0] }, mapType: (options?["MKLaunchOptionsMapType"] as? NSNumber)?.intValue)
    if let value = options?["MKLaunchOptionsMapCenter"] as? NSValue {
        var center = CLLocationCoordinate2D()
        value.getValue(&center, size: MemoryLayout<CLLocationCoordinate2D>.size)
        link.center = Coordinate(center)
    }
    if let value = options?["MKLaunchOptionsMapSpan"] as? NSValue {
        var span = MKCoordinateSpan()
        value.getValue(&span, size: MemoryLayout<MKCoordinateSpan>.size)
        link.span = (span.latitudeDelta, span.longitudeDelta)
    }
    return link.url.map { .passRetained($0 as NSURL) }
}

// MARK: What a view shows

private final class ViewportBox: NSObject {
    var viewport: Viewport
    init(_ viewport: Viewport) { self.viewport = viewport }
}
private func box(_ object: AnyObject) -> ViewportBox { unsafeDowncast(object, to: ViewportBox.self) }
private extension Padding {
    init(_ insets: EdgeInsets) { self.init(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right) }
}

@_cdecl("MKViewportCreate") func viewportCreate(_ size: CGSize) -> Unmanaged<AnyObject> { .passRetained(ViewportBox(Viewport(width: size.width, height: size.height))) }
@_cdecl("MKViewportResize") func viewportResize(_ object: AnyObject, _ size: CGSize) { box(object).viewport.resize(size.width, size.height) }
@_cdecl("MKViewportGetRect") func viewportRect(_ object: AnyObject) -> MKMapRect { box(object).viewport.visibleRect.value }
@_cdecl("MKViewportGetRegion") func viewportRegion(_ object: AnyObject) -> MKCoordinateRegion { box(object).viewport.region.value }
@_cdecl("MKViewportFit") func viewportFit(_ object: AnyObject, _ rect: MKMapRect, _ padding: EdgeInsets) -> MKMapRect { box(object).viewport.fitting(MapRect(rect), padding: Padding(padding)).value }
@_cdecl("MKViewportShowRect") func viewportShow(_ object: AnyObject, _ rect: MKMapRect, _ padding: EdgeInsets) { box(object).viewport.show(MapRect(rect), padding: Padding(padding)) }
@_cdecl("MKViewportShowRegion") func viewportShow(_ object: AnyObject, _ region: MKCoordinateRegion) { box(object).viewport.show(Region(region)) }
@_cdecl("MKViewportMove") func viewportMove(_ object: AnyObject, _ center: CLLocationCoordinate2D) { box(object).viewport.move(to: Coordinate(center)) }
@_cdecl("MKViewportGetDistance") func viewportDistance(_ object: AnyObject) -> Double { box(object).viewport.cameraDistance }
@_cdecl("MKViewportLook") func viewportLook(_ object: AnyObject, _ center: CLLocationCoordinate2D, _ distance: Double) { box(object).viewport.look(at: Coordinate(center), distance: distance) }
@_cdecl("MKViewportSetDistances") func viewportSetDistances(_ object: AnyObject, _ least: Double, _ most: Double) {
    let lower = max(least, 0), upper = most < 0 ? Double.greatestFiniteMagnitude : most
    box(object).viewport.distances = (least < 0 && most < 0) || lower > upper ? nil : lower...upper
}
@_cdecl("MKViewportSetBoundary") func viewportSetBoundary(_ object: AnyObject, _ rect: MKMapRect) { box(object).viewport.boundary = MapRect(rect).isNull ? nil : MapRect(rect) }
@_cdecl("MKViewportGetPosition") func viewportPosition(_ object: AnyObject, _ point: MKMapPoint) -> CGPoint {
    let position = box(object).viewport.position(of: MapPoint(point))
    return CGPoint(x: position.x, y: position.y)
}
@_cdecl("MKViewportGetPoint") func viewportPoint(_ object: AnyObject, _ position: CGPoint) -> MKMapPoint { box(object).viewport.point(at: position.x, position.y).value }
@_cdecl("MKViewportDrag") func viewportDrag(_ object: AnyObject, _ from: CGPoint, _ to: CGPoint, _ zoom: Double) {
    box(object).viewport.drag(fromX: from.x, from.y, toX: to.x, to.y, zoom: zoom)
}
@_cdecl("MKMapRectShowing") func mapRect(showing places: UnsafePointer<CLLocationCoordinate2D>?, _ count: Int) -> MKMapRect { Viewport.rect(showing: coordinates(places, count)).value }
