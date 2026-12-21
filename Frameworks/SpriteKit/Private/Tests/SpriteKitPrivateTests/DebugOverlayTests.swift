import Testing
import SpriteCore
import SpriteGraph
import SpritePhysics
@testable import SpriteKitPrivate

@MainActor @Suite struct DebugOverlayTests {
    private func render(_ scene: Scene, width: Int, height: Int, _ options: DebugOverlayOptions, fps: Int? = nil) throws -> PixelBuffer {
        let renderer = SoftwareRenderer(width: width, height: height)
        let size = Vector2(Float(width), Float(height))
        let frame = scene.makeFrame(viewportSize: size)
        try renderer.render(frame, clearColor: .black)
        var image = renderer.image
        DebugOverlay.draw(options, scene: scene, frame: frame, framesPerSecond: fps, onto: &image)
        return image
    }

    private func isWhite(_ image: PixelBuffer, _ x: Int, _ y: Int) -> Bool {
        let c = image[x, y]
        return c.red > 0.99 && c.green > 0.99 && c.blue > 0.99
    }

    private func scene() -> Scene {
        let scene = Scene(size: Vector2(200, 100))
        scene.anchorPoint = .zero
        scene.backgroundColor = .black
        return scene
    }

    @Test func counterTextListsTheChosenCounters() {
        #expect(DebugOverlay.counterText([], nodes: 3, draws: 1, quads: 2, framesPerSecond: 60) == nil)
        #expect(DebugOverlay.counterText([.nodeCount, .drawCount, .quadCount], nodes: 3, draws: 1, quads: 2, framesPerSecond: nil) == "nodes:3 draws:1 quads:2")
        #expect(DebugOverlay.counterText([.framesPerSecond, .quadCount], nodes: 3, draws: 1, quads: 2, framesPerSecond: 60) == "60 fps quads:2")
    }

    @Test func countersDrawWhiteTextAtTheBottomRight() throws {
        let scene = scene()
        let sprite = Sprite(color: .red, size: Vector2(10, 10))
        sprite.position = Vector2(50, 50)
        scene.addChild(sprite)
        let plain = try render(scene, width: 200, height: 100, [])
        let counted = try render(scene, width: 200, height: 100, [.nodeCount, .drawCount, .quadCount])
        var low = (x: 200, y: 100), high = (x: -1, y: -1)
        for y in 0..<100 { for x in 0..<200 where counted[x, y] != plain[x, y] {
            low = (min(low.x, x), min(low.y, y)); high = (max(high.x, x), max(high.y, y))
        } }
        #expect(high.x >= 0, "text was drawn")
        #expect(high.x <= 200 - DebugOverlay.rightMargin && high.x >= 200 - DebugOverlay.rightMargin - 3)
        #expect(high.y <= 100 - DebugOverlay.bottomMargin + 4 && low.y > 100 / 2)
        let anyWhite = (low.x...high.x).contains { x in (low.y...high.y).contains { isWhite(counted, x, $0) } }
        #expect(anyWhite)
        // Nothing was drawn that no overlay asked for.
        #expect(try render(scene, width: 200, height: 100, []) == plain)
    }

    @Test func wideTextGrowsLeftwardFromTheMargin() throws {
        let scene = scene()
        let one = try render(scene, width: 300, height: 60, [.nodeCount])
        let all = try render(scene, width: 300, height: 60, [.nodeCount, .drawCount, .quadCount])
        func leftmost(_ image: PixelBuffer) -> Int { (0..<300).first { x in (0..<60).contains { isWhite(image, x, $0) } } ?? 300 }
        #expect(leftmost(all) < leftmost(one) - 40)
    }

    @Test func physicsBodiesAreOutlinedInTheLineColor() throws {
        let scene = scene()
        let box = Sprite(color: .black, size: Vector2(40, 20))
        box.position = Vector2(100, 50)
        box.physicsBody = PhysicsBody(shape: .rectangle(size: Vector2(40, 20)))
        scene.addChild(box)
        let image = try render(scene, width: 200, height: 100, [.physics])
        func isLine(_ x: Int, _ y: Int) -> Bool {
            let c = image[x, y]
            return abs(c.red - 0.4) < 0.01 && abs(c.green - 0.8) < 0.01 && abs(c.blue - 0.8) < 0.01
        }
        // The box spans x 80...120 and y 40...60 up, so rows 40...60 down; its edges carry the line.
        #expect(isLine(100, 40) || isLine(100, 39) || isLine(100, 41))
        #expect(isLine(80, 50) || isLine(79, 50) || isLine(81, 50))
        #expect(!isLine(100, 50) && !isLine(10, 10))
        let none = try render(scene, width: 200, height: 100, [.fields])
        #expect(!(0..<200).contains { x in (0..<100).contains { y in none[x, y].green > 0.7 } })
    }

    @Test func fieldsShowTheirRegion() throws {
        let scene = scene()
        let field = FieldNode.radialGravity()
        field.position = Vector2(100, 50)
        field.region = .circle(radius: 30)
        scene.addChild(field)
        let image = try render(scene, width: 200, height: 100, [.fields])
        func lit(_ x: Int, _ y: Int) -> Bool { image[x, y].green > 0.7 }
        // The circle crosses the axes 30 pixels from the center.
        #expect((69...71).contains { lit($0, 50) } && (129...131).contains { lit($0, 50) })
        #expect((19...21).contains { lit(100, $0) } && (79...81).contains { lit(100, $0) })
        #expect(!lit(5, 5))
    }
}
