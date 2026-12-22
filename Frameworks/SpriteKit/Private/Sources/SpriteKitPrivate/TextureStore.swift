import Synchronization
import SpriteCore

/// Keeps the pixels behind every texture the framework has made, so a texture
/// can be drawn by id and read back as an image. Pixels are premultiplied RGBA.
public final class TextureStore: Sendable {
    /// The store every adapter shares.
    public static let shared = TextureStore()

    private struct State {
        var next: UInt32 = 1
        var images: [UInt32: PixelBuffer] = [:]
        /// Images drawn with nearest sampling; every other image is sampled linearly.
        var nearest: Set<UInt32> = []
        /// The texture stored for each deferred image, and the images, kept so their identities stay unique.
        var deferred: [ObjectIdentifier: Texture] = [:]
        var deferredOwners: [AnyObject] = []
    }
    private let state = Mutex(State())

    /// Stores the image and returns a texture covering all of it.
    public func register(_ image: PixelBuffer) -> Texture {
        let id = state.withLock { state -> UInt32 in
            let id = state.next
            state.next += 1
            state.images[id] = image
            return id
        }
        return Texture(id: TextureID(rawValue: id), textureSize: image.size)
    }

    /// The texture stored for an object's pixels, which `load` gives the first time; nil when it gives none.
    func deferredTexture(for key: ObjectIdentifier, keeping owner: AnyObject & Sendable, load: () -> PixelBuffer?) -> Texture? {
        if let known = state.withLock({ $0.deferred[key] }) { return known }
        guard let pixels = load() else { return nil }
        return state.withLock { state -> Texture in
            if let known = state.deferred[key] { return known }
            let id = state.next
            state.next += 1
            state.images[id] = pixels
            let texture = Texture(id: TextureID(rawValue: id), textureSize: pixels.size)
            state.deferred[key] = texture
            state.deferredOwners.append(owner)
            return texture
        }
    }

    /// Replaces the pixels behind a texture with new ones of the same size.
    public func replace(_ texture: Texture, with image: PixelBuffer) {
        state.withLock { $0.images[texture.id.rawValue] = image }
    }

    /// Forgets the image behind a texture.
    public func remove(_ texture: Texture) {
        state.withLock {
            _ = $0.images.removeValue(forKey: texture.id.rawValue)
            $0.nearest.remove(texture.id.rawValue)
        }
    }

    /// Chooses how the image behind a texture is sampled when it is drawn. Textures cut from
    /// the same image share the choice. A new image is sampled linearly.
    public func setFiltering(_ filtering: TextureFiltering, for texture: Texture) {
        state.withLock {
            if filtering == .nearest { $0.nearest.insert(texture.id.rawValue) } else { $0.nearest.remove(texture.id.rawValue) }
        }
    }

    /// How the image behind a texture is sampled when it is drawn.
    public func filtering(of texture: Texture) -> TextureFiltering {
        filtering(ofID: texture.id)
    }

    /// How the image behind a texture identifier is sampled when it is drawn.
    public func filtering(ofID id: TextureID) -> TextureFiltering {
        state.withLock { $0.nearest.contains(id.rawValue) ? .nearest : .linear }
    }

    /// The pixels of the image a texture was cut from, if the store knows it.
    public func image(of texture: Texture) -> PixelBuffer? {
        state.withLock { $0.images[texture.id.rawValue] }
    }

    /// The pixels a texture covers, copied out of its image.
    public func pixels(of texture: Texture) -> PixelBuffer? {
        guard let image = image(of: texture) else { return nil }
        let region = texture.region
        let x0 = Int(region.origin.x.rounded())
        let y0 = Int(region.origin.y.rounded())
        let width = max(Int(region.size.x.rounded()), 1)
        let height = max(Int(region.size.y.rounded()), 1)
        var result = PixelBuffer(width: width, height: height)
        for y in 0..<height {
            for x in 0..<width {
                let sx = x0 + x, sy = y0 + y
                if sx >= 0, sy >= 0, sx < image.width, sy < image.height { result[x, y] = image[sx, sy] }
            }
        }
        return result
    }
}
