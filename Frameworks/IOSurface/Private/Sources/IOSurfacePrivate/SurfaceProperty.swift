/// A value a surface is described with.
public enum SurfaceProperty: Equatable, Sendable {
    case number(Int)
    case list([SurfaceProperty])
    case record([String: SurfaceProperty])
    /// Anything else, which has no meaning for the layout.
    case other

    var records: [[String: SurfaceProperty]?]? {
        guard case .list(let items) = self else { return nil }
        return items.map { if case .record(let record) = $0 { record } else { nil } }
    }
}

extension [String: SurfaceProperty] {
    /// The number under a key, or a default if there is none. Throws for something that isn't a number of at least `least`.
    func number(_ key: String, default standard: Int, least: Int = 0) throws(LayoutError) -> Int {
        guard let value = self[key] else { return standard }
        guard case .number(let number) = value, number >= least else { throw .badProperty(key) }
        return number
    }

    /// The numbers under a key, or none.
    func numbers(_ key: String) throws(LayoutError) -> [Int]? {
        guard let value = self[key] else { return nil }
        guard case .list(let items) = value else { throw .badProperty(key) }
        var numbers: [Int] = []
        for item in items {
            guard case .number(let number) = item else { throw .badProperty(key) }
            numbers.append(number)
        }
        return numbers
    }
}

/// Why there can be no surface with some properties.
public enum LayoutError: Error, Equatable {
    /// The property has no meaning, or one that no surface can have.
    case badProperty(String)
    /// The memory or the row that was asked for is too small.
    case tooSmall
    /// The size isn't said, or makes no surface.
    case noSize
}
