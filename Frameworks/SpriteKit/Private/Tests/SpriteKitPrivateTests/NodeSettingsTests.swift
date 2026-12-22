import SpriteCore
import SpriteGraph
import Testing
@testable import SpriteKitPrivate

@Test func shapeRadiiStayWithinHalfTheShorterSide() {
    #expect(ShapeGeometry.cornerRadius(5, width: 40, height: 20) == 5)
    #expect(ShapeGeometry.cornerRadius(15, width: 40, height: 20) == 10)
    #expect(ShapeGeometry.cornerRadius(-3, width: 40, height: 20) == 0)
}

@Test func shapesCenterOnTheOrigin() {
    #expect(ShapeGeometry.centeredOrigin(width: 10, height: 4) == (-5, -2))
    let offset = ShapeGeometry.centeringOffset(x: 10, y: -4, width: 20, height: 8)
    #expect(offset == (-20, 0))
}

// Line caps and joins use Core Graphics' codes; unknown codes give the default.
@Test func lineStylesMapThroughTheirCodes() {
    #expect(ShapeGeometry.lineCap(code: 0) == .butt)
    #expect(ShapeGeometry.lineCap(code: 1) == .round)
    #expect(ShapeGeometry.lineCap(code: 2) == .square)
    #expect(ShapeGeometry.lineCap(code: 9) == .butt)
    #expect(ShapeGeometry.lineJoin(code: 0) == .miter)
    #expect(ShapeGeometry.lineJoin(code: 1) == .round)
    #expect(ShapeGeometry.lineJoin(code: 2) == .bevel)
    #expect(ShapeGeometry.lineJoin(code: 9) == .bevel)
    for cap in [LineCap.butt, .round, .square] { #expect(ShapeGeometry.lineCap(code: ShapeGeometry.code(of: cap)) == cap) }
    for join in [LineJoin.miter, .round, .bevel] { #expect(ShapeGeometry.lineJoin(code: ShapeGeometry.code(of: join)) == join) }
    #expect(ShapeGeometry.width(-2) == 0)
    #expect(ShapeGeometry.width(1.5) == 1.5)
}

@Test func warpGridsHaveAVertexAtEveryCorner() {
    let layout = WarpGridLayout(columns: 2, rows: 1)
    #expect(layout.vertexCount == 6)
    #expect(layout.regularPositions == [[0, 0], [0.5, 0], [1, 0], [0, 1], [0.5, 1], [1, 1]])
    #expect(layout.accepts([]))
    #expect(layout.accepts(Array(repeating: .zero, count: 6)))
    #expect(!layout.accepts(Array(repeating: .zero, count: 4)))
}

@Test func warpGridsHaveAtLeastOneCell() {
    let layout = WarpGridLayout(columns: 0, rows: -3)
    #expect(layout.columns == 1 && layout.rows == 1)
    #expect(layout.regularPositions == [[0, 0], [1, 0], [0, 1], [1, 1]])
}

@MainActor @Test func emittersStartWithSpriteKitsValues() {
    let emitter = ParticleEmitter()
    EmitterSettings.applyDefaults(to: emitter)
    #expect(emitter.particleLifetime == 0)
    #expect(emitter.particleColorBlendFactor == 0)
    #expect(emitter.particleColor == Color(red: 1, green: 1, blue: 1, alpha: 0))
    #expect(emitter.emissionAngle == Float.pi / 2)
}

@Test func emitterValuesMapToTheEngine() {
    #expect(EmitterSettings.engineParticleSize(.zero) == nil)
    #expect(EmitterSettings.engineParticleSize(Vector2(4, 2)) == Vector2(4, 2))
    #expect(EmitterSettings.particleSize(engine: nil) == .zero)
    #expect(EmitterSettings.particleSize(engine: Vector2(3, 3)) == Vector2(3, 3))
    #expect(EmitterSettings.renderOrder(code: 0) == .oldestLast)
    #expect(EmitterSettings.renderOrder(code: 1) == ParticleEmitter.RenderOrder(rawValue: 1))
    #expect(EmitterSettings.renderOrder(code: 99) == .oldestLast)
    #expect(EmitterSettings.particlesToEmit(engine: -4) == 0)
    #expect(EmitterSettings.particlesToEmit(engine: 12) == 12)
}

// A sprite's center rectangle has y up; the engine's has y down.
@Test func spriteCenterRectsFlipVertically() {
    let engine = SpriteCenterRect.engine(x: 0.25, y: 0.125, width: 0.5, height: 0.25)
    #expect(engine == Rect(x: 0.25, y: 0.625, width: 0.5, height: 0.25))
    let back = SpriteCenterRect.sdk(engine)
    #expect(back.x == 0.25 && back.y == 0.125 && back.width == 0.5 && back.height == 0.25)
    #expect(SpriteCenterRect.engine(x: 0, y: 0, width: 1, height: 1) == Rect.unit)
}

// QUIRK pinned: scaling a sprite to a size sets the scale that shows its size at the target.
@Test func spritesScaleToASize() {
    #expect(SpriteSizing.scale(showing: Vector2(10, 20), at: Vector2(30, 10)) == Vector2(3, 0.5))
    #expect(SpriteSizing.scale(showing: Vector2(0, 20), at: Vector2(30, 10)) == nil)
    #expect(SpriteSizing.scale(showing: .zero, at: .zero) == nil)
}

// Scale mode codes follow the SDK's order; a new scene fills, where the engine's default does not.
@Test func sceneScaleModeCodesFollowTheSDKOrder() {
    #expect(SceneScaleModeCode.allCases.map(\.rawValue) == [0, 1, 2, 3])
    for code in SceneScaleModeCode.allCases { #expect(SceneScaleModeCode(code.engine) == code) }
    #expect(SceneScaleModeCode(code: 8) == .resizeFill)
    #expect(SceneScaleModeCode.initial.engine == .fill)
}
