import Foundation
import CoreGraphics
import SpriteKitPrivate
import SpriteCore
import SpriteGraph

/// The engine sprite behind an SK3DNode: it asks the node for a new picture just before each frame draws it.
final class SK3DEngineSprite: SpriteGraph.Sprite {
    var frameHandler: ((TimeInterval) -> Void)?

    override func draw(in context: inout RenderContext) {
        frameHandler?(context.time)
        super.draw(in: &context)
    }
}

/// What SK3DNode.m needs from the engine: a sprite the size of the viewport, and a way to replace its picture.
extension SKNode {
    @objc(sk_install3DWithSize:frameHandler:) final func install3D(size: CGSize, frameHandler: @escaping (TimeInterval) -> Void) {
        let sprite = SK3DEngineSprite(texture: nil, color: Color(red: 0, green: 0, blue: 0, alpha: 0), size: size.vector)
        sprite.frameHandler = frameHandler
        sprite.retainedOwner = self
        engineNode = sprite
    }

    @objc(sk_set3DSize:) final func set3D(size: CGSize) {
        (engineNode as? SK3DEngineSprite)?.size = size.vector
    }

    /// Shows the image, or nothing for nil. The picture's texture is reused while its size stays the same.
    @objc(sk_set3DImage:) final func set3D(image: CGImage?) {
        guard let sprite = engineNode as? SK3DEngineSprite else { return }
        guard let image else {
            if let old = sprite.texture { TextureStore.shared.remove(old) }
            sprite.texture = nil
            return
        }
        let pixels = SKTexture.pixelBuffer(of: image)
        if let old = sprite.texture, Int(old.textureSize.x) == pixels.width, Int(old.textureSize.y) == pixels.height {
            TextureStore.shared.replace(old, with: pixels)
        } else {
            if let old = sprite.texture { TextureStore.shared.remove(old) }
            sprite.texture = TextureStore.shared.register(pixels)
        }
    }
}
