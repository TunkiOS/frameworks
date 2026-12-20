import SpriteCore

/// Several named images packed into one.
public struct PackedAtlas: Sendable {
    /// The combined pixels.
    public var image: PixelBuffer
    /// Where each name's pixels sit in `image`, from its top-left corner.
    public var frames: [String: Rect]
}

/// Lays named images out on a sheet.
public enum AtlasBuilder {
    /// Packs the images into one sheet no larger than `maxSize` on a side, or
    /// returns nil if they do not fit. Names are placed in sorted order.
    public static func pack(_ images: [String: PixelBuffer], maxSize: Int = 4096, padding: Int = 1) -> PackedAtlas? {
        guard !images.isEmpty else { return PackedAtlas(image: PixelBuffer(width: 1, height: 1), frames: [:]) }
        let names = images.keys.sorted()
        let packer = AtlasPacker(maxWidth: maxSize, maxHeight: maxSize, padding: padding)
        guard let layout = try? packer.pack(names.map { (images[$0]!.width, images[$0]!.height) }) else { return nil }
        var sheet = PixelBuffer(width: layout.width, height: layout.height)
        var frames: [String: Rect] = [:]
        for (index, name) in names.enumerated() {
            let image = images[name]!, place = layout.placements[index]
            sheet.blit(image, x: place.x, y: place.y)
            frames[name] = Rect(x: Float(place.x), y: Float(place.y), width: Float(image.width), height: Float(image.height))
        }
        return PackedAtlas(image: sheet, frames: frames)
    }
}
