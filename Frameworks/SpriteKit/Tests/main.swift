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

// MARK: - Visual nodes, shaders and particles

// Reads one pixel of a texture, counting rows from the top, as premultiplied 0...255 values.
func texel(_ texture: SKTexture, _ x: Int, _ y: Int) -> [Int] {
    let image = texture.cgImage()
    let bytes = CFDataGetBytePtr(image.dataProvider!.data)!
    let index = y * image.bytesPerRow + x * 4
    return (0..<4).map { Int(bytes[index + $0]) }
}
// Draws a node on its own and returns the pixels, as the view does for `texture(from:)`.
func snapshot(_ node: SKNode, crop: CGRect? = nil) -> SKTexture {
    let view = SKView(frame: NSRect(x: 0, y: 0, width: 10, height: 10))
    return crop.map { view.texture(from: node, crop: $0)! } ?? view.texture(from: node)!
}
func close(_ a: CGFloat, _ b: CGFloat, _ tolerance: CGFloat = 0.01) -> Bool { abs(a - b) <= tolerance }

// SKKeyframeSequence: values recorded from the system's sequence of 0, 10 and 20 at 0, 0.5 and 1.
let ramp = SKKeyframeSequence(keyframeValues: [0.0, 10.0, 20.0], times: [0, 0.5, 1])
precondition(ramp.count() == 3 && ramp.interpolationMode == .linear && ramp.repeatMode == .clamp)
precondition((ramp.sample(atTime: 0.25) as? NSNumber)?.doubleValue == 5)
precondition((ramp.sample(atTime: 0.75) as? NSNumber)?.doubleValue == 15)
precondition((ramp.sample(atTime: 2) as? NSNumber)?.doubleValue == 20 && (ramp.sample(atTime: -1) as? NSNumber)?.doubleValue == 0)
ramp.interpolationMode = .spline
precondition(close(CGFloat((ramp.sample(atTime: 0.25) as! NSNumber).doubleValue), 3.75) && close(CGFloat((ramp.sample(atTime: 0.75) as! NSNumber).doubleValue), 16.25))
ramp.interpolationMode = .step
precondition((ramp.sample(atTime: 0.25) as? NSNumber)?.doubleValue == 0 && (ramp.sample(atTime: 0.75) as? NSNumber)?.doubleValue == 10)
ramp.interpolationMode = .linear
ramp.repeatMode = .loop
precondition((ramp.sample(atTime: 1.25) as? NSNumber)?.doubleValue == 5 && (ramp.sample(atTime: -0.25) as? NSNumber)?.doubleValue == 15)
let rampCopy = ramp.copy() as! SKKeyframeSequence
precondition(rampCopy !== ramp && rampCopy.count() == 3 && rampCopy.repeatMode == .loop)
let colorRamp = SKKeyframeSequence(keyframeValues: [SKColor.red, SKColor.blue], times: [0, 1])
var cr: CGFloat = 0, cg: CGFloat = 0, cb: CGFloat = 0, ca: CGFloat = 0
(colorRamp.sample(atTime: 0.5) as! SKColor).usingColorSpace(.deviceRGB)!.getRed(&cr, green: &cg, blue: &cb, alpha: &ca)
precondition(close(cr, 0.5) && close(cb, 0.5) && close(cg, 0) && ca == 1)
let growing = SKKeyframeSequence(capacity: 4)
precondition(growing.count() == 0 && growing.sample(atTime: 0) == nil)
growing.addKeyframeValue(1.0, time: 0); growing.addKeyframeValue(2.0, time: 1); growing.addKeyframeValue(5.0, time: 0.5)
precondition(growing.count() == 3 && growing.getKeyframeTime(for: 2) == 0.5 && (growing.getKeyframeValue(for: 2) as? NSNumber)?.doubleValue == 5)
// Keyframes are not sorted: the first segment holding the time is used.
precondition((growing.sample(atTime: 0.5) as? NSNumber)?.doubleValue == 1.5)
growing.removeLastKeyframe(); growing.removeKeyframe(at: 0)
precondition(growing.count() == 1 && (growing.getKeyframeValue(for: 0) as? NSNumber)?.doubleValue == 2)
growing.setKeyframeValue(7.0, for: 0)
precondition((growing.getKeyframeValue(for: 0) as? NSNumber)?.doubleValue == 7)

// SKUniform: the type is fixed by the first value, and every value shares its storage (as the system's does).
let plain = SKUniform(name: "plain")
precondition(plain.name == "plain" && plain.uniformType == .none && plain.floatValue == 0)
plain.floatValue = 2
precondition(plain.uniformType == .float)
let triple = SKUniform(name: "triple", vectorFloat3: vector_float3(1, 2, 3))
precondition(triple.uniformType == .floatVector3 && triple.vectorFloat2Value == vector_float2(1, 2) && triple.floatValue == 1)
precondition(triple.vectorFloat4Value == vector_float4(1, 2, 3, 0))
triple.floatValue = 9
precondition(triple.uniformType == .floatVector3 && triple.vectorFloat3Value == vector_float3(9, 2, 3))
let twoByTwo = SKUniform(name: "m", matrixFloat2x2: matrix_float2x2(columns: (vector_float2(1, 2), vector_float2(3, 4))))
precondition(twoByTwo.uniformType == .floatMatrix2 && twoByTwo.floatValue == 1 && twoByTwo.vectorFloat4Value == vector_float4(1, 2, 3, 4))
let sampled = SKUniform(name: "t", texture: texture)
precondition(sampled.uniformType == .texture && sampled.textureValue === texture)
let tripleCopy = triple.copy() as! SKUniform
precondition(tripleCopy !== triple && tripleCopy.name == "triple" && tripleCopy.vectorFloat3Value == vector_float3(9, 2, 3))

// SKShader keeps its source and uniforms, replacing a uniform added twice under one name.
let glow = SKShader(source: "void main() { gl_FragColor = vec4(1.0); }", uniforms: [triple])
precondition(glow.source == "void main() { gl_FragColor = vec4(1.0); }" && glow.uniforms.count == 1 && glow.uniformNamed("triple") === triple)
glow.addUniform(SKUniform(name: "g", float: 1))
glow.addUniform(SKUniform(name: "g", float: 2))
precondition(glow.uniforms.map { $0.name } == ["triple", "g"] && glow.uniformNamed("g")?.floatValue == 2)
glow.removeUniformNamed("triple")
precondition(glow.uniforms.map { $0.name } == ["g"] && glow.uniformNamed("triple") == nil)
precondition(SKShader().source == "" && SKShader(fileNamed: "no-such-shader").source == nil)
glow.attributes = [SKAttribute(name: "a_size", type: .vectorFloat2)]
precondition(glow.attributes.count == 1 && glow.attributes[0].name == "a_size" && glow.attributes[0].type == .vectorFloat2)
let shaded = SKSpriteNode(color: .red, size: CGSize(width: 4, height: 4))
shaded.shader = glow
precondition(shaded.shader === glow)

// SKAttributeValue and the values a node keeps for its shaders' attributes.
let attribute = SKAttributeValue(vectorFloat3: vector_float3(1, 2, 3))
precondition(attribute.vectorFloat3Value == vector_float3(1, 2, 3) && attribute.floatValue == 1 && attribute.vectorFloat2Value == vector_float2(1, 2))
attribute.floatValue = 9
precondition(attribute.vectorFloat3Value == vector_float3(9, 2, 3))
precondition(SKAttributeValue(float: 2).floatValue == 2 && SKAttributeValue().floatValue == 0)
let holder = SKNode()
precondition(holder.value(forAttributeNamed: "a") == nil)
holder.setValue(attribute, forAttribute: "a")
precondition(holder.value(forAttributeNamed: "a") === attribute && holder.attributeValues.keys.contains("a"))
shaded.setValue(SKAttributeValue(float: 3), forAttribute: "a_size")
precondition(shaded.value(forAttributeNamed: "a_size")?.floatValue == 3 && shaded.attributeValues.count == 1)

// SKLabelNode: defaults and sizes recorded from the system's label.
let hello = SKLabelNode(text: "Hello")
precondition(hello.text == "Hello" && hello.attributedText == nil)
precondition(hello.fontName == "HelveticaNeue-UltraLight" && hello.fontSize == 32 && hello.numberOfLines == 1)
precondition(hello.horizontalAlignmentMode == .center && hello.verticalAlignmentMode == .baseline && hello.preferredMaxLayoutWidth == 0)
// The system's frame for this label is 62 by 26; ours is built from our own glyph sheet, so it is near.
precondition(abs(hello.frame.width - 62) <= 6 && abs(hello.frame.height - 26) <= 6, "label frame \(hello.frame)")
precondition(abs(hello.frame.midX) <= 1.5, "centered on its origin \(hello.frame)")
hello.fontName = "Helvetica"
hello.fontSize = 20
let small = hello.frame
precondition(abs(small.width - 46) <= 4 && abs(small.height - 18) <= 4, "Helvetica 20 frame \(small)")
hello.fontSize = 40
precondition(hello.frame.width > small.width * 1.8 && hello.frame.width < small.width * 2.2, "size scales the frame")
hello.fontSize = 20
hello.horizontalAlignmentMode = .left
precondition(abs(hello.frame.minX) <= 1.5, "left aligned \(hello.frame)")
hello.horizontalAlignmentMode = .right
precondition(abs(hello.frame.maxX) <= 1.5, "right aligned \(hello.frame)")
hello.horizontalAlignmentMode = .center
hello.verticalAlignmentMode = .top
precondition(abs(hello.frame.maxY) <= 1.5, "top aligned \(hello.frame)")
hello.verticalAlignmentMode = .center
precondition(abs(hello.frame.midY) <= 1.5, "centered vertically \(hello.frame)")
hello.verticalAlignmentMode = .baseline
hello.text = "Hello World"
precondition(hello.frame.width > small.width * 1.8, "longer text is wider")
hello.text = nil
precondition(hello.frame.width == 0 && hello.frame.height == 0)
let lines = SKLabelNode(text: "Hi\nThere")
lines.fontName = "Helvetica"; lines.fontSize = 20; lines.numberOfLines = 0
let oneLine = SKLabelNode(text: "Hi There"); oneLine.fontName = "Helvetica"; oneLine.fontSize = 20
precondition(lines.frame.height > oneLine.frame.height * 1.8, "two lines are about twice as tall: \(lines.frame) \(oneLine.frame)")
let wrapped = SKLabelNode(text: "one two three four five six"); wrapped.fontName = "Helvetica"; wrapped.fontSize = 20; wrapped.numberOfLines = 0
let unwrapped = wrapped.frame
wrapped.preferredMaxLayoutWidth = 100
precondition(wrapped.frame.width <= 104 && wrapped.frame.height > unwrapped.height * 1.8, "wraps at the preferred width \(wrapped.frame)")
let styled = SKLabelNode(attributedText: NSAttributedString(string: "Abc", attributes: [.font: NSFont(name: "Helvetica", size: 30)!, .foregroundColor: NSColor.red]))
precondition(styled.text == nil && styled.attributedText?.string == "Abc" && styled.fontSize == 32)
precondition(abs(styled.frame.width - 53) <= 6, "attributed text takes the font of its run \(styled.frame)")
let tinted = SKLabelNode(fontNamed: "Helvetica")
precondition(tinted.fontName == "Helvetica" && tinted.text == nil)
tinted.text = "MMMM"; tinted.fontSize = 40; tinted.fontColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1)
let tintedPixels = snapshot(tinted)
precondition(tintedPixels.size().width > 20)
var redPixels = 0, otherPixels = 0
for y in 0..<Int(tintedPixels.size().height) { for x in 0..<Int(tintedPixels.size().width) {
    let p = texel(tintedPixels, x, y)
    if p[3] > 200 { if p[0] > 200 && p[1] < 30 && p[2] < 30 { redPixels += 1 } else { otherPixels += 1 } }
} }
precondition(redPixels > 50 && otherPixels == 0, "the label draws in its font color: \(redPixels) red, \(otherPixels) other")

// SKShapeNode: frames recorded from the system's shapes (the outline grows by half the line width plus 1.2).
let circle = SKShapeNode(circleOfRadius: 10)
precondition(circle.lineWidth == 1 && circle.lineJoin == .bevel && circle.lineCap == .butt && circle.miterLimit == 0.5 && circle.isAntialiased)
precondition(circle.glowWidth == 0 && circle.fillColor == SKColor.clear && circle.strokeColor == SKColor.white)
precondition(close(circle.frame.width, 23.4, 0.3) && close(circle.frame.minX, -11.7, 0.15), "circle frame \(circle.frame)")
circle.lineWidth = 11
precondition(close(circle.frame.width, 33.4, 0.3), "wider line, wider frame \(circle.frame)")
circle.lineWidth = 0
precondition(close(circle.frame.width, 20, 0.2), "no stroke \(circle.frame)")
circle.lineWidth = 1; circle.glowWidth = 5
precondition(close(circle.frame.width, 33.4, 0.3), "glow widens the frame \(circle.frame)")
let box = SKShapeNode(rectOf: CGSize(width: 100, height: 50))
precondition(close(box.frame.width, 103.4, 0.5) && close(box.frame.height, 53.4, 0.5) && close(box.frame.midX, 0, 0.1), "rect frame \(box.frame)")
let offsetBox = SKShapeNode(rect: CGRect(x: 10, y: 10, width: 20, height: 20))
precondition(close(offsetBox.frame.minX, 8.3, 0.2) && close(offsetBox.frame.width, 23.4, 0.3), "rect in place \(offsetBox.frame)")
var corner = [CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10)]
let polyline = SKShapeNode(points: &corner, count: 3)
// Butt ends do not reach past the ends of the line.
precondition(close(polyline.frame.minX, 0, 0.2) && close(polyline.frame.minY, -1.7, 0.2) && close(polyline.frame.width, 11.7, 0.2) && close(polyline.frame.height, 11.7, 0.2), "polyline frame \(polyline.frame)")
let curve = SKShapeNode(splinePoints: &corner, count: 3)
precondition(curve.path != nil && curve.frame.width > 10 && curve.frame.height > 10)
let rounded = SKShapeNode(rectOf: CGSize(width: 20, height: 20), cornerRadius: 5)
precondition(close(rounded.frame.width, 23.4, 0.3))
let centered = SKShapeNode(path: CGPath(rect: CGRect(x: 100, y: 100, width: 10, height: 10), transform: nil), centered: true)
precondition(close(centered.frame.midX, 0, 0.1) && close(centered.frame.midY, 0, 0.1), "centered path \(centered.frame)")
let ellipse = SKShapeNode(ellipseOf: CGSize(width: 40, height: 20))
precondition(close(ellipse.frame.width, 43.4, 0.4) && close(ellipse.frame.height, 23.4, 0.4))
precondition(SKShapeNode().frame == .zero)
// Setting the path changes the frame.
circle.glowWidth = 0; circle.lineWidth = 1
circle.path = CGPath(ellipseIn: CGRect(x: -20, y: -20, width: 40, height: 40), transform: nil)
precondition(close(circle.frame.width, 43.4, 0.4))
// A filled shape draws its fill; its stroke draws in the stroke color.
let filled = SKShapeNode(rectOf: CGSize(width: 10, height: 10))
filled.fillColor = SKColor(red: 0, green: 1, blue: 0, alpha: 1)
filled.lineWidth = 0
let filledPixels = snapshot(filled)
let center = texel(filledPixels, Int(filledPixels.size().width) / 2, Int(filledPixels.size().height) / 2)
precondition(center[1] > 250 && center[0] < 5 && center[3] > 250, "fill color \(center)")
let outline = SKShapeNode(rectOf: CGSize(width: 20, height: 20))
outline.strokeColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1); outline.lineWidth = 4; outline.isAntialiased = false
let outlinePixels = snapshot(outline, crop: CGRect(x: -12, y: -12, width: 24, height: 24))
let onEdge = texel(outlinePixels, 12, 2), inside = texel(outlinePixels, 12, 12)
precondition(onEdge[2] > 250 && onEdge[3] > 250, "stroke color on the edge \(onEdge)")
precondition(inside[3] == 0, "an unfilled shape is clear inside \(inside)")

// SKEmitterNode: defaults, and particle counts after advancing the simulation.
let sparks = SKEmitterNode()
precondition(sparks.particleBirthRate == 0 && sparks.particleLifetime == 0 && sparks.particleAlpha == 1 && sparks.particleScale == 1)
precondition(sparks.particleColorBlendFactor == 0 && close(sparks.emissionAngle, .pi / 2, 1e-5) && sparks.particleSize == .zero)
typealias Count = @convention(c) (AnyObject, Selector) -> Int
func particleCount(_ emitter: SKEmitterNode) -> Int {
    let selector = NSSelectorFromString("sk_particleCount")
    return unsafeBitCast(emitter.method(for: selector), to: Count.self)(emitter, selector)
}
precondition(particleCount(sparks) == 0)
sparks.advanceSimulationTime(2)
precondition(particleCount(sparks) == 0, "a zero birth rate emits nothing")
sparks.particleBirthRate = 100
sparks.particleLifetime = 1
sparks.advanceSimulationTime(0.5)
precondition((45...55).contains(particleCount(sparks)), "100 a second for half a second: \(particleCount(sparks))")
sparks.advanceSimulationTime(5)
precondition((95...105).contains(particleCount(sparks)), "particles die after their lifetime: \(particleCount(sparks))")
sparks.resetSimulation()
precondition(particleCount(sparks) == 0)
sparks.numParticlesToEmit = 10
sparks.advanceSimulationTime(0.5)
precondition(particleCount(sparks) == 10 && sparks.numParticlesToEmit == 10)
sparks.advanceSimulationTime(3)
precondition(particleCount(sparks) == 0, "a finite emitter stops after its count")
sparks.particleTexture = texture
sparks.particleSize = CGSize(width: 6, height: 6)
sparks.particleScaleSequence = SKKeyframeSequence(keyframeValues: [1.0, 0.5], times: [0, 1])
sparks.particleColorSequence = SKKeyframeSequence(keyframeValues: [SKColor.red, SKColor.blue], times: [0, 1])
precondition(sparks.particleTexture === texture && sparks.particleSize == CGSize(width: 6, height: 6) && sparks.particleScaleSequence != nil)
sparks.fieldBitMask = 4; sparks.particleBlendMode = .add; sparks.particleZPosition = 2; sparks.particlePositionRange = CGVector(dx: 4, dy: 2)
precondition(sparks.fieldBitMask == 4 && sparks.particleBlendMode == .add && sparks.particleZPosition == 2 && sparks.particlePositionRange == CGVector(dx: 4, dy: 2))
let aim = SKNode()
sparks.targetNode = aim
precondition(sparks.targetNode === aim)
// Particles are drawn: a steady emitter of solid red squares fills the middle of its snapshot.
let burst = SKEmitterNode()
burst.particleBirthRate = 1000; burst.particleLifetime = 10; burst.particleSize = CGSize(width: 6, height: 6)
burst.particleColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1); burst.particleColorBlendFactor = 1
burst.particleAlpha = 1
burst.advanceSimulationTime(0.2)
precondition(particleCount(burst) > 100)
let burstPixels = snapshot(burst, crop: CGRect(x: -3, y: -3, width: 6, height: 6))
let burstCenter = texel(burstPixels, 3, 3)
precondition(burstCenter[0] > 250 && burstCenter[1] < 5 && burstCenter[3] > 250, "particles draw in the particle color \(burstCenter)")

// A particle action runs on every particle: one that fades them out leaves nothing to draw.
let fading = SKEmitterNode()
fading.particleBirthRate = 1000; fading.particleLifetime = 10; fading.particleSize = CGSize(width: 6, height: 6)
fading.particleColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1); fading.particleColorBlendFactor = 1
fading.particleAction = SKAction.fadeAlpha(to: 0, duration: 0.05)
fading.numParticlesToEmit = 200
fading.particleRenderOrder = .oldestFirst
fading.particleZPositionRange = 4; fading.particleZPositionSpeed = 1
fading.advanceSimulationTime(0.5)
precondition(particleCount(fading) > 100)
let fadedTexel = texel(snapshot(fading, crop: CGRect(x: -3, y: -3, width: 6, height: 6)), 3, 3)
precondition(fadedTexel[3] < 5, "a fade-out particle action hides the particles \(fadedTexel) \(particleCount(fading))")

// SKCropNode: only the part of the content under the mask's opaque pixels shows.
let cropHost = SKNode()
let cropper = SKCropNode()
precondition(cropper.maskNode == nil && cropper.frame == .zero)
let cropMask = SKSpriteNode(color: .white, size: CGSize(width: 10, height: 10))
cropper.maskNode = cropMask
precondition(cropper.maskNode === cropMask)
cropper.addChild(SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 30, height: 30)))
cropHost.addChild(cropper)
let cropped = snapshot(cropHost, crop: CGRect(x: -15, y: -15, width: 30, height: 30))
let croppedMiddle = texel(cropped, 15, 15), croppedOutside = texel(cropped, 3, 15)
precondition(croppedMiddle[0] > 250 && croppedMiddle[3] > 250, "inside the mask \(croppedMiddle)")
precondition(croppedOutside[3] == 0, "outside the mask \(croppedOutside)")
cropper.maskNode = nil
let uncropped = snapshot(cropHost, crop: CGRect(x: -15, y: -15, width: 30, height: 30))
precondition(texel(uncropped, 3, 15)[3] > 250, "without a mask everything shows")

// SKEffectNode: defaults from the system's, and filters drawn by the CPU renderer.
let effect = SKEffectNode()
precondition(effect.shouldEnableEffects && !effect.shouldRasterize && effect.shouldCenterFilter && effect.blendMode == .alpha && effect.filter == nil)
let effectSquare = SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 10, height: 10))
effect.addChild(effectSquare)
let effectHost = SKNode()
effectHost.addChild(effect)
let effectCrop = CGRect(x: -15, y: -15, width: 30, height: 30)
effect.filter = CIFilter(name: "CIColorInvert")
precondition(effect.filter?.name == "CIColorInvert")
let inverted = texel(snapshot(effectHost, crop: effectCrop), 15, 15)
precondition(inverted[0] < 5 && inverted[1] > 250 && inverted[2] > 250 && inverted[3] > 250, "inverted red is cyan \(inverted)")
effect.shouldEnableEffects = false
let notInverted = texel(snapshot(effectHost, crop: effectCrop), 15, 15)
precondition(notInverted[0] > 250 && notInverted[1] < 5, "effects off draws the children as they are \(notInverted)")
effect.shouldEnableEffects = true
let blur = CIFilter(name: "CIGaussianBlur")!
blur.setValue(6, forKey: "inputRadius")
effect.filter = blur
let blurred = snapshot(effectHost, crop: effectCrop)
let blurredEdge = texel(blurred, 15 + 5 + 2, 15), blurredMiddle = texel(blurred, 15, 15)
precondition(blurredEdge[3] > 5 && blurredEdge[3] < 200, "blur spreads past the edge \(blurredEdge)")
precondition(blurredMiddle[3] > 150 && blurredMiddle[3] < 255, "blur softens the middle \(blurredMiddle)")
effect.filter = nil
precondition(texel(snapshot(effectHost, crop: effectCrop), 15 + 5 + 2, 15)[3] == 0)

// SKLightNode: defaults from the system's, and lit sprites drawn brighter near a light.
let lamp = SKLightNode()
precondition(lamp.isEnabled && lamp.falloff == 1 && lamp.categoryBitMask == 1)
precondition(lamp.lightColor == SKColor.white && lamp.shadowColor == SKColor(red: 0, green: 0, blue: 0, alpha: 0.5))
lamp.ambientColor = SKColor(red: 0, green: 0, blue: 0, alpha: 1)
lamp.falloff = 0.5; lamp.categoryBitMask = 2
precondition(lamp.falloff == 0.5 && lamp.categoryBitMask == 2)
lamp.categoryBitMask = 1; lamp.falloff = 1
let litHost = SKNode()
// Lighting needs a texture to light.
let wall = SKSpriteNode(texture: SKTexture(data: Data(repeating: 255, count: 64), size: CGSize(width: 4, height: 4)), size: CGSize(width: 40, height: 40))
wall.lightingBitMask = 1
litHost.addChild(wall)
lamp.position = CGPoint(x: -15, y: 0)
litHost.addChild(lamp)
let litPixels = snapshot(litHost)
let nearLight = texel(litPixels, 5, 20), farFromLight = texel(litPixels, 36, 20)
precondition(nearLight[0] > farFromLight[0] + 40, "lit nearer the lamp: \(nearLight) against \(farFromLight)")
lamp.isEnabled = false
let unlit = snapshot(litHost)
precondition(texel(unlit, 36, 20)[0] > 250, "a sprite no light reaches is drawn unlit")

// SKTransformNode: rotations about x, y and z; the matrix is the one the system makes for these angles.
let turned = SKTransformNode()
turned.xRotation = 0.5; turned.yRotation = 0.25; turned.zRotation = 0.3
let turnedMatrix = turned.rotationMatrix()
precondition(close(CGFloat(turnedMatrix.columns.0.x), 0.92563736, 1e-4) && close(CGFloat(turnedMatrix.columns.0.y), 0.28633323, 1e-4) && close(CGFloat(turnedMatrix.columns.0.z), -0.24740396, 1e-4))
precondition(close(CGFloat(turnedMatrix.columns.1.z), 0.4645214, 1e-4) && close(CGFloat(turnedMatrix.columns.2.z), 0.8503006, 1e-4))
let turnedAngles = turned.eulerAngles()
precondition(close(CGFloat(turnedAngles.x), 0.5, 1e-4) && close(CGFloat(turnedAngles.y), 0.25, 1e-4) && close(CGFloat(turnedAngles.z), 0.3, 1e-4))
precondition(close(CGFloat(turned.quaternion().vector.w), 0.9551672, 1e-4) && close(CGFloat(turned.quaternion().vector.x), 0.22466527, 1e-4))
turned.setEulerAngles(vector_float3(0.1, 0.2, 0.3))
precondition(close(turned.xRotation, 0.1, 1e-5) && close(turned.yRotation, 0.2, 1e-5) && close(turned.zRotation, 0.3, 1e-5))
// A matrix or quaternion replaces the rotation without changing the angle properties, as the system's does.
turned.setRotationMatrix(matrix_float3x3(columns: (vector_float3(0, 1, 0), vector_float3(-1, 0, 0), vector_float3(0, 0, 1))))
precondition(close(CGFloat(turned.eulerAngles().z), .pi / 2, 1e-5) && close(turned.xRotation, 0.1, 1e-5))
turned.setQuaternion(simd_quatf(angle: 1, axis: SIMD3<Float>(0, 1, 0)))
precondition(close(CGFloat(turned.eulerAngles().y), 1, 1e-4) && close(turned.yRotation, 0.2, 1e-5))
// Turned about y, a node looks narrower from the front: a 10 wide child turned 60 degrees is 5 wide.
let swivel = SKTransformNode()
swivel.addChild(SKSpriteNode(color: .red, size: CGSize(width: 10, height: 10)))
swivel.yRotation = .pi / 3
let swivelFrame = swivel.calculateAccumulatedFrame()
precondition(close(swivelFrame.width, 5, 1e-3) && close(swivelFrame.height, 10, 1e-3), "narrowed \(swivelFrame)")
swivel.yRotation = 0; swivel.xRotation = .pi / 3
precondition(close(swivel.calculateAccumulatedFrame().height, 5, 1e-3))
swivel.xRotation = 0
swivel.xScale = 2
precondition(swivel.xScale == 2 && close(swivel.calculateAccumulatedFrame().width, 20, 1e-3))

// A child added without another reference keeps its wrapper alive.
do {
    let holder = SKNode()
    holder.addChild(SKSpriteNode(color: .red, size: CGSize(width: 1, height: 1)))
    precondition(holder.children.count == 1 && holder.children[0] is SKSpriteNode)
}
// MARK: - Physics, fields, constraints

@MainActor final class PhysicsHarness {
    let scene: SKScene
    let view: SKView
    private let selector = NSSelectorFromString("sk_renderFrameAtTime:")
    private let render: @convention(c) (AnyObject, Selector, Double) -> Void
    private var time = 0.0

    init(size: CGSize = CGSize(width: 400, height: 400), gravity: CGVector? = nil) {
        scene = SKScene(size: size)
        view = SKView(frame: NSRect(origin: .zero, size: size))
        render = unsafeBitCast(view.method(for: selector), to: (@convention(c) (AnyObject, Selector, Double) -> Void).self)
        if let gravity { scene.physicsWorld.gravity = gravity }
        view.presentScene(scene)
        render(view, selector, 0)
    }

    /// Steps the scene for `seconds` in sixtieths of a second.
    func step(_ seconds: Double) {
        for _ in 0 ..< Int((seconds * 60).rounded()) {
            time += 1.0 / 60
            render(view, selector, time)
        }
    }
}

final class ContactLog: NSObject, SKPhysicsContactDelegate {
    var began: [SKPhysicsContact] = []
    var ended = 0
    func didBegin(_ contact: SKPhysicsContact) { began.append(contact) }
    func didEnd(_ contact: SKPhysicsContact) { ended += 1 }
}

@MainActor func ballNode(radius: CGFloat = 10, at point: CGPoint) -> SKNode {
    let node = SKNode()
    node.position = point
    node.physicsBody = SKPhysicsBody(circleOfRadius: radius)
    return node
}

@MainActor func physicsTests() {
    // Bodies start as SpriteKit's do, in its units.
    let circle = SKPhysicsBody(circleOfRadius: 10)
    precondition(abs(circle.mass - 0.013962636) < 1e-6 && abs(circle.area - circle.mass) < 1e-9 && circle.density == 1)
    let box = SKPhysicsBody(rectangleOf: CGSize(width: 100, height: 100))
    precondition(abs(box.area - 0.4444444) < 1e-5 && abs(box.mass - 0.4444444) < 1e-5)
    precondition(abs(circle.friction - 0.2) < 1e-6 && abs(circle.restitution - 0.2) < 1e-6)
    precondition(abs(circle.linearDamping - 0.1) < 1e-6 && abs(circle.angularDamping - 0.1) < 1e-6)
    precondition(circle.isDynamic && circle.affectedByGravity && circle.allowsRotation && !circle.pinned && !circle.usesPreciseCollisionDetection)
    precondition(circle.categoryBitMask == .max && circle.collisionBitMask == .max && circle.fieldBitMask == .max && circle.contactTestBitMask == 0)
    box.mass = 2
    precondition(abs(box.mass - 2) < 1e-5 && abs(box.density - 2 / box.area) < 1e-2)
    box.density = 3
    precondition(abs(box.mass - 3 * box.area) < 1e-6)
    let edge = SKPhysicsBody(edgeFrom: .zero, to: CGPoint(x: 10, y: 0))
    precondition(edge.mass == 0 && edge.area == 0 && edge.isDynamic)
    let triangle = CGMutablePath()
    triangle.move(to: .zero); triangle.addLine(to: CGPoint(x: 10, y: 0)); triangle.addLine(to: CGPoint(x: 0, y: 10)); triangle.closeSubpath()
    precondition(abs(SKPhysicsBody(polygonFrom: triangle).area - 50 / 22500) < 1e-6)
    let compound = SKPhysicsBody(bodies: [SKPhysicsBody(circleOfRadius: 10), SKPhysicsBody(rectangleOf: CGSize(width: 10, height: 10))])
    precondition(abs(compound.mass - (0.013962636 + 100.0 / 22500)) < 1e-5)
    let clone = circle.copy() as! SKPhysicsBody
    precondition(clone !== circle && abs(clone.mass - circle.mass) < 1e-9)

    // A node and its body are linked both ways.
    let linked = SKNode()
    let linkedBody = SKPhysicsBody(circleOfRadius: 5)
    linked.physicsBody = linkedBody
    precondition(linked.physicsBody === linkedBody && linkedBody.node === linked)
    linked.physicsBody = nil
    precondition(linked.physicsBody == nil && linkedBody.node == nil)

    // Impulses change velocity by impulse over mass, and angular impulses by the SDK's units.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = ballNode(at: CGPoint(x: 200, y: 200))
        node.physicsBody!.linearDamping = 0
        node.physicsBody!.angularDamping = 0
        h.scene.addChild(node)
        node.physicsBody!.applyImpulse(CGVector(dx: 1, dy: 0))
        precondition(abs(node.physicsBody!.velocity.dx - 71.6197) < 0.05, "impulse gave \(node.physicsBody!.velocity)")
        node.physicsBody!.velocity = .zero
        node.physicsBody!.applyAngularImpulse(1)
        precondition(abs(node.physicsBody!.angularVelocity - 32228.87) < 5, "angular impulse gave \(node.physicsBody!.angularVelocity)")
    }

    // A body falls under the world's gravity, and the node follows it.
    do {
        let h = PhysicsHarness()
        precondition(abs(h.scene.physicsWorld.gravity.dy + 9.8) < 1e-5 && h.scene.physicsWorld.speed == 1)
        let node = ballNode(at: CGPoint(x: 200, y: 300))
        h.scene.addChild(node)
        h.step(0.5)
        precondition(node.position.y < 200 && node.physicsBody!.velocity.dy < -500, "fell to \(node.position) at \(node.physicsBody!.velocity)")
        precondition(abs(node.position.x - 200) < 1e-3)
        // Without gravity, or with the body unaffected, nothing falls.
        let still = PhysicsHarness(gravity: .zero)
        let hovering = ballNode(at: CGPoint(x: 200, y: 300))
        still.scene.addChild(hovering)
        still.step(0.5)
        precondition(abs(hovering.position.y - 300) < 1e-3)
        let free = PhysicsHarness()
        let unaffected = ballNode(at: CGPoint(x: 200, y: 300))
        unaffected.physicsBody!.affectedByGravity = false
        free.scene.addChild(unaffected)
        free.step(0.5)
        precondition(abs(unaffected.position.y - 300) < 1e-3)
        // A static body stays put.
        let wall = ballNode(at: CGPoint(x: 100, y: 300))
        wall.physicsBody!.isDynamic = false
        free.scene.addChild(wall)
        free.step(0.5)
        precondition(abs(wall.position.y - 300) < 1e-3)
    }

    // A ball dropped in an edge loop lands on the floor and reports the contact.
    do {
        let h = PhysicsHarness()
        let log = ContactLog()
        h.scene.physicsWorld.contactDelegate = log
        precondition(h.scene.physicsWorld.contactDelegate === log)
        let floorBody = SKPhysicsBody(edgeLoopFrom: h.scene.frame)
        floorBody.categoryBitMask = 2
        h.scene.physicsBody = floorBody
        let node = ballNode(at: CGPoint(x: 200, y: 100))
        node.physicsBody!.categoryBitMask = 1
        node.physicsBody!.contactTestBitMask = 2
        h.scene.addChild(node)
        h.step(2)
        precondition(node.position.y > 5 && node.position.y < 30, "rests at \(node.position)")
        precondition(log.began.count >= 1, "no contact began")
        let contact = log.began[0]
        precondition((contact.bodyA === node.physicsBody && contact.bodyB === h.scene.physicsBody) || (contact.bodyB === node.physicsBody && contact.bodyA === h.scene.physicsBody))
        precondition(contact.contactPoint.y < 30 && abs(contact.contactNormal.dy) > 0.9, "contact at \(contact.contactPoint) normal \(contact.contactNormal)")
        precondition(contact.collisionImpulse > 0)
        precondition(node.physicsBody!.allContactedBodies().contains { $0 === floorBody })
        // A body that passes through still reports a contact when it tests for it.
        let ghost = PhysicsHarness()
        let ghostLog = ContactLog()
        ghost.scene.physicsWorld.contactDelegate = ghostLog
        let sensor = ballNode(at: CGPoint(x: 200, y: 100))
        sensor.physicsBody!.isDynamic = false
        sensor.physicsBody!.categoryBitMask = 4
        let passer = ballNode(at: CGPoint(x: 200, y: 160))
        passer.physicsBody!.categoryBitMask = 8
        passer.physicsBody!.collisionBitMask = 0
        passer.physicsBody!.contactTestBitMask = 4
        ghost.scene.addChild(sensor)
        ghost.scene.addChild(passer)
        ghost.step(1)
        precondition(ghostLog.began.count >= 1 && ghostLog.ended >= 1, "ghost contacts \(ghostLog.began.count) \(ghostLog.ended)")
        precondition(passer.position.y < 80, "passed through to \(passer.position)")
    }

    // Forces and impulses from actions reach the body.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = ballNode(at: CGPoint(x: 200, y: 200))
        let body = node.physicsBody!
        body.linearDamping = 0
        h.scene.addChild(node)
        // A force of mass times 100 for a second adds 100 points a second.
        node.run(SKAction.applyForce(CGVector(dx: 100 * body.mass, dy: 0), duration: 1))
        h.step(1.5)
        precondition(abs(body.velocity.dx - 100) < 2, "force action gave \(body.velocity)")
        node.run(SKAction.applyImpulse(CGVector(dx: -100 * body.mass, dy: 0), duration: 0.5))
        h.step(1)
        precondition(abs(body.velocity.dx) < 2, "impulse action gave \(body.velocity)")
    }

    // Joints hold bodies together.
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let bob = ballNode(at: CGPoint(x: 260, y: 300))
        h.scene.addChild(anchor)
        h.scene.addChild(bob)
        let pin = SKPhysicsJointPin.joint(withBodyA: anchor.physicsBody!, bodyB: bob.physicsBody!, anchor: anchor.position)
        precondition(pin.bodyA === anchor.physicsBody && pin.bodyB === bob.physicsBody)
        h.scene.physicsWorld.add(pin)
        precondition(bob.physicsBody!.joints.count == 1 && bob.physicsBody!.joints[0] === pin)
        h.step(1)
        let reach = hypot(bob.position.x - 200, bob.position.y - 300)
        precondition(abs(reach - 60) < 2 && bob.position.y < 290, "pin swung to \(bob.position)")
        h.scene.physicsWorld.remove(pin)
        precondition(bob.physicsBody!.joints.isEmpty)
        let fall = bob.position.y
        h.step(0.5)
        precondition(bob.position.y < fall - 50, "freed bob stayed at \(bob.position)")
    }
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let weight = ballNode(at: CGPoint(x: 200, y: 250))
        h.scene.addChild(anchor)
        h.scene.addChild(weight)
        let rope = SKPhysicsJointLimit.joint(withBodyA: anchor.physicsBody!, bodyB: weight.physicsBody!, anchorA: anchor.position, anchorB: weight.position)
        precondition(abs(rope.maxLength - 50) < 1e-3)
        rope.maxLength = 80
        h.scene.physicsWorld.add(rope)
        h.step(2)
        let length = hypot(weight.position.x - 200, weight.position.y - 300)
        precondition(length > 70 && length < 85, "rope length \(length)")
    }
    do {
        let h = PhysicsHarness()
        let anchor = ballNode(at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        let weight = ballNode(at: CGPoint(x: 200, y: 250))
        h.scene.addChild(anchor)
        h.scene.addChild(weight)
        let spring = SKPhysicsJointSpring.joint(withBodyA: anchor.physicsBody!, bodyB: weight.physicsBody!, anchorA: anchor.position, anchorB: weight.position)
        precondition(spring.frequency == 0 && spring.damping == 0)
        spring.frequency = 2
        spring.damping = 0.5
        precondition(spring.frequency == 2 && spring.damping == 0.5)
        h.scene.physicsWorld.add(spring)
        h.step(3)
        precondition(abs(weight.position.x - 200) < 5 && weight.position.y < 250, "spring settled at \(weight.position)")
        let fixedHarness = PhysicsHarness()
        let a = ballNode(at: CGPoint(x: 100, y: 300))
        a.physicsBody!.isDynamic = false
        let b = ballNode(at: CGPoint(x: 140, y: 300))
        fixedHarness.scene.addChild(a)
        fixedHarness.scene.addChild(b)
        fixedHarness.scene.physicsWorld.add(SKPhysicsJointFixed.joint(withBodyA: a.physicsBody!, bodyB: b.physicsBody!, anchor: CGPoint(x: 120, y: 300)))
        fixedHarness.step(1)
        precondition(abs(b.position.y - 300) < 2 && abs(b.position.x - 140) < 2, "fixed joint moved to \(b.position)")
        let slideHarness = PhysicsHarness()
        let rail = ballNode(at: CGPoint(x: 100, y: 300))
        rail.physicsBody!.isDynamic = false
        let cart = ballNode(at: CGPoint(x: 140, y: 300))
        slideHarness.scene.addChild(rail)
        slideHarness.scene.addChild(cart)
        let slide = SKPhysicsJointSliding.joint(withBodyA: rail.physicsBody!, bodyB: cart.physicsBody!, anchor: CGPoint(x: 120, y: 300), axis: CGVector(dx: 1, dy: 0))
        slide.shouldEnableLimits = true
        slide.lowerDistanceLimit = 0
        slide.upperDistanceLimit = 30
        slideHarness.scene.physicsWorld.add(slide)
        cart.physicsBody!.affectedByGravity = false
        cart.physicsBody!.applyImpulse(CGVector(dx: 2, dy: 0))
        slideHarness.step(1)
        precondition(abs(cart.position.y - 300) < 2 && cart.position.x > 150 && cart.position.x < 175, "slider at \(cart.position)")
    }

    // Fields push bodies, only inside their regions and categories.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let near = ballNode(at: CGPoint(x: 100, y: 200))
        near.physicsBody!.linearDamping = 0
        let far = ballNode(at: CGPoint(x: 300, y: 200))
        far.physicsBody!.linearDamping = 0
        let field = SKFieldNode.linearGravityField(withVector: vector_float3(0, 5, 0))
        field.position = CGPoint(x: 100, y: 200)
        field.region = SKRegion(radius: 50)
        precondition(field.direction == vector_float3(0, 5, 0) && field.isEnabled && field.strength == 1)
        h.scene.addChild(near)
        h.scene.addChild(far)
        h.scene.addChild(field)
        h.step(0.5)
        precondition(near.physicsBody!.velocity.dy > 100, "field gave \(near.physicsBody!.velocity)")
        precondition(abs(far.physicsBody!.velocity.dy) < 1e-3)
        field.isEnabled = false
        let before = near.physicsBody!.velocity.dy
        h.step(0.5)
        precondition(abs(near.physicsBody!.velocity.dy - before) < 1)
        field.isEnabled = true
        near.physicsBody!.fieldBitMask = 0
        near.physicsBody!.velocity = .zero
        field.categoryBitMask = 1
        h.step(0.25)
        precondition(abs(near.physicsBody!.velocity.dy) < 1e-3, "masked body moved \(near.physicsBody!.velocity)")
        let sample = h.scene.physicsWorld.sampleFields(at: vector_float3(100, 200, 0))
        precondition(sample.y > 4.5 && sample.y < 5.5, "sampled \(sample)")
    }
    do {
        let h = PhysicsHarness(gravity: .zero)
        let ball = ballNode(at: CGPoint(x: 200, y: 200))
        ball.physicsBody!.linearDamping = 0
        h.scene.addChild(ball)
        let drag = SKFieldNode.dragField()
        drag.strength = 10
        h.scene.addChild(drag)
        ball.physicsBody!.velocity = CGVector(dx: 100, dy: 0)
        h.step(0.5)
        precondition(ball.physicsBody!.velocity.dx < 90, "drag left \(ball.physicsBody!.velocity)")
        let noise = SKFieldNode.noiseField(withSmoothness: 0.5, animationSpeed: 2)
        precondition(noise.smoothness == 0.5 && noise.animationSpeed == 2 && SKFieldNode.radialGravityField().falloff == 2)
        noise.smoothness = 0.25
        precondition(noise.smoothness == 0.25)
        let custom = SKFieldNode.customField { _, _, _, _, _ in vector_float3(0, 3, 0) }
        h.scene.addChild(custom)
        drag.isEnabled = false
        ball.physicsBody!.velocity = .zero
        h.step(0.5)
        precondition(ball.physicsBody!.velocity.dy > 100, "custom field gave \(ball.physicsBody!.velocity)")
        let plain = SKFieldNode()
        precondition(!plain.isEnabled && plain.strength == 0 && plain.categoryBitMask == 0)
    }

    // Regions follow SpriteKit's edges: a circle holds its rim, a rectangle does not.
    do {
        let big = SKRegion(radius: 10), small = SKRegion(radius: 5)
        precondition(big.contains(CGPoint(x: 10, y: 0)) && !big.contains(CGPoint(x: 10.001, y: 0)))
        precondition(!big.inverse().contains(.zero) && big.inverse().contains(CGPoint(x: 11, y: 0)))
        precondition(big.byDifference(from: small).contains(CGPoint(x: 7, y: 0)) && !big.byDifference(from: small).contains(CGPoint(x: 3, y: 0)))
        precondition(!small.byDifference(from: big).contains(CGPoint(x: 3, y: 0)))
        precondition(big.byUnion(with: small).contains(CGPoint(x: 9, y: 0)) && small.byIntersection(with: big).contains(CGPoint(x: 4, y: 0)))
        precondition(!big.byIntersection(with: small).contains(CGPoint(x: 7, y: 0)))
        let rectangle = SKRegion(size: CGSize(width: 20, height: 10))
        precondition(rectangle.contains(CGPoint(x: 9.9, y: 4.9)) && !rectangle.contains(CGPoint(x: 10, y: 5)) && !rectangle.contains(CGPoint(x: -10, y: -5)))
        precondition(SKRegion.infinite().contains(CGPoint(x: 1e9, y: 0)) && !SKRegion.infinite().inverse().contains(.zero) && !SKRegion().contains(.zero))
        let square = CGPath(rect: CGRect(x: 0, y: 0, width: 10, height: 10), transform: nil)
        let shaped = SKRegion(path: square)
        precondition(shaped.contains(CGPoint(x: 5, y: 5)) && !shaped.contains(CGPoint(x: -1, y: 5)) && shaped.path === square)
    }

    // Ranges and their factories.
    do {
        precondition(SKRange().lowerLimit == -.greatestFiniteMagnitude && SKRange().upperLimit == .greatestFiniteMagnitude)
        let lower = SKRange(lowerLimit: 3)
        precondition(lower.lowerLimit == 3 && lower.upperLimit == .greatestFiniteMagnitude)
        let upper = SKRange(upperLimit: 3)
        precondition(upper.lowerLimit == -.greatestFiniteMagnitude && upper.upperLimit == 3)
        let varied = SKRange(value: 5, variance: 2)
        precondition(varied.lowerLimit == 3 && varied.upperLimit == 7)
        let constant = SKRange(constantValue: 4)
        precondition(constant.lowerLimit == 4 && constant.upperLimit == 4)
        let both = SKRange(lowerLimit: 1, upperLimit: 2)
        precondition(both.lowerLimit == 1 && both.upperLimit == 2)
        let none = SKRange.withNoLimits()
        precondition(none.lowerLimit == -.greatestFiniteMagnitude && none.upperLimit == .greatestFiniteMagnitude)
    }

    // Constraints clamp a node after each frame, and keep their order and switches.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let node = SKNode()
        node.position = CGPoint(x: 50, y: 50)
        h.scene.addChild(node)
        let clamp = SKConstraint.positionX(SKRange(lowerLimit: 0, upperLimit: 10), y: SKRange(constantValue: 20))
        precondition(clamp.enabled && clamp.referenceNode == nil)
        node.constraints = [clamp]
        precondition(node.constraints?.count == 1 && node.constraints?[0] === clamp)
        h.step(0.1)
        precondition(node.position == CGPoint(x: 10, y: 20), "constrained to \(node.position)")
        clamp.enabled = false
        node.position = CGPoint(x: 50, y: 50)
        h.step(0.1)
        precondition(node.position == CGPoint(x: 50, y: 50))
        node.constraints = nil
        precondition(node.constraints == nil)
        let target = SKNode()
        target.position = CGPoint(x: 100, y: 0)
        h.scene.addChild(target)
        let follower = SKNode()
        follower.position = CGPoint(x: 0, y: 0)
        h.scene.addChild(follower)
        follower.constraints = [SKConstraint.distance(SKRange(upperLimit: 40), to: target)]
        h.step(0.1)
        precondition(abs(follower.position.x - 60) < 1e-3, "followed to \(follower.position)")
        let pointer = SKNode()
        pointer.position = CGPoint(x: 0, y: 0)
        h.scene.addChild(pointer)
        pointer.constraints = [SKConstraint.orient(to: CGPoint(x: 0, y: 10), offset: SKRange(constantValue: 0))]
        h.step(0.1)
        precondition(abs(pointer.zRotation - .pi / 2) < 1e-3, "oriented to \(pointer.zRotation)")
        let turner = SKNode()
        turner.zRotation = 3
        h.scene.addChild(turner)
        turner.constraints = [SKConstraint.zRotation(SKRange(lowerLimit: -1, upperLimit: 1))]
        h.step(0.1)
        precondition(abs(turner.zRotation - 1) < 1e-3)
        let relative = SKNode()
        relative.position = CGPoint(x: 130, y: 0)
        h.scene.addChild(relative)
        let reference = SKConstraint.positionX(SKRange(upperLimit: 10))
        reference.referenceNode = target
        precondition(reference.referenceNode === target)
        relative.constraints = [reference]
        h.step(0.1)
        precondition(abs(relative.position.x - 110) < 1e-3, "reference clamp gave \(relative.position)")
    }

    // Reach constraints keep their limits, and changes reach the node holding them.
    do {
        let limits = SKReachConstraints(lowerAngleLimit: 1, upperAngleLimit: 2)
        precondition(limits.lowerAngleLimit == 1 && limits.upperAngleLimit == 2)
        let joint = SKNode()
        joint.reachConstraints = limits
        precondition(joint.reachConstraints === limits)
        limits.upperAngleLimit = 3
        precondition(joint.reachConstraints?.upperAngleLimit == 3)
        precondition(SKReachConstraints().upperAngleLimit == 2 * .pi && SKReachConstraints().lowerAngleLimit == 0)
    }

    // The world answers questions about where its bodies are.
    do {
        let h = PhysicsHarness(gravity: .zero)
        let block = SKNode()
        block.position = CGPoint(x: 200, y: 200)
        block.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 40))
        block.physicsBody!.isDynamic = false
        h.scene.addChild(block)
        let world = h.scene.physicsWorld
        precondition(world.body(at: CGPoint(x: 210, y: 190)) === block.physicsBody)
        precondition(world.body(at: CGPoint(x: 300, y: 300)) == nil)
        precondition(world.body(in: CGRect(x: 150, y: 150, width: 60, height: 60)) === block.physicsBody)
        precondition(world.body(in: CGRect(x: 0, y: 0, width: 50, height: 50)) == nil)
        precondition(world.body(alongRayStart: CGPoint(x: 100, y: 200), end: CGPoint(x: 300, y: 200)) === block.physicsBody)
        var hits = 0
        world.enumerateBodies(alongRayStart: CGPoint(x: 100, y: 200), end: CGPoint(x: 300, y: 200)) { body, point, normal, stop in
            hits += 1
            precondition(body === block.physicsBody && abs(point.x - 180) < 0.5 && normal.dx < -0.9)
        }
        precondition(hits == 1)
        var found = 0
        world.enumerateBodies(at: CGPoint(x: 200, y: 200)) { _, _ in found += 1 }
        world.enumerateBodies(in: CGRect(x: 0, y: 0, width: 400, height: 400)) { _, _ in found += 1 }
        precondition(found == 2)
        world.speed = 0
        precondition(world.speed == 0)
    }

    // A world that is paused (speed 0) lets nothing fall, and pinned bodies stay where they are.
    do {
        let h = PhysicsHarness()
        h.scene.physicsWorld.speed = 0
        let node = ballNode(at: CGPoint(x: 200, y: 300))
        h.scene.addChild(node)
        h.step(0.5)
        precondition(abs(node.position.y - 300) < 1e-3)
        h.scene.physicsWorld.speed = 1
        node.physicsBody!.pinned = true
        precondition(node.physicsBody!.pinned)
        h.step(0.5)
        precondition(abs(node.position.y - 300) < 1)
    }
}
MainActor.assumeIsolated { physicsTests() }
// ===== Content, tiles, media and scene files =====
import Metal
import AVFoundation
import ImageIO
import CoreImage
import UniformTypeIdentifiers

/// Encodes a solid color image of the size as PNG data.
func contentPNG(width: Int, height: Int, red: UInt8, green: UInt8, blue: UInt8) -> Data {
    var bytes = [UInt8](repeating: 255, count: width * height * 4)
    for i in 0..<width * height { bytes[i * 4] = red; bytes[i * 4 + 1] = green; bytes[i * 4 + 2] = blue }
    let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    precondition(CGImageDestinationFinalize(destination))
    return data as Data
}

/// The RGBA bytes of a pixel of a texture, counting rows from the top.
func contentPixel(_ texture: SKTexture, _ x: Int, _ y: Int) -> [UInt8] {
    let image = texture.cgImage()
    let data = image.dataProvider!.data! as Data
    let i = y * image.bytesPerRow + x * 4
    return [data[i], data[i + 1], data[i + 2], data[i + 3]]
}

func contentSolidTexture(_ red: UInt8, _ green: UInt8, _ blue: UInt8, size: Int = 2) -> SKTexture {
    var bytes = [UInt8]()
    for _ in 0..<size * size { bytes += [red, green, blue, 255] }
    return SKTexture(data: Data(bytes), size: CGSize(width: size, height: size), flipped: true)
}

// Texture atlases: a compiled `.atlasc` folder in the app's resources, as Xcode's TextureAtlas tool
// writes one, and a dictionary of images. Expectations observed on macOS 27 with the system's SpriteKit.
func contentDisplayScale() -> Int {
    var count: UInt32 = 0
    CGGetActiveDisplayList(0, nil, &count)
    var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
    CGGetActiveDisplayList(count, &displays, &count)
    let scales = displays.compactMap { CGDisplayCopyDisplayMode($0).map { Int((Double($0.pixelWidth) / Double(max($0.width, 1))).rounded()) } }
    return max(scales.max() ?? 1, 1)
}

/// PNG data of RGBA pixels.
func contentPNG(rgba bytes: [UInt8], width: Int, height: Int) -> Data {
    let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue), provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    precondition(CGImageDestinationFinalize(destination))
    return data as Data
}

do {
    let folder = Bundle.main.bundleURL.appendingPathComponent("SKContentTest.atlasc")
    let loose = Bundle.main.bundleURL.appendingPathComponent("SKContentLoose.atlas")
    for url in [folder, loose] {
        try? FileManager.default.removeItem(at: url)
        try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }
    defer { try? FileManager.default.removeItem(at: folder); try? FileManager.default.removeItem(at: loose) }
    try! contentPNG(width: 4, height: 2, red: 255, green: 0, blue: 0).write(to: loose.appendingPathComponent("red.png"))
    // Page 1: red 4x2 at (1, 1) and blue 3x3 at (1, 4) on an 8x8 sheet; page 1@2x: green 6x6 at (1, 1).
    func paint(_ bytes: inout [UInt8], _ x0: Int, _ y0: Int, _ w: Int, _ h: Int, _ rgb: [UInt8]) {
        for y in y0..<y0 + h { for x in x0..<x0 + w { bytes.replaceSubrange((y * 8 + x) * 4 ..< (y * 8 + x) * 4 + 4, with: rgb + [255]) } }
    }
    var sheet = [UInt8](repeating: 0, count: 8 * 8 * 4)
    paint(&sheet, 1, 1, 4, 2, [255, 0, 0])
    paint(&sheet, 1, 4, 3, 3, [0, 0, 255])
    var double = [UInt8](repeating: 0, count: 8 * 8 * 4)
    paint(&double, 1, 1, 6, 6, [0, 255, 0])
    try! contentPNG(rgba: sheet, width: 8, height: 8).write(to: folder.appendingPathComponent("SKContentTest.1.png"))
    try! contentPNG(rgba: double, width: 8, height: 8).write(to: folder.appendingPathComponent("SKContentTest.1@2x.png"))
    func subimage(_ name: String, _ rect: String, _ size: String) -> [String: Any] {
        ["name": name, "textureRect": rect, "textureRotated": false, "spriteOffset": "{0, 0}", "spriteSourceSize": size]
    }
    let description: [String: Any] = ["format": "APPL", "version": 1, "images": [
        ["path": "SKContentTest.1.png", "size": "{8, 8}", "subimages": [subimage("red.png", "{{1, 1}, {4, 2}}", "{4, 2}"), subimage("blue.png", "{{1, 4}, {3, 3}}", "{3, 3}")]],
        ["path": "SKContentTest.1@2x.png", "size": "{8, 8}", "subimages": [subimage("green@2x.png", "{{1, 1}, {6, 6}}", "{6, 6}")]],
    ]]
    try! PropertyListSerialization.data(fromPropertyList: description, format: .binary, options: 0).write(to: folder.appendingPathComponent("SKContentTest.plist"))

    let atlas = SKTextureAtlas(named: "SKContentTest")
    // The names keep their extensions and scale suffixes; a found atlas is given again for its name.
    precondition(atlas.textureNames.sorted() == ["blue.png", "green@2x.png", "red.png"], "\(atlas.textureNames)")
    precondition(SKTextureAtlas(named: "SKContentTest") === atlas && SKTextureAtlas(named: "SKContentTest.atlasc").textureNames.count == 3)
    precondition(atlas.textureNamed("red").size() == CGSize(width: 4, height: 2) && atlas.textureNamed("red.png").size() == CGSize(width: 4, height: 2))
    precondition(atlas.textureNamed("blue").size() == CGSize(width: 3, height: 3))
    // A texture is part of its sheet, its rectangle from the bottom left.
    precondition(atlas.textureNamed("red").textureRect() == CGRect(x: 0.125, y: 0.625, width: 0.5, height: 0.25), "\(atlas.textureNamed("red").textureRect())")
    precondition(contentPixel(atlas.textureNamed("red"), 3, 1) == [255, 0, 0, 255])
    precondition(contentPixel(atlas.textureNamed("blue"), 1, 1) == [0, 0, 255, 255])
    // An image of scale 2 is half as large in points as in pixels.
    precondition(atlas.textureNamed("green").size() == CGSize(width: 3, height: 3) && contentPixel(atlas.textureNamed("green@2x.png"), 5, 5) == [0, 255, 0, 255])
    // A name the atlas does not hold gives the placeholder image.
    precondition(atlas.textureNamed("missing").size() == CGSize(width: 128, height: 128))
    // Loose `.atlas` folders are not read, and a name that finds nothing gives a new empty atlas.
    precondition(SKTextureAtlas(named: "SKContentLoose").textureNames.isEmpty && SKTextureAtlas(named: "NoSuchAtlas").textureNames.isEmpty)
    precondition(SKTextureAtlas(named: "NoSuchAtlas") !== SKTextureAtlas(named: "NoSuchAtlas"))
    // Images inside compiled atlases are found by name as textures too.
    precondition(SKTexture(imageNamed: "blue").size() == CGSize(width: 3, height: 3) && contentPixel(SKTexture(imageNamed: "blue"), 1, 1) == [0, 0, 255, 255])
    precondition(SKTexture(imageNamed: "red.png").textureRect() == CGRect(x: 0.125, y: 0.625, width: 0.5, height: 0.25))
    var preloaded = false
    atlas.preload { preloaded = true }
    precondition(preloaded)
    var preloadError: Error?
    var preloadedAtlases: [SKTextureAtlas] = []
    SKTextureAtlas.preloadTextureAtlasesNamed(["SKContentTest", "NoSuchAtlas"]) { error, atlases in preloadError = error; preloadedAtlases = atlases }
    // A name that finds no atlas still gives one, and no error.
    precondition(preloadError == nil && preloadedAtlases.count == 2 && preloadedAtlases[0] === atlas && preloadedAtlases[1].textureNames.isEmpty)

    let image = NSImage(data: contentPNG(width: 5, height: 5, red: 9, green: 8, blue: 7))!
    let made = SKTextureAtlas(dictionary: ["five": image, "file.png": loose.appendingPathComponent("red.png")])
    precondition(made.textureNames == ["file.png", "five"])
    precondition(made.textureNamed("file").size() == CGSize(width: 4, height: 2) && made.textureNamed("file.png").size() == CGSize(width: 4, height: 2))
    precondition(made.textureNamed("five").size().width >= 5)
}

// Named images: found with or without an extension, at the display's scale, read when first needed.
// Observed on macOS 27 with the system's SKTexture(imageNamed:).
do {
    let resources = Bundle.main.bundleURL
    let names = ["SKContentPlain.png", "SKContentBoth.png", "SKContentBoth@2x.png", "SKContentOnly3x@3x.png", "SKContentLazy.png", "SKContentSub/SKContentInner.png"]
    try? FileManager.default.createDirectory(at: resources.appendingPathComponent("SKContentSub"), withIntermediateDirectories: true)
    defer {
        for name in names { try? FileManager.default.removeItem(at: resources.appendingPathComponent(name)) }
        try? FileManager.default.removeItem(at: resources.appendingPathComponent("SKContentSub"))
    }
    try! contentPNG(width: 10, height: 10, red: 255, green: 0, blue: 0).write(to: resources.appendingPathComponent(names[0]))
    try! contentPNG(width: 10, height: 10, red: 255, green: 0, blue: 0).write(to: resources.appendingPathComponent(names[1]))
    try! contentPNG(width: 20, height: 20, red: 0, green: 255, blue: 0).write(to: resources.appendingPathComponent(names[2]))
    try! contentPNG(width: 30, height: 30, red: 0, green: 0, blue: 255).write(to: resources.appendingPathComponent(names[3]))
    try! contentPNG(width: 3, height: 3, red: 255, green: 0, blue: 0).write(to: resources.appendingPathComponent(names[4]))
    try! contentPNG(width: 5, height: 5, red: 255, green: 255, blue: 255).write(to: resources.appendingPathComponent(names[5]))
    precondition(SKTexture(imageNamed: "SKContentPlain").size() == CGSize(width: 10, height: 10) && SKTexture(imageNamed: "SKContentPlain.png").size() == CGSize(width: 10, height: 10))
    let scale = contentDisplayScale()
    let both = SKTexture(imageNamed: "SKContentBoth")
    precondition(both.size() == CGSize(width: 10, height: 10) && both.cgImage().width == (scale >= 2 ? 20 : 10), "\(both.size()) \(both.cgImage().width)")
    precondition(SKTexture(imageNamed: "SKContentBoth@2x").cgImage().width == 20 && SKTexture(imageNamed: "SKContentBoth@2x").size() == CGSize(width: 10, height: 10))
    precondition(SKTexture(imageNamed: "SKContentOnly3x").size() == CGSize(width: 10, height: 10))
    // Paths below the resources are followed; subfolders are not searched, and letter case counts.
    precondition(SKTexture(imageNamed: "SKContentSub/SKContentInner").size() == CGSize(width: 5, height: 5))
    precondition(SKTexture(imageNamed: "SKContentInner").size() == CGSize(width: 128, height: 128))
    precondition(SKTexture(imageNamed: "SKCONTENTPLAIN").size() == CGSize(width: 128, height: 128))
    precondition(SKTexture().size() == .zero)
    // The file is read when first needed, not when the texture is made, and textures of a file share
    // the image the first one read.
    let lazy = SKTexture(imageNamed: "SKContentLazy")
    precondition(lazy.textureRect() == CGRect(x: 0, y: 0, width: 1, height: 1))
    try! contentPNG(width: 7, height: 7, red: 0, green: 255, blue: 0).write(to: resources.appendingPathComponent(names[4]))
    precondition(lazy.size() == CGSize(width: 7, height: 7))
    try! contentPNG(width: 3, height: 3, red: 255, green: 0, blue: 0).write(to: resources.appendingPathComponent(names[4]))
    precondition(SKTexture(imageNamed: "SKContentLazy.png").size() == CGSize(width: 7, height: 7))
    var done = false
    SKTexture(imageNamed: "SKContentPlain").preload { done = true }
    precondition(done)
}

// Tile sets in archives keep their groups, rules and definitions, as the system restores them
// (observed on macOS 27 with archives written by NSKeyedArchiver).
do {
    func uid(_ value: Int) -> [String: Int] { ["CF$UID": value] }
    func classInfo(_ name: String) -> [String: Any] { ["$classname": name, "$classes": [name, "NSObject"]] }
    /// The objects of a keyed archive, the root second.
    final class Objects {
        var list: [Any] = ["$null", "root"]
        func add(_ object: Any) -> [String: Int] { list.append(object); return ["CF$UID": list.count - 1] }
    }
    /// An archive whose root `root` makes, adding the objects it refers to.
    func archive(_ root: (Objects) -> Any) -> Data {
        let objects = Objects()
        objects.list[1] = root(objects)
        return try! PropertyListSerialization.data(fromPropertyList: ["$archiver": "NSKeyedArchiver", "$version": 100_000, "$top": ["root": uid(1)], "$objects": objects.list] as [String: Any], format: .binary, options: 0)
    }
    /// Adds a tile set called `name`: group "meadow" with rule "edge" (up) of grass and flowers, and an unnamed
    /// group of grass; meadow is the default group.
    func addSet(_ objects: Objects, name: String) -> Any {
        let array = objects.add(classInfo("NSArray"))
        let texture = objects.add(["$class": objects.add(classInfo("SKTexture")), "_imgName": objects.add("SKContentNoTileImage")] as [String: Any])
        let textures = objects.add(["$class": array, "NS.objects": [texture]] as [String: Any])
        let none = objects.add(["$class": array, "NS.objects": []] as [String: Any])
        let definitionClass = objects.add(classInfo("SKTileDefinition"))
        let userData = objects.add(["$class": objects.add(classInfo("NSDictionary")), "NS.keys": [objects.add("cost")], "NS.objects": [objects.add(2)]] as [String: Any])
        let grass = objects.add(["$class": definitionClass, "_name": objects.add("grass"), "_placementWeight": 3, "_width": 16.0, "_height": 16.0,
                                   "_textures": textures, "_normals": none, "_userData": userData] as [String: Any])
        let flowers = objects.add(["$class": definitionClass, "_name": objects.add("flowers"), "_width": 16.0, "_height": 20.0, "_textures": textures, "_normals": none] as [String: Any])
        let ruleClass = objects.add(classInfo("SKTileGroupRule"))
        let edge = objects.add(["$class": ruleClass, "_adjacency": 1, "_name": objects.add("edge"),
                                  "_tileDefinitions": objects.add(["$class": array, "NS.objects": [grass, flowers]] as [String: Any])] as [String: Any])
        let any = objects.add(["$class": ruleClass, "_adjacency": 255, "_tileDefinitions": objects.add(["$class": array, "NS.objects": [grass]] as [String: Any])] as [String: Any])
        let groupClass = objects.add(classInfo("SKTileGroup"))
        let meadow = objects.add(["$class": groupClass, "_name": objects.add("meadow"), "_rules": objects.add(["$class": array, "NS.objects": [edge]] as [String: Any])] as [String: Any])
        let plain = objects.add(["$class": groupClass, "_rules": objects.add(["$class": array, "NS.objects": [any]] as [String: Any])] as [String: Any])
        return ["$class": objects.add(classInfo("SKTileSet")), "_name": objects.add(name), "_type": 1, "_defaultTileGroup": meadow,
                "_defaultTileSize.width": 18.0, "_defaultTileSize.height": 12.0,
                "_groups": objects.add(["$class": array, "NS.objects": [meadow, plain]] as [String: Any])] as [String: Any]
    }
    let resources = Bundle.main.bundleURL
    let standalone = resources.appendingPathComponent("SKContentFileName.sks")
    let several = resources.appendingPathComponent("SKContentSets.sks")
    let map = resources.appendingPathComponent("SKContentMap.sks")
    defer { for url in [standalone, several, map] { try? FileManager.default.removeItem(at: url) } }
    try! archive { addSet($0, name: "SKContentMeadows") }.write(to: standalone)
    try! archive { objects in
        let set = objects.add(addSet(objects, name: "SKContentArrayed"))
        return ["$class": objects.add(classInfo("NSArray")), "NS.objects": [set]] as [String: Any]
    }.write(to: several)

    // A set is found by its own name in any file whose root is one set; files of several are not read.
    precondition(SKTileSet(named: "SKContentFileName") == nil && SKTileSet(named: "SKContentArrayed") == nil)
    precondition(SKTileSet(from: several) == nil)
    func check(_ set: SKTileSet?) {
        guard let set else { preconditionFailure("tile set not found") }
        precondition(set.name == "SKContentMeadows" && set.type == .isometric && set.defaultTileSize == CGSize(width: 18, height: 12))
        precondition(set.tileGroups.map(\.name) == ["meadow", nil] && set.defaultTileGroup === set.tileGroups[0])
        let edge = set.tileGroups[0].rules[0]
        precondition(edge.name == "edge" && edge.adjacency == .adjacencyUp && edge.tileDefinitions.map(\.name) == ["grass", "flowers"])
        let grass = edge.tileDefinitions[0]
        precondition(grass.placementWeight == 3 && grass.userData?["cost"] as? Int == 2 && grass.textures.count == 1)
        precondition(edge.tileDefinitions[1].size == CGSize(width: 16, height: 20) && edge.tileDefinitions[1].placementWeight == 1)
        // A definition shared by groups stays one object.
        precondition(set.tileGroups[1].rules[0].adjacency == .adjacencyAll && set.tileGroups[1].rules[0].tileDefinitions[0] === grass)
    }
    check(SKTileSet(named: "SKContentMeadows"))
    check(SKTileSet(from: standalone))
    // A set made from groups suggests its first definition's size.
    let made = SKTileDefinition(texture: contentSolidTexture(1, 2, 3), size: CGSize(width: 10, height: 12))
    precondition(SKTileSet(tileGroups: [SKTileGroup(tileDefinition: made)]).defaultTileSize == CGSize(width: 10, height: 12))
    precondition(SKTileSet(tileGroups: [SKTileGroup.empty(), SKTileGroup(tileDefinition: made)], tileSetType: .grid).defaultTileSize == CGSize(width: 10, height: 12))

    // A loaded map's cells keep their groups and definitions, from the set it carries.
    var cells = Data()
    for word in [UInt32(0) << 16 | 1, UInt32(1) << 16 | 0, 0x7fff_ffff] { withUnsafeBytes(of: word.littleEndian) { cells.append(contentsOf: $0) } }
    try! archive { objects in
        let set = objects.add(addSet(objects, name: "SKContentMeadows"))
        return ["$class": objects.add(classInfo("SKTileMapNode")), "_name": objects.add("map"), "_currentColumns": 3, "_currentRows": 1,
                "_tileWidth": 16.0, "_tileHeight": 16.0, "_tileSet": set, "_rawTiles": cells, "_enableAutomapping": false] as [String: Any]
    }.write(to: map)
    guard let loaded = SKNode(fileNamed: "SKContentMap") as? SKTileMapNode else { preconditionFailure("tile map not loaded") }
    precondition(loaded.numberOfColumns == 3 && loaded.tileSet.name == "SKContentMeadows" && !loaded.enableAutomapping)
    precondition(loaded.tileGroup(atColumn: 0, row: 0) === loaded.tileSet.tileGroups[0])
    precondition(loaded.tileDefinition(atColumn: 0, row: 0)?.name == "flowers")
    precondition(loaded.tileGroup(atColumn: 1, row: 0) === loaded.tileSet.tileGroups[1] && loaded.tileDefinition(atColumn: 1, row: 0)?.name == "grass")
    precondition(loaded.tileGroup(atColumn: 2, row: 0) == nil && loaded.tileDefinition(atColumn: 2, row: 0) == nil)
    // Setting a cell afterwards works with the loaded groups.
    loaded.setTileGroup(loaded.tileSet.tileGroups[1], forColumn: 2, row: 0)
    precondition(loaded.tileDefinition(atColumn: 2, row: 0)?.name == "grass")
}

// Mutable textures hand their pixels to a block.
do {
    let mutable = SKMutableTexture(size: CGSize(width: 2, height: 2))!
    precondition(mutable.size() == CGSize(width: 2, height: 2) && contentPixel(mutable, 0, 0) == [0, 0, 0, 0])
    var lengthSeen = 0
    mutable.modifyPixelData { pointer, length in
        lengthSeen = length
        let bytes = pointer!.assumingMemoryBound(to: UInt8.self)
        for pixel in 0..<4 { bytes[pixel * 4] = 200; bytes[pixel * 4 + 1] = UInt8(pixel * 10); bytes[pixel * 4 + 2] = 5; bytes[pixel * 4 + 3] = 255 }
    }
    precondition(lengthSeen == 16)
    precondition(contentPixel(mutable, 1, 1) == [200, 30, 5, 255] && contentPixel(mutable, 0, 0) == [200, 0, 5, 255])
    precondition(SKMutableTexture(size: .zero) == nil)
    precondition(SKMutableTexture(size: CGSize(width: 3, height: 1)).map { $0.size() } == CGSize(width: 3, height: 1))
}

// Texture extras: normal maps, noise, Core Image filters.
do {
    var flat = [UInt8]()
    for _ in 0..<16 { flat += [128, 128, 128, 255] }
    let flatTexture = SKTexture(data: Data(flat), size: CGSize(width: 4, height: 4), flipped: true)
    let normals = flatTexture.generatingNormalMap()
    precondition(normals.size() == flatTexture.size() && normals !== flatTexture)
    let center = contentPixel(normals, 2, 2)
    precondition(abs(Int(center[0]) - 128) <= 2 && abs(Int(center[1]) - 128) <= 2 && center[2] >= 250 && center[3] == 255, "\(center)")
    // A ramp from dark on the left to bright on the right tilts the normal sideways.
    var ramp = [UInt8]()
    for _ in 0..<8 { for x in 0..<8 { ramp += [UInt8(x * 36), UInt8(x * 36), UInt8(x * 36), 255] } }
    let rampNormals = SKTexture(data: Data(ramp), size: CGSize(width: 8, height: 8), flipped: true)
        .generatingNormalMap(withSmoothness: 0.5, contrast: 1.5)
    let tilted = contentPixel(rampNormals, 4, 4)
    precondition(abs(Int(tilted[0]) - 128) > 20 && abs(Int(tilted[1]) - 128) <= 2, "\(tilted)")

    let gray = SKTexture(noiseWithSmoothness: 0.5, size: CGSize(width: 8, height: 4), grayscale: true)
    precondition(gray.size() == CGSize(width: 8, height: 4))
    let grayPixel = contentPixel(gray, 3, 2)
    precondition(grayPixel[0] == grayPixel[1] && grayPixel[1] == grayPixel[2] && grayPixel[3] == 255)
    precondition(SKTexture(vectorNoiseWithSmoothness: 0.2, size: CGSize(width: 6, height: 6)).size() == CGSize(width: 6, height: 6))
    let colored = SKTexture(noiseWithSmoothness: 0, size: CGSize(width: 8, height: 8), grayscale: false)
    precondition((0..<8).contains { let p = contentPixel(colored, $0, 0); return p[0] != p[1] })

    let red = contentSolidTexture(255, 0, 0)
    let inverted = red.applying(CIFilter(name: "CIColorInvert")!)
    precondition(inverted.size() == red.size() && contentPixel(inverted, 0, 0) == [0, 255, 255, 255], "\(contentPixel(inverted, 0, 0))")
    precondition(contentPixel(red, 0, 0) == [255, 0, 0, 255])
    red.filteringMode = .nearest
    precondition(red.generatingNormalMap().filteringMode == .nearest)
}

// Tile maps.
do {
    let redTile = SKTileDefinition(texture: contentSolidTexture(255, 0, 0), size: CGSize(width: 10, height: 10))
    let greenTile = SKTileDefinition(texture: contentSolidTexture(0, 255, 0), size: CGSize(width: 10, height: 10))
    precondition(redTile.size == CGSize(width: 10, height: 10) && redTile.placementWeight == 1 && redTile.textures.count == 1)
    precondition(SKTileDefinition(texture: contentSolidTexture(1, 2, 3, size: 4)).size == CGSize(width: 4, height: 4))
    let redGroup = SKTileGroup(tileDefinition: redTile)
    let greenGroup = SKTileGroup(tileDefinition: greenTile)
    precondition(redGroup.rules.count == 1 && redGroup.rules[0].tileDefinitions == [redTile] && SKTileGroup.empty().rules.isEmpty)
    let set = SKTileSet(tileGroups: [redGroup, greenGroup])
    precondition(set.tileGroups.count == 2 && set.type == .grid)

    let map = SKTileMapNode(tileSet: set, columns: 4, rows: 3, tileSize: CGSize(width: 10, height: 10))
    precondition(map.numberOfColumns == 4 && map.numberOfRows == 3 && map.mapSize == CGSize(width: 40, height: 30) && map.tileSize == CGSize(width: 10, height: 10))
    precondition(map.tileGroup(atColumn: 1, row: 1) == nil && map.tileDefinition(atColumn: 1, row: 1) == nil)
    map.setTileGroup(redGroup, forColumn: 1, row: 2)
    precondition(map.tileGroup(atColumn: 1, row: 2) === redGroup && map.tileDefinition(atColumn: 1, row: 2) === redTile)
    map.setTileGroup(nil, forColumn: 1, row: 2)
    precondition(map.tileGroup(atColumn: 1, row: 2) == nil)
    map.setTileGroup(redGroup, forColumn: 9, row: 9)
    map.fill(with: greenGroup)
    precondition((0..<4).allSatisfy { c in (0..<3).allSatisfy { r in map.tileDefinition(atColumn: UInt(c), row: UInt(r)) === greenTile } })
    map.setTileGroup(redGroup, andTileDefinition: redTile, forColumn: 0, row: 0)
    precondition(map.tileGroup(atColumn: 0, row: 0) === redGroup)
    map.fill(with: nil)
    precondition(map.tileGroup(atColumn: 3, row: 2) == nil)
    precondition(map.centerOfTile(atColumn: 0, row: 0) == CGPoint(x: 5, y: 5) && map.centerOfTile(atColumn: 3, row: 2) == CGPoint(x: 35, y: 25))
    precondition(map.tileColumnIndex(fromPosition: CGPoint(x: 25, y: 5)) == 2 && map.tileRowIndex(fromPosition: CGPoint(x: 25, y: 25)) == 2)
    // Outside the map, the nearest edge cell.
    precondition(map.tileColumnIndex(fromPosition: CGPoint(x: 500, y: 5)) == 3 && map.tileRowIndex(fromPosition: CGPoint(x: 5, y: -50)) == 0)
    map.anchorPoint = CGPoint(x: 0.5, y: 0.5)
    precondition(map.centerOfTile(atColumn: 0, row: 0) == CGPoint(x: -15, y: -10) && map.tileColumnIndex(fromPosition: CGPoint(x: -15, y: -10)) == 0)

    // Every cell's center falls back into its own cell, in every kind of map.
    for type in [SKTileSetType.grid, .isometric, .hexagonalFlat, .hexagonalPointy] {
        let kindSet = SKTileSet(tileGroups: [redGroup], tileSetType: type)
        precondition(kindSet.type == type)
        let kindMap = SKTileMapNode(tileSet: kindSet, columns: 5, rows: 4, tileSize: CGSize(width: 20, height: 20), fillWith: redGroup)
        precondition(kindMap.mapSize.width > 0 && kindMap.mapSize.height > 0)
        for column in 0..<5 {
            for row in 0..<4 {
                let center = kindMap.centerOfTile(atColumn: UInt(column), row: UInt(row))
                precondition(kindMap.tileColumnIndex(fromPosition: center) == UInt(column) && kindMap.tileRowIndex(fromPosition: center) == UInt(row), "\(type.rawValue) \(column),\(row)")
            }
        }
    }
    // Hexagons: the odd columns of a flat map sit half a tile higher; the odd rows of a pointy one half a tile to the right.
    let flat = SKTileMapNode(tileSet: SKTileSet(tileGroups: [redGroup], tileSetType: .hexagonalFlat), columns: 4, rows: 4, tileSize: CGSize(width: 20, height: 20))
    precondition(flat.centerOfTile(atColumn: 1, row: 0).y > flat.centerOfTile(atColumn: 0, row: 0).y)
    let pointy = SKTileMapNode(tileSet: SKTileSet(tileGroups: [redGroup], tileSetType: .hexagonalPointy), columns: 4, rows: 4, tileSize: CGSize(width: 20, height: 20))
    precondition(pointy.centerOfTile(atColumn: 0, row: 1).x > pointy.centerOfTile(atColumn: 0, row: 0).x)

    // Layouts run row by row from the top.
    let layout = SKTileMapNode(tileSet: set, columns: 2, rows: 2, tileSize: CGSize(width: 10, height: 10), tileGroupLayout: [redGroup, greenGroup, greenGroup, redGroup])
    precondition(layout.tileGroup(atColumn: 0, row: 1) === redGroup && layout.tileGroup(atColumn: 1, row: 1) === greenGroup)
    precondition(layout.tileGroup(atColumn: 0, row: 0) === greenGroup && layout.tileGroup(atColumn: 1, row: 0) === redGroup)

    // Automapping picks the rule that matches the neighbours.
    func rule(_ mask: UInt, _ definition: SKTileDefinition) -> SKTileGroupRule { SKTileGroupRule(adjacency: SKTileAdjacencyMask(rawValue: mask), tileDefinitions: [definition]) }
    let alone = SKTileDefinition(texture: contentSolidTexture(1, 1, 1), size: CGSize(width: 10, height: 10))
    let leftEnd = SKTileDefinition(texture: contentSolidTexture(2, 2, 2), size: CGSize(width: 10, height: 10))
    let middle = SKTileDefinition(texture: contentSolidTexture(3, 3, 3), size: CGSize(width: 10, height: 10))
    let rightEnd = SKTileDefinition(texture: contentSolidTexture(4, 4, 4), size: CGSize(width: 10, height: 10))
    let right: UInt = 1 << 2, left: UInt = 1 << 6
    let road = SKTileGroup(rules: [rule(0, alone), rule(right, leftEnd), rule(left | right, middle), rule(left, rightEnd)])
    let roads = SKTileMapNode(tileSet: SKTileSet(tileGroups: [road]), columns: 3, rows: 1, tileSize: CGSize(width: 10, height: 10))
    roads.enableAutomapping = true
    precondition(roads.enableAutomapping)
    for column in 0..<3 { roads.setTileGroup(road, forColumn: UInt(column), row: 0) }
    precondition(roads.tileDefinition(atColumn: 0, row: 0) === leftEnd && roads.tileDefinition(atColumn: 1, row: 0) === middle && roads.tileDefinition(atColumn: 2, row: 0) === rightEnd)
    roads.setTileGroup(nil, forColumn: 2, row: 0)
    precondition(roads.tileDefinition(atColumn: 1, row: 0) === rightEnd && roads.tileDefinition(atColumn: 0, row: 0) === leftEnd)
    roads.setTileGroup(nil, forColumn: 1, row: 0)
    precondition(roads.tileDefinition(atColumn: 0, row: 0) === alone)
    // Without automapping the group's first rule is used.
    let plain = SKTileMapNode(tileSet: SKTileSet(tileGroups: [road]), columns: 3, rows: 1, tileSize: CGSize(width: 10, height: 10), fillWith: road)
    precondition((0..<3).allSatisfy { plain.tileDefinition(atColumn: UInt($0), row: 0) === alone })
    // Hexagonal neighbours: two flat-hex cells side by side in one column touch up and down.
    let up: UInt = 1 << 0, down: UInt = 1 << 3
    let column = SKTileGroup(rules: [rule(0, alone), rule(up, rightEnd), rule(down, leftEnd), rule(up | down, middle)])
    let hexes = SKTileMapNode(tileSet: SKTileSet(tileGroups: [column], tileSetType: .hexagonalFlat), columns: 2, rows: 3, tileSize: CGSize(width: 10, height: 10))
    hexes.enableAutomapping = true
    for row in 0..<3 { hexes.setTileGroup(column, forColumn: 0, row: UInt(row)) }
    precondition(hexes.tileDefinition(atColumn: 0, row: 0) === rightEnd && hexes.tileDefinition(atColumn: 0, row: 1) === middle && hexes.tileDefinition(atColumn: 0, row: 2) === leftEnd)

    // Animated definitions and weights.
    let animated = SKTileDefinition(textures: [contentSolidTexture(1, 0, 0), contentSolidTexture(0, 1, 0)], size: CGSize(width: 10, height: 10), timePerFrame: 0.5)
    precondition(animated.textures.count == 2 && animated.timePerFrame == 0.5)
    let heavy = SKTileDefinition(texture: contentSolidTexture(9, 9, 9))
    heavy.placementWeight = 5
    let never = SKTileDefinition(texture: contentSolidTexture(8, 8, 8))
    never.placementWeight = 0
    let weighted = SKTileGroup(rules: [SKTileGroupRule(adjacency: SKTileAdjacencyMask(rawValue: 0xFF), tileDefinitions: [never, heavy])])
    let weights = SKTileMapNode(tileSet: SKTileSet(tileGroups: [weighted]), columns: 6, rows: 6, tileSize: CGSize(width: 10, height: 10), fillWith: weighted)
    precondition((0..<6).allSatisfy { c in (0..<6).allSatisfy { r in weights.tileDefinition(atColumn: UInt(c), row: UInt(r)) === heavy } })

    // Drawing: the map sits in a scene and changes its picture when a new tile definition appears.
    let tileScene = SKScene(size: CGSize(width: 40, height: 40))
    tileScene.backgroundColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1)
    let drawn = SKTileMapNode(tileSet: set, columns: 2, rows: 2, tileSize: CGSize(width: 20, height: 20))
    tileScene.addChild(drawn)
    drawn.setTileGroup(redGroup, forColumn: 0, row: 0)
    let tileView = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
    tileView.presentScene(tileScene)
    var snapshot = tileView.texture(from: tileScene, crop: CGRect(x: 0, y: 0, width: 40, height: 40))!
    precondition(contentPixel(snapshot, 5, 35) == [255, 0, 0, 255], "bottom-left tile \(contentPixel(snapshot, 5, 35))")
    precondition(contentPixel(snapshot, 35, 5)[3] == 0, "an empty cell draws nothing: \(contentPixel(snapshot, 35, 5))")
    drawn.setTileGroup(greenGroup, forColumn: 1, row: 1)
    precondition(drawn.parent === tileScene && tileScene.children == [drawn])
    snapshot = tileView.texture(from: tileScene, crop: CGRect(x: 0, y: 0, width: 40, height: 40))!
    precondition(contentPixel(snapshot, 25, 15) == [0, 255, 0, 255] && contentPixel(snapshot, 5, 35) == [255, 0, 0, 255], "tiles after a new definition: \(contentPixel(snapshot, 25, 15)) \(contentPixel(snapshot, 5, 35))")
    drawn.color = .white
    drawn.colorBlendFactor = 1
    drawn.blendMode = .alpha
    drawn.position = CGPoint(x: 10, y: 10)
    precondition(drawn.blendMode == .alpha && drawn.colorBlendFactor == 1 && drawn.position == CGPoint(x: 10, y: 10))
    // Resizing keeps the cells that still fit and the node's place in the tree.
    drawn.numberOfColumns = 3
    precondition(drawn.numberOfColumns == 3 && drawn.tileGroup(atColumn: 0, row: 0) === redGroup && drawn.tileGroup(atColumn: 1, row: 1) === greenGroup)
    // Editing tiles, even with a new definition or a new size, keeps the node's running action, children and place.
    let slide = SKTileMapNode(tileSet: set, columns: 2, rows: 2, tileSize: CGSize(width: 20, height: 20))
    let blueGroup = SKTileGroup(tileDefinition: SKTileDefinition(texture: contentSolidTexture(0, 0, 255), size: CGSize(width: 10, height: 10)))
    let slideChild = SKNode()
    slide.addChild(slideChild)
    tileScene.addChild(slide)
    slide.run(SKAction.moveBy(x: 20, y: 0, duration: 2), withKey: "slide")
    let slideRender = unsafeBitCast(tileView.method(for: NSSelectorFromString("sk_renderFrameAtTime:")), to: Render.self)
    slideRender(tileView, NSSelectorFromString("sk_renderFrameAtTime:"), 100)
    slideRender(tileView, NSSelectorFromString("sk_renderFrameAtTime:"), 101)
    let before = slide.position.x
    precondition(before > 5 && before < 15, "slid to \(before)")
    slide.setTileGroup(blueGroup, forColumn: 0, row: 0)
    slide.numberOfRows = 3
    precondition(slide.action(forKey: "slide") != nil && slideChild.parent === slide && slide.parent === tileScene)
    slideRender(tileView, NSSelectorFromString("sk_renderFrameAtTime:"), 101.5)
    precondition(slide.position.x > before && slide.tileGroup(atColumn: 0, row: 0) === blueGroup, "kept sliding: \(slide.position.x)")
    precondition(drawn.parent === tileScene && drawn.position == CGPoint(x: 10, y: 10))
}

// User data, and the frame of a node with children.
do {
    let node = SKNode()
    precondition(node.userData == nil)
    node.userData = ["score": 42, "name": "hero", "alive": true, "weights": [1.5, 2.5], "nested": ["a": 1]]
    precondition(node.userData?["score"] as? Int == 42 && node.userData?["name"] as? String == "hero" && node.userData?["alive"] as? Bool == true)
    node.userData?["extra"] = 7
    precondition((node.userData?["nested"] as? [String: Any])?["a"] as? Int == 1 && node.userData?.count == 6)
    node.userData = nil
    precondition(node.userData == nil)

    let parent = SKNode()
    parent.position = CGPoint(x: 10, y: 10)
    let a = SKSpriteNode(color: .red, size: CGSize(width: 20, height: 20))
    a.position = CGPoint(x: 5, y: 5)
    let b = SKSpriteNode(color: .red, size: CGSize(width: 10, height: 10))
    b.position = CGPoint(x: 40, y: 0)
    parent.addChild(a)
    parent.addChild(b)
    precondition(parent.calculateAccumulatedFrame() == CGRect(x: 5, y: 5, width: 50, height: 20), "\(parent.calculateAccumulatedFrame())")
    precondition(parent.frame.isEmpty || parent.frame.size == .zero)
    b.setScale(2)
    precondition(parent.calculateAccumulatedFrame() == CGRect(x: 5, y: 0, width: 55, height: 25), "\(parent.calculateAccumulatedFrame())")
}

// Scene files: an archive written as XML, as the Scene Editor's files read.
do {
    func archive(_ objects: [Any]) -> Data {
        try! PropertyListSerialization.data(fromPropertyList: ["$archiver": "NSKeyedArchiver", "$version": 100_000, "$top": ["root": ["CF$UID": 1]], "$objects": ["$null"] + objects] as [String: Any], format: .xml, options: 0)
    }
    func uid(_ value: Int) -> [String: Int] { ["CF$UID": value] }
    func classInfo(_ name: String) -> [String: Any] { ["$classname": name, "$classes": [name, "NSObject"]] }
    let directory = Bundle.main.bundleURL.appendingPathComponent("SKContentScenes")
    try? FileManager.default.removeItem(at: directory)
    try! FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }

    // A node with two children and user data.
    let nodes = archive([
        ["$class": uid(2), "_name": "level", "_position": "{12, 34}", "_children": [uid(3), uid(4)], "_userData": uid(5), "_opacity": 0.5] as [String: Any],
        classInfo("SKNode"),
        ["$class": uid(2), "_name": "a", "_position": "{1, 2}"] as [String: Any],
        ["$class": uid(2), "_name": "b", "_xScale": 2.0] as [String: Any],
        ["$class": uid(6), "NS.keys": [uid(7)], "NS.objects": [uid(8)]] as [String: Any],
        classInfo("NSMutableDictionary"),
        "score", 42,
    ])
    let nodeURL = directory.appendingPathComponent("Level.sks")
    try! nodes.write(to: nodeURL)
    let loaded = SKNode(fileNamed: nodeURL.path)
    precondition(loaded != nil && loaded!.name == "level" && loaded!.position == CGPoint(x: 12, y: 34), "\(String(describing: loaded))")
    precondition(loaded!.children.map { $0.name } == ["a", "b"] && loaded!.childNode(withName: "a")?.position == CGPoint(x: 1, y: 2), "\(loaded!.children.map { ($0.name ?? "-", $0.position) })")
    precondition(loaded!.childNode(withName: "b")?.xScale == 2 && loaded!.alpha == 0.5)
    precondition(loaded!.userData?["score"] as? Int == 42, "\(String(describing: loaded!.userData))")
    precondition(loaded!.childNode(withName: "a")?.parent === loaded)
    // A file in the app's resources is found by its name, with or without the extension.
    let resourceCopy = Bundle.main.bundleURL.appendingPathComponent("SKContentLevel.sks")
    try! nodes.write(to: resourceCopy)
    defer { try? FileManager.default.removeItem(at: resourceCopy) }
    precondition(SKNode(fileNamed: "SKContentLevel")?.name == "level" && SKNode(fileNamed: "SKContentLevel.sks")?.name == "level")
    precondition(SKNode(fileNamed: "SKContentMissing") == nil)
    precondition(SKNode(fileNamed: directory.appendingPathComponent("Nothing.sks").path) == nil)
    var loadError: NSError?
    do { _ = try SKNode(fileNamed: directory.appendingPathComponent("Nothing.sks").path, securelyWithClasses: []) } catch { loadError = error as NSError }
    precondition(loadError != nil)
    _ = try? SKNode(fileNamed: nodeURL.path, securelyWithClasses: []).name

    // A scene with a sprite and a node, loaded as a scene class of the app's own.
    final class LoadedScene: SKScene {}
    let scenes = archive([
        ["$class": uid(2), "Scene_bounds": "{{0, 0}, {320, 240}}", "_anchorPoint": "{0.5, 0.5}", "_scaleMode": 2, "_children": [uid(3), uid(4)], "_name": "main"] as [String: Any],
        classInfo("SKScene"),
        ["$class": uid(5), "_name": "box", "_bounds": "{{0, 0}, {16, 8}}", "_position": "{10, 20}"] as [String: Any],
        ["$class": uid(6), "_name": "holder"] as [String: Any],
        classInfo("SKSpriteNode"),
        classInfo("SKNode"),
    ])
    try! scenes.write(to: directory.appendingPathComponent("Main.sks"))
    let scene = SKScene(fileNamed: directory.appendingPathComponent("Main.sks").path)
    let viaSubclass = LoadedScene.perform(NSSelectorFromString("nodeWithFileNamed:"), with: directory.appendingPathComponent("Main.sks").path)?.takeUnretainedValue()
    precondition(viaSubclass is LoadedScene, "\(String(describing: viaSubclass))")
    precondition(scene != nil && scene!.size == CGSize(width: 320, height: 240) && scene!.anchorPoint == CGPoint(x: 0.5, y: 0.5) && scene!.scaleMode == SKSceneScaleMode.aspectFit, "\(String(describing: scene))")
    precondition(scene!.name == "main" && scene!.children.count == 2)
    let box = scene!.childNode(withName: "box") as? SKSpriteNode
    precondition(box != nil && box!.size == CGSize(width: 16, height: 8) && box!.position == CGPoint(x: 10, y: 20) && box!.scene === scene)
    // The loaded scene is a working scene: it can be presented and drawn.
    let sceneView = SKView(frame: NSRect(x: 0, y: 0, width: 320, height: 240))
    sceneView.presentScene(scene!)
    precondition(scene!.view === sceneView)

    // A reference node holds the content of the file it names.
    let reference = SKReferenceNode(url: nodeURL)
    precondition(reference.children.count == 1 && reference.children[0].children.map { $0.name } == ["a", "b"], "\(reference.children)")
    let byName = SKReferenceNode(fileNamed: directory.appendingPathComponent("Main.sks").path)
    precondition(byName.children.count == 1 && byName.children[0].children.count == 2)
    precondition(SKReferenceNode(fileNamed: "NoSuchFile").children.isEmpty)
}

// Audio and video nodes.
do {
    // Observed on macOS 27.0.1: positional by default, and a player node even for a missing file.
    let audio = SKAudioNode(fileNamed: "NoSuchSound.wav")
    precondition(audio.autoplayLooped && audio.isPositional && audio.avAudioNode is AVAudioPlayerNode)
    audio.autoplayLooped = false
    audio.isPositional = false
    precondition(!audio.autoplayLooped && !audio.isPositional)
    precondition(SKAudioNode().avAudioNode == nil && SKAudioNode(avAudioNode: nil).avAudioNode == nil)
    let wav = FileManager.default.temporaryDirectory.appendingPathComponent("skcontent-\(getpid()).wav")
    var header = Data("RIFF".utf8)
    let samples = 800
    func le32(_ v: UInt32) -> Data { withUnsafeBytes(of: v.littleEndian) { Data($0) } }
    func le16(_ v: UInt16) -> Data { withUnsafeBytes(of: v.littleEndian) { Data($0) } }
    header += le32(UInt32(36 + samples * 2))
    header += Data("WAVEfmt ".utf8)
    header += le32(16)
    header += le16(1)
    header += le16(1)
    header += le32(8000)
    header += le32(16000)
    header += le16(2)
    header += le16(16)
    header += Data("data".utf8)
    header += le32(UInt32(samples * 2))
    header += Data(count: samples * 2)
    try! header.write(to: wav)
    defer { try? FileManager.default.removeItem(at: wav) }
    let sound = SKAudioNode(url: wav)
    precondition(sound.autoplayLooped && sound.avAudioNode is AVAudioPlayerNode)
    let engineNode = AVAudioPlayerNode()
    let given = SKAudioNode(avAudioNode: engineNode)
    precondition(given.avAudioNode === engineNode)
    let audioScene = SKScene(size: CGSize(width: 20, height: 20))
    precondition(audioScene.audioEngine === audioScene.audioEngine)
    precondition(audioScene.audioEngine.attachedNodes.contains { $0 is AVAudioEnvironmentNode })
    let holder = SKNode()
    holder.position = CGPoint(x: 10, y: 20)
    holder.setScale(2)
    audioScene.addChild(holder)
    sound.position = CGPoint(x: 5, y: 5)
    holder.addChild(sound)
    audioScene.addChild(given)
    let audioView = SKView(frame: NSRect(x: 0, y: 0, width: 20, height: 20))
    audioView.presentScene(audioScene)
    let renderSelector = NSSelectorFromString("sk_renderFrameAtTime:")
    typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
    let renderFrame = unsafeBitCast(audioView.method(for: renderSelector), to: RenderFrame.self)
    for step in 0..<3 { renderFrame(audioView, renderSelector, Double(step) * 0.1) }
    // Both engine nodes join the scene's engine and feed its environment node.
    let audioEngine = audioScene.audioEngine
    for node in [sound.avAudioNode!, engineNode] {
        precondition(node.engine === audioEngine)
        precondition(audioEngine.outputConnectionPoints(for: node, outputBus: 0).contains { $0.node is AVAudioEnvironmentNode })
    }
    // The node's place in the scene, and its volume, pan and rate (held to 0.5...2), set the player's mixing.
    let mixing = sound.avAudioNode as! AVAudioPlayerNode
    precondition(mixing.position.x == 20 && mixing.position.y == 30)
    sound.run(.group([.changeVolume(to: 0.25, duration: 0), .stereoPan(to: -0.5, duration: 0), .changePlaybackRate(to: 5, duration: 0)]))
    for step in 3..<6 { renderFrame(audioView, renderSelector, Double(step) * 0.1) }
    precondition(mixing.volume == 0.25 && mixing.pan == -0.5 && mixing.rate == 2, "mixing \(mixing.volume) \(mixing.pan) \(mixing.rate)")
    // A node that leaves the scene takes its engine node out of the engine.
    given.removeFromParent()
    for step in 6..<8 { renderFrame(audioView, renderSelector, Double(step) * 0.1) }
    precondition(engineNode.engine == nil && mixing.engine === audioEngine)

    // Video: a tiny movie of red frames.
    let movie = FileManager.default.temporaryDirectory.appendingPathComponent("skcontent-\(getpid()).mov")
    try? FileManager.default.removeItem(at: movie)
    defer { try? FileManager.default.removeItem(at: movie) }
    var wrote = false
    if let writer = try? AVAssetWriter(outputURL: movie, fileType: .mov) {
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 32, AVVideoHeightKey: 16])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: 32, kCVPixelBufferHeightKey as String: 16])
        if writer.canAdd(input) {
            writer.add(input)
            writer.startWriting()
            writer.startSession(atSourceTime: .zero)
            for frame in 0..<30 {
                var buffer: CVPixelBuffer?
                CVPixelBufferCreate(nil, 32, 16, kCVPixelFormatType_32BGRA, nil, &buffer)
                guard let buffer else { break }
                CVPixelBufferLockBaseAddress(buffer, [])
                let base = CVPixelBufferGetBaseAddress(buffer)!.assumingMemoryBound(to: UInt8.self)
                for pixel in 0..<(CVPixelBufferGetBytesPerRow(buffer) / 4 * 16) { base[pixel * 4] = 0; base[pixel * 4 + 1] = 0; base[pixel * 4 + 2] = 255; base[pixel * 4 + 3] = 255 }
                CVPixelBufferUnlockBaseAddress(buffer, [])
                while !input.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.005) }
                adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(frame), timescale: 15))
            }
            input.markAsFinished()
            let done = DispatchSemaphore(value: 0)
            writer.finishWriting { done.signal() }
            done.wait()
            wrote = writer.status == .completed
        }
    }
    let video = SKVideoNode(url: movie)
    precondition(video.size == .zero && video.anchorPoint == CGPoint(x: 0.5, y: 0.5))
    let player = AVPlayer()
    precondition(SKVideoNode(avPlayer: player).size == .zero)
    precondition(SKVideoNode(videoFileNamed: "NoSuchVideo.mov").size == .zero)
    let sized = SKVideoNode(url: movie)
    sized.size = CGSize(width: 64, height: 32)
    precondition(sized.size == CGSize(width: 64, height: 32))
    if wrote {
        let videoScene = SKScene(size: CGSize(width: 64, height: 32))
        videoScene.addChild(video)
        video.position = CGPoint(x: 32, y: 16)
        let videoView = SKView(frame: NSRect(x: 0, y: 0, width: 64, height: 32))
        videoView.presentScene(videoScene)
        video.play()
        let draw = unsafeBitCast(videoView.method(for: renderSelector), to: RenderFrame.self)
        var shown = false
        for step in 0..<80 where !shown {
            draw(videoView, renderSelector, 10 + Double(step) * 0.05)
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))
            shown = video.size == CGSize(width: 32, height: 16)
        }
        precondition(shown, "the video node took the movie's size, got \(video.size)")
        let frame = videoView.texture(from: videoScene, crop: CGRect(x: 0, y: 0, width: 64, height: 32))!
        let middle = contentPixel(frame, 32, 16)
        precondition(middle[0] > 200 && middle[1] < 60 && middle[2] < 60, "video frame \(middle)")
        video.pause()
    }
}

// Rendering a scene into a Metal target.
do {
    if let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() {
        let rendered = SKScene(size: CGSize(width: 16, height: 16))
        rendered.backgroundColor = SKColor(red: 1, green: 0, blue: 0, alpha: 1)
        let patch = SKSpriteNode(color: SKColor(red: 0, green: 1, blue: 0, alpha: 1), size: CGSize(width: 8, height: 8))
        patch.position = CGPoint(x: 4, y: 12)
        rendered.addChild(patch)
        let renderer = SKRenderer(device: device)
        renderer.scene = rendered
        precondition(renderer.scene === rendered)
        renderer.update(atTime: 0)
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 16, height: 16, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = device.hasUnifiedMemory ? .shared : .managed
        let target = device.makeTexture(descriptor: descriptor)!
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = target
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        pass.colorAttachments[0].storeAction = .store
        let buffer = queue.makeCommandBuffer()!
        renderer.render(withViewport: CGRect(x: 0, y: 0, width: 16, height: 16), commandBuffer: buffer, renderPassDescriptor: pass)
        if !device.hasUnifiedMemory { let blit = buffer.makeBlitCommandEncoder()!; blit.synchronize(resource: target); blit.endEncoding() }
        buffer.commit()
        buffer.waitUntilCompleted()
        var bytes = [UInt8](repeating: 0, count: 16 * 16 * 4)
        target.getBytes(&bytes, bytesPerRow: 64, from: MTLRegionMake2D(0, 0, 16, 16), mipmapLevel: 0)
        // Blue, green, red, alpha: the background is red, the top-left patch green.
        precondition(Array(bytes[(15 * 16 + 15) * 4 ..< (15 * 16 + 15) * 4 + 4]) == [0, 0, 255, 255], "background \(bytes[(15 * 16 + 15) * 4 ..< (15 * 16 + 15) * 4 + 4])")
        precondition(Array(bytes[(2 * 16 + 2) * 4 ..< (2 * 16 + 2) * 4 + 4]) == [0, 255, 0, 255], "patch \(bytes[(2 * 16 + 2) * 4 ..< (2 * 16 + 2) * 4 + 4])")
    }
}

// Archiving keeps physics body and range values; audio engine nodes reach the scene's engine.
do {
    let body = SKPhysicsBody(circleOfRadius: 5)
    body.friction = 0.25; body.restitution = 0.5; body.categoryBitMask = 6; body.mass = 3
    let data = try NSKeyedArchiver.archivedData(withRootObject: body, requiringSecureCoding: true)
    let back = try NSKeyedUnarchiver.unarchivedObject(ofClass: SKPhysicsBody.self, from: data)!
    precondition(back.friction == 0.25 && back.restitution == 0.5 && back.categoryBitMask == 6 && abs(back.mass - 3) < 0.001)
    let range = SKRange(lowerLimit: 1, upperLimit: 4)
    let rangeBack = try NSKeyedUnarchiver.unarchivedObject(ofClass: SKRange.self, from: NSKeyedArchiver.archivedData(withRootObject: range, requiringSecureCoding: true))!
    precondition(rangeBack.lowerLimit == 1 && rangeBack.upperLimit == 4)
    let host = SKScene(size: CGSize(width: 10, height: 10))
    let mixer = AVAudioMixerNode()
    host.addChild(SKAudioNode(avAudioNode: mixer))
    let audioView = SKView(frame: NSRect(x: 0, y: 0, width: 10, height: 10))
    audioView.presentScene(host)
    precondition(host.audioEngine.attachedNodes.contains(mixer))
}

// Custom shaders run on the CPU renderer: a flat color, a gradient, a uniform, and a source that does not compile.
do {
    func shaderPixels(_ source: String, uniforms: [SKUniform] = []) -> SKTexture {
        let shaderScene = SKScene(size: CGSize(width: 8, height: 8))
        shaderScene.backgroundColor = SKColor(red: 0, green: 0, blue: 1, alpha: 1)
        let sprite = SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 8, height: 8))
        sprite.position = CGPoint(x: 4, y: 4)
        sprite.shader = SKShader(source: source, uniforms: uniforms)
        shaderScene.addChild(sprite)
        let shaderView = SKView(frame: NSRect(x: 0, y: 0, width: 8, height: 8))
        shaderView.presentScene(shaderScene)
        let selector = NSSelectorFromString("sk_renderFrameAtTime:")
        typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
        let renderFrame = unsafeBitCast(shaderView.method(for: selector), to: RenderFrame.self)
        renderFrame(shaderView, selector, 0)
        return shaderView.texture(from: shaderScene)!
    }
    let flat = shaderPixels("void main() { gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }")
    for (x, y) in [(0, 0), (4, 4), (7, 7)] {
        let pixel = texel(flat, x, y)
        precondition(pixel[0] < 4 && pixel[1] > 250 && pixel[2] < 4, "flat shader \(pixel) at \(x),\(y)")
    }
    // Texture coordinates run up the sprite and right along it.
    let gradient = shaderPixels("void main() { gl_FragColor = vec4(v_tex_coord.x, v_tex_coord.y, 0.0, 1.0); }")
    let top = texel(gradient, 0, 0), bottom = texel(gradient, 7, 7)
    precondition(top[0] < 30 && top[1] > 220, "gradient top-left \(top)")
    precondition(bottom[0] > 220 && bottom[1] < 30, "gradient bottom-right \(bottom)")
    let tinted = shaderPixels("void main() { gl_FragColor = vec4(tint, 1.0); }",
                              uniforms: [SKUniform(name: "tint", vectorFloat3: vector_float3(1, 0.5, 0))])
    let tintPixel = texel(tinted, 4, 4)
    precondition(tintPixel[0] > 250 && abs(tintPixel[1] - 128) < 4 && tintPixel[2] < 4, "uniform shader \(tintPixel)")
    // A source that does not compile draws the sprite as it would without a shader.
    let broken = texel(shaderPixels("void main() { gl_FragColor = "), 4, 4)
    precondition(broken[0] > 250 && broken[1] < 4 && broken[2] < 4, "broken shader \(broken)")
}

// MARK: SKLabelNode truncation
// Frames recorded from the system's label (Helvetica 20, a width of 150, numberOfLines 2): a head, middle or
// tail truncating paragraph style makes one line about as wide as the limit, clipping makes one unbroken line,
// word wrapping makes three, and the plain lineBreakMode property changes nothing.
do {
    func attributedLabel(_ text: String, _ mode: NSLineBreakMode, lines: Int = 2, width: CGFloat = 150) -> SKLabelNode {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = mode
        let label = SKLabelNode(attributedText: NSAttributedString(string: text, attributes: [.font: NSFont(name: "Helvetica", size: 20)!, .foregroundColor: NSColor.white, .paragraphStyle: style]))
        label.numberOfLines = lines
        label.preferredMaxLayoutWidth = width
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .top
        return label
    }
    let long = "The quick brown fox jumps over the lazy dog and more words here"
    let lineHeight = attributedLabel("Short", .byWordWrapping).frame.height
    for mode in [NSLineBreakMode.byTruncatingHead, .byTruncatingMiddle, .byTruncatingTail] {
        let frame = attributedLabel(long, mode).frame
        precondition(abs(frame.width - 150) <= 10 && abs(frame.height - lineHeight) <= 6, "truncated frame \(mode.rawValue) \(frame)")
        precondition(attributedLabel(long, mode, lines: 1).frame.width > 400, "a single line is never truncated")
        precondition(attributedLabel(long, mode, width: 0).frame.width > 400, "no width, no truncation")
        precondition(abs(attributedLabel("Short", mode).frame.width - 50) <= 6, "short text is left alone")
    }
    let clipped = attributedLabel(long, .byClipping).frame
    precondition(clipped.width > 400 && abs(clipped.height - lineHeight) <= 6, "clipped frame \(clipped)")
    let wrapped = attributedLabel(long, .byWordWrapping).frame
    precondition(wrapped.width <= 152 && wrapped.height > lineHeight * 2, "wrapped frame \(wrapped)")
    let paragraphs = attributedLabel("Line one is quite long indeed\nSecond line also long enough here", .byTruncatingTail, lines: 3, width: 120).frame
    precondition(abs(paragraphs.height - lineHeight * 2) <= 8 && paragraphs.width <= 126, "each paragraph is a line: \(paragraphs)")

    let plain = SKLabelNode(fontNamed: "Helvetica")
    plain.fontSize = 20
    plain.text = long
    plain.numberOfLines = 2
    plain.preferredMaxLayoutWidth = 150
    let before = plain.frame
    plain.lineBreakMode = .byTruncatingHead
    precondition(plain.frame == before && plain.lineBreakMode == .byTruncatingHead, "the lineBreakMode property does not change the layout")

    // Drawn pixels stay inside the width, ellipsis included.
    let view = SKView(frame: NSRect(x: 0, y: 0, width: 400, height: 100))
    let scene = SKScene(size: CGSize(width: 400, height: 100))
    scene.backgroundColor = .black
    let drawn = attributedLabel(long, .byTruncatingTail)
    drawn.position = CGPoint(x: 20, y: 50)
    scene.addChild(drawn)
    view.presentScene(scene)
    let renderSelector = NSSelectorFromString("sk_renderFrameAtTime:")
    typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
    unsafeBitCast(view.method(for: renderSelector), to: RenderFrame.self)(view, renderSelector, 0)
    let image = view.texture(from: scene)!.cgImage()
    var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
    let context = CGContext(data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let scale = image.width / 400
    var maxX = -1
    for y in 0 ..< image.height { for x in 0 ..< image.width where pixels[(y * image.width + x) * 4] > 60 { maxX = max(maxX, x) } }
    precondition(maxX >= 0 && maxX / scale <= 20 + 150 + 4, "drawn ink ends at \(maxX / scale)")
}

// MARK: SK3DNode
// The node draws a SceneKit scene it finds at run time, so the test builds one through the Objective-C
// runtime too. Without SceneKit only the defaults and the blank picture are checked.
do {
    let plain = SK3DNode(viewportSize: CGSize(width: 50, height: 40))
    precondition(plain.frame == CGRect(x: -25, y: -20, width: 50, height: 40), "centered on its position: \(plain.frame)")
    precondition(!plain.isPlaying && !plain.loops && plain.sceneTime == 0 && plain.autoenablesDefaultLighting)
    // Swift cannot see the members whose types are SceneKit's, so they are reached by selector.
    typealias HitTest = @convention(c) (AnyObject, Selector, CGPoint, AnyObject?) -> NSArray
    let hitSelector = NSSelectorFromString("hitTest:options:")
    func hitTest(_ node: SK3DNode, _ point: CGPoint) -> NSArray { unsafeBitCast(node.method(for: hitSelector), to: HitTest.self)(node, hitSelector, point, nil) }
    precondition(hitTest(plain, .zero).count == 0)
    precondition(plain.projectPoint(vector_float3(1, 2, 3)) == vector_float3(0, 0, 0) && plain.unprojectPoint(vector_float3(1, 2, 3)) == vector_float3(0, 0, 0))
    plain.viewportSize = CGSize(width: 10, height: 10)
    precondition(plain.frame == CGRect(x: -5, y: -5, width: 10, height: 10))
    precondition(SK3DNode().viewportSize == CGSize(width: 1, height: 1))

    let host = SKView(frame: NSRect(x: 0, y: 0, width: 200, height: 100))
    let hostScene = SKScene(size: CGSize(width: 200, height: 100))
    let backdrop = SKSpriteNode(color: .green, size: CGSize(width: 200, height: 100))
    backdrop.position = CGPoint(x: 100, y: 50)
    backdrop.zPosition = -1
    hostScene.addChild(backdrop)
    hostScene.addChild(plain)
    plain.position = CGPoint(x: 100, y: 50)
    plain.viewportSize = CGSize(width: 200, height: 100)
    host.presentScene(hostScene)
    let renderSelector = NSSelectorFromString("sk_renderFrameAtTime:")
    typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
    let render = unsafeBitCast(host.method(for: renderSelector), to: RenderFrame.self)
    func pixels(_ node: SKNode) -> (data: [UInt8], width: Int, height: Int) {
        let image = host.texture(from: node)!.cgImage()
        var data = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = CGContext(data: &data, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return (data, image.width, image.height)
    }
    render(host, renderSelector, 0)
    let blank = pixels(hostScene)
    precondition(blank.data[0] == 0 && blank.data[1] == 255 && blank.data[2] == 0, "a node without a scene draws nothing: \(Array(blank.data[0..<4])) \(blank.width)")

    if dlopen("/System/Library/Frameworks/SceneKit.framework/SceneKit", RTLD_NOW) != nil, let sceneClass = NSClassFromString("SCNScene") as? NSObject.Type,
       let nodeClass = NSClassFromString("SCNNode") as? NSObject.Type, let cameraClass = NSClassFromString("SCNCamera") as? NSObject.Type,
       let boxClass = NSClassFromString("SCNBox") {
        func vector(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> NSValue {
            var value = (x, y, z)
            return NSValue(bytes: &value, objCType: "{SCNVector3=ddd}")
        }
        typealias MakeBox = @convention(c) (AnyClass, Selector, CGFloat, CGFloat, CGFloat, CGFloat) -> AnyObject
        let makeBox = unsafeBitCast(boxClass.method(for: NSSelectorFromString("boxWithWidth:height:length:chamferRadius:")), to: MakeBox.self)
        let scene = sceneClass.init()
        let camera = nodeClass.init()
        camera.setValue(cameraClass.init(), forKey: "camera")
        camera.setValue(vector(0, 0, 10), forKey: "position")
        let box = nodeClass.init()
        let geometry = makeBox(boxClass, NSSelectorFromString("boxWithWidth:height:length:chamferRadius:"), 2, 2, 2, 0)
        (geometry.value(forKeyPath: "firstMaterial.diffuse") as AnyObject).setValue(NSColor.red, forKey: "contents")
        box.setValue(geometry, forKey: "geometry")
        box.setValue("box", forKey: "name")
        box.setValue(vector(2, 1, 0), forKey: "position")
        let root = scene.value(forKey: "rootNode") as AnyObject
        _ = root.perform(NSSelectorFromString("addChildNode:"), with: camera)
        _ = root.perform(NSSelectorFromString("addChildNode:"), with: box)
        let node = SK3DNode(viewportSize: CGSize(width: 200, height: 100))
        node.position = CGPoint(x: 100, y: 50)
        node.setValue(scene, forKey: "scnScene")
        node.setValue(camera, forKey: "pointOfView")
        plain.removeFromParent()
        hostScene.addChild(node)

        // The scene is drawn upright: the box, up and to the right of the axis, is in the upper right of the node.
        render(host, renderSelector, 1)
        let picture = pixels(hostScene)
        var sumX = 0, sumY = 0, count = 0
        for y in 0 ..< picture.height { for x in 0 ..< picture.width {
            let o = (y * picture.width + x) * 4
            if picture.data[o] > 100 && picture.data[o + 1] < 80 && picture.data[o + 2] < 80 { sumX += x; sumY += y; count += 1 }
        } }
        precondition(count > 100, "the box is drawn red (\(count) pixels)")
        precondition(sumX / count > picture.width / 2 && sumY / count < picture.height / 2, "upright, to the right: \(sumX / count), \(sumY / count) in \(picture.width) x \(picture.height)")

        // QUIRK: projections are in pixels of the picture, from the bottom left, y up.
        let scale = Float(NSScreen.main?.backingScaleFactor ?? 1)
        let center = node.projectPoint(vector_float3(0, 0, 0))
        precondition(abs(center.x - 100 * scale) < 1.5 && abs(center.y - 50 * scale) < 1.5, "origin projects to the middle: \(center)")
        let boxPoint = node.projectPoint(vector_float3(2, 1, 0))
        precondition(boxPoint.x > center.x + 10 && boxPoint.y > center.y + 5, "up and right: \(boxPoint)")
        let back = node.unprojectPoint(boxPoint)
        precondition(abs(back.x - 2) < 0.05 && abs(back.y - 1) < 0.05, "unproject undoes project: \(back)")
        let hits = hitTest(node, CGPoint(x: CGFloat(boxPoint.x), y: CGFloat(boxPoint.y)))
        precondition(hits.count > 0 && ((hits[0] as AnyObject).value(forKey: "node") as AnyObject).value(forKey: "name") as? String == "box")
        precondition(hitTest(node, CGPoint(x: CGFloat(boxPoint.x), y: CGFloat(100 * scale * 2 - boxPoint.y) - 1)).count == 0, "the y axis is not flipped")

        // Time: a node that plays moves the scene's clock with the frames and wraps at the scene's end when it loops.
        precondition(node.sceneTime == 0, "paused scene time stays")
        render(host, renderSelector, 2)
        precondition(node.sceneTime == 0)
        node.isPlaying = true
        render(host, renderSelector, 2.5)
        render(host, renderSelector, 3.0)
        precondition(abs(node.sceneTime - 1.0) < 0.001, "time advances while playing: \(node.sceneTime)")
        let endKey = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "SCNSceneEndTimeAttributeKey")!.assumingMemoryBound(to: NSString.self).pointee
        _ = scene.perform(NSSelectorFromString("setAttribute:forKey:"), with: NSNumber(value: 1.5), with: endKey)
        node.loops = true
        render(host, renderSelector, 4.0)
        precondition(abs(node.sceneTime - 0.5) < 0.001, "a looping scene wraps at its end: \(node.sceneTime)")
        node.isPlaying = false
        let frozen = node.sceneTime
        render(host, renderSelector, 10)
        precondition(node.sceneTime == frozen)
    }
}

// Texture filtering, the effect node's filter centering and the debug overlays, end to end through a view.
@MainActor func shownPixels(_ view: SKView) -> (data: [UInt8], width: Int, height: Int) {
    let image = view.layer!.contents as! CGImage
    var data = [UInt8](repeating: 0, count: image.width * image.height * 4)
    let context = CGContext(data: &data, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    return (data, image.width, image.height)
}
MainActor.assumeIsolated {
    let selector = NSSelectorFromString("sk_renderFrameAtTime:")
    typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
    var clock = 0.0
    func draw(_ view: SKView) {
        let render = unsafeBitCast(view.method(for: selector), to: RenderFrame.self)
        clock += 1.0 / 60
        render(view, selector, clock)
    }

    // A two pixel texture stretched over eight pixels: nearest keeps a hard edge, linear ramps across it.
    for mode in [SKTextureFilteringMode.nearest, .linear] {
        let texture = SKTexture(data: Data([0, 0, 0, 255, 255, 255, 255, 255]), size: CGSize(width: 2, height: 1))
        precondition(texture.filteringMode == .linear, "linear by default")
        texture.filteringMode = mode
        precondition(texture.filteringMode == mode)
        let scene = SKScene(size: CGSize(width: 8, height: 2))
        scene.anchorPoint = .zero
        let sprite = SKSpriteNode(texture: texture, size: CGSize(width: 8, height: 2))
        sprite.anchorPoint = .zero
        scene.addChild(sprite)
        let view = SKView(frame: NSRect(x: 0, y: 0, width: 8, height: 2))
        view.presentScene(scene)
        draw(view)
        let shown = shownPixels(view)
        let row = (0..<8).map { Int(shown.data[$0 * 4]) }
        if mode == .nearest {
            precondition(row[0...3].allSatisfy { $0 < 3 } && row[4...7].allSatisfy { $0 > 252 }, "nearest keeps a hard edge: \(row)")
        } else {
            precondition(row[3] > 40 && row[3] < 140 && row[4] > 115 && row[4] < 215, "linear blends across the edge: \(row)")
            // Changing the mode after the sprite has the texture takes effect on the next frame.
            texture.filteringMode = .nearest
            draw(view)
            let again = shownPixels(view)
            let hard = (0..<8).map { Int(again.data[$0 * 4]) }
            precondition(hard[3] < 3 && hard[4] > 252, "a change reaches sprites already drawing the texture: \(hard)")
        }
    }
    // A custom shader samples linearly even from a nearest texture, as observed on macOS 27.0.1.
    do {
        let texture = SKTexture(data: Data([0, 0, 0, 255, 255, 255, 255, 255]), size: CGSize(width: 2, height: 1))
        texture.filteringMode = .nearest
        let scene = SKScene(size: CGSize(width: 8, height: 2))
        scene.anchorPoint = .zero
        let sprite = SKSpriteNode(texture: texture, size: CGSize(width: 8, height: 2))
        sprite.anchorPoint = .zero
        sprite.shader = SKShader(source: "void main() { gl_FragColor = texture2D(u_texture, v_tex_coord); }")
        scene.addChild(sprite)
        let view = SKView(frame: NSRect(x: 0, y: 0, width: 8, height: 2))
        view.presentScene(scene)
        draw(view)
        let row = (0..<8).map { Int(shownPixels(view).data[$0 * 4]) }
        precondition(row[3] > 40 && row[3] < 140 && row[4] > 115 && row[4] < 215, "shaders blend across the edge: \(row)")
    }
    // usesMipmaps is kept and changes nothing drawn: a striped 64-texel texture shrunk eightfold
    // draws the same either way (observed through SKView.texture(from:) and SKRenderer on macOS 27.0.1).
    do {
        @MainActor func stripes(mipmapped: Bool) -> [UInt8] {
            var bytes = [UInt8](repeating: 255, count: 64 * 64 * 4)
            for y in 0..<64 { for x in 0..<64 where x % 8 != 1 { for c in 0..<3 { bytes[(y * 64 + x) * 4 + c] = 0 } } }
            let texture = SKTexture(data: Data(bytes), size: CGSize(width: 64, height: 64))
            texture.usesMipmaps = mipmapped
            precondition(texture.usesMipmaps == mipmapped)
            let scene = SKScene(size: CGSize(width: 8, height: 8))
            scene.anchorPoint = .zero
            let sprite = SKSpriteNode(texture: texture, size: CGSize(width: 8, height: 8))
            sprite.anchorPoint = .zero
            scene.addChild(sprite)
            let view = SKView(frame: NSRect(x: 0, y: 0, width: 8, height: 8))
            view.presentScene(scene)
            draw(view)
            return shownPixels(view).data
        }
        precondition(stripes(mipmapped: true) == stripes(mipmapped: false), "usesMipmaps changes nothing drawn")
    }
    // A texture made from another keeps its filtering mode.
    let nearestSource = SKTexture(data: Data([255, 0, 0, 255]), size: CGSize(width: 1, height: 1))
    nearestSource.filteringMode = .nearest
    precondition(nearestSource.generatingNormalMap().filteringMode == .nearest)

    // The filter's centering is kept, and a node draws the same either way.
    do {
        @MainActor func effectPixels(centered: Bool) -> [UInt8] {
            let scene = SKScene(size: CGSize(width: 40, height: 40))
            scene.anchorPoint = .zero
            let effect = SKEffectNode()
            effect.filter = CIFilter(name: "CIGaussianBlur", parameters: ["inputRadius": 2])
            effect.shouldCenterFilter = centered
            precondition(effect.shouldCenterFilter == centered)
            effect.position = CGPoint(x: 20, y: 20)
            let child = SKSpriteNode(color: .red, size: CGSize(width: 10, height: 10))
            child.position = CGPoint(x: 8, y: -5)
            effect.addChild(child)
            scene.addChild(effect)
            let view = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
            view.presentScene(scene)
            draw(view)
            return shownPixels(view).data
        }
        precondition(effectPixels(centered: true) == effectPixels(centered: false), "centering the filter does not move the picture")
    }

    // Debug overlays on a view: counters at the bottom-right, outlines and field regions in teal.
    do {
        @MainActor func overlaid(_ configure: (SKView) -> Void) -> (data: [UInt8], width: Int, height: Int) {
            let scene = SKScene(size: CGSize(width: 200, height: 100))
            scene.anchorPoint = .zero
            scene.backgroundColor = .black
            let box = SKSpriteNode(color: .black, size: CGSize(width: 40, height: 20))
            box.position = CGPoint(x: 100, y: 50)
            box.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 20))
            box.physicsBody?.affectedByGravity = false
            scene.addChild(box)
            let field = SKFieldNode.radialGravityField()
            field.position = CGPoint(x: 40, y: 50)
            field.region = SKRegion(radius: 25)
            scene.addChild(field)
            let view = SKView(frame: NSRect(x: 0, y: 0, width: 200, height: 100))
            view.presentScene(scene)
            configure(view)
            draw(view)
            return shownPixels(view)
        }
        func differences(_ a: (data: [UInt8], width: Int, height: Int), _ b: (data: [UInt8], width: Int, height: Int)) -> [(x: Int, y: Int)] {
            (0..<(a.width * a.height)).filter { Array(a.data[$0 * 4 ..< $0 * 4 + 4]) != Array(b.data[$0 * 4 ..< $0 * 4 + 4]) }.map { ($0 % a.width, $0 / a.width) }
        }
        let plain = overlaid { _ in }
        precondition(differences(plain, overlaid { _ in }).isEmpty, "no overlay, no change")
        let counted = overlaid { $0.showsNodeCount = true }
        let changed = differences(plain, counted)
        precondition(!changed.isEmpty && changed.allSatisfy { $0.x > 200 / 2 && $0.y > 100 / 2 }, "counters stay in the bottom-right half")
        precondition(changed.map(\.x).max()! <= 200 - 11, "text ends inside the right margin")
        let physics = overlaid { $0.showsPhysics = true }
        let outline = differences(plain, physics)
        precondition(outline.count > 100 && outline.allSatisfy { $0.x >= 78 && $0.x <= 122 && $0.y >= 38 && $0.y <= 62 }, "the body's outline: \(outline.count)")
        let fields = overlaid { $0.showsFields = true }
        let spokes = differences(plain, fields)
        precondition(spokes.count > 50 && spokes.allSatisfy { $0.x >= 13 && $0.x <= 67 && $0.y >= 22 && $0.y <= 78 }, "the field's region: \(spokes.count)")
        let fps = overlaid { $0.showsFPS = true }
        precondition(differences(plain, fps).isEmpty, "the first frame has no frame rate to show yet")
    }
}

// SKRenderer draws the counters, outlines and fields over its picture.
do {
    if let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() {
        func rendered(_ configure: (SKRenderer) -> Void) -> [UInt8] {
            let scene = SKScene(size: CGSize(width: 200, height: 100))
            scene.anchorPoint = .zero
            scene.backgroundColor = .black
            let box = SKSpriteNode(color: .black, size: CGSize(width: 40, height: 20))
            box.position = CGPoint(x: 100, y: 50)
            box.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: 20))
            scene.addChild(box)
            let renderer = SKRenderer(device: device)
            renderer.scene = scene
            configure(renderer)
            renderer.update(atTime: 0)
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: 200, height: 100, mipmapped: false)
            descriptor.usage = [.renderTarget, .shaderRead]
            descriptor.storageMode = device.hasUnifiedMemory ? .shared : .managed
            let target = device.makeTexture(descriptor: descriptor)!
            let pass = MTLRenderPassDescriptor()
            pass.colorAttachments[0].texture = target
            pass.colorAttachments[0].loadAction = .clear
            pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
            pass.colorAttachments[0].storeAction = .store
            let buffer = queue.makeCommandBuffer()!
            renderer.render(withViewport: CGRect(x: 0, y: 0, width: 200, height: 100), commandBuffer: buffer, renderPassDescriptor: pass)
            if !device.hasUnifiedMemory { let blit = buffer.makeBlitCommandEncoder()!; blit.synchronize(resource: target); blit.endEncoding() }
            buffer.commit()
            buffer.waitUntilCompleted()
            var bytes = [UInt8](repeating: 0, count: 200 * 100 * 4)
            target.getBytes(&bytes, bytesPerRow: 800, from: MTLRegionMake2D(0, 0, 200, 100), mipmapLevel: 0)
            return bytes
        }
        func changedPixels(_ a: [UInt8], _ b: [UInt8]) -> [(x: Int, y: Int)] {
            (0..<20000).filter { Array(a[$0 * 4 ..< $0 * 4 + 4]) != Array(b[$0 * 4 ..< $0 * 4 + 4]) }.map { ($0 % 200, $0 / 200) }
        }
        let plain = rendered { _ in }
        let counted = changedPixels(plain, rendered { $0.showsNodeCount = true })
        precondition(!counted.isEmpty && counted.allSatisfy { $0.x > 100 && $0.y > 50 } && counted.map(\.x).max()! <= 189, "counters at the bottom-right")
        let outline = changedPixels(plain, rendered { $0.showsPhysics = true })
        precondition(outline.count > 100 && outline.allSatisfy { $0.x >= 78 && $0.x <= 122 && $0.y >= 38 && $0.y <= 62 }, "outline: \(outline.count)")
        precondition(changedPixels(plain, rendered { _ in }).isEmpty)
    }
}

// MARK: Texture velocity fields, joint reactions and 3D rotation of transform nodes

MainActor.assumeIsolated {
    // A velocity field reads its texture's red and green channels: a byte c is (c - 127) / 127 meters a second,
    // at 150 points to the meter, from the texel at the middle of the texture, wherever the body is. As observed on macOS 27.0.1.
    @MainActor func textureField(_ red: UInt8, _ green: UInt8, side: Int = 4, strength: Float = 1) -> (SKFieldNode, PhysicsHarness) {
        var bytes = [UInt8]()
        for _ in 0 ..< side * side { bytes += [red, green, 128, 255] }
        let field = SKFieldNode.velocityField(with: SKTexture(data: Data(bytes), size: CGSize(width: side, height: side)))
        field.strength = strength
        field.position = CGPoint(x: 200, y: 200)
        let harness = PhysicsHarness(gravity: .zero)
        harness.scene.addChild(field)
        return (field, harness)
    }
    @MainActor func settledVelocity(_ red: UInt8, _ green: UInt8, side: Int = 4, strength: Float = 1, at point: CGPoint = CGPoint(x: 200, y: 200)) -> CGVector {
        let (_, harness) = textureField(red, green, side: side, strength: strength)
        let ball = ballNode(radius: 2, at: point)
        ball.physicsBody!.linearDamping = 0
        ball.physicsBody!.collisionBitMask = 0
        harness.scene.addChild(ball)
        harness.step(0.1)
        return ball.physicsBody!.velocity
    }
    let low = settledVelocity(0, 64)
    precondition(close(low.dx, -150, 0.5) && close(low.dy, -74.4, 0.5), "texel bytes 0 and 64: \(low)")
    let high = settledVelocity(192, 255)
    precondition(close(high.dx, 76.8, 0.5) && close(high.dy, 151.2, 0.5), "texel bytes 192 and 255: \(high)")
    let far = settledVelocity(192, 64, at: CGPoint(x: 20, y: 380))
    precondition(close(far.dx, 76.8, 0.5) && close(far.dy, -74.4, 0.5), "the texture does not vary with position: \(far)")
    let doubled = settledVelocity(192, 64, strength: 2)
    precondition(close(doubled.dx, 307.1, 1) && close(doubled.dy, -297.6, 1), "strength acts twice: \(doubled)")
    let reversed = settledVelocity(192, 64, strength: -1)
    precondition(close(reversed.dx, 76.8, 0.5), "a negative strength does not turn it: \(reversed)")

    // The property reads nil, a texture set on a vector field takes over from the direction, and nil gives it back.
    let (made, _) = textureField(255, 255)
    precondition(made.texture == nil && made.direction.x == .greatestFiniteMagnitude)
    let vectorHarness = PhysicsHarness(gravity: .zero)
    let vectorField = SKFieldNode.velocityField(withVector: vector_float3(0.5, 0, 0))
    vectorField.position = CGPoint(x: 200, y: 200)
    vectorHarness.scene.addChild(vectorField)
    let drifter = ballNode(radius: 2, at: CGPoint(x: 200, y: 200))
    drifter.physicsBody!.linearDamping = 0
    vectorHarness.scene.addChild(drifter)
    vectorHarness.step(0.1)
    precondition(close(drifter.physicsBody!.velocity.dx, 75, 0.5) && close(drifter.physicsBody!.velocity.dy, 0, 0.5))
    var bytes = [UInt8]()
    for _ in 0 ..< 16 { bytes += [255, 127, 128, 255] }
    vectorField.texture = SKTexture(data: Data(bytes), size: CGSize(width: 4, height: 4))
    precondition(vectorField.texture == nil)
    vectorHarness.step(0.1)
    precondition(close(drifter.physicsBody!.velocity.dx, 151.2, 0.5) && close(drifter.physicsBody!.velocity.dy, 0, 0.5), "texture velocity: \(drifter.physicsBody!.velocity)")
    vectorField.texture = nil
    vectorHarness.step(0.1)
    precondition(close(drifter.physicsBody!.velocity.dx, 75, 0.5), "direction again: \(drifter.physicsBody!.velocity)")

    // A joint's reaction is the impulse of a 1/120 s step in newtons: a ten-point circle held still by a joint
    // reads its weight (0.0136834) over 120, and its torque about the anchor reads the same over the anchor's arm in meters.
    @MainActor func hangingReaction(_ joint: (SKPhysicsBody, SKPhysicsBody) -> SKPhysicsJoint, gravity: CGFloat) -> (CGVector, CGFloat) {
        let harness = PhysicsHarness(gravity: CGVector(dx: 0, dy: gravity))
        let anchor = ballNode(radius: 5, at: CGPoint(x: 200, y: 300))
        anchor.physicsBody!.isDynamic = false
        anchor.physicsBody!.collisionBitMask = 0
        let weight = ballNode(radius: 10, at: CGPoint(x: 230, y: 300))
        weight.physicsBody!.collisionBitMask = 0
        harness.scene.addChild(anchor)
        harness.scene.addChild(weight)
        let made = joint(anchor.physicsBody!, weight.physicsBody!)
        harness.scene.physicsWorld.add(made)
        harness.step(0.2)
        return (made.reactionForce, made.reactionTorque)
    }
    let fixedReaction = hangingReaction({ SKPhysicsJointFixed.joint(withBodyA: $0, bodyB: $1, anchor: CGPoint(x: 215, y: 300)) }, gravity: -9.8)
    precondition(close(fixedReaction.0.dy, 0.0011403, 1e-6) && abs(fixedReaction.0.dx) < 2e-5, "fixed joint force \(fixedReaction.0)")
    precondition(close(fixedReaction.1, 0.00011403, 2e-6), "fixed joint torque \(fixedReaction.1)")
    let doubleGravity = hangingReaction({ SKPhysicsJointFixed.joint(withBodyA: $0, bodyB: $1, anchor: CGPoint(x: 215, y: 300)) }, gravity: -19.6)
    precondition(close(doubleGravity.0.dy, 0.0022806, 4e-5), "twice the gravity \(doubleGravity.0)")
    let hung = PhysicsHarness(gravity: CGVector(dx: 0, dy: -9.8))
    let pinAnchor = ballNode(radius: 5, at: CGPoint(x: 200, y: 300))
    pinAnchor.physicsBody!.isDynamic = false
    pinAnchor.physicsBody!.collisionBitMask = 0
    let bob = ballNode(radius: 10, at: CGPoint(x: 200, y: 240))
    bob.physicsBody!.collisionBitMask = 0
    hung.scene.addChild(pinAnchor)
    hung.scene.addChild(bob)
    let pin = SKPhysicsJointPin.joint(withBodyA: pinAnchor.physicsBody!, bodyB: bob.physicsBody!, anchor: CGPoint(x: 200, y: 300))
    hung.scene.physicsWorld.add(pin)
    hung.step(0.2)
    precondition(close(pin.reactionForce.dy, 0.0011403, 2e-5) && abs(pin.reactionTorque) < 2e-5, "pin \(pin.reactionForce) \(pin.reactionTorque)")

    // A transform node shows its children as seen straight on, with no perspective. As observed on macOS 27.0.1:
    // turned about x its children are as tall as the cosine of the angle, about y as wide, and about z alone
    // it turns the other way, clockwise, with the rotation matrix's transpose.
    @MainActor func seen(x: CGFloat = 0, y: CGFloat = 0, z: CGFloat = 0, scale: (CGFloat, CGFloat) = (1, 1)) -> (CGPoint, CGPoint) {
        let node = SKTransformNode()
        let child = SKNode()
        node.addChild(child)
        let scene = SKScene(size: CGSize(width: 400, height: 400))
        scene.addChild(node)
        node.xRotation = x; node.yRotation = y; node.zRotation = z
        node.xScale = scale.0; node.yScale = scale.1
        let o = child.convert(.zero, to: scene)
        let ex = child.convert(CGPoint(x: 1, y: 0), to: scene), ey = child.convert(CGPoint(x: 0, y: 1), to: scene)
        return (CGPoint(x: ex.x - o.x, y: ex.y - o.y), CGPoint(x: ey.x - o.x, y: ey.y - o.y))
    }
    let tilted = seen(x: 0.7854)
    precondition(close(tilted.0.x, 1, 1e-3) && close(tilted.0.y, 0, 1e-3) && close(tilted.1.x, 0, 1e-3) && close(tilted.1.y, 0.7071, 1e-3), "x rotation \(tilted)")
    let swung = seen(y: 0.7854)
    precondition(close(swung.0.x, 0.7071, 1e-3) && close(swung.1.y, 1, 1e-3), "y rotation \(swung)")
    let spun = seen(z: 0.5236)
    precondition(close(spun.0.x, 0.8660, 1e-3) && close(spun.0.y, -0.5, 1e-3) && close(spun.1.x, 0.5, 1e-3) && close(spun.1.y, 0.8660, 1e-3), "z rotation \(spun)")
    let both = seen(x: 0.7854, y: 0.7854)
    precondition(close(both.0.x, 0.7071, 1e-3) && close(both.0.y, 0.5, 1e-3) && close(both.1.x, 0, 1e-3) && close(both.1.y, 0.7071, 1e-3), "x and y \(both)")
    let all = seen(x: 0.7854, y: 0.3, z: 0.5, scale: (2, 3))
    precondition(close(all.0.x, 1.6768, 2e-3) && close(all.0.y, -0.4669, 2e-3) && close(all.1.x, 0.9160, 2e-3) && close(all.1.y, 2.1622, 2e-3), "turned and scaled \(all)")

    // Drawn, a 100 by 60 box on a node turned a quarter turn about y is 71 wide, and its center is where the child puts it.
    let rotatedHost = PhysicsHarness(gravity: .zero)
    rotatedHost.scene.backgroundColor = .clear
    let turnedNode = SKTransformNode()
    turnedNode.position = CGPoint(x: 200, y: 200)
    let box = SKSpriteNode(color: .red, size: CGSize(width: 100, height: 60))
    box.position = CGPoint(x: 40, y: 30)
    turnedNode.addChild(box)
    rotatedHost.scene.addChild(turnedNode)
    turnedNode.yRotation = 0.7853981634
    let turnedFrame = turnedNode.calculateAccumulatedFrame()
    precondition(close(turnedFrame.width, 70.71, 0.05) && close(turnedFrame.height, 60, 0.05) && close(turnedFrame.minX, 192.93, 0.05), "frame \(turnedFrame)")
    turnedNode.xRotation = 0.7853981634
    let centre = box.convert(.zero, to: rotatedHost.scene)
    precondition(close(centre.x, 228.28, 0.05) && close(centre.y, 241.21, 0.05), "center \(centre)")
}

// MARK: - Probes of drawn pictures

/// The mean place, in points from the center of a 200 by 200 point snapshot (y up), of the opaque pixels near a color, or nil.
func centroid(of node: SKNode, near color: [Int], crop: CGRect = CGRect(x: -100, y: -100, width: 200, height: 200)) -> CGPoint? {
    let texture = snapshot(node, crop: crop)
    let image = texture.cgImage()
    let bytes = CFDataGetBytePtr(image.dataProvider!.data)!
    let scale = CGFloat(image.width) / crop.width
    var sumX = 0.0, sumY = 0.0, count = 0.0
    for y in 0..<image.height {
        for x in 0..<image.width {
            let i = y * image.bytesPerRow + x * 4
            if bytes[i + 3] > 250 && (0..<3).allSatisfy({ abs(Int(bytes[i + $0]) - color[$0]) < 40 }) {
                sumX += Double(x); sumY += Double(y); count += 1
            }
        }
    }
    guard count > 0 else { return nil }
    return CGPoint(x: crop.minX + sumX / count / scale, y: crop.maxY - sumY / count / scale)
}

// SKTransformNode draws without perspective, as the matrix's upper-left part transposed.
// Four colored quarters of a 80 by 40 box show where each part of the node goes.
do {
    func quarters(_ node: SKNode) {
        let parts: [(SKColor, CGFloat, CGFloat)] = [(.red, -20, 10), (.green, 20, 10), (.blue, -20, -10), (.yellow, 20, -10)]
        for (color, x, y) in parts {
            let part = SKSpriteNode(color: color, size: CGSize(width: 40, height: 20))
            part.position = CGPoint(x: x, y: y)
            node.addChild(part)
        }
    }
    let colors = [[255, 0, 0], [0, 255, 0], [0, 0, 255], [255, 255, 0]]
    // QUIRK: (x, y, z) -> where the four parts land; measured from the system on macOS 27.0.1.
    let observed: [((CGFloat, CGFloat, CGFloat), [(CGFloat, CGFloat)])] = [
        ((1, 0, 0), [(-20.0, 5.4), (20.0, 5.4), (-20.0, -5.4), (20.0, -5.4)]),
        ((0, 0, 0.5), [(-12.8, 18.4), (22.3, -0.8), (-22.3, 0.8), (12.8, -18.4)]),
        ((1, 1, 0), [(-10.8, -8.8), (10.8, 19.6), (-10.8, -19.6), (10.8, 8.8)]),
    ]
    for (angles, places) in observed {
        let node = SKTransformNode()
        node.xRotation = angles.0; node.yRotation = angles.1; node.zRotation = angles.2
        quarters(node)
        for (index, color) in colors.enumerated() {
            let found = centroid(of: node, near: color)
            precondition(found != nil && close(found!.x, places[index].0, 1.0) && close(found!.y, places[index].1, 1.0),
                         "transform \(angles) part \(index) at \(String(describing: found)), expected \(places[index])")
        }
    }
    // The node's own scale applies after the turn, as the system draws it: x scale 2, y scale 0.5, turned 0.5 about z.
    let scaled = SKTransformNode()
    scaled.zRotation = 0.5; scaled.xScale = 2; scaled.yScale = 0.5
    quarters(scaled)
    let red = centroid(of: scaled, near: [255, 0, 0])
    precondition(red != nil && close(red!.x, -25.5, 1.0) && close(red!.y, 9.2, 1.0), "scaled turned node: \(String(describing: red))")
}

// A velocity field made from a texture reads a texture given to it later instead (measured from the system on macOS 27.0.1).
MainActor.assumeIsolated {
    func grid(_ red: UInt8, _ green: UInt8) -> SKTexture {
        var bytes: [UInt8] = []
        for _ in 0 ..< 4 { bytes += [red, green, 0, 255] }
        return SKTexture(data: Data(bytes), size: CGSize(width: 2, height: 2), flipped: false)
    }
    let field = SKFieldNode.velocityField(with: grid(192, 64))
    field.texture = grid(255, 127)
    let harness = PhysicsHarness(gravity: .zero)
    let body = ballNode(at: CGPoint(x: 210, y: 200))
    body.physicsBody!.linearDamping = 0
    harness.scene.addChild(body)
    field.position = CGPoint(x: 200, y: 200)
    harness.scene.addChild(field)
    harness.step(0.1)
    let changed = body.physicsBody!.velocity
    precondition(close(changed.dx, 151.2, 1) && close(changed.dy, 0, 1), "swapped texture: \(changed)")
}


// MARK: Physics archives, loaded joints, body factories, impulse actions and transformed velocity fields

// What the system writes and reads, observed on macOS 27.0.1 with NSKeyedArchiver.
MainActor.assumeIsolated {
    func root(_ object: Any) -> (fields: [String: Any], objects: [Any], className: String) {
        let data = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let plist = try! PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any]
        let objects = plist["$objects"] as! [Any]
        func index(_ value: Any?) -> Int { Int("\(value!)".split(separator: "=").last!.trimmingCharacters(in: CharacterSet(charactersIn: " }")))! }
        let fields = objects[index((plist["$top"] as! [String: Any])["root"])] as! [String: Any]
        let info = objects[index(fields["$class"])] as! [String: Any]
        return (fields, objects, info["$classname"] as! String)
    }
    func roundTrip<T: NSObject & NSSecureCoding>(_ object: T) -> T {
        try! NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true))!
    }

    // A body is written as a PKPhysicsBody under PhysicsKit's keys; its mass comes back from its density.
    let circle = SKPhysicsBody(circleOfRadius: 10, center: CGPoint(x: 2, y: 3))
    circle.friction = 0.5; circle.restitution = 0.7; circle.linearDamping = 0.3; circle.angularDamping = 0.4
    circle.categoryBitMask = 5; circle.collisionBitMask = 6; circle.contactTestBitMask = 7; circle.fieldBitMask = 8
    circle.charge = 2; circle.velocity = CGVector(dx: 11, dy: 12); circle.angularVelocity = 1.25
    circle.affectedByGravity = false; circle.allowsRotation = false; circle.pinned = true; circle.usesPreciseCollisionDetection = true
    circle.density = 3
    let written = root(circle)
    precondition(written.className == "PKPhysicsBody", written.className)
    let f = written.fields
    precondition(f["_shapeType"] as? Int == 1 && f["_radius"] as? Double == 10 && f["mass"] == nil, "\(f)")
    precondition(f["allowRotation"] as? Bool == false && f["needsContinuousCollsionDetection"] as? Bool == true && f["pinned"] as? Bool == true)
    precondition(f["intersectionTestBitMask"] as? Int == 7 && f["density"] as? Double == 3 && f["dynamic"] as? Bool == true)
    precondition(SKPhysicsBody(rectangleOf: CGSize(width: 20, height: 30)).isDynamic && root(SKPhysicsBody(rectangleOf: CGSize(width: 20, height: 30))).fields["categoryBitMask"] as? Int == -1)
    let back = roundTrip(circle)
    precondition(close(back.area, circle.area, 1e-6) && close(back.mass, circle.mass, 1e-5) && back.density == 3, "\(back.area) \(back.mass)")
    precondition(close(back.friction, 0.5, 1e-6) && close(back.restitution, 0.7, 1e-6) && close(back.linearDamping, 0.3, 1e-6) && close(back.angularDamping, 0.4, 1e-6))
    precondition(back.categoryBitMask == 5 && back.collisionBitMask == 6 && back.contactTestBitMask == 7 && back.fieldBitMask == 8 && back.charge == 2)
    precondition(back.velocity == CGVector(dx: 11, dy: 12) && back.angularVelocity == 1.25)
    precondition(!back.affectedByGravity && !back.allowsRotation && back.pinned && back.usesPreciseCollisionDetection && back.isDynamic)
    // A body set to a mass keeps it through its density.
    let heavy = SKPhysicsBody(rectangleOf: CGSize(width: 20, height: 10))
    heavy.mass = 3
    precondition(close(roundTrip(heavy).mass, 3, 1e-4))
    // Edges, paths and bodies of several come back with their shapes.
    let edge = SKPhysicsBody(edgeFrom: CGPoint(x: 1, y: 2), to: CGPoint(x: 3, y: 4))
    precondition(root(edge).fields["_shapeType"] as? Int == 4 && roundTrip(edge).area == 0 && roundTrip(edge).isDynamic)
    let triangle = CGMutablePath()
    triangle.move(to: .zero); triangle.addLine(to: CGPoint(x: 30, y: 0)); triangle.addLine(to: CGPoint(x: 0, y: 30)); triangle.closeSubpath()
    let polygon = SKPhysicsBody(polygonFrom: triangle)
    precondition(root(polygon).fields["_shapeType"] as? Int == 3 && close(roundTrip(polygon).area, polygon.area, 1e-6))
    let several = SKPhysicsBody(bodies: [SKPhysicsBody(circleOfRadius: 30, center: CGPoint(x: 15, y: 6)), SKPhysicsBody(rectangleOf: CGSize(width: 4, height: 4))])
    let severalFields = root(several).fields
    precondition(severalFields["_shapeType"] as? Int == 7 && severalFields["_compoundBodyCount"] as? Int == 2, "\(severalFields)")
    precondition(severalFields["$0"] != nil && severalFields["$3"] != nil, "the parts are filed without keys")
    // Read without secure coding, every part comes back; a secure archive keeps the parts before the first polygon.
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: NSKeyedArchiver.archivedData(withRootObject: several, requiringSecureCoding: false))
    unarchiver.requiresSecureCoding = false
    let insecure = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as! SKPhysicsBody
    precondition(close(insecure.area, several.area, 1e-5), "\(insecure.area) \(several.area)")
    precondition(close(roundTrip(several).area, SKPhysicsBody(circleOfRadius: 30).area, 1e-5), "\(roundTrip(several).area)")
    let circleAndEdge = SKPhysicsBody(bodies: [SKPhysicsBody(circleOfRadius: 30, center: CGPoint(x: 15, y: 6)), SKPhysicsBody(edgeFrom: .zero, to: CGPoint(x: 5, y: 0))])
    precondition(close(roundTrip(circleAndEdge).area, circleAndEdge.area, 1e-5))

    // A range is written as its two limits and reads zeros where they are missing.
    let range = root(SKRange(lowerLimit: 1.5, upperLimit: 7))
    precondition(range.className == "SKRange" && range.fields["_lowerLimit"] as? Double == 1.5 && range.fields["_upperLimit"] as? Double == 7, "\(range.fields)")
    let open = roundTrip(SKRange.withNoLimits())
    precondition(open.lowerLimit == -.greatestFiniteMagnitude && open.upperLimit == .greatestFiniteMagnitude)
    let emptyArchiver = NSKeyedArchiver(requiringSecureCoding: false)
    emptyArchiver.finishEncoding()
    let empty = SKRange(coder: try! NSKeyedUnarchiver(forReadingFrom: emptyArchiver.encodedData))!
    precondition(empty.lowerLimit == 0 && empty.upperLimit == 0)
}

// Body factories as the system builds them (observed on macOS 27.0.1).
MainActor.assumeIsolated {
    // A polygon or edge chain from a path of several subpaths takes the first.
    let two = CGMutablePath()
    two.addRect(CGRect(x: 0, y: 0, width: 30, height: 30))
    two.addRect(CGRect(x: 50, y: 50, width: 15, height: 15))
    precondition(close(SKPhysicsBody(polygonFrom: two).area, 0.04, 1e-5), "\(SKPhysicsBody(polygonFrom: two).area)")
    let lines = CGMutablePath()
    lines.move(to: .zero); lines.addLine(to: CGPoint(x: 10, y: 0))
    lines.move(to: CGPoint(x: 0, y: 20)); lines.addLine(to: CGPoint(x: 10, y: 20))
    let harness = PhysicsHarness(size: CGSize(width: 100, height: 100), gravity: .zero)
    let chain = SKNode()
    chain.physicsBody = SKPhysicsBody(edgeChainFrom: lines)
    harness.scene.addChild(chain)
    precondition(harness.scene.physicsWorld.body(alongRayStart: CGPoint(x: 5, y: 10), end: CGPoint(x: 5, y: -5)) != nil)
    precondition(harness.scene.physicsWorld.body(alongRayStart: CGPoint(x: 5, y: 30), end: CGPoint(x: 5, y: 15)) == nil)
    // A body of several takes the first body's density, friction and restitution, and nothing else of it.
    let first = SKPhysicsBody(circleOfRadius: 10)
    first.density = 4; first.friction = 0.9; first.restitution = 0.8; first.linearDamping = 0.7; first.categoryBitMask = 3; first.isDynamic = false
    let combined = SKPhysicsBody(bodies: [first, SKPhysicsBody(circleOfRadius: 10)])
    precondition(combined.density == 4 && close(combined.friction, 0.9, 1e-6) && close(combined.restitution, 0.8, 1e-6), "\(combined.density)")
    precondition(close(combined.linearDamping, 0.1, 1e-6) && combined.categoryBitMask == 0xFFFF_FFFF && combined.isDynamic)
    precondition(close(combined.mass, 4 * combined.area, 1e-6))
}

// Torque and angular impulse actions work in SpriteKit's units, as the body's own methods do.
MainActor.assumeIsolated {
    let harness = PhysicsHarness(gravity: .zero)
    let spun = ballNode(at: CGPoint(x: 100, y: 200))
    spun.physicsBody!.angularDamping = 0
    let direct = ballNode(at: CGPoint(x: 300, y: 200))
    direct.physicsBody!.angularDamping = 0
    harness.scene.addChild(spun)
    harness.scene.addChild(direct)
    // Small values keep the spin under the engine's limit of a quarter turn a step.
    spun.run(SKAction.applyAngularImpulse(0.001, duration: 0.1))
    direct.physicsBody!.applyAngularImpulse(0.001)
    harness.step(0.2)
    let viaAction = spun.physicsBody!.angularVelocity, viaBody = direct.physicsBody!.angularVelocity
    precondition(close(viaBody, 32.229, 0.1) && close(viaAction, viaBody, 0.5), "\(viaAction) \(viaBody)")
    let torqued = ballNode(at: CGPoint(x: 200, y: 300))
    torqued.physicsBody!.angularDamping = 0
    harness.scene.addChild(torqued)
    torqued.run(SKAction.applyTorque(0.001, duration: 0.5))
    harness.step(0.6)
    // A torque of 0.001 newton-meters for half a second is an angular impulse of 0.0005.
    precondition(close(torqued.physicsBody!.angularVelocity, viaBody / 2, 1), "\(torqued.physicsBody!.angularVelocity)")
}

// A scene loaded from a file gets the file's joints, joining the loaded nodes' bodies.
MainActor.assumeIsolated {
    func uid(_ value: Int) -> [String: Int] { ["CF$UID": value] }
    func classInfo(_ name: String) -> [String: Any] { ["$classname": name, "$classes": [name, "NSObject"]] }
    let objects: [Any] = [
        "$null",
        ["$class": uid(2), "Scene_bounds": "{{0, 0}, {400, 400}}", "_anchorPoint": "{0, 0}", "_scaleMode": 0, "_children": [uid(3), uid(4)], "_physicsWorld": uid(8)] as [String: Any],
        classInfo("SKScene"),
        ["$class": uid(5), "_name": "a", "_position": "{100, 200}", "_PKPhysicsBody": uid(6)] as [String: Any],
        ["$class": uid(5), "_name": "b", "_position": "{130, 200}", "_PKPhysicsBody": uid(7)] as [String: Any],
        classInfo("SKNode"),
        ["$class": uid(9), "_shapeType": 1, "_radius": 5, "_p0": "{0, 0}", "dynamic": false] as [String: Any],
        ["$class": uid(9), "_shapeType": 1, "_radius": 5, "_p0": "{0, 0}", "dynamic": true] as [String: Any],
        ["$class": uid(10), "gravity": "{0, -9.8}", "speedMultiplier": 1, "_joints": uid(11)] as [String: Any],
        classInfo("PKPhysicsBody"),
        classInfo("PKPhysicsWorld"),
        ["$class": uid(12), "NS.objects": [uid(13)]] as [String: Any],
        classInfo("NSArray"),
        ["$class": uid(14), "_bodyA": uid(6), "_bodyB": uid(7), "_anchor": "{100, 200}", "enableLimits": false, "frictionTorque": 0] as [String: Any],
        classInfo("PKPhysicsJointRevolute"),
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: ["$archiver": "NSKeyedArchiver", "$version": 100_000, "$top": ["root": uid(1)], "$objects": objects] as [String: Any], format: .xml, options: 0)
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("SKJointScene-\(getpid()).sks")
    try! data.write(to: url)
    defer { try? FileManager.default.removeItem(at: url) }
    guard let scene = SKScene(fileNamed: url.path) else { preconditionFailure("the joint scene did not load") }
    let a = scene.childNode(withName: "a")!, b = scene.childNode(withName: "b")!
    let joints = b.physicsBody!.joints
    precondition(joints.count == 1 && joints[0] is SKPhysicsJointPin, "\(joints)")
    precondition(joints[0].bodyA === a.physicsBody && joints[0].bodyB === b.physicsBody)
    // The pin holds the body on its circle around the anchor as it swings down.
    let view = SKView(frame: NSRect(x: 0, y: 0, width: 400, height: 400))
    let render = unsafeBitCast(view.method(for: NSSelectorFromString("sk_renderFrameAtTime:")), to: (@convention(c) (AnyObject, Selector, Double) -> Void).self)
    view.presentScene(scene)
    for frame in 0 ..< 60 { render(view, NSSelectorFromString("sk_renderFrameAtTime:"), Double(frame) / 60) }
    let offset = CGVector(dx: b.position.x - 100, dy: b.position.y - 200)
    precondition(close(hypot(offset.dx, offset.dy), 30, 1.5) && b.position.y < 195, "\(b.position)")
}

// A velocity field's node turn and scale leave a vector's velocity alone, and a texture's velocity grows with
// the node's area (observed on macOS 27.0.1 with fields turned a quarter turn and scaled by 2).
MainActor.assumeIsolated {
    @MainActor func drift(_ field: SKFieldNode) -> CGVector {
        let harness = PhysicsHarness(gravity: .zero)
        field.position = CGPoint(x: 200, y: 200)
        harness.scene.addChild(field)
        let ball = ballNode(radius: 2, at: CGPoint(x: 205, y: 200))
        ball.physicsBody!.linearDamping = 0
        ball.physicsBody!.collisionBitMask = 0
        harness.scene.addChild(ball)
        harness.step(0.1)
        return ball.physicsBody!.velocity
    }
    let vector = SKFieldNode.velocityField(withVector: vector_float3(1, 0, 0))
    vector.zRotation = .pi / 2
    vector.setScale(2)
    let steady = drift(vector)
    precondition(close(steady.dx, 150, 0.5) && close(steady.dy, 0, 0.5), "vector field: \(steady)")
    var bytes = [UInt8]()
    for _ in 0 ..< 16 { bytes += [254, 127, 128, 255] }
    let textured = SKFieldNode.velocityField(with: SKTexture(data: Data(bytes), size: CGSize(width: 4, height: 4)))
    textured.zRotation = .pi / 2
    textured.setScale(2)
    let grown = drift(textured)
    precondition(close(grown.dx, 600, 2) && close(grown.dy, 0, 1), "texture field: \(grown)")
}

// SKAction durations, speeds and copies, as recorded from the system's on macOS 27: a duration
// set later sticks, reads back whatever the speed, and changes how long the action runs.
do {
    let move = SKAction.moveBy(x: 20, y: 0, duration: 2)
    precondition(move.duration == 2)
    move.duration = 4
    move.speed = 2
    precondition(move.duration == 4 && move.speed == 2, "duration \(move.duration)")
    let copy = move.copy() as! SKAction
    precondition(copy !== move && copy.duration == 4 && copy.speed == 2 && copy.timingMode == .linear)
    move.timingMode = .easeIn
    precondition(copy.timingMode == .linear && move.timingMode == .easeIn)
    let sequence = SKAction.sequence([.wait(forDuration: 1), .wait(forDuration: 3)])
    precondition(sequence.duration == 4)
    sequence.duration = 8
    precondition(sequence.duration == 8)
    let negative = SKAction.wait(forDuration: 1)
    negative.duration = -3
    precondition(negative.duration == -3)
    precondition(SKAction.repeatForever(.wait(forDuration: 1)).duration == 0)
    precondition(SKAction.playSoundFileNamed("no such sound", waitForCompletion: true).duration == 0)

    // A two-second move given a duration of one second is done after one second.
    let scene = SKScene(size: CGSize(width: 40, height: 40))
    let mover = SKNode()
    scene.addChild(mover)
    let quick = SKAction.moveBy(x: 20, y: 0, duration: 2)
    quick.duration = 1
    mover.run(quick)
    let view = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
    view.presentScene(scene)
    let renderer = unsafeBitCast(view.method(for: NSSelectorFromString("sk_renderFrameAtTime:")), to: Render.self)
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 0)
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 0.5)
    precondition(close(mover.position.x, 10, 0.5), "half way: \(mover.position.x)")
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 1)
    precondition(close(mover.position.x, 20, 0.5) && !mover.hasActions(), "done: \(mover.position.x)")
}

// SKKeyframeSequence archives its keyframes and modes under the keys the system's uses, and reads them back.
do {
    let sequence = SKKeyframeSequence(keyframeValues: [0.0, 10.0], times: [0, 1])
    sequence.interpolationMode = .step
    sequence.repeatMode = .loop
    let data = try! NSKeyedArchiver.archivedData(withRootObject: sequence, requiringSecureCoding: true)
    let objects = (try! PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any])["$objects"] as! [Any]
    let root = objects.compactMap { $0 as? [String: Any] }.first { $0["_values"] != nil }!
    precondition(root["_times"] != nil && root["_interpolationMode"] as? Int == 3 && root["_repeatMode"] as? Int == 2)
    let back = try! NSKeyedUnarchiver.unarchivedObject(ofClass: SKKeyframeSequence.self, from: data)!
    precondition(back.count() == 2 && back.interpolationMode == .step && back.repeatMode == .loop)
    precondition((back.sample(atTime: 0.5) as? NSNumber)?.doubleValue == 0 && back.getKeyframeTime(for: 1) == 1)
    // Values that are neither numbers nor colors sample to nothing.
    precondition(SKKeyframeSequence(keyframeValues: ["a", "b"], times: [0, 1]).sample(atTime: 0.5) == nil)
}

// A duration set on a sequence reads back but does not change how long it runs (observed on macOS 27).
do {
    let scene = SKScene(size: CGSize(width: 40, height: 40))
    let mover = SKNode()
    scene.addChild(mover)
    let steps = SKAction.sequence([.moveBy(x: 10, y: 0, duration: 1), .moveBy(x: 10, y: 0, duration: 1)])
    steps.duration = 1
    precondition(steps.duration == 1)
    mover.run(steps)
    let view = SKView(frame: NSRect(x: 0, y: 0, width: 40, height: 40))
    view.presentScene(scene)
    let renderer = unsafeBitCast(view.method(for: NSSelectorFromString("sk_renderFrameAtTime:")), to: Render.self)
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 0)
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 1)
    precondition(close(mover.position.x, 10, 0.5) && mover.hasActions(), "after one second: \(mover.position.x)")
    renderer(view, NSSelectorFromString("sk_renderFrameAtTime:"), 2)
    precondition(close(mover.position.x, 20, 0.5) && !mover.hasActions(), "after two: \(mover.position.x)")
}

// scaleToSize: changes a sprite's scale, not its size, as recorded from the system on macOS 27.
do {
    let sprite = SKSpriteNode(color: .red, size: CGSize(width: 10, height: 20))
    sprite.xScale = 2
    sprite.scale(to: CGSize(width: 30, height: 10))
    precondition(sprite.xScale == 3 && sprite.yScale == 0.5, "scale \(sprite.xScale) \(sprite.yScale)")
    precondition(sprite.frame == CGRect(x: -15, y: -5, width: 30, height: 10), "frame \(sprite.frame)")
    let empty = SKSpriteNode(color: .red, size: .zero)
    empty.scale(to: CGSize(width: 30, height: 10))
    precondition(empty.xScale == 1 && empty.yScale == 1)
}

// A new scene fills its view, whichever initializer made it.
precondition(SKScene(size: CGSize(width: 1, height: 1)).scaleMode == .fill && SKScene().scaleMode == .fill)

// A warp geometry set on a sprite reaches what is drawn: this grid squeezes the sprite into its left half.
do {
    let sprite = SKSpriteNode(color: SKColor(red: 1, green: 0, blue: 0, alpha: 1), size: CGSize(width: 8, height: 8))
    let plain = snapshot(sprite)
    precondition(texel(plain, 6, 4)[0] > 200, "unwarped \(texel(plain, 6, 4))")
    let squeezed: [SIMD2<Float>] = [[0, 0], [0.5, 0], [0, 1], [0.5, 1]]
    let grid = SKWarpGeometryGrid(columns: 1, rows: 1, sourcePositions: [], destinationPositions: squeezed)
    sprite.warpGeometry = grid
    precondition(sprite.warpGeometry === grid)
    let warped = snapshot(sprite)
    precondition(texel(warped, 6, 4)[3] < 50 && texel(warped, 1, 4)[0] > 200, "warped \(texel(warped, 6, 4)) \(texel(warped, 1, 4))")
}

// What nodes, actions and the rest keep in archives.
MainActor.assumeIsolated { runArchiveTests() }
