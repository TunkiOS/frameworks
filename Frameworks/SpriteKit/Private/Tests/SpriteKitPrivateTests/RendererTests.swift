import Testing
import SpriteCore
import SpriteGraph
@testable import SpriteKitPrivate

@MainActor @Suite struct RendererTests {
    @Test func drawsASolidSprite() throws {
        let scene = Scene(size: Vector2(8, 8))
        scene.backgroundColor = Color(red: 0, green: 0, blue: 1)
        let sprite = Sprite(color: Color(red: 1, green: 0, blue: 0), size: Vector2(4, 4))
        sprite.position = Vector2(4, 4)
        scene.addChild(sprite)
        let renderer = SoftwareRenderer(width: 8, height: 8)
        let presenter = ScenePresenter(backend: renderer)
        presenter.presentScene(scene)
        try presenter.renderFrame(atTime: 0)
        let inside = renderer.image[4, 4], outside = renderer.image[0, 0]
        #expect(inside.red > 0.99 && inside.blue < 0.01)
        #expect(outside.blue > 0.99 && outside.red < 0.01)
    }

    @Test func drawsATexture() throws {
        var pixels = PixelBuffer(width: 2, height: 1)
        pixels[0, 0] = Color(red: 0, green: 1, blue: 0)
        pixels[1, 0] = Color(red: 1, green: 1, blue: 0)
        let texture = TextureStore.shared.register(pixels)
        let scene = Scene(size: Vector2(4, 2))
        let sprite = Sprite(texture: texture)
        sprite.size = Vector2(4, 2)
        sprite.position = Vector2(2, 1)
        scene.addChild(sprite)
        let renderer = SoftwareRenderer(width: 4, height: 2)
        let presenter = ScenePresenter(backend: renderer)
        presenter.presentScene(scene)
        try presenter.renderFrame(atTime: 0)
        #expect(renderer.image[0, 0].blue < 0.01 && renderer.image[0, 0].red < 0.01 && renderer.image[0, 0].green > 0.99)
        #expect(renderer.image[3, 0].red > 0.99)
    }
}
