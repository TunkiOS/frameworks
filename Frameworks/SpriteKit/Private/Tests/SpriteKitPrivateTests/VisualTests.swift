import SpriteCore
import SpriteGraph
import Testing
#if canImport(simd)
import simd
#endif
@testable import SpriteKitPrivate

// Values below come from black-box sampling of the system keyframe sequence on three
// keyframes, 0, 10 and 20 at times 0, 0.5 and 1.
@Test func keyframesInterpolateLinearlyAndClamp() {
    let sampler = KeyframeSampler(times: [0, 0.5, 1], values: [[0], [10], [20]])
    #expect(sampler.sample(at: 0.25) == [5])
    #expect(sampler.sample(at: 0.75) == [15])
    #expect(sampler.sample(at: 2) == [20])
    #expect(sampler.sample(at: -1) == [0])
}

@Test func keyframesStepAndSpline() {
    var sampler = KeyframeSampler(times: [0, 0.5, 1], values: [[0], [10], [20]], interpolation: .step)
    #expect(sampler.sample(at: 0.25) == [0])
    #expect(sampler.sample(at: 0.5) == [10])
    #expect(sampler.sample(at: 0.75) == [10])
    sampler.interpolation = .spline
    #expect(sampler.sample(at: 0.25) == [3.75])
    #expect(sampler.sample(at: 0.75) == [16.25])
}

@Test func keyframesLoop() {
    let sampler = KeyframeSampler(times: [0, 0.5, 1], values: [[0], [10], [20]], repeatMode: .loop)
    #expect(sampler.sample(at: 1.25) == [5])
    #expect(sampler.sample(at: 2.5) == [10])
    #expect(sampler.sample(at: -0.25) == [15])
}

@Test func keyframesOutOfOrderUseTheFirstEnclosingSegment() {
    // Keyframes added later with an earlier time are not sorted into place.
    let sampler = KeyframeSampler(times: [0, 1, 0.5], values: [[1], [2], [5]])
    #expect(sampler.sample(at: 0.5) == [1.5])
    #expect(sampler.sample(at: 0.25) == [1.25])
    #expect(KeyframeSampler(times: [], values: []).sample(at: 0) == nil)
}

@Test func keyframesInterpolateEveryComponent() {
    let sampler = KeyframeSampler(times: [0, 1], values: [[1, 0, 0, 1], [0, 0, 1, 1]])
    #expect(sampler.sample(at: 0.5) == [0.5, 0, 0.5, 1])
}

#if canImport(simd)
@Test func eulerAnglesRoundTripThroughTheMatrix() {
    let angles = SIMD3<Float>(0.5, 0.25, 0.3)
    let matrix = RotationMath.matrix(euler: angles)
    // Columns measured from the system's rotation matrix for these angles.
    #expect(abs(matrix.columns.0.x - 0.92563736) < 1e-5)
    #expect(abs(matrix.columns.0.y - 0.28633323) < 1e-5)
    #expect(abs(matrix.columns.0.z - -0.24740396) < 1e-5)
    #expect(abs(matrix.columns.1.z - 0.4645214) < 1e-5 && abs(matrix.columns.2.y - -0.39385015) < 1e-5)
    let back = RotationMath.euler(from: matrix)
    #expect(abs(back.x - 0.5) < 1e-5 && abs(back.y - 0.25) < 1e-5 && abs(back.z - 0.3) < 1e-5)
}

@Test func aQuarterTurnAboutZMakesTheSwappedAxes() {
    let matrix = simd_float3x3(columns: (SIMD3(0, 1, 0), SIMD3(-1, 0, 0), SIMD3(0, 0, 1)))
    let angles = RotationMath.euler(from: matrix)
    #expect(abs(angles.z - Float.pi / 2) < 1e-5 && abs(angles.x) < 1e-5 && abs(angles.y) < 1e-5)
}

@Test func aNodeTurnedAboutXAndYIsSeenOrthographically() {
    // Turned about y alone, a node is as wide as the cosine of the angle.
    let narrow = RotationMath.projection(RotationMath.matrix(euler: SIMD3(0, .pi / 3, 0)))
    #expect(abs(narrow.x.x - 0.5) < 1e-5 && abs(narrow.x.y) < 1e-5 && abs(narrow.y.y - 1) < 1e-5)
    // Facing away mirrors it.
    let behind = RotationMath.projection(RotationMath.matrix(euler: SIMD3(0, .pi, 0)))
    #expect(abs(behind.x.x + 1) < 1e-5 && abs(behind.y.y - 1) < 1e-5)
    // Turned about z alone the picture turns the other way, as measured from the system.
    let spun = RotationMath.projection(RotationMath.matrix(euler: SIMD3(0, 0, 0.5236)))
    #expect(abs(spun.x.x - 0.8660) < 1e-3 && abs(spun.x.y + 0.5) < 1e-3)
    // The unit vectors' images measured for angles of 0.7854, 0.3 and 0.5 about x, y and z.
    let all = RotationMath.projection(RotationMath.matrix(euler: SIMD3(0.7854, 0.3, 0.5)))
    #expect(abs(all.x.x - 0.8384) < 1e-3 && abs(all.x.y + 0.1556) < 1e-3)
    #expect(abs(all.y.x - 0.4580) < 1e-3 && abs(all.y.y - 0.7207) < 1e-3)
}
#endif

@Test func splinePassesThroughItsPoints() {
    let points: [Vector2] = [Vector2(0, 0), Vector2(10, 0), Vector2(10, 10)]
    let segments = SplineCurve.segments(through: points)
    #expect(segments.count == 2)
    #expect(segments.map { $0.end } == [Vector2(10, 0), Vector2(10, 10)])
    #expect(SplineCurve.segments(through: [Vector2(1, 1)]).isEmpty)
}

@Test func shelfPackerStartsANewRowWhenFull() {
    var packer = ShelfPacker(width: 10)
    #expect(packer.place(width: 6, height: 3) == (0, 0))
    #expect(packer.place(width: 3, height: 5) == (6, 0))
    #expect(packer.place(width: 4, height: 2) == (0, 5))
    #expect(packer.height == 7)
}

@Test func blurSpreadsAndKeepsEnergy() {
    var image = PixelBuffer(width: 9, height: 9)
    image[4, 4] = Color(red: 1, green: 1, blue: 1, alpha: 1)
    let blurred = BatchShading.blurred(image, sigma: 1)
    #expect(blurred[4, 4].alpha < 1 && blurred[4, 4].alpha > 0.1)
    #expect(blurred[5, 4].alpha > 0)
    let before = image.pixels.enumerated().filter { $0.offset % 4 == 3 }.map { Int($0.element) }.reduce(0, +)
    let after = blurred.pixels.enumerated().filter { $0.offset % 4 == 3 }.map { Int($0.element) }.reduce(0, +)
    #expect(abs(after - before) < 40)
}

@Test func lightFallsOffAwayFromTheLight() {
    let lighting = Lighting(ambient: Color(red: 0, green: 0, blue: 0), lights: [
        Lighting.Light(position: Vector2(10, 10), color: .white, falloffRadius: 5)], height: 10)
    let near = BatchShading.light(at: Vector2(10, 10), uv: .zero, lighting: lighting, normals: nil)
    let far = BatchShading.light(at: Vector2(60, 10), uv: .zero, lighting: lighting, normals: nil)
    #expect(near.x > 0.99)
    #expect(far.x < near.x / 4)
    let lit = BatchShading(.lit(lighting), source: nil)
    let shaded = lit.shade((1, 1, 1, 1), pixel: Vector2(10, 10), uv: .zero, target: Vector2(20, 20))
    #expect(shaded.red > 0.99)
}

@Test func shadowsAppearBehindCasters() {
    var casters = PixelBuffer(width: 20, height: 20)
    for y in 8..<12 { for x in 8..<12 { casters[x, y] = .white } }
    let casting = ShadowCasting(lightPosition: Vector2(0, 10), color: Color(red: 0, green: 0, blue: 0, alpha: 0.5),
                                casterBounds: Rect(x: 0, y: 0, width: 20, height: 20))
    #expect(BatchShading.isShadowed(Vector2(16, 10), by: casting, in: casters, target: Vector2(20, 20)))
    #expect(!BatchShading.isShadowed(Vector2(16, 3), by: casting, in: casters, target: Vector2(20, 20)))
}

@Test func colorFilterInvertsAPixel() {
    let invert = BatchShading(.filter(.color(ColorTransform(rows: [[-1, 0, 0, 0], [0, -1, 0, 0], [0, 0, -1, 0], [0, 0, 0, 1]], bias: [1, 1, 1, 0]))), source: nil)
    let result = invert.shade((1, 0, 0, 1), pixel: .zero, uv: .zero, target: Vector2(1, 1))
    #expect(result.red == 0 && result.green == 1 && result.blue == 1)
}
