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

// Texture atlases: a `.atlas` folder in the app's resources and a dictionary of images.
do {
    let folder = Bundle.main.bundleURL.appendingPathComponent("SKContentTest.atlas")
    try? FileManager.default.removeItem(at: folder)
    try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try! contentPNG(width: 4, height: 2, red: 255, green: 0, blue: 0).write(to: folder.appendingPathComponent("red.png"))
    try! contentPNG(width: 3, height: 3, red: 0, green: 0, blue: 255).write(to: folder.appendingPathComponent("blue.png"))
    try! contentPNG(width: 6, height: 6, red: 0, green: 255, blue: 0).write(to: folder.appendingPathComponent("green@2x.png"))
    defer { try? FileManager.default.removeItem(at: folder) }
    let atlas = SKTextureAtlas(named: "SKContentTest")
    precondition(atlas.textureNames.sorted() == ["blue", "green", "red"], "\(atlas.textureNames)")
    precondition(atlas.textureNamed("red").size() == CGSize(width: 4, height: 2))
    precondition(atlas.textureNamed("blue").size() == CGSize(width: 3, height: 3))
    precondition(contentPixel(atlas.textureNamed("red"), 3, 1) == [255, 0, 0, 255])
    precondition(contentPixel(atlas.textureNamed("blue"), 1, 1) == [0, 0, 255, 255])
    precondition(contentPixel(atlas.textureNamed("green"), 5, 5) == [0, 255, 0, 255])
    // A name the atlas does not hold gives the placeholder image.
    precondition(atlas.textureNamed("missing").size() == CGSize(width: 128, height: 128))
    precondition(SKTextureAtlas(named: "NoSuchAtlas").textureNames.isEmpty)
    var preloaded = false
    atlas.preload { preloaded = true }
    precondition(preloaded)
    var preloadError: Error?
    var preloadedAtlases: [SKTextureAtlas] = []
    SKTextureAtlas.preloadTextureAtlasesNamed(["SKContentTest", "NoSuchAtlas"]) { error, atlases in preloadError = error; preloadedAtlases = atlases }
    precondition(preloadError != nil && preloadedAtlases.count == 1)

    let image = NSImage(data: contentPNG(width: 5, height: 5, red: 9, green: 8, blue: 7))!
    let made = SKTextureAtlas(dictionary: ["five": image, "file": folder.appendingPathComponent("red.png")])
    precondition(made.textureNames == ["file", "five"])
    precondition(made.textureNamed("file").size() == CGSize(width: 4, height: 2))
    precondition(made.textureNamed("five").size().width >= 5)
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
    let audio = SKAudioNode(fileNamed: "NoSuchSound.wav")
    precondition(audio.autoplayLooped && !audio.isPositional)
    audio.autoplayLooped = false
    audio.isPositional = true
    precondition(!audio.autoplayLooped && audio.isPositional)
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
    sound.isPositional = false
    precondition(sound.autoplayLooped && sound.avAudioNode == nil)
    let engineNode = AVAudioPlayerNode()
    precondition(SKAudioNode(avAudioNode: engineNode).avAudioNode === engineNode)
    let audioScene = SKScene(size: CGSize(width: 20, height: 20))
    audioScene.addChild(sound)
    let audioView = SKView(frame: NSRect(x: 0, y: 0, width: 20, height: 20))
    audioView.presentScene(audioScene)
    let renderSelector = NSSelectorFromString("sk_renderFrameAtTime:")
    typealias RenderFrame = @convention(c) (AnyObject, Selector, Double) -> Void
    let renderFrame = unsafeBitCast(audioView.method(for: renderSelector), to: RenderFrame.self)
    for step in 0..<3 { renderFrame(audioView, renderSelector, Double(step) * 0.1) }
    precondition(sound.parent === audioScene)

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
