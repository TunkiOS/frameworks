import Foundation

/// The objects in a GeoJSON document (RFC 7946).
public indirect enum GeoJSONObject: Equatable, Sendable {
    case point(Coordinate)
    case points([Coordinate])
    case line([Coordinate])
    case lines([[Coordinate]])
    /// The outline, then the holes.
    case polygon([[Coordinate]])
    case polygons([[[Coordinate]]])
    /// The properties are JSON.
    case feature(identifier: String?, properties: Data?, geometry: [GeoJSONObject])

    public struct Problem: Error, Equatable { public var message: String }

    /// The objects of a document, with those of collections one after another. Throws a `Problem`, or JSON's own error.
    public static func objects(in data: Data) throws -> [GeoJSONObject] {
        let root = try JSONSerialization.jsonObject(with: data)
        guard let root = root as? [String: Any] else { throw Problem(message: "The document isn't an object") }
        return try objects(root)
    }

    private static func objects(_ object: [String: Any]) throws -> [GeoJSONObject] {
        guard let type = object["type"] as? String else { throw Problem(message: "An object has no type") }
        switch type {
        case "FeatureCollection":
            guard let features = object["features"] as? [[String: Any]] else { throw Problem(message: "A collection has no features") }
            return try features.flatMap { try objects($0) }
        case "Feature":
            guard let geometry = object["geometry"] else { throw Problem(message: "A feature has no geometry") }
            var properties: Data?
            if let value = object["properties"], !(value is NSNull) { properties = try JSONSerialization.data(withJSONObject: value) }
            let identifier = (object["id"] as? String) ?? (object["id"] as? NSNumber)?.stringValue
            return [.feature(identifier: identifier, properties: properties, geometry: try (geometry as? [String: Any]).map { try objects($0) } ?? [])]
        case "GeometryCollection":
            guard let geometries = object["geometries"] as? [[String: Any]] else { throw Problem(message: "A collection has no geometries") }
            return try geometries.flatMap { try objects($0) }
        case "Point": return [.point(try position(object["coordinates"]))]
        case "MultiPoint": return [.points(try positions(object["coordinates"]))]
        case "LineString": return [.line(try positions(object["coordinates"]))]
        case "MultiLineString": return [.lines(try list(object["coordinates"]).map(positions))]
        case "Polygon": return [.polygon(try rings(object["coordinates"]))]
        case "MultiPolygon": return [.polygons(try list(object["coordinates"]).map(rings))]
        default: throw Problem(message: "There is no type \(type)")
        }
    }

    private static func list(_ value: Any?) throws -> [Any] {
        guard let list = value as? [Any] else { throw Problem(message: "Coordinates aren't an array") }
        return list
    }
    private static func rings(_ value: Any?) throws -> [[Coordinate]] {
        let rings = try list(value).map(positions)
        guard !rings.isEmpty else { throw Problem(message: "A polygon has no outline") }
        return rings
    }
    private static func positions(_ value: Any?) throws -> [Coordinate] { try list(value).map(position) }
    /// The longitude is first. What follows the latitude is left out.
    private static func position(_ value: Any?) throws -> Coordinate {
        let numbers = try list(value)
        guard numbers.count >= 2 else { throw Problem(message: "A position has fewer than two numbers") }
        guard let longitude = (numbers[0] as? NSNumber)?.doubleValue, let latitude = (numbers[1] as? NSNumber)?.doubleValue else { throw Problem(message: "A position isn't made of numbers") }
        let coordinate = Coordinate(latitude, longitude)
        guard coordinate.isValid else { throw Problem(message: "A position isn't on the earth") }
        return coordinate
    }
}
