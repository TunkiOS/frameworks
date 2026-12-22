/// How large the thumbnail of an image is.
public enum ThumbnailSize {
    /// The longest side, in pixels, that an image has in a thumbnail, or nil if there is no room for one. An image is never
    /// enlarged. The room is given in points, of which each is `scale` pixels, and a part of a pixel counts as a whole one.
    public static func longestSide(ofWidth width: Int, height: Int, inWidth roomWidth: Double, height roomHeight: Double, scale: Double) -> Int? {
        let scale = scale.isFinite && scale > 0 ? scale : 1
        let room = (width: (roomWidth * scale).rounded(.up), height: (roomHeight * scale).rounded(.up))
        guard width > 0, height > 0, room.width >= 1, room.height >= 1 else { return nil }
        let fit = min(1, room.width / Double(width), room.height / Double(height))
        return max(1, Int((Double(max(width, height)) * fit).rounded()))
    }
}
