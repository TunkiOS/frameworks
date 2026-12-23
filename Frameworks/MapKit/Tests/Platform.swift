import CoreGraphics
import Foundation
import ImageIO
import MapKit

// What the tests need from each platform, and the tests of what only one of them has.

/// A picture whose first pixel is at the top left.
struct Bitmap {
    let context: CGContext
    struct Pixel { var red, green, blue, alpha: Double }
    func colorAt(x: Int, y: Int) -> Pixel {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self) + y * context.bytesPerRow + x * 4
        return Pixel(red: Double(bytes[0]) / 255, green: Double(bytes[1]) / 255, blue: Double(bytes[2]) / 255, alpha: Double(bytes[3]) / 255)
    }
    var png: Data {
        let data = NSMutableData(), target = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(target, context.makeImage()!, nil)
        precondition(CGImageDestinationFinalize(target))
        return data as Data
    }
}
/// Draws into a square with y going down.
func picture(_ size: Int, _ draw: (CGContext) -> Void) -> Bitmap {
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.translateBy(x: 0, y: CGFloat(size))
    context.scaleBy(x: 1, y: -1)
    draw(context)
    return Bitmap(context: context)
}

#if targetEnvironment(macCatalyst)
import UIKit

typealias EdgeInsets = UIEdgeInsets
let isTouch = true
let red = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
func blankImage(_ size: CGSize) -> UIImage { UIGraphicsImageRenderer(size: size).image { _ in } }
@MainActor func drawing(of view: UIView, _ size: Int) -> Bitmap {
    view.setNeedsDisplay()
    view.layer.displayIfNeeded()
    return picture(size) { view.layer.render(in: $0) }
}

// Swift hides what was deprecated before Mac Catalyst, but programs still have it. These call it by name.
private func old(_ name: String, _ initializer: String, _ argument: AnyObject) -> NSObject {
    let type: AnyObject = NSClassFromString(name)!
    return type.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue().perform(NSSelectorFromString(initializer), with: argument)!.takeRetainedValue() as! NSObject
}
private func call<Function>(_ object: NSObject, _ name: String, as type: Function.Type) -> Function { unsafeBitCast(object.method(for: NSSelectorFromString(name)), to: type) }
private func path(of view: NSObject) -> CGPath? {
    let selector = NSSelectorFromString("path")
    return call(view, "path", as: (@convention(c) (AnyObject, Selector) -> Unmanaged<CGPath>?).self)(view, selector)?.takeUnretainedValue()
}
private func position(of point: MKMapPoint, in view: NSObject) -> CGPoint {
    call(view, "pointForMapPoint:", as: (@convention(c) (AnyObject, Selector, MKMapPoint) -> CGPoint).self)(view, NSSelectorFromString("pointForMapPoint:"), point)
}
private func number(_ object: NSObject, _ key: String) -> Double { (object.value(forKey: key) as! NSNumber).doubleValue }

@MainActor private class OldViews: NSObject {
    var calls: [String] = []
    func take() -> [String] { defer { calls = [] }; return calls }
    @objc(mapView:viewForOverlay:) func mapView(_ mapView: MKMapView, oldViewFor overlay: any MKOverlay) -> UIView {
        calls.append("view")
        let view = old("MKPolygonView", "initWithPolygon:", overlay) as! UIView
        view.setValue(red, forKey: "fillColor")
        return view
    }
    @objc(mapView:didAddOverlayViews:) func mapView(_ mapView: MKMapView, didAddOldViews views: [Any]) { calls.append("views \(views.count)") }
}
@MainActor private final class Views: OldViews, @preconcurrency MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) { calls.append("select view") }
    func mapView(_ mapView: MKMapView, didSelect annotation: any MKAnnotation) { calls.append("select") }
    func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) { calls.append("deselect view") }
    func mapView(_ mapView: MKMapView, didDeselect annotation: any MKAnnotation) { calls.append("deselect") }
}

@MainActor func testPlatform() {
    testOverlayViews()
    testTouchControls()
    testTouchMaps()
    if isOurs { testReverseGeocoder() }
}

@MainActor private func testOverlayViews() {
    let polygon = MKPolygon(coordinates: [place(0, 0), place(4, 0), place(4, -4), place(0, -4)], count: 4), bounds = polygon.boundingMapRect
    let loose = old("MKPolygonView", "initWithPolygon:", polygon)
    check((loose as! UIView).frame == .zero && number(loose, "lineWidth") == 0 && number(loose, "lineJoin") == 1 && number(loose, "lineCap") == 1 && number(loose, "miterLimit") == 0, "overlay views")
    check(loose.value(forKey: "fillColor") == nil && loose.value(forKey: "strokeColor") == nil && loose.value(forKey: "polygon") as AnyObject === polygon && loose.value(forKey: "overlay") as AnyObject === polygon, "overlay")
    check(near(position(of: bounds.origin, in: loose).x, bounds.minX, 0.01) && near(path(of: loose)!.boundingBox.minY, bounds.minY, 0.01), "loose")
    check(path(of: old("MKOverlayPathView", "initWithOverlay:", polygon)) == nil, "no path")
    let circle = MKCircle(center: place(4, 0), radius: 1000), round = old("MKCircleView", "initWithCircle:", circle)
    check(round.value(forKey: "circle") as AnyObject === circle && near(path(of: round)!.boundingBox.width, circle.boundingMapRect.width, 0.1), "circle")
    let line = MKPolyline(coordinates: [place(0, 0), place(1, 1)], count: 2)
    check(old("MKPolylineView", "initWithPolyline:", line).value(forKey: "polyline") as AnyObject === line, "line")

    let map = MKMapView(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), delegate = Views()
    map.region = area(0, 0, 10, 10)
    map.delegate = delegate
    map.addOverlay(polygon)
    check(delegate.take() == ["view", "views 1"] && map.renderer(for: polygon) == nil, "asked")
    let view = map.perform(NSSelectorFromString("viewForOverlay:"), with: polygon)!.takeUnretainedValue() as! UIView
    check(near(view.frame.minX, bounds.minX, 0.01) && near(position(of: bounds.origin, in: view).x, 0, 0.01) && near(path(of: view)!.boundingBox.minX, 0, 0.01), "attached")
    if isOurs {
        let image = drawing(of: map, 200)
        check(image.colorAt(x: 60, y: 60).green < 0.3 && image.colorAt(x: 140, y: 60).green > 0.8 && image.colorAt(x: 60, y: 140).green > 0.8, "drawn")
    }
}

@MainActor private func testTouchControls() {
    let map = MKMapView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    let scale = MKScaleView(mapView: map), button = MKUserTrackingButton(mapView: map), item = MKUserTrackingBarButtonItem(mapView: map)
    check(scale.frame == CGRect(x: 0, y: 0, width: 170, height: 20) && scale.scaleVisibility == .adaptive && scale.legendAlignment == .leading && scale.mapView === map, "scale")
    check(button.frame.size == CGSize(width: 36, height: 36) && button.intrinsicContentSize == CGSize(width: 44, height: 44) && button.mapView === map, "tracking")
    check(item.mapView === map && item.customView != nil, "item")
    let compass = MKCompassButton(mapView: map), zoom = MKZoomControl(mapView: map), pitch = MKPitchControl(mapView: map)
    check(compass.frame.size == CGSize(width: 44, height: 44) && zoom.frame.size == CGSize(width: 44, height: 88) && zoom.intrinsicContentSize.height == 88 && pitch.frame.size == CGSize(width: 44, height: 88), "controls")
    if isOurs {
        let image = drawing(of: scale, 170)
        check((0..<85).contains { image.colorAt(x: $0, y: 1).alpha > 0.5 }, "drawn scale")
    }
}

@MainActor private func testTouchMaps() {
    let map = MKMapView(frame: CGRect(x: 0, y: 0, width: 400, height: 300)), delegate = Views()
    check(map.selectableMapFeatures == [] && !map.showsUserTrackingButton && map.isMultipleTouchEnabled && map.isOpaque && map.clipsToBounds, "touch map")
    map.selectableMapFeatures = [.pointsOfInterest, .territories]
    check(map.selectableMapFeatures.rawValue == 3, "features")
    let watcher = Watcher()
    map.delegate = watcher
    map.frame.size.width = 200
    check(watcher.take() == ["will", "did"], "frame")
    map.bounds.size.width = 300
    check(watcher.take() == ["will", "did"], "bounds")
    map.region = area(0, 0, 10, 10)
    map.delegate = delegate
    let annotation = MKPointAnnotation(coordinate: place(0, 0), title: "a", subtitle: "s")
    map.addAnnotation(annotation)
    map.selectAnnotation(annotation, animated: false)
    map.deselectAnnotation(annotation, animated: false)
    check(delegate.take() == ["select view", "select", "deselect view", "deselect"], "both kinds")
    let view = map.view(for: annotation)!, middle = view.convert(CGPoint(x: view.bounds.midX - view.centerOffset.x, y: view.bounds.midY - view.centerOffset.y), to: map), expected = map.convert(place(0, 0), toPointTo: map)
    // Apple's waits for a window to place views.
    if isOurs { check(near(middle.x, expected.x, 0.01) && near(middle.y, expected.y, 0.01), "placed") }
    let pin = MKPinAnnotationView(annotation: nil, reuseIdentifier: nil)
    check(pin.frame == CGRect(x: -16, y: -19.5, width: 32, height: 39) && pin.subviews.isEmpty, "around the middle")

    let options = MKMapSnapshotter.Options()
    options.traitCollection = UITraitCollection(displayScale: 3)
    check(options.scale == 3, "scale of the traits")
    options.scale = 1
    check(options.traitCollection.displayScale == 1, "traits of the scale")
    check(MKMapItem.writableTypeIdentifiersForItemProvider.first == MKMapItemTypeIdentifier && MKMapItem.readableTypeIdentifiersForItemProvider.first == MKMapItemTypeIdentifier, "types")
    let provider = NSItemProvider(object: MKMapItem(placemark: MKPlacemark(coordinate: place(3, 4))))
    nonisolated(unsafe) var item: MKMapItem?
    _ = provider.loadObject(ofClass: MKMapItem.self) { item = $0 as? MKMapItem; _ = $1 }
    wait { item != nil }
    check(item?.placemark.coordinate.longitude == 4, "dropped")
    let pasted = MKMapItemDetailViewController(mapItem: item, displaysMap: isOurs)
    if isOurs { check(pasted.view.subviews.isEmpty == false, "details") }
}

private final class GeocoderWatcher: NSObject {
    var error: (any Error)?
    @objc(reverseGeocoder:didFailWithError:) func failed(_ geocoder: NSObject, _ error: any Error) { self.error = error }
}
/// Ours: there is no service.
private func testReverseGeocoder() {
    let selector = NSSelectorFromString("initWithCoordinate:"), type: AnyObject = NSClassFromString("MKReverseGeocoder")!
    let empty = type.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue() as! NSObject
    let geocoder = call(empty, "initWithCoordinate:", as: (@convention(c) (AnyObject, Selector, CLLocationCoordinate2D) -> Unmanaged<NSObject>).self)(empty, selector, place(4, 5)).takeUnretainedValue()
    let watcher = GeocoderWatcher()
    geocoder.setValue(watcher, forKey: "delegate")
    check(number(geocoder, "querying") == 0, "geocoder")
    geocoder.perform(NSSelectorFromString("start"))
    check(number(geocoder, "querying") == 1, "asking")
    wait { watcher.error != nil }
    check((watcher.error as? MKError)?.code == .serverFailure && number(geocoder, "querying") == 0, "no address")
}
#else
import AppKit

typealias EdgeInsets = NSEdgeInsets
let isTouch = false
let red = NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
func blankImage(_ size: CGSize) -> NSImage { NSImage(size: size) }
@MainActor func drawing(of view: NSView, _ size: Int) -> Bitmap {
    let image = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
    view.cacheDisplay(in: view.bounds, to: image)
    return picture(size) {
        $0.translateBy(x: 0, y: CGFloat(size))
        $0.scaleBy(x: 1, y: -1)
        $0.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: size, height: size))
    }
}

@MainActor func testPlatform() {
    let map = MKMapView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    check(map.isFlipped, "flipped")
    let zoom = MKZoomControl(mapView: map), compass = MKCompassButton(mapView: map)
    check(zoom.frame.size == CGSize(width: 36, height: 72) && compass.frame.size == CGSize(width: 36, height: 36), "controls")
}
#endif
