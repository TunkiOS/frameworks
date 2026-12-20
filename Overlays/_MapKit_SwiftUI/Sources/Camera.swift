// Where a map looks: its camera and position, the bounds the camera keeps
// to, the interactions it allows, and what it tells views as it moves.

public import CoreLocation
public import Foundation
public import MapKit

// MARK: - MapCamera

/// A camera looking at a point on the map, from a distance, with a heading
/// and a pitch.
public struct MapCamera: Equatable {
    /// The point the camera looks at.
    public var centerCoordinate: CLLocationCoordinate2D
    /// How far the camera is from the center, in meters.
    public var distance: Double
    /// The most recent heading, if known.
    public var heading: Double
    /// The camera tilt in degrees; 0 looks straight down.
    public var pitch: Double

    /// Whether two values describe the same thing.
    public static func == (lhs: MapCamera, rhs: MapCamera) -> Bool {
        lhs.centerCoordinate.latitude == rhs.centerCoordinate.latitude
            && lhs.centerCoordinate.longitude == rhs.centerCoordinate.longitude
            && lhs.distance == rhs.distance && lhs.heading == rhs.heading && lhs.pitch == rhs.pitch
    }

    /// Creates the value from the given parameters.
    public init(centerCoordinate: CLLocationCoordinate2D, distance: Double, heading: Double = 0, pitch: Double = 0) {
        self.centerCoordinate = centerCoordinate
        self.distance = distance
        self.heading = heading
        self.pitch = pitch
    }

    /// Creates the value from the given parameters.
    public init(_ camera: MKMapCamera) {
        self.init(centerCoordinate: camera.centerCoordinate, distance: camera.centerCoordinateDistance,
                  heading: camera.heading, pitch: camera.pitch)
    }

    /// The region a camera straight down sees from its distance, its
    /// altitude above the center: as tall as the view, which the map fits
    /// to its shape.
    var region: MKCoordinateRegion {
        MapGeometry.region(center: centerCoordinate, altitude: distance)
    }
}

/// Conversions between distances and spans of degrees, on a sphere.
enum MapGeometry {
    static let metersPerDegree = 111_320.0

    static func region(center: CLLocationCoordinate2D, meters: Double) -> MKCoordinateRegion {
        let latitudeDelta = max(meters / metersPerDegree, 0.0005)
        let longitudeDelta = latitudeDelta / max(cos(center.latitude * .pi / 180), 0.01)
        return MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta))
    }

    /// MapKit's camera sees 30° from top to bottom of the view: from an
    /// altitude, the view is 2 · altitude · tan 15° tall.
    static let heightPerAltitude = 2 * tan(15 * Double.pi / 180)

    /// A region as tall as a camera at `altitude` meters above `center`
    /// sees the view, and no wider, so the view's height sets the zoom.
    static func region(center: CLLocationCoordinate2D, altitude: Double) -> MKCoordinateRegion {
        let latitudeDelta = max(altitude * heightPerAltitude / metersPerDegree, 0.0005)
        return MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: 0))
    }

    /// The altitude a camera sees a region's height from.
    static func altitude(of region: MKCoordinateRegion) -> Double {
        region.span.latitudeDelta * metersPerDegree / heightPerAltitude
    }

    static func meters(of region: MKCoordinateRegion) -> Double {
        region.span.latitudeDelta * metersPerDegree
    }

    static func rect(of region: MKCoordinateRegion) -> MKMapRect {
        let topLeft = MKMapPoint(CLLocationCoordinate2D(
            latitude: region.center.latitude + region.span.latitudeDelta / 2,
            longitude: region.center.longitude - region.span.longitudeDelta / 2))
        let bottomRight = MKMapPoint(CLLocationCoordinate2D(
            latitude: region.center.latitude - region.span.latitudeDelta / 2,
            longitude: region.center.longitude + region.span.longitudeDelta / 2))
        return MKMapRect(x: topLeft.x, y: topLeft.y, width: bottomRight.x - topLeft.x, height: bottomRight.y - topLeft.y)
    }

    static func region(of rect: MKMapRect) -> MKCoordinateRegion {
        let topLeft = MKMapPoint(x: rect.minX, y: rect.minY).coordinate
        let bottomRight = MKMapPoint(x: rect.maxX, y: rect.maxY).coordinate
        let center = CLLocationCoordinate2D(latitude: (topLeft.latitude + bottomRight.latitude) / 2,
                                            longitude: (topLeft.longitude + bottomRight.longitude) / 2)
        return MKCoordinateRegion(center: center, span: MKCoordinateSpan(
            latitudeDelta: abs(topLeft.latitude - bottomRight.latitude),
            longitudeDelta: abs(bottomRight.longitude - topLeft.longitude)))
    }
}

// MARK: - MapCameraPosition

/// Where a map's camera is: chosen by the map, framing a region, a rect or
/// an item, from a camera, or following the user's location.
public struct MapCameraPosition: Equatable {
    enum Kind {
        case automatic
        case camera(MapCamera)
        case region(MKCoordinateRegion)
        case rect(MKMapRect)
        case item(MKMapItem, allowsAutomaticPitch: Bool)
        case userLocation(followsHeading: Bool)
    }

    var kind: Kind
    var fallback: [MapCameraPosition] = []
    var isPositionedByUser = false

    /// Lets the map choose.
    public static var automatic: MapCameraPosition { MapCameraPosition(kind: .automatic) }

    /// The camera, if this value describes one.
    public static func camera(_ camera: MapCamera) -> MapCameraPosition {
        MapCameraPosition(kind: .camera(camera))
    }

    /// The region, if this value describes one.
    public static func region(_ region: MKCoordinateRegion) -> MapCameraPosition {
        MapCameraPosition(kind: .region(region))
    }

    /// The map rectangle, if this value describes one.
    public static func rect(_ rect: MKMapRect) -> MapCameraPosition {
        MapCameraPosition(kind: .rect(rect))
    }

    /// The map item, if this value describes one.
    public static func item(_ item: MKMapItem, allowsAutomaticPitch: Bool = true) -> MapCameraPosition {
        MapCameraPosition(kind: .item(item, allowsAutomaticPitch: allowsAutomaticPitch))
    }

    /// A position that follows the user, with a fallback until the location is known.
    public static func userLocation(followsHeading: Bool = false, fallback: MapCameraPosition) -> MapCameraPosition {
        MapCameraPosition(kind: .userLocation(followsHeading: followsHeading), fallback: [fallback])
    }

    /// The camera, if this value describes one.
    public var camera: MapCamera? {
        if case let .camera(camera) = kind { return camera }
        return nil
    }

    /// The region, if this value describes one.
    public var region: MKCoordinateRegion? {
        if case let .region(region) = kind { return region }
        return nil
    }

    /// The map rectangle, if this value describes one.
    public var rect: MKMapRect? {
        if case let .rect(rect) = kind { return rect }
        return nil
    }

    /// The map item, if this value describes one.
    public var item: MKMapItem? {
        if case let .item(item, _) = kind { return item }
        return nil
    }

    /// Whether the user moved the map, rather than the app.
    public var positionedByUser: Bool { isPositionedByUser }

    /// Whether the map follows the user.
    public var followsUserLocation: Bool {
        if case .userLocation = kind { return true }
        return false
    }

    /// Whether the map also turns with the user's heading.
    public var followsUserHeading: Bool {
        if case let .userLocation(followsHeading) = kind { return followsHeading }
        return false
    }

    /// The position used while the user's location is unavailable.
    public var fallbackPosition: MapCameraPosition? { fallback.first }

    /// Whether the map may tilt the camera by itself.
    public var allowsAutomaticPitch: Bool {
        if case let .item(_, allows) = kind { return allows }
        return false
    }

    /// The region the position frames, where it says; nil leaves the map
    /// where it is.
    var resolvedRegion: MKCoordinateRegion? {
        switch kind {
        case .automatic: nil
        case let .camera(camera): camera.region
        case let .region(region): region
        case let .rect(rect): MapGeometry.region(of: rect)
        case let .item(item, _): MapGeometry.region(center: item.placemark.coordinate, meters: 1000)
        case .userLocation: fallback.first?.resolvedRegion
        }
    }

    /// Whether two values describe the same thing.
    public static func == (a: MapCameraPosition, b: MapCameraPosition) -> Bool {
        guard a.isPositionedByUser == b.isPositionedByUser, a.fallback == b.fallback else { return false }
        switch (a.kind, b.kind) {
        case (.automatic, .automatic): return true
        case let (.camera(x), .camera(y)): return x == y
        case let (.region(x), .region(y)):
            return x.center.latitude == y.center.latitude && x.center.longitude == y.center.longitude
                && x.span.latitudeDelta == y.span.latitudeDelta && x.span.longitudeDelta == y.span.longitudeDelta
        case let (.rect(x), .rect(y)): return MKMapRectEqualToRect(x, y)
        case let (.item(x, p), .item(y, q)): return x === y && p == q
        case let (.userLocation(x), .userLocation(y)): return x == y
        default: return false
        }
    }
}

// MARK: - Bounds and interactions

/// Limits on where a map's camera can go.
public struct MapCameraBounds {
    var centerCoordinateBounds: MKCoordinateRegion?
    var minimumDistance: Double?
    var maximumDistance: Double?

    /// Creates the value from the given parameters.
    public init(centerCoordinateBounds: MKCoordinateRegion, minimumDistance: Double? = nil, maximumDistance: Double? = nil) {
        self.centerCoordinateBounds = centerCoordinateBounds
        self.minimumDistance = minimumDistance
        self.maximumDistance = maximumDistance
    }

    /// Creates the value from the given parameters.
    public init(centerCoordinateBounds: MKMapRect, minimumDistance: Double? = nil, maximumDistance: Double? = nil) {
        self.centerCoordinateBounds = MapGeometry.region(of: centerCoordinateBounds)
        self.minimumDistance = minimumDistance
        self.maximumDistance = maximumDistance
    }

    /// Creates the value from the given parameters.
    public init(minimumDistance: Double? = nil, maximumDistance: Double? = nil) {
        self.minimumDistance = minimumDistance
        self.maximumDistance = maximumDistance
    }
}

/// The ways people can move a map.
public struct MapInteractionModes: OptionSet {
    /// The raw bit value.
    public let rawValue: Int

    /// Creates the value from the given parameters.
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Dragging to move.
    public static let pan = MapInteractionModes(rawValue: 1 << 0)
    /// Pinching or scrolling to zoom.
    public static let zoom = MapInteractionModes(rawValue: 1 << 1)
    /// Every kind.
    public static let all = MapInteractionModes(rawValue: 0xff)
}

extension MapInteractionModes {
    /// Rotating the map.
    public static let rotate = MapInteractionModes(rawValue: 1 << 2)
    /// The camera tilt in degrees; 0 looks straight down.
    public static let pitch = MapInteractionModes(rawValue: 1 << 3)
}

// MARK: - Camera changes

/// Where the camera is, as views watching it are told.
public struct MapCameraUpdateContext {
    /// The camera, if this value describes one.
    public let camera: MapCamera
    /// The region, if this value describes one.
    public let region: MKCoordinateRegion
    /// The map rectangle, if this value describes one.
    public let rect: MKMapRect

    init(region: MKCoordinateRegion) {
        self.region = region
        self.camera = MapCamera(centerCoordinate: region.center, distance: MapGeometry.altitude(of: region))
        self.rect = MapGeometry.rect(of: region)
    }
}

/// How often views watching the camera are told it moved: when it stops,
/// or as it moves.
public struct MapCameraUpdateFrequency {
    var isContinuous: Bool

    /// Report only when a move ends.
    public static var onEnd: MapCameraUpdateFrequency { MapCameraUpdateFrequency(isContinuous: false) }
    /// Report throughout a move.
    public static var continuous: MapCameraUpdateFrequency { MapCameraUpdateFrequency(isContinuous: true) }
}

// MARK: - Styles

/// Points of interest a map shows.
public struct PointOfInterestCategories {
    var included: [MKPointOfInterestCategory]?
    var excluded: [MKPointOfInterestCategory]

    /// Every kind.
    public static var all: PointOfInterestCategories { PointOfInterestCategories(included: nil, excluded: []) }
    /// Show no points of interest.
    public static var excludingAll: PointOfInterestCategories { PointOfInterestCategories(included: [], excluded: []) }

    /// Show only the given categories.
    public static func including(_ categories: [MKPointOfInterestCategory]) -> PointOfInterestCategories {
        PointOfInterestCategories(included: categories, excluded: [])
    }

    /// Show only the given categories.
    public static func including(_ categories: MKPointOfInterestCategory...) -> PointOfInterestCategories {
        including(categories)
    }

    /// Show all but the given categories.
    public static func excluding(_ categories: [MKPointOfInterestCategory]) -> PointOfInterestCategories {
        PointOfInterestCategories(included: nil, excluded: categories)
    }

    /// Show all but the given categories.
    public static func excluding(_ categories: MKPointOfInterestCategory...) -> PointOfInterestCategories {
        excluding(categories)
    }
}

extension PointOfInterestCategories: ExpressibleByArrayLiteral {
    /// Creates the value from the given parameters.
    public init(arrayLiteral: MKPointOfInterestCategory...) {
        self = .including(arrayLiteral)
    }
}

/// How a map draws its tiles: as a street map, as imagery, or both.
public struct MapStyle {
    enum Kind { case standard, imagery, hybrid }

    var kind: Kind
    var showsTraffic = false

    /// How the map shows height.
    public struct Elevation {
        /// Lets the map choose.
        public static var automatic: Elevation { Elevation() }
        /// A flat map.
        public static var flat: Elevation { Elevation() }
        /// A map with realistic terrain.
        public static var realistic: Elevation { Elevation() }
    }

    /// How strongly a street map draws its features.
    public struct StandardEmphasis {
        /// Lets the map choose.
        public static var automatic: StandardEmphasis { StandardEmphasis() }
        /// A subdued look for the standard map.
        public static var muted: StandardEmphasis { StandardEmphasis() }
    }

    /// The standard map look.
    public static var standard: MapStyle { MapStyle(kind: .standard) }
    /// Satellite imagery.
    public static var imagery: MapStyle { MapStyle(kind: .imagery) }
    /// Satellite imagery with labels.
    public static var hybrid: MapStyle { MapStyle(kind: .hybrid) }

    /// The standard map look.
    public static func standard(
        elevation: Elevation = .automatic,
        emphasis: StandardEmphasis = .automatic,
        pointsOfInterest: PointOfInterestCategories = .all,
        showsTraffic: Bool = false
    ) -> MapStyle {
        MapStyle(kind: .standard, showsTraffic: showsTraffic)
    }

    /// Satellite imagery.
    public static func imagery(elevation: Elevation = .automatic) -> MapStyle {
        MapStyle(kind: .imagery)
    }

    /// Satellite imagery with labels.
    public static func hybrid(
        elevation: Elevation = .automatic,
        pointsOfInterest: PointOfInterestCategories = .all,
        showsTraffic: Bool = false
    ) -> MapStyle {
        MapStyle(kind: .hybrid, showsTraffic: showsTraffic)
    }

    var mapType: MKMapType {
        switch kind {
        case .standard: .standard
        case .imagery: .satellite
        case .hybrid: .hybrid
        }
    }
}
