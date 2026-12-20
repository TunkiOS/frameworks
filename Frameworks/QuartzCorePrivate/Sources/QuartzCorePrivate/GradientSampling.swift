import Foundation

/// Colors along a gradient's stops, as arrays of components.
public enum GradientSampling {
    /// The components at `t` (0 to 1) between stops placed at `locations` (spread evenly when nil or the wrong count); before the first and after the last stop the nearest stop's colors hold.
    public static func components(at t: Double, colors: [[Double]], locations: [Double]?) -> [Double] {
        guard let first = colors.first else { return [] }
        guard colors.count > 1 else { return first }
        let places: [Double]
        if let locations, locations.count == colors.count {
            places = locations
        } else {
            places = (0..<colors.count).map { Double($0) / Double(colors.count - 1) }
        }
        if t <= places[0] { return first }
        for index in 1..<colors.count where t <= places[index] {
            let span = places[index] - places[index - 1]
            let f = span > 0 ? (t - places[index - 1]) / span : 1
            return zip(colors[index - 1], colors[index]).map { $0 + ($1 - $0) * f }
        }
        return colors[colors.count - 1]
    }
}
