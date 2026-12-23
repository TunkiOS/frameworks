/// A city.
public struct Place: Equatable, Sendable {
    /// Its name in English, the code of its country, and its time zone.
    public var name: String, country: String, zone: String
    public var latitude: Double, longitude: Double
    /// Whether it stands for its country and its time zone before others.
    public var isMain: Bool

    public init(_ name: String, _ country: String, _ zone: String, _ latitude: Double, _ longitude: Double, isMain: Bool = false) {
        (self.name, self.country, self.zone, self.latitude, self.longitude, self.isMain) = (name, country, zone, latitude, longitude, isMain)
    }

    /// A number that stays the same for a city, whatever other cities there are: the FNV-1a hash of its zone and name, without its sign.
    public var number: Int32 {
        Int32((zone + "/" + name).utf8.reduce(2_166_136_261 as UInt32) { ($0 ^ UInt32($1)) &* 16_777_619 } & 0x7fff_ffff)
    }

    /// A city from a line of the time zone database's zone.tab: the country, the place in ISO 6709, and the zone, which is named after it.
    init?(line: Substring) {
        let fields = line.split(separator: "\t")
        guard line.first != "#", fields.count >= 3, let split = fields[1].dropFirst().firstIndex(where: { $0 == "+" || $0 == "-" }),
              let latitude = Self.degrees(fields[1][..<split], digits: 2), let longitude = Self.degrees(fields[1][split...], digits: 3),
              let name = fields[2].split(separator: "/").last else { return nil }
        self.init(name.split(separator: "_").joined(separator: " "), String(fields[0]), String(fields[2]), latitude, longitude)
    }
    /// Degrees written as a sign, so many digits of degrees, two of minutes, and two of seconds or none.
    private static func degrees(_ text: Substring, digits: Int) -> Double? {
        let body = text.dropFirst()
        guard body.count == digits + 2 || body.count == digits + 4, body.allSatisfy({ ("0"..."9").contains($0) }),
              let degrees = Double(body.prefix(digits)), let minutes = Double(body.dropFirst(digits).prefix(2)) else { return nil }
        let value = degrees + minutes / 60 + (Double(body.dropFirst(digits + 2)) ?? 0) / 3600
        return text.first == "-" ? -value : value
    }
}

extension Place {
    /// Large or well-known cities that no time zone is named after, and the main ones of some countries.
    static let known = [
        Place("Cupertino", "US", "America/Los_Angeles", 37.32, -122.03, isMain: true), Place("New York", "US", "America/New_York", 40.71, -74.01, isMain: true),
        Place("London", "GB", "Europe/London", 51.51, -0.13, isMain: true), Place("Berlin", "DE", "Europe/Berlin", 52.52, 13.41, isMain: true),
        Place("Beijing", "CN", "Asia/Shanghai", 39.90, 116.41, isMain: true), Place("Mumbai", "IN", "Asia/Kolkata", 19.08, 72.88, isMain: true),
        Place("São Paulo", "BR", "America/Sao_Paulo", -23.55, -46.63, isMain: true), Place("Moscow", "RU", "Europe/Moscow", 55.76, 37.62, isMain: true),
        Place("Sydney", "AU", "Australia/Sydney", -33.87, 151.21, isMain: true), Place("Toronto", "CA", "America/Toronto", 43.65, -79.38, isMain: true),
        Place("Mexico City", "MX", "America/Mexico_City", 19.43, -99.13, isMain: true), Place("Madrid", "ES", "Europe/Madrid", 40.42, -3.70, isMain: true),

        Place("San Francisco", "US", "America/Los_Angeles", 37.77, -122.42), Place("San Diego", "US", "America/Los_Angeles", 32.72, -117.16),
        Place("San Jose", "US", "America/Los_Angeles", 37.34, -121.89), Place("Seattle", "US", "America/Los_Angeles", 47.61, -122.33),
        Place("Portland", "US", "America/Los_Angeles", 45.52, -122.68), Place("Las Vegas", "US", "America/Los_Angeles", 36.17, -115.14),
        Place("Salt Lake City", "US", "America/Denver", 40.76, -111.89), Place("Dallas", "US", "America/Chicago", 32.78, -96.80),
        Place("Houston", "US", "America/Chicago", 29.76, -95.37), Place("Austin", "US", "America/Chicago", 30.27, -97.74),
        Place("Minneapolis", "US", "America/Chicago", 44.98, -93.27), Place("New Orleans", "US", "America/Chicago", 29.95, -90.07),
        Place("Atlanta", "US", "America/New_York", 33.75, -84.39), Place("Boston", "US", "America/New_York", 42.36, -71.06),
        Place("Miami", "US", "America/New_York", 25.76, -80.19), Place("Philadelphia", "US", "America/New_York", 39.95, -75.17),
        Place("Washington, D.C.", "US", "America/New_York", 38.91, -77.04),
        Place("Montreal", "CA", "America/Toronto", 45.50, -73.57), Place("Ottawa", "CA", "America/Toronto", 45.42, -75.70),
        Place("Calgary", "CA", "America/Edmonton", 51.04, -114.07), Place("Guadalajara", "MX", "America/Mexico_City", 20.66, -103.35),
        Place("Brasília", "BR", "America/Sao_Paulo", -15.79, -47.88), Place("Rio de Janeiro", "BR", "America/Sao_Paulo", -22.91, -43.17),
        Place("Edinburgh", "GB", "Europe/London", 55.95, -3.19), Place("Cardiff", "GB", "Europe/London", 51.48, -3.18),
        Place("Manchester", "GB", "Europe/London", 53.48, -2.24), Place("Belfast", "GB", "Europe/London", 54.60, -5.93),
        Place("Munich", "DE", "Europe/Berlin", 48.14, 11.58), Place("Frankfurt", "DE", "Europe/Berlin", 50.11, 8.68), Place("Hamburg", "DE", "Europe/Berlin", 53.55, 9.99),
        Place("Lyon", "FR", "Europe/Paris", 45.76, 4.84), Place("Marseille", "FR", "Europe/Paris", 43.30, 5.37), Place("Barcelona", "ES", "Europe/Madrid", 41.39, 2.17),
        Place("Milan", "IT", "Europe/Rome", 45.46, 9.19), Place("Naples", "IT", "Europe/Rome", 40.85, 14.27), Place("Geneva", "CH", "Europe/Zurich", 46.20, 6.14),
        Place("Kraków", "PL", "Europe/Warsaw", 50.06, 19.94), Place("Saint Petersburg", "RU", "Europe/Moscow", 59.93, 30.34),
        Place("Ankara", "TR", "Europe/Istanbul", 39.93, 32.86), Place("Tel Aviv", "IL", "Asia/Jerusalem", 32.09, 34.78),
        Place("Abu Dhabi", "AE", "Asia/Dubai", 24.45, 54.38), Place("Islamabad", "PK", "Asia/Karachi", 33.68, 73.05),
        Place("New Delhi", "IN", "Asia/Kolkata", 28.61, 77.21), Place("Bengaluru", "IN", "Asia/Kolkata", 12.97, 77.59), Place("Chennai", "IN", "Asia/Kolkata", 13.08, 80.27),
        Place("Hanoi", "VN", "Asia/Ho_Chi_Minh", 21.03, 105.85), Place("Guangzhou", "CN", "Asia/Shanghai", 23.13, 113.26), Place("Shenzhen", "CN", "Asia/Shanghai", 22.54, 114.06),
        Place("Osaka", "JP", "Asia/Tokyo", 34.69, 135.50), Place("Kyoto", "JP", "Asia/Tokyo", 35.01, 135.77),
        Place("Canberra", "AU", "Australia/Sydney", -35.28, 149.13), Place("Wellington", "NZ", "Pacific/Auckland", -41.29, 174.78),
        Place("Cape Town", "ZA", "Africa/Johannesburg", -33.92, 18.42), Place("Alexandria", "EG", "Africa/Cairo", 31.20, 29.92),
    ]
    /// The cities of a map of the world, from west to east.
    static let onTheMap = ["San Francisco", "New York", "London", "Paris", "Moscow", "Beijing", "Tokyo", "Sydney"]
    /// Former names of time zones that are still in use.
    static let formerZones = [
        "US/Pacific": "America/Los_Angeles", "US/Mountain": "America/Denver", "US/Central": "America/Chicago", "US/Eastern": "America/New_York",
        "US/Alaska": "America/Anchorage", "US/Hawaii": "Pacific/Honolulu", "US/Arizona": "America/Phoenix", "America/Buenos_Aires": "America/Argentina/Buenos_Aires",
        "America/Indianapolis": "America/Indiana/Indianapolis", "America/Louisville": "America/Kentucky/Louisville", "GB": "Europe/London", "Europe/Kiev": "Europe/Kyiv",
        "Turkey": "Europe/Istanbul", "Asia/Istanbul": "Europe/Istanbul", "Israel": "Asia/Jerusalem", "Asia/Calcutta": "Asia/Kolkata", "Asia/Dacca": "Asia/Dhaka",
        "Asia/Katmandu": "Asia/Kathmandu", "Asia/Rangoon": "Asia/Yangon", "Asia/Saigon": "Asia/Ho_Chi_Minh", "Asia/Chongqing": "Asia/Shanghai", "PRC": "Asia/Shanghai",
        "Hongkong": "Asia/Hong_Kong", "Singapore": "Asia/Singapore", "Japan": "Asia/Tokyo", "ROK": "Asia/Seoul", "NZ": "Pacific/Auckland",
    ]
}
