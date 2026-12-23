#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// A square picture of a part of the map. Tiles are numbered from the north west.
public struct Tile: Hashable, Sendable {
    public var x: Int, y: Int, z: Int
    public init(x: Int, y: Int, z: Int) { (self.x, self.y, self.z) = (x, y, z) }

    /// How many points of the map the tiles of a level are wide.
    public static func side(_ z: Int) -> Double { MapPoint.world / Double(1 << z) }
    public var rect: MapRect { let side = Self.side(z); return MapRect(Double(x) * side, Double(y) * side, side, side) }
    /// The number in schemes that count from the south.
    public var flippedY: Int { (1 << z) - 1 - y }

    /// The level whose tiles are nearest to their size on the screen, or nil if there is none that is as coarse. Beyond the finest
    /// one, its tiles are made larger.
    public static func level(zoomScale: Double, tileSize: Double, levels: ClosedRange<Int>) -> Int? {
        guard zoomScale > 0, tileSize > 0 else { return nil }
        let level = Int(log2(MapPoint.world * zoomScale / tileSize).rounded())
        return level < levels.lowerBound ? nil : min(level, levels.upperBound, 30)
    }

    /// The tiles of a level that a rectangle needs, which stop at the ends of the world.
    public static func tiles(in rect: MapRect, z: Int) -> [Tile] {
        let rect = rect.intersection(.world), side = side(z)
        guard !rect.isEmpty else { return [] }
        let last = (1 << z) - 1
        let columns = Int(rect.x / side)...max(min(Int((rect.maxX / side).rounded(.up)) - 1, last), Int(rect.x / side))
        let rows = Int(rect.y / side)...max(min(Int((rect.maxY / side).rounded(.up)) - 1, last), Int(rect.y / side))
        return rows.flatMap { y in columns.map { Tile(x: $0, y: y, z: z) } }
    }

    /// Puts the numbers of a tile into a template with {x}, {y}, {z} and {scale}.
    public static func address(_ template: String, x: Int, y: Int, z: Int, scale: Double) -> String {
        var result = "", rest = template[...]
        let values = ["{x}": x, "{y}": y, "{z}": z, "{scale}": Int(scale.rounded())]
        while let first = rest.first {
            if first == "{", let (name, value) = values.first(where: { rest.hasPrefix($0.key) }) {
                result += String(value)
                rest = rest.dropFirst(name.count)
            } else {
                result.append(first)
                rest = rest.dropFirst()
            }
        }
        return result
    }
}
