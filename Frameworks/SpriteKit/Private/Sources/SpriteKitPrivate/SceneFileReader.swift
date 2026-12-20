import Foundation
import SpriteCore
import SpriteScene
internal import SpriteFormats

/// Reads the engine's file formats for the framework, which cannot load the readers' own modules.
public enum SceneFileReader {
    /// The nodes of a scene archive (`.sks` file contents).
    public static func scene(from data: Data) throws -> SpriteKitSceneArchive {
        try SpriteKitSceneArchive.decode(data)
    }

    /// The tile sets of a tile set archive, or of a file holding several.
    public static func tileSets(from data: Data) throws -> [SpriteKitTileSetArchive] {
        try SpriteKitTileSetArchive.decode(data)
    }

    /// The picture drawn in place of an image that cannot be found.
    public static var missingImage: PixelBuffer { SpriteKitSceneArchive.missingImage }

    /// The images of a compiled atlas, by texture name, from its property list; `page` gives the
    /// pixels of a sheet by file name. Trimmed and rotated images come out whole.
    public static func atlasImages(propertyList: Data, page: (String) -> PixelBuffer?) throws -> [String: PixelBuffer] {
        let document = try SpriteKitAtlas.parse(propertyList: propertyList)
        var images: [String: PixelBuffer] = [:]
        for sheet in document.pages {
            guard let pixels = page(sheet.imageName) else { continue }
            for region in sheet.regions {
                if let image = try? region.extract(from: pixels) { images[region.name] = image }
            }
        }
        return images
    }
}
