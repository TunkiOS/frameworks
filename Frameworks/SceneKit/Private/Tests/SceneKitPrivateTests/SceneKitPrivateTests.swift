import Foundation
import Testing
@testable import SceneKitPrivate

private func isClose(_ a: Double, _ b: Double, _ tolerance: Double = 1e-3) -> Bool { abs(a - b) <= tolerance }
private func isClose(_ a: Vector3, _ b: Vector3, _ tolerance: Double = 1e-3) -> Bool { (a - b).length <= tolerance }

/// A node with nothing but what actions change.
private final class Body: ActionTarget {
    var actionPosition = Vector3.zero
    var actionEulerAngles = Vector3.zero { didSet { turn = Rotation.quaternion(eulerAngles: actionEulerAngles) } }
    private var turn = Rotation.identity
    var actionOrientation: Vector4 {
        get { turn }
        set { actionEulerAngles = Rotation.eulerAngles(quaternion: newValue) }
    }
    var actionScale = Vector3(1, 1, 1)
    var actionOpacity = 1.0
    var actionIsHidden = false
    var isRemoved = false
    func actionRemoveFromParent() { isRemoved = true }
}

/// Runs an action, and reads a value at each of some times after its start.
private func play<T>(_ action: ActionModel, on body: Body = Body(), at times: [Double], _ read: (Body) -> T) -> [T] {
    let run = ActionRun(action)
    var last = 0.0, isOver = false
    return times.map {
        if !isOver { isOver = run.advance(by: $0 - last, on: body) != nil }
        last = $0
        return read(body)
    }
}

private func areClose(_ a: [Double], _ b: [Double], _ tolerance: Double = 1e-3) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { isClose($0, $1, tolerance) }
}

/// Expected values were read from SceneKit on macOS 27 through its public API.
struct ActionTests {

    private let quarters = [0.25, 0.5, 0.75, 1.1]

    @Test func timingModes() {
        let expected = [[0.25, 0.5, 0.75, 1], [0.1094, 0.375, 0.7031, 1], [0.2969, 0.625, 0.8906, 1], [0.1562, 0.5, 0.8438, 1]]
        for (mode, values) in expected.enumerated() {
            let action = ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1)
            action.curve = TimingCurve(mode: mode)
            #expect(areClose(play(action, at: quarters) { $0.actionPosition.x }, values))
        }
    }

    @Test func customTiming() {
        let action = ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1)
        action.customCurve = { $0 * $0 * $0 }
        #expect(areClose(play(action, at: quarters) { $0.actionPosition.x }, [0.01562, 0.125, 0.4219, 1]))
    }

    @Test func rotations() {
        #expect(areClose(play(ActionModel(.rotateBy(Vector3(0, 7, 0)), duration: 1), at: quarters) { $0.actionEulerAngles.y }, [1.75, 3.5, 5.25, 7]))
        let long = ActionModel(.rotateTo(Vector3(0, 5, 0), shortestArc: false), duration: 1)
        #expect(areClose(play(long, at: quarters) { $0.actionEulerAngles.y }, [1.25, 2.5, 3.75, 5]))
        let short = ActionModel(.rotateTo(Vector3(0, 5, 0), shortestArc: true), duration: 1)
        #expect(areClose(play(short, at: quarters) { $0.actionEulerAngles.y }, [-0.3208, -0.6416, -0.9624, -1.283]))
        let turned = Body()
        turned.actionEulerAngles = Vector3(1, 0, 0)
        let about = play(ActionModel(.turnBy(angle: 2, axis: Vector3(0, 0, 2)), duration: 1), on: turned, at: quarters) { $0.actionEulerAngles }
        #expect(areClose(about.map(\.x), [1, 1, 1, 1]))
        #expect(areClose(about.map(\.z), [0.5, 1, 1.5, 2]))
        #expect(areClose(play(ActionModel(.turnTo(axisAngle: Vector4(0, 1, 0, 1)), duration: 1), at: quarters) { $0.actionEulerAngles.y }, quarters.map { min($0, 1) }))
    }

    @Test func scalesAndFades() {
        let big = Body()
        big.actionScale = Vector3(2, 2, 2)
        #expect(areClose(play(ActionModel(.scaleBy(3), duration: 1), on: big, at: quarters) { $0.actionScale.x }, [3, 4, 5, 6]))
        big.actionScale = Vector3(2, 2, 2)
        #expect(areClose(play(ActionModel(.scaleTo(3), duration: 1), on: big, at: quarters) { $0.actionScale.x }, [2.25, 2.5, 2.75, 3]))
        let dim = Body()
        dim.actionOpacity = 0.5
        #expect(areClose(play(ActionModel(.fade(isIn: false), duration: 1), on: dim, at: quarters) { $0.actionOpacity }, [0.375, 0.25, 0.125, 0]))
        #expect(areClose(play(ActionModel(.fadeBy(-0.5), duration: 1), at: quarters) { $0.actionOpacity }, [0.875, 0.75, 0.625, 0.5]))
    }

    @Test func groups() {
        let first = ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1), second = ActionModel(.moveBy(Vector3(0, 1, 0)), duration: 1)
        let sequence = ActionModel(.sequence([first, second]))
        #expect(sequence.duration == 2)
        let steps = play(sequence, at: [0.5, 1.5, 1.9, 2.1]) { $0.actionPosition }
        #expect(areClose(steps.map(\.x), [0.5, 1, 1, 1]))
        #expect(areClose(steps.map(\.y), [0, 0.5, 0.9, 1]))
        sequence.curve = .easeIn
        let eased = play(sequence, at: [0.5, 1, 1.5, 1.9, 2.1]) { $0.actionPosition }
        #expect(areClose(eased.map(\.x), [0.2188, 0.75, 1, 1, 1]))
        #expect(areClose(eased.map(\.y), [0, 0, 0.4062, 0.8952, 1]))
        let group = ActionModel(.group([first, ActionModel(.moveBy(Vector3(0, 0, 1)), duration: 2)]))
        #expect(group.duration == 2)
        let both = play(group, at: [0.5, 1.5, 2.1]) { $0.actionPosition }
        #expect(areClose(both.map(\.x), [0.5, 1, 1]))
        #expect(areClose(both.map(\.z), [0.25, 0.75, 1]))
    }

    @Test func repeats() {
        let action = ActionModel(.repeat(ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 0.5), count: 3))
        #expect(action.duration == 1.5)
        #expect(areClose(play(action, at: [0.25, 0.5, 0.9, 1.2, 1.6]) { $0.actionPosition.x }, [0.5, 1, 1.8, 2.4, 3]))
        let forever = ActionModel(.repeat(ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1), count: nil))
        #expect(forever.duration == 0)
        #expect(areClose(play(forever, at: [1.5, 10, 20.25]) { $0.actionPosition.x }, [1.5, 10, 20.25]))
        var calls = 0
        let still = ActionRun(ActionModel(.repeat(ActionModel(.run { calls += 1 }), count: nil)))
        #expect(still.advance(by: 1, on: Body()) == nil)
        #expect(calls == 1)
    }

    @Test func speed() {
        let action = ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1)
        action.speed = 2
        #expect(areClose(play(action, at: [0.25, 0.5, 0.6]) { $0.actionPosition.x }, [0.5, 1, 1]))
        action.speed = 0
        #expect(areClose(play(action, at: [0.25, 5]) { $0.actionPosition.x }, [0, 0]))
    }

    @Test func instants() {
        #expect(play(ActionModel(.hide(true)), at: [0.1]) { $0.actionIsHidden } == [true])
        #expect(play(ActionModel(.remove), at: [0.1]) { $0.isRemoved } == [true])
        var times: [Double] = []
        _ = play(ActionModel(.custom { _, time in times.append(time) }, duration: 1), at: [0] + quarters) { _ in }
        #expect(times == [0, 0.25, 0.5, 0.75, 1])
    }

    @Test func reversedActions() {
        func reversed(_ kind: ActionModel.Kind) -> ActionModel { ActionModel(kind, duration: 1).reversed() }
        #expect(play(reversed(.fade(isIn: true)), at: [0.25]) { $0.actionOpacity } == [0])
        #expect(play(reversed(.fadeTo(0.3)), at: [0.25]) { $0.actionOpacity } == [0.3])
        #expect(areClose(play(reversed(.scaleBy(2)), at: quarters) { $0.actionScale.x }, [0.875, 0.75, 0.625, 0.5]))
        #expect(play(reversed(.moveTo(Vector3(4, 0, 0))), at: [0.5, 1.1]) { $0.actionPosition.x } == [0, 0])
        #expect(reversed(.scaleTo(4)).duration == 1)
        let sequence = ActionModel(.sequence([ActionModel(.moveBy(Vector3(1, 0, 0)), duration: 1), ActionModel(.moveBy(Vector3(0, 1, 0)), duration: 1)]))
        let steps = play(sequence.reversed(), at: [0.5, 1.5, 2.1]) { $0.actionPosition }
        #expect(areClose(steps.map(\.x), [0, -0.5, -1]))
        #expect(areClose(steps.map(\.y), [-0.5, -1, -1]))
        let hidden = Body()
        hidden.actionIsHidden = true
        #expect(play(reversed(.hide(true)), on: hidden, at: [0.1]) { $0.actionIsHidden } == [false])
    }

    @Test func randomWait() {
        for _ in 0..<50 {
            let run = ActionRun(ActionModel(.wait(range: 1), duration: 2))
            #expect(run.advance(by: 1.4, on: Body()) == nil)
            #expect(run.advance(by: 1.2, on: Body()) != nil)
        }
    }
}

struct AnimationTests {

    @Test func clock() {
        var clock = AnimationClock(duration: 2)
        #expect(clock.moment(at: 0.5) == .playing(fraction: 0.25, pass: 0))
        #expect(clock.moment(at: 2) == .over)
        clock.fillsForward = true
        #expect(clock.moment(at: 5) == .holding(fraction: 1))
        clock.delay = 1
        #expect(clock.moment(at: 0.5) == .waiting)
        clock.fillsBackward = true
        #expect(clock.moment(at: 0.5) == .playing(fraction: 0, pass: 0))
        clock = AnimationClock(duration: 1)
        clock.repeatCount = 2.5
        #expect(clock.activeDuration == 2.5)
        #expect(clock.moment(at: 2.25) == .playing(fraction: 0.25, pass: 2))
        clock.fillsForward = true
        #expect(clock.moment(at: 3) == .holding(fraction: 0.5))
        clock.repeatCount = 1
        clock.autoreverses = true
        #expect(clock.moment(at: 1.25) == .playing(fraction: 0.75, pass: 0))
        #expect(clock.moment(at: 2) == .holding(fraction: 0))
        clock.repeatCount = .infinity
        #expect(clock.moment(at: 1000.5) == .playing(fraction: 0.5, pass: 500))
    }

    @Test func bezier() {
        // An ease-in curve's values, as an animation with that timing function shows them.
        let curve = TimingCurve.bezier(0.42, 0, 1, 1)
        #expect(isClose(curve.value(at: 0.25), 0.09339))
        #expect(isClose(curve.value(at: 0.5), 0.3153))
        #expect(curve.value(at: -1) < 1e-6 && curve.value(at: 2) > 1 - 1e-6)
    }

    @Test func keyframes() {
        #expect(Keyframes.position(at: 0.75, count: 3, times: nil, isDiscrete: false) == (1, 0.5))
        #expect(Keyframes.position(at: 1, count: 3, times: nil, isDiscrete: false) == (1, 1))
        #expect(Keyframes.position(at: 0.1, count: 3, times: [0, 0.2, 1], isDiscrete: false) == (0, 0.5))
        #expect(Keyframes.position(at: 0.6, count: 3, times: [0, 0.2, 1], isDiscrete: false).index == 1)
        #expect(Keyframes.position(at: 0.9, count: 3, times: nil, isDiscrete: true) == (2, 0))
        #expect(Keyframes.position(at: 0.5, count: 1, times: nil, isDiscrete: false) == (0, 0))
    }
}

struct RotationTests {

    @Test func eulerAngles() {
        let q = Rotation.quaternion(eulerAngles: Vector3(0.3, 0.5, 0.7))
        #expect(isClose(q.x, 0.05213) && isClose(q.y, 0.2794) && isClose(q.z, 0.2938) && isClose(q.w, 0.9126))
        #expect(isClose(Rotation.eulerAngles(quaternion: q), Vector3(0.3, 0.5, 0.7), 1e-9))
        let up = Rotation.quaternion(eulerAngles: Vector3(0.4, .pi / 2, 0))
        let back = Rotation.quaternion(eulerAngles: Rotation.eulerAngles(quaternion: up))
        #expect(abs(abs((up * back).sum()) - 1) < 1e-6)
    }

    @Test func looking() {
        let q = Rotation.look(along: Vector3(1, 0, 0), up: Vector3(0, 1, 0))
        #expect(isClose(Rotation.rotate(Vector3(0, 0, -1), by: q), Vector3(1, 0, 0)))
        #expect(isClose(Rotation.rotate(Vector3(0, 1, 0), by: q), Vector3(0, 1, 0)))
        let straightUp = Rotation.look(along: Vector3(0, 1, 0), up: Vector3(0, 1, 0))
        #expect(isClose(Rotation.rotate(Vector3(0, 0, -1), by: straightUp), Vector3(0, 1, 0)))
        let opposite = Rotation.from(Vector3(1, 0, 0), to: Vector3(-1, 0, 0))
        #expect(isClose(Rotation.rotate(Vector3(1, 0, 0), by: opposite), Vector3(-1, 0, 0)))
    }
}

struct ShapeTests {

    /// How many vertices SceneKit's shapes have, and the triangles in each part.
    @Test func counts() {
        func check(_ mesh: ShapeMesh, _ vertices: Int, _ triangles: [Int]) {
            #expect(mesh.positions.count == vertices)
            #expect(mesh.parts.map { $0.count / 3 } == triangles)
        }
        check(.box(width: 1, height: 1, length: 1), 24, [12])
        check(.sphere(radius: 1, segments: 24), 625, [1104])
        check(.plane(width: 1, height: 1), 4, [2])
        check(.cone(topRadius: 1, bottomRadius: 1, height: 1, radialSegments: 48, heightSegments: 1), 294, [96, 48, 48])
        check(.cone(topRadius: 0, bottomRadius: 1, height: 1, radialSegments: 48, heightSegments: 1), 196, [48, 48])
        check(.tube(innerRadius: 0.5, outerRadius: 1, height: 1, radialSegments: 48, heightSegments: 1), 392, [96, 96, 96, 96])
        check(.capsule(capRadius: 0.5, height: 2, radialSegments: 48, heightSegments: 1, capSegments: 24), 2548, [4608])
        check(.torus(ringRadius: 0.5, pipeRadius: 0.25, ringSegments: 48, pipeSegments: 24), 1225, [2304])
        check(.pyramid(width: 1, height: 1, length: 1), 20, [1, 1, 1, 1, 2])
        check(.floor(width: 0, length: 0), 121, [200])
        #expect(ShapeMesh.box(width: 1, height: 1, length: 1, chamferRadius: 0.2).parts.map { $0.count / 3 } == [1452])
        #expect(ShapeMesh.geodesicSphere(radius: 1, segments: 24).parts.map { $0.count / 3 } == [1280])
    }

    /// Every triangle faces the way its vertices' normals do.
    @Test func windings() {
        let ring: [SIMD2<Double>] = [SIMD2(0, 0), SIMD2(4, 0), SIMD2(4, 4), SIMD2(0, 4)]
        let hole: [SIMD2<Double>] = [SIMD2(1, 1), SIMD2(3, 1), SIMD2(3, 3), SIMD2(1, 3)]
        let shapes: [(String, ShapeMesh)] = [
            ("box", .box(width: 1, height: 2, length: 3)), ("chamfered box", .box(width: 1, height: 2, length: 3, chamferRadius: 0.2)),
            ("sphere", .sphere(radius: 2, segments: 12)), ("geodesic", .geodesicSphere(radius: 2, segments: 12)),
            ("plane", .plane(width: 1, height: 2)), ("rounded plane", .plane(width: 1, height: 2, cornerRadius: 0.3)),
            ("cone", .cone(topRadius: 0.5, bottomRadius: 1, height: 1, radialSegments: 12, heightSegments: 2)),
            ("tube", .tube(innerRadius: 0.5, outerRadius: 1, height: 1, radialSegments: 12, heightSegments: 2)),
            ("capsule", .capsule(capRadius: 0.5, height: 2, radialSegments: 12, heightSegments: 1, capSegments: 6)),
            ("torus", .torus(ringRadius: 1, pipeRadius: 0.25, ringSegments: 12, pipeSegments: 8)),
            ("pyramid", .pyramid(width: 1, height: 1, length: 1)), ("floor", .floor(width: 1, length: 1)),
            ("extrusion", .extrusion(of: [ring, hole], depth: 1)), ("chamfered", .extrusion(of: [ring, hole.reversed()], depth: 1, chamferRadius: 0.2)),
        ]
        for (name, mesh) in shapes {
            var wrong = 0
            for part in mesh.parts {
                for i in stride(from: 0, to: part.count, by: 3) {
                    let corners = (0..<3).map { Int(part[i + $0]) }
                    let a = Vector3(mesh.positions[corners[0]])
                    let normal = (Vector3(mesh.positions[corners[1]]) - a).cross(Vector3(mesh.positions[corners[2]]) - a)
                    let shown = corners.reduce(Vector3.zero) { $0 + Vector3(mesh.normals[$1]) }
                    if normal.dot(shown) <= 0 { wrong += 1 }
                }
            }
            #expect(wrong == 0, "\(name)")
        }
    }

    @Test func sizes() throws {
        let box = try #require(ShapeMesh.box(width: 1, height: 2, length: 3, chamferRadius: 0.2).bounds)
        #expect(isClose(Vector3(box.max), Vector3(0.5, 1, 1.5)) && isClose(Vector3(box.min), Vector3(-0.5, -1, -1.5)))
        let capsule = try #require(ShapeMesh.capsule(capRadius: 0.5, height: 2, radialSegments: 48, heightSegments: 1, capSegments: 24).bounds)
        #expect(isClose(Vector3(capsule.max), Vector3(0.5, 1, 0.5)))
        #expect(ShapeMesh.box(width: 1, height: 1, length: 1).interleaved.count == 24 * 8)
        let ring: [SIMD2<Double>] = [SIMD2(0, 0), SIMD2(4, 0), SIMD2(4, 4), SIMD2(0, 4), SIMD2(0, 0)]
        let hole: [SIMD2<Double>] = [SIMD2(1, 1), SIMD2(3, 1), SIMD2(3, 3), SIMD2(1, 3)]
        let mesh = ShapeMesh.extrusion(of: [ring, hole], depth: 2)
        #expect(mesh.parts.count == 3)
        var area = 0.0
        for i in stride(from: 0, to: mesh.parts[0].count, by: 3) {
            let p = (0..<3).map { Vector3(mesh.positions[Int(mesh.parts[0][i + $0])]) }
            area += (p[1] - p[0]).cross(p[2] - p[0]).length / 2
        }
        #expect(isClose(area, 12))
        #expect(ShapeMesh.extrusion(of: [ring], depth: 0).parts.count == 1)
        #expect(ShapeMesh.extrusion(of: [], depth: 1).parts.isEmpty)
    }

    @Test func curves() {
        let points = ShapeMesh.flatten(from: SIMD2(0, 0), SIMD2(0, 1), SIMD2(1, 1), to: SIMD2(1, 0), flatness: 0.01)
        #expect(points.count > 3 && points.last == SIMD2(1, 0))
        #expect(ShapeMesh.flatten(from: .zero, .zero, SIMD2(1, 1), to: SIMD2(1, 1), flatness: 10).count == 1)
    }

    @Test func madeNormals() {
        let normals = ShapeMesh.normals(positions: [SIMD3(0, 0, 0), SIMD3(1, 0, 0), SIMD3(0, 1, 0)], triangles: [0, 1, 2, 7, 8, 9])
        #expect(normals == [SIMD3(0, 0, 1), SIMD3(0, 0, 1), SIMD3(0, 0, 1)])
    }
}

struct CameraTests {

    @Test func lens() {
        var camera = CameraModel()
        #expect(isClose(camera.focalLength, 20.7846))
        camera.focalLength = 50
        #expect(isClose(camera.fieldOfView, 26.9915))
    }

    @Test func projections() {
        var camera = CameraModel()
        let upright = camera.projection(aspectRatio: 2)
        #expect(isClose(upright[0], 0.866) && isClose(upright[5], 1.732) && isClose(upright[10], -1.0202) && isClose(upright[14], -2.0202))
        camera.isHorizontal = true
        let wide = camera.projection(aspectRatio: 2)
        #expect(isClose(wide[0], 1.732) && isClose(wide[5], 3.464))
        camera.isHorizontal = false
        camera.isOrthographic = true
        camera.orthographicScale = 3
        let flat = camera.projection(aspectRatio: 2)
        #expect(isClose(flat[0], 1.0 / 6) && isClose(flat[5], 1.0 / 3) && flat[15] == 1 && flat[11] == 0)
    }

    @Test func controller() {
        var pose = CameraPose(position: Vector3(0, 0, 10), orientation: Rotation.identity)
        pose.orbit(yaw: 90, pitch: 0, target: .zero, up: Vector3(0, 1, 0))
        #expect(isClose(pose.position, Vector3(10, 0, 0)))
        #expect(isClose(pose.front, Vector3(-1, 0, 0)))
        pose.orbit(yaw: 0, pitch: -200, target: .zero, up: Vector3(0, 1, 0))
        #expect(isClose(pose.position.length, 10) && pose.position.y > 9.9)
        pose.orbit(yaw: 0, pitch: 500, target: .zero, up: Vector3(0, 1, 0), vertical: (-10, 30))
        #expect(isClose(asin(pose.position.y / 10) * 180 / .pi, -10))
        pose.dolly(by: 100, to: .zero)
        #expect(pose.position.length < 0.01)
        pose = CameraPose(position: Vector3(0, 0, 10), orientation: Rotation.identity)
        pose.roll(by: 90, about: .zero)
        #expect(isClose(abs(pose.up.x), 1))
        pose.level(about: pose.front, up: Vector3(0, 1, 0))
        #expect(isClose(pose.up, Vector3(0, 1, 0)))
        // About another axis than its own the camera looks elsewhere afterward.
        pose.orientation = Rotation.quaternion(eulerAngles: Vector3(0.1, 0.2, 0.3))
        pose.level(about: Vector3(0, 0, -1), up: Vector3(0, 1, 0))
        #expect(isClose(Rotation.eulerAngles(quaternion: pose.orientation), Vector3(0.1, 0.2, 0)))
        pose.orientation = Rotation.identity
        pose.frame(center: Vector3(1, 0, 0), radius: 1, fieldOfView: 60)
        #expect(isClose(pose.position, Vector3(1, 0, 2)))
    }

    @Test func reaching() {
        let points = [Vector3(0, 0, 0), Vector3(0, 1, 0), Vector3(0, 2, 0)]
        func end(_ turns: [Vector4]) -> Vector3 {
            Rotation.rotate(Vector3(0, 1, 0), by: turns[0]) + Rotation.rotate(Vector3(0, 1, 0), by: turns[1])
        }
        let target = Vector3(1, 1, 0)
        #expect(isClose(end(InverseKinematics.solve(points: points, target: target, limits: [180, 180], passes: 200)), target, 0.01))
        let stiff = InverseKinematics.solve(points: points, target: target, limits: [0, 0])
        #expect(isClose(end(stiff), Vector3(0, 2, 0)))
        #expect(InverseKinematics.solve(points: [.zero], target: target, limits: []).isEmpty)
    }
}

struct DeformationTests {

    @Test func skinning() {
        let still: [Float] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]
        var moved = still
        moved[12] = 2
        let points: [Float] = [0, 0, 0, 1, 1, 1]
        let result = Deformation.skin(points, isNormal: false, weights: [1, 0, 0.5, 0.5], bones: [1, 0, 0, 1], perVertex: 2, matrices: [still, moved])
        #expect(result == [2, 0, 0, 2, 1, 1])
        #expect(Deformation.skin([0, 0, 1], isNormal: true, weights: [1], bones: [0], perVertex: 1, matrices: [moved]) == [0, 0, 1])
        #expect(Deformation.skin(points, isNormal: false, weights: [1], bones: [0], perVertex: 2, matrices: [moved]) == points)
    }

    @Test func morphing() {
        #expect(Deformation.morph([1, 1], targets: [([3, 5], 0.5)], isAdditive: false) == [2, 3])
        #expect(Deformation.morph([1, 1], targets: [([3, 5], 0.5)], isAdditive: true) == [2.5, 3.5])
        #expect(Deformation.morph([1, 1], targets: [([3], 1), ([2, 2], 0)], isAdditive: false) == [1, 1])
    }
}

struct PhysicsTests {

    @Test func fields() {
        var field = FieldModel(.radialGravity)
        #expect(isClose(field.force(at: Vector3(2, 0, 0), velocity: .zero, mass: 3, charge: 0, time: 0), Vector3(-3, 0, 0)))
        field.falloffExponent = 2
        #expect(isClose(field.force(at: Vector3(2, 0, 0), velocity: .zero, mass: 4, charge: 0, time: 0), Vector3(-1, 0, 0)))
        field.halfExtent = Vector3(1, 1, 1)
        #expect(!field.contains(Vector3(2, 0, 0)) && field.contains(Vector3(0.9, 0.9, 0.9)))
        field.isEllipsoid = true
        #expect(!field.contains(Vector3(0.9, 0.9, 0.9)))
        field.isOutside = true
        #expect(field.contains(Vector3(0.9, 0.9, 0.9)))
        #expect(isClose(FieldModel(.drag).force(at: .zero, velocity: Vector3(1, 2, 0), mass: 1, charge: 0, time: 0), Vector3(-1, -2, 0)))
        #expect(isClose(FieldModel(.spring).force(at: Vector3(0, 2, 0), velocity: .zero, mass: 1, charge: 0, time: 0), Vector3(0, -2, 0)))
        #expect(FieldModel(.electric).force(at: Vector3(1, 0, 0), velocity: .zero, mass: 1, charge: 0, time: 0) == .zero)
        for x in stride(from: -3.0, to: 3, by: 0.37) {
            let push = FieldModel(.noise(smoothness: 0.2, speed: 1)).force(at: Vector3(x, 1, 2), velocity: .zero, mass: 1, charge: 0, time: x)
            #expect(max(abs(push.x), abs(push.y), abs(push.z)) <= 1)
        }
    }

    private func cube(_ center: Vector3) -> ConvexSolid {
        ConvexSolid((0..<8).map { center + Vector3(Double($0 & 1), Double($0 >> 1 & 1), Double($0 >> 2)) - Vector3(repeating: 0.5) })
    }

    @Test func contacts() throws {
        let apart = try #require(cube(Vector3(3, 0, 0)).separation(from: cube(.zero)))
        #expect(isClose(apart.distance, 2) && isClose(apart.normal, Vector3(1, 0, 0)) && isClose(apart.point.x, 0.5))
        let diagonal = try #require(cube(Vector3(2, 2, 0)).separation(from: cube(.zero)))
        #expect(isClose(diagonal.distance, 2.0.squareRoot()))
        let within = try #require(cube(Vector3(0, 0.9, 0)).separation(from: cube(.zero)))
        #expect(isClose(within.distance, -0.1) && isClose(within.normal, Vector3(0, 1, 0)))
        #expect(ConvexSolid([]).separation(from: cube(.zero)) == nil)
    }

    @Test func sweeps() throws {
        let hit = try #require(cube(Vector3(0, 5, 0)).sweep(by: Vector3(0, -8, 0), against: cube(.zero)))
        #expect(isClose(hit.fraction, 0.5) && isClose(hit.contact.normal, Vector3(0, 1, 0)))
        #expect(cube(Vector3(0, 5, 0)).sweep(by: Vector3(0, 8, 0), against: cube(.zero)) == nil)
        #expect(cube(Vector3(0, 5, 0)).sweep(by: Vector3(0, -2, 0), against: cube(.zero)) == nil)
    }
}

struct LayoutTests {

    /// The round shapes start at -z and go over -x, the bottoms the other way.
    @Test func seams() {
        let ball = ShapeMesh.sphere(radius: 1, segments: 4)
        #expect(isClose(Vector3(ball.positions[2]), Vector3(0, 0, -1)) && isClose(Vector3(ball.positions[7]), Vector3(-1, 0, 0)))
        let cylinder = ShapeMesh.cone(topRadius: 1, bottomRadius: 1, height: 2, radialSegments: 4, heightSegments: 1)
        #expect(isClose(Vector3(cylinder.positions[12]), Vector3(-1, 1, 0)) && cylinder.textureCoordinates[12] == SIMD2(0.5, 1))
        #expect(isClose(Vector3(cylinder.positions[22]), Vector3(1, -1, 0)) && cylinder.textureCoordinates[22] == SIMD2(0.5, 1))
        let tube = ShapeMesh.tube(innerRadius: 0.5, outerRadius: 1, height: 2, radialSegments: 4, heightSegments: 1)
        #expect(isClose(Vector3(tube.positions[10]), Vector3(0, 1, -0.5)) && isClose(Vector3(tube.normals[10]), Vector3(0, 0, 1)))
    }

    /// A cone's side has level normals.
    @Test func coneNormals() {
        let cone = ShapeMesh.cone(topRadius: 0, bottomRadius: 1, height: 1, radialSegments: 8, heightSegments: 1)
        #expect(cone.normals[..<18].allSatisfy { $0.y == 0 })
    }

    /// A texture goes up a capsule by height, the balls' part each their radius.
    @Test func capsuleTexture() {
        let mesh = ShapeMesh.capsule(capRadius: 0.5, height: 5, radialSegments: 4, heightSegments: 2, capSegments: 2)
        let expected = [1, 0.95, 0.9, 0.9, 0.5, 0.1, 0.1, 0.05, 0]
        #expect(zip(mesh.textureCoordinates, expected).allSatisfy { isClose(Double($0.y), $1) })
    }
}

struct WheelTests {

    @Test func spring() {
        let wheel = WheelModel()
        #expect(wheel.springLength(ground: 2.1) == 1.6)
        #expect(wheel.springLength(ground: 100) == nil)
        #expect(wheel.springLength(ground: 0) == 0)
        // At rest the spring pushes by how far it is in; coming down it pushes more, and it never pulls.
        #expect(isClose(wheel.suspensionForce(length: 1.1, closing: 0, mass: 10), 10))
        #expect(isClose(wheel.suspensionForce(length: 1.1, closing: 1, mass: 10), 54))
        #expect(wheel.suspensionForce(length: 3, closing: 0, mass: 10) == 0)
        #expect(wheel.suspensionForce(length: 0, closing: 1000, mass: 10) == wheel.maximumForce)
    }

    @Test func grip() {
        let wheel = WheelModel()
        let driven = wheel.impulses(engine: 10, brake: 0, forwardSpeed: 0, sideSpeed: 0, load: 1000, sharedMass: 1, time: 0.1)
        #expect(isClose(driven.forward, 1) && driven.side == 0)
        let stopped = wheel.impulses(engine: 0, brake: 5, forwardSpeed: 2, sideSpeed: -1, load: 1000, sharedMass: 1, time: 0.1)
        #expect(isClose(stopped.forward, -2) && isClose(stopped.side, 1))
        let slipping = wheel.impulses(engine: 300, brake: 0, forwardSpeed: 0, sideSpeed: 40, load: 100, sharedMass: 1, time: 0.1)
        #expect(isClose((slipping.forward * slipping.forward + slipping.side * slipping.side).squareRoot(), 10))
    }
}

struct ReadingTests {

    @Test func numbers() throws {
        let read = ReadGeometry(EngineBox(width: 1, height: 2, length: 3, chamferRadius: 0))
        let places = try #require(read.sources.first { $0.semantic == "kGeometrySourceSemanticVertex" })
        #expect(places.components == 3 && places.values.max() == 1.5 && places.values.min() == -1.5)
        #expect(read.elements.reduce(0) { $0 + $1.primitiveCount } == 12)
        #expect(read.elements.allSatisfy { $0.primitive == 0 && $0.indices.count == $0.primitiveCount * 3 })
        #expect(read.elements.flatMap(\.indices).allSatisfy { Int($0) < places.values.count / 3 })
    }

    @Test func colors() {
        let color = encodedColor(SIMD4(0.21404, 1, 0.001, 0.5))
        #expect(isClose(Double(color.x), 0.5) && isClose(Double(color.y), 1) && isClose(Double(color.z), 0.01292) && color.w == 0.5)
    }
}
