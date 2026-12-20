import Foundation
import SpriteKit

// Every factory makes a transition that pauses both scenes.
let transitions: [SKTransition] = [
    .crossFade(withDuration: 1), .fade(withDuration: 1), .fade(with: .red, duration: 1),
    .flipHorizontal(withDuration: 1), .flipVertical(withDuration: 1),
    .reveal(with: .left, duration: 1), .moveIn(with: .up, duration: 1), .push(with: .down, duration: 1),
    .doorsOpenHorizontal(withDuration: 1), .doorsOpenVertical(withDuration: 1),
    .doorsCloseHorizontal(withDuration: 1), .doorsCloseVertical(withDuration: 1), .doorway(withDuration: 1),
]
for transition in transitions {
    precondition(transition.pausesIncomingScene && transition.pausesOutgoingScene)
}

// The direction values follow the SDK's order.
precondition(SKTransitionDirection.up.rawValue == 0)
precondition(SKTransitionDirection.down.rawValue == 1)
precondition(SKTransitionDirection.right.rawValue == 2)
precondition(SKTransitionDirection.left.rawValue == 3)

// The flags are writable, and a copy keeps them without sharing them.
let original = SKTransition.crossFade(withDuration: 2)
original.pausesIncomingScene = false
let copy = original.copy() as! SKTransition
precondition(!copy.pausesIncomingScene && copy.pausesOutgoingScene)
copy.pausesOutgoingScene = false
precondition(original.pausesOutgoingScene)

// Factories that Swift imports as initializers still make objects of the right class.
precondition(SKUniform(name: "u").isKind(of: SKUniform.self))
precondition(SKSpriteNode(color: .red, size: CGSize(width: 4, height: 2)).anchorPoint == CGPoint(x: 0.5, y: 0.5))
precondition(SKNode().xScale == 1 && SKNode().alpha == 1)
precondition(SKScene(size: CGSize(width: 10, height: 10)) is SKNode)

// SKWarpGeometryGrid keeps its size and vertex positions.
let regular = SKWarpGeometryGrid(columns: 2, rows: 1)
precondition(regular.numberOfColumns == 2 && regular.numberOfRows == 1 && regular.vertexCount == 6)
precondition(regular.sourcePosition(at: 1) == SIMD2<Float>(0.5, 0))
precondition(regular.destPosition(at: 5) == SIMD2<Float>(1, 1))
let moved = (0..<6).map { SIMD2<Float>(Float($0), 0) }
let custom = SKWarpGeometryGrid(columns: 2, rows: 1, sourcePositions: [], destinationPositions: moved)
precondition(custom.destPosition(at: 3) == SIMD2<Float>(3, 0))
precondition(custom.sourcePosition(at: 3) == regular.sourcePosition(at: 3))
let replaced = custom.replacingBySourcePositions(positions: moved)
precondition(replaced.sourcePosition(at: 4) == SIMD2<Float>(4, 0) && replaced.destPosition(at: 4) == custom.destPosition(at: 4))

// The initializing entry point that code built against the SDK calls on an allocated object.
@_silgen_name("$sSo18SKWarpGeometryGridC9SpriteKitE7columns4rows15sourcePositions011destinationI0ABSi_SiSays5SIMD2VySfGGAKtcfc")
func sdkInitializer(_ columns: Int, _ rows: Int, _ source: [SIMD2<Float>], _ destination: [SIMD2<Float>], _ allocated: SKWarpGeometryGrid) -> SKWarpGeometryGrid
let allocated = (SKWarpGeometryGrid.self as NSObject.Type).perform(NSSelectorFromString("alloc")).takeUnretainedValue() as! SKWarpGeometryGrid
let viaSDK = sdkInitializer(2, 1, [], moved, allocated)
precondition(viaSDK.vertexCount == 6 && viaSDK.destPosition(at: 2) == SIMD2<Float>(2, 0))

// The scene graph: hierarchy, transforms, names and coordinate conversion.
let root = SKNode()
let childA = SKNode(), childB = SKNode()
childA.name = "a"; childB.name = "b"
root.addChild(childA); root.insertChild(childB, at: 0)
precondition(root.children == [childB, childA])
precondition(childA.parent === root && root.childNode(withName: "b") === childB)
childA.position = CGPoint(x: 10, y: 20)
childA.zRotation = 0
precondition(childA.convert(CGPoint(x: 1, y: 1), to: root) == CGPoint(x: 11, y: 21))
childA.setScale(2)
precondition(childA.xScale == 2 && childA.yScale == 2)
childB.removeFromParent()
precondition(root.children == [childA] && childB.parent == nil)
let world = SKScene(size: CGSize(width: 320, height: 480))
world.addChild(root)
precondition(root.scene === world && childA.scene === world && world.size.height == 480)
world.scaleMode = .aspectFit
precondition(world.scaleMode == .aspectFit)
world.backgroundColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1)
var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
world.backgroundColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
precondition(red == 1 && green == 0)
let camera = SKCameraNode()
world.camera = camera
precondition(world.camera === camera)

// Sprites: size, color, anchor and textures made from pixel data.
let pixels = Data([255, 0, 0, 255,  0, 255, 0, 255,  0, 0, 255, 255,  255, 255, 255, 255])
let texture = SKTexture(data: pixels, size: CGSize(width: 2, height: 2), flipped: true)
precondition(texture.size() == CGSize(width: 2, height: 2))
let half = SKTexture(rect: CGRect(x: 0, y: 0.5, width: 1, height: 0.5), in: texture)
precondition(half.size() == CGSize(width: 2, height: 1) && half.textureRect() == CGRect(x: 0, y: 0.5, width: 1, height: 0.5))
let sprite = SKSpriteNode(texture: texture)
precondition(sprite.size == CGSize(width: 2, height: 2) && sprite.anchorPoint == CGPoint(x: 0.5, y: 0.5) && sprite.texture === texture)
sprite.scale(to: CGSize(width: 10, height: 6))
precondition(sprite.frame == CGRect(x: -5, y: -3, width: 10, height: 6))
sprite.position = CGPoint(x: 100, y: 50)
precondition(sprite.frame.origin == CGPoint(x: 95, y: 47))
let solid = SKSpriteNode(color: .blue, size: CGSize(width: 4, height: 4))
precondition(solid.colorBlendFactor == 1 && solid.texture == nil)
solid.blendMode = .add
precondition(solid.blendMode == .add)
precondition(texture.cgImage().width == 2)

// Presenting a scene draws it, runs its actions and calls its callbacks.
final class Probe: SKScene {
    var updates = 0, moved = false
    override func update(_ currentTime: TimeInterval) { updates += 1 }
    override func didMove(to view: SKView) { moved = true }
}
let probe = Probe(size: CGSize(width: 40, height: 40))
probe.backgroundColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1)
let square = SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 10, height: 10))
square.position = CGPoint(x: 10, y: 10)
probe.addChild(square)
square.run(SKAction.move(to: CGPoint(x: 30, y: 30), duration: 1))
let skView = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
skView.presentScene(probe)
precondition(probe.view === skView && probe.moved && skView.scene === probe)
let renderSel = NSSelectorFromString("sk_renderFrameAtTime:")
typealias Render = @convention(c) (AnyObject, Selector, Double) -> Void
let render = unsafeBitCast(skView.method(for: renderSel), to: Render.self)
render(skView, renderSel, 0)
render(skView, renderSel, 1.0)
precondition(probe.updates >= 1)
precondition(abs(square.position.x - 30) < 0.5 && abs(square.position.y - 30) < 0.5, "moved to \(square.position)")
precondition(!square.hasActions())
let bits = skView.texture(from: square)
precondition(bits?.size() == CGSize(width: 10, height: 10))
