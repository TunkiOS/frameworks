import Foundation

/// The links that open places in a maps app.
public struct MapLink: Equatable, Sendable {
    public struct Place: Equatable, Sendable {
        public var name: String?, coordinate: Coordinate?
        public init(name: String?, coordinate: Coordinate?) { (self.name, self.coordinate) = (name, coordinate) }
        var isHere: Bool { coordinate == nil }
        var position: String { coordinate.map { "\($0.latitude),\($0.longitude)" } ?? "Current Location" }
    }
    public enum Way: String, Sendable { case driving = "d", walking = "w", transit = "r", cycling = "c", any = "" }

    public var places: [Place]
    /// How to get there, if directions are asked for.
    public var way: Way?
    /// 0 for the standard map, 1 for the satellite, 2 for both.
    public var mapType: Int?
    public var center: Coordinate?, span: (Double, Double)?
    public init(places: [Place], way: Way? = nil, mapType: Int? = nil, center: Coordinate? = nil, span: (Double, Double)? = nil) {
        (self.places, self.way, self.mapType, self.center, self.span) = (places, way, mapType, center, span)
    }
    public static func == (a: MapLink, b: MapLink) -> Bool { a.url == b.url }

    /// The link, with the parameters that Apple describes in its Map Links guide, or nil without a place to show.
    /// https://developer.apple.com/library/archive/featuredarticles/iPhoneURLScheme_Reference/MapLinks/MapLinks.html
    public var url: URL? {
        guard let last = places.last else { return nil }
        var items: [(String, String)] = []
        if let way {
            // One place is where to go to from here.
            if places.count > 1, !places[0].isHere { items.append(("saddr", places[0].position)) }
            items.append(("daddr", last.position))
            if way != .any { items.append(("dirflg", way.rawValue)) }
        } else {
            if last.isHere { return nil }
            items += [("ll", last.position), ("q", last.name ?? last.position)]
        }
        if let mapType, (0...2).contains(mapType) { items.append(("t", ["m", "k", "h"][mapType])) }
        if let center { items.append(("sll", "\(center.latitude),\(center.longitude)")) }
        if let span { items.append(("spn", "\(span.0),\(span.1)")) }
        var link = URLComponents()
        (link.scheme, link.host, link.path) = ("maps", "", "/")
        link.queryItems = items.map { URLQueryItem(name: $0.0, value: $0.1) }
        return link.url
    }
}

/// What an address dictionary says, in one line.
public enum AddressText {
    public static func line(_ parts: [String?]) -> String? {
        let parts = parts.compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
    /// Whether a text can be the identifier of a place: an I, then up to 16 hexadecimal digits.
    public static func isIdentifier(_ text: String) -> Bool { (2...17).contains(text.count) && text.first == "I" && text.dropFirst().allSatisfy { $0.isASCII && $0.isHexDigit } }
}
