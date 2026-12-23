import SceneCore
import SceneModel
import Testing
@testable import ModelIOPrivate

struct ValueShapeTests {
    @Test func strides() {
        let vectors: [Float] = [1, 2, 3, 99, 4, 5, 6, 99]
        let read = vectors.withUnsafeBytes { ValueShape.vector3.read($0.baseAddress!, count: 2, double: false) }
        #expect(read == [1, 2, 3, 4, 5, 6])
        var doubles = [Double](repeating: -1, count: 8)
        let written = doubles.withUnsafeMutableBytes { ValueShape.vector3.write(read, to: $0.baseAddress!, maxCount: 9, double: true) }
        #expect(written == 2)
        #expect(doubles == [1, 2, 3, -1, 4, 5, 6, -1])
    }

    @Test func limits() {
        var floats = [Float](repeating: 0, count: 2)
        let written = floats.withUnsafeMutableBytes { ValueShape.scalar.write([7, 8, 9], to: $0.baseAddress!, maxCount: 2, double: false) }
        #expect(written == 2)
        #expect(floats == [7, 8])
        let none = floats.withUnsafeBytes { ValueShape.scalar.read($0.baseAddress!, count: 0, double: false) }
        #expect(none.isEmpty)
    }
}

struct KeyStoreTests {
    @Test func values() {
        var keys: any KeyStore = ValueKeys<SIMD2<Double>>(width: 2)
        #expect(keys.times.isEmpty)
        #expect(keys.precision == .undefined)
        keys.set([2, 4], at: 1, double: false)
        keys.set([4, 8], at: 3, double: true)
        #expect(keys.precision == .float)
        #expect(keys.times == [1, 3])
        #expect(keys.values(at: 2) == [3, 6])
        #expect(keys.allValues == [2, 4, 4, 8])
        keys.reset([1, 1, 2, 2], times: [0, 5], double: true)
        #expect(keys.times == [0, 5])
        keys.clear()
        #expect(keys.times.isEmpty)
    }

    @Test func arrays() {
        var keys = ArrayKeys<SIMD3<Double>>(elementCount: 2, components: 3)
        #expect(keys.width == 6)
        keys.set([1, 2, 3], at: 0)
        #expect(keys.values(at: 0) == [1, 2, 3, 0, 0, 0])
        keys.set([3, 4, 5, 2, 2, 2], at: 2)
        #expect(keys.values(at: 1) == [2, 3, 4, 1, 1, 1])
    }

    @Test func sharedWithAnOperation() {
        let operation = ModelTransformOp(name: "move", kind: .translate)
        var keys = operation.sharedKeys()
        keys.set([1, 2, 3], at: 0, double: false)
        #expect(operation.matrix(at: 0).columns.3 == SIMD4(1, 2, 3, 1))
        var copy = keys.detached()
        copy.set([9, 9, 9], at: 0, double: false)
        #expect(operation.matrix(at: 0).columns.3 == SIMD4(1, 2, 3, 1))
        #expect(copy.values(at: 0) == [9, 9, 9])
    }

    @Test func sharedWithAnAnimation() {
        let animation = ModelPackedJointAnimation(name: "walk", jointPaths: ["a", "a/b"])
        var keys = animation.sharedKeys(\.scales)
        keys.set([1, 1, 1, 2, 2, 2], at: 0, double: false)
        #expect(animation.scales.value(at: 0) == [SIMD3(1, 1, 1), SIMD3(2, 2, 2)])
        #expect(animation.sharedRotationKeys().width == 8)
    }

    @Test func matrices() {
        let matrix = Matrix4x4(doubles: (0..<16).map(Double.init)[...])
        #expect(matrix.columns.1 == SIMD4(4, 5, 6, 7))
        #expect(matrix.doubles == (0..<16).map(Double.init))
    }
}

struct CopyTests {
    @Test func transforms() {
        let transform = ModelTransform()
        transform.setTranslation(SIMD3(1, 0, 0), at: 1)
        transform.setTranslation(SIMD3(3, 0, 0), at: 2)
        transform.resetsTransform = true
        let copy = transform.copy()
        transform.setTranslation(SIMD3(9, 0, 0), at: 1)
        #expect(copy.translation(at: 1.5) == SIMD3(2, 0, 0))
        #expect(copy.resetsTransform)
    }

    @Test func stacks() {
        let stack = ModelTransformStack()
        let move = stack.addTranslateOp(named: "move")
        move.set(SIMD3<Float>(1, 0, 0), at: 0)
        let copy = stack.copy()
        move.set(SIMD3<Float>(5, 0, 0), at: 0)
        #expect(copy.count == 1)
        #expect(copy.localTransform(at: 0).columns.3.x == 1)
    }
}

struct PeerRegistryTests {
    final class Engine {}
    final class Peer { let engine: Engine; init(_ engine: Engine) { self.engine = engine } }

    @Test func onePeerWhileItLives() {
        let registry = PeerRegistry<Peer>(), engine = Engine()
        var peer: Peer? = Peer(engine)
        registry.register(peer!, for: engine)
        #expect(registry.peer(of: engine) { $0.engine === engine } === peer)
        #expect(registry.peer(of: engine) { _ in false } == nil)
        peer = nil
        #expect(registry.peer(of: engine) { _ in true } == nil)
    }
}

struct CubeMapTests {
    func face(_ value: UInt8, size: Int32 = 2) -> ModelTexture {
        let texels = [[UInt8]](repeating: [value, value, value, 255], count: Int(size * size)).flatMap { $0 }
        return ModelTexture(data: texels, topLeftOrigin: true, name: "face", dimensions: SIMD2(size, size), rowStride: Int(size) * 4,
                            channelCount: 4, channelEncoding: .uInt8, isCube: false)
    }

    @Test func cubes() throws {
        let cube = try #require(CubeMaps.cube(faces: (0..<6).map { face(UInt8($0)) }))
        #expect(cube.dimensions == SIMD2(2, 12))
        #expect(cube.isCube)
        let texels = try #require(cube.texelDataWithTopLeftOrigin())
        #expect(stride(from: 0, to: texels.count, by: 16).map { texels[$0] } == [0, 1, 2, 3, 4, 5])
        #expect(CubeMaps.cube(faces: [face(0)]) == nil)
        #expect(CubeMaps.cube(faces: (0..<5).map { face(UInt8($0)) } + [face(9, size: 4)]) == nil)
    }

    @Test func directions() {
        for face in 0..<6 {
            for (u, v) in [(Float(0.25), Float(-0.5)), (-0.75, 0.125), (0, 0)] {
                let place = CubeMaps.place(of: CubeMaps.direction(face: face, u: u, v: v))
                #expect(place.face == face)
                #expect(abs(place.u - u) < 1e-5)
                #expect(abs(place.v - v) < 1e-5)
            }
        }
    }

    @Test func aMirrorShowsTheSource() throws {
        let cube = try #require(CubeMaps.cube(faces: (0..<6).map { face(UInt8($0 * 40), size: 4) }))
        #expect(CubeMaps.prefiltered(cube, size: 4, roughness: 0) == cube.texelDataWithTopLeftOrigin())
    }

    /// The middle row of a lit face, as Model I/O on macOS 27.0 gives it for a source with one face of 200 and the rest dark.
    @Test(arguments: [(1, [82, 92, 103, 109, 109, 103, 93, 82]), (0.5, [108, 139, 164, 176, 176, 164, 139, 108])] as [(Float, [Int])])
    func roughness(_ value: Float, _ recorded: [Int]) throws {
        let cube = try #require(CubeMaps.cube(faces: (0..<6).map { face($0 == 0 ? 200 : 0, size: 16) }))
        let texels = try #require(CubeMaps.prefiltered(cube, size: 8, roughness: value))
        let row = (0..<8).map { Int(texels[(3 * 8 + $0) * 4]) }
        for (made, expected) in zip(row, recorded) { #expect(abs(made - expected) <= 6, "\(row)") }
    }

    @Test func levels() throws {
        let cube = try #require(CubeMaps.cube(faces: (0..<6).map { face(UInt8($0 * 40), size: 8) }))
        let made = try #require(CubeMaps.irradianceLevels(cube, name: "sky", dimensions: SIMD2(8, 8)))
        #expect(made.levels.map(\.count) == [8, 4, 2, 1].map { $0 * $0 * 24 })
        #expect(made.texture.name == "sky")
        #expect(CubeMaps.irradiance(ModelTexture(), name: "", dimensions: SIMD2(8, 8), roughness: 0) == nil)
    }
}

struct BokehTests {
    func rows(_ texture: ModelTexture) -> [String] {
        let texels = texture.texelDataWithTopLeftOrigin()!, width = Int(texture.dimensions.x)
        return stride(from: 0, to: texels.count, by: width * 4).map { row in
            String((0..<width).map { texels[row + $0 * 4] == 255 ? "#" : "." })
        }
    }

    @Test func disc() {
        #expect(rows(Bokeh.kernel(size: SIMD2(4, 4), bladeCount: 0)) == ["....", ".###", ".###", ".###"])
        let large = rows(Bokeh.kernel(size: SIMD2(16, 16), bladeCount: 0))
        #expect(large[1] == ".....#######....")
        #expect(large[2] == "...###########..")
        #expect(large[5] == ".###############")
    }

    @Test func blades() {
        #expect(Bokeh.contains(SIMD2(7.9, 0), radius: 8, bladeCount: 5))
        #expect(!Bokeh.contains(SIMD2(-7.9, 0), radius: 8, bladeCount: 5))
        #expect(Bokeh.contains(SIMD2(-6.4, 0), radius: 8, bladeCount: 5))
    }
}
