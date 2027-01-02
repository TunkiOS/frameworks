/// How the tiles of a pattern stand. A tile is drawn with its y axis up, and its top is to be at the origin of a space whose y axis
/// goes down, the one a drawing starts in.
public enum PatternTiles {
    /// The pattern's matrix, as a, b, c, d, tx and ty.
    ///
    /// - Parameter space: that space as the one patterns are measured in has it, or nil where they are the same.
    public static func matrix(tileHeight: Double, in space: [Double]? = nil) -> [Double] {
        let upright = [1, 0, 0, -1, 0, tileHeight]
        guard let s = space, s.count == 6 else { return upright }
        return [s[0], s[1], -s[2], -s[3], tileHeight * s[2] + s[4], tileHeight * s[3] + s[5]]
    }
}
