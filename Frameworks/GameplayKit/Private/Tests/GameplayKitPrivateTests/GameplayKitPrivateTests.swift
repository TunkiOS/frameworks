import Foundation
import Testing
@testable import GameplayKitPrivate

// The numbers here are those of the system's framework on macOS 27.0 for the same seeds.
@Test func seededNumbers() {
    func bits(_ generator: any Generator) -> [UInt32] { (0..<4).map { _ in generator.next() } }
    let key = Array("Key".utf8)
    #expect(bits(MersenneTwister(seed: 5489)) == [0xc96d191c, 0x401f7ac7, 0xb5ee8cb6, 0xf258d22d])
    #expect(bits(LinearCongruentialGenerator(state: 5489)) == [0x7de0d578, 0x487c136d, 0x6995a832, 0xf7eeb227])
    #expect(bits(ARC4Generator(seed: key)) == [0xeb9f7781, 0xb734ca72, 0xa7194a28, 0x67b64295])

    let twister = MersenneTwister(seed: 5489)
    #expect((0..<3).map { _ in twister.uniform() } == [0.786821067333, 0.25048032403, 0.710671246052])
    let arc4 = ARC4Generator(seed: key)
    #expect((0..<3).map { _ in arc4.uniform() } == [0.92040211, 0.506701767, 0.790812075])
    let bools = ARC4Generator(seed: key)
    #expect((0..<10).map { _ in bools.bool() ? "1" : "0" }.joined() == "1111100011")

    func below(_ bound: UInt) -> [UInt] { let twister = MersenneTwister(seed: 5489); return (0..<4).map { _ in twister.below(bound) } }
    #expect(below(100) == [68, 71, 86, 45])
    #expect(below(16) == [0xc, 0x4, 0xb, 0xf])
    #expect(below(1 << 32) == [0xc96d191c, 0x401f7ac7, 0xb5ee8cb6, 0xf258d22d])
    #expect(below(1 << 40)[0] == 1_830_362_112)
    #expect(below(1 << 63) == [0, 0x80000000, 0, 0x80000000])
    #expect(below(0) == [0, 0, 0, 0])
}

@Test func arc4State() {
    let key = Array("Key".utf8)
    let generator = ARC4Generator(seed: key)
    _ = generator.next()
    #expect((generator.first, generator.second) == (4, 20))
    let copy = generator.copy()
    #expect(copy.next() == generator.next())
    let mixed = ARC4Generator(seed: key)
    _ = mixed.next()
    mixed.mix(key)
    #expect(Int32(bitPattern: mixed.next()) == -500_198_553)
    // Bounds of 0 and 1 need no bytes.
    let fresh = ARC4Generator(seed: key)
    _ = (fresh.below(0), fresh.below(1))
    #expect(fresh.next() == 0xeb9f7781)
    #expect(ARC4Generator(bytes: [1], first: 0, second: 0) == nil)
    #expect(MersenneTwister(words: [], index: 0) == nil)
}

@Test func shuffling() {
    func order(_ generator: any Generator) -> [Int] { shuffledOrder(count: 6) { generator.below($0) } }
    #expect(order(MersenneTwister(seed: 5489)) == [5, 0, 1, 3, 4, 2])
    #expect(order(LinearCongruentialGenerator(state: 5489)) == [1, 2, 0, 3, 5, 4])
    #expect(order(ARC4Generator(seed: Array("Key".utf8))) == [4, 1, 3, 2, 5, 0])
}

@Test func normalNumbers() {
    let twister = MersenneTwister(seed: 1)
    let numbers = (0..<6).map { _ in Int(normal(twister.uniform(), twister.uniform(), mean: 5000.5, deviation: 9999 / 6).rounded()) }
    #expect(numbers == [7188, 7085, 7048, 6827, 3834, 1564])
}

/// A vehicle on the ground.
private func vehicle(_ x: Float, _ y: Float, _ angle: Float, _ speed: Float) -> Vehicle {
    var vehicle = Vehicle()
    vehicle.position = Vector(x, 0, y)
    vehicle.forward = Vector(cos(angle), 0, sin(angle))
    vehicle.speed = speed
    vehicle.maximumSpeed = 100
    vehicle.maximumAcceleration = 10000
    return vehicle
}
private func isNear(_ force: Vector, _ x: Float, _ y: Float) -> Bool { abs(force.x - x) < 0.02 && abs(force.z - y) < 0.02 }

// The forces are those that the system's agents had on macOS 27.0, from their speeds after a step.
@Test func steering() {
    let first = vehicle(0, 0, 0, 30), second = vehicle(1, 2, 0.7, 30), third = vehicle(-3, 1, -2, 25)
    let target = vehicle(10, 5, 0, 0)
    #expect(isNear(Steering.seek(target).force(on: first), -20, 5))
    #expect(isNear(Steering.seek(target).force(on: third), 23.404, 26.732))
    #expect(isNear(Steering.flee(target).force(on: second), -31.945, -22.327))
    #expect(isNear(Steering.speed(5).force(on: third), 8.3229, 18.186))

    let moving = vehicle(10, 5, 1.2, 3), fast = vehicle(40, 5, 1.2, 20)
    #expect(isNear(Steering.intercept(moving, seconds: 1).force(on: first), -19.271, 6.8757))
    #expect(isNear(Steering.intercept(moving, seconds: 0.1).force(on: second), -13.837, -16.047))
    #expect(isNear(Steering.intercept(fast, seconds: 20).force(on: first), 27.529, 50.086))
    #expect(isNear(Steering.intercept(fast, seconds: 20).force(on: third), 103.48, 155.53))
    #expect(isNear(Steering.intercept(vehicle(40, 5, 3.2, 20), seconds: 20).force(on: first), -12.804, 3.6666))
    #expect(isNear(Steering.intercept(vehicle(40, 5, 0, 20), seconds: 20).force(on: third), 81.042, 26.732))
    #expect(isNear(Steering.intercept(vehicle(-40, 5, 0, 20), seconds: 20).force(on: first), -56.563, 5))

    let near = vehicle(4, 1, 0.3, 0), other = vehicle(3, -2, 1, 10)
    #expect(isNear(Steering.separate([near, other], distance: 20, angle: 3.2).force(on: first), -0.9799, 0.19977))
    #expect(isNear(Steering.align([near, other], distance: 20, angle: 3.2).force(on: second), -0.2193, -0.97566))
    #expect(isNear(Steering.cohere([near, other], distance: 20, angle: 3.2).force(on: third), 0.97439, -0.22488))
    #expect(isNear(Steering.cohere([near, other], distance: 20, angle: 0.2).force(on: first), 0, 0))

    #expect(isNear(Steering.avoid([vehicle(0.5, 0.2, 0, 0)], seconds: 5).force(on: first), 0, -0.2))
    #expect(isNear(Steering.avoid([other], seconds: 5).force(on: first), 0, -1))
    #expect(isNear(Steering.avoid([near], seconds: 5).force(on: first), 0, 0))
    #expect(isNear(Steering.avoid([vehicle(20, 0.3, .pi, 10)], seconds: 5).force(on: first), 0, -1))
    #expect(isNear(Steering.avoid([vehicle(20, 10, -.pi / 2, 15)], seconds: 5).force(on: first), 0, 1))
}

@Test func pathsAndBarriers() {
    let first = vehicle(0, 0, 0, 30), second = vehicle(1, 2, 0.7, 30), third = vehicle(-3, 1, -2, 25)
    func route(_ radius: Float, _ isCyclical: Bool) -> Route {
        Route(points: [Vector(0, 0, -1), Vector(100, 0, -1), Vector(100, 0, 100)], radius: radius, isCyclical: isCyclical)
    }
    #expect(isNear(Steering.follow(route(0.5, false), seconds: 0.1, forward: true).force(on: first), -27, -1))
    #expect(isNear(Steering.follow(route(0.5, false), seconds: 0.1, forward: false).force(on: third), 13.404, 20.732))
    #expect(isNear(Steering.follow(route(5, false), seconds: 0.1, forward: true).force(on: second), 0, 0))
    #expect(isNear(Steering.follow(route(5, false), seconds: 1, forward: true).force(on: second), 7.0548, -22.326))
    #expect(isNear(Steering.follow(route(0.5, true), seconds: 0.1, forward: true).force(on: first), -27.711, -1))
    #expect(isNear(Steering.follow(route(0.5, true), seconds: 1, forward: false).force(on: first), -8.3927, 20.823))
    #expect(isNear(Steering.stay(route(0.5, false), seconds: 0.1).force(on: second), -20.651, -22.327))
    #expect(isNear(Steering.stay(route(5, false), seconds: 0.1).force(on: third), 0, 0))

    func around(_ barriers: Barrier..., from vehicle: Vehicle) -> Vector { Steering.avoidBarriers(barriers, seconds: 1).force(on: vehicle) / vehicle.maximumAcceleration }
    #expect(isNear(around(.sphere(center: Vector(10, 0, 0.3), radius: 1), from: first), 0, -1))
    #expect(isNear(around(.sphere(center: Vector(10, 0, -0.9), radius: 1), from: first), 0, 1))
    #expect(isNear(around(.sphere(center: Vector(10, 0, 1.6), radius: 1), from: first), 0, 0))
    #expect(isNear(around(.sphere(center: Vector(100, 0, 0.3), radius: 1), from: first), 0, 0))
    #expect(isNear(around(.sphere(center: Vector(-3, 0, 0.5), radius: 1), from: first), 0, 0))
    let square: [Point] = [Point(10, -1), Point(12, -1), Point(12, 3), Point(10, 3)]
    #expect(isNear(around(.polygon(square), from: first), 0, -1))
    #expect(isNear(around(.polygon(square.reversed()), from: first), 0, -1))
    #expect(isNear(around(.polygon(square), from: vehicle(0, 2.8, 0, 30)), 0, 1))
    #expect(isNear(around(.polygon(square), from: vehicle(0, 5, 0, 30)), 0, 0))
}

@Test func moving() {
    var vehicle = Vehicle()
    vehicle.maximumSpeed = 10
    vehicle.maximumAcceleration = 100
    // Something that stands starts forward, whatever pulls at it.
    for speed: Float in [0.2, 0.512, 0.87872, 1.263603] {
        vehicle.move(under: Steering.speed(5).force(on: vehicle), for: 0.1)
        #expect(abs(vehicle.speed - speed) < 1e-5)
    }
    #expect(vehicle.position.x == 0 && abs(vehicle.position.z - 0.2854323) < 1e-5)
    vehicle.speed = 50
    vehicle.acceleration = .zero
    vehicle.move(under: .zero, for: 1)
    #expect(vehicle.speed == 10)
    vehicle.turn(to: Vector(1, 1, 0))
    #expect(abs(vehicle.forward.x - vehicle.forward.y) < 1e-6 && abs(dot(vehicle.forward, vehicle.up)) < 1e-6)
    vehicle.turn(to: vehicle.up)
    #expect(abs(vehicle.up.length - 1) < 1e-5)
}

@Test func outlines() {
    let square = [Point(4, -2), Point(6, -2), Point(6, 2), Point(4, 2)]
    #expect(outline(of: square, radius: 0.5) == [Point(3.5, -2.5), Point(6.5, -2.5), Point(6.5, 2.5), Point(3.5, 2.5)])
    #expect(outline(of: square.reversed(), radius: 0.5) == outline(of: square, radius: 0.5).reversed())
    let triangle = outline(of: [Point(0, 0), Point(4, 0), Point(0, 3)], radius: 1)
    #expect(abs(triangle[1].x - 7) < 1e-4 && abs(triangle[2].y - 5) < 1e-4)
    // At a dent the edges move toward each other.
    #expect(abs(outline(of: [Point(0, 0), Point(4, 0), Point(4, 4), Point(2, 1), Point(0, 4)], radius: 0.25)[3].y - 1.4507) < 1e-3)

    #expect(blocks(square, from: Point(0, 0), to: Point(10, 0)))
    #expect(blocks(square, from: Point(5, 0), to: Point(5, 0.5)))
    #expect(blocks(square, from: Point(4, -2), to: Point(6, 2)))
    #expect(!blocks(square, from: Point(4, -2), to: Point(4, 2)))
    #expect(!blocks(square, from: Point(0, 0), to: Point(3, 0)))
    #expect(!blocks(square, from: Point(0, 3), to: Point(10, 3)))
}

@Test func triangles() {
    func area(_ triangles: [(Point, Point, Point)]) -> Float { triangles.reduce(0) { $0 + turn($1.1 - $1.0, $1.2 - $1.0) / 2 } }
    let minimum = Point(0, -5), maximum = Point(10, 5)
    let empty = triangulate(minimum: minimum, maximum: maximum, holes: [])
    #expect(empty.count == 2 && area(empty) == 100)
    let square = [Point(4, -2), Point(6, -2), Point(6, 2), Point(4, 2)]
    let one = triangulate(minimum: minimum, maximum: maximum, holes: [square])
    #expect(one.count == 8 && abs(area(one) - 92) < 1e-3)
    let far = square.map { $0 + Point(2.5, 1) }
    let two = triangulate(minimum: minimum, maximum: maximum, holes: [square, far.reversed()])
    #expect(two.count == 14 && abs(area(two) - 84) < 1e-3)
    // Holes that overlap become one, whose hull has six corners.
    let joined = triangulate(minimum: minimum, maximum: maximum, holes: [square, square.map { $0 + Point(1, 1) }])
    #expect(joined.count == 10 && abs(area(joined) - 86) < 1e-2)
    // One over the edge is cut off there.
    let cut = triangulate(minimum: minimum, maximum: maximum, holes: [square.map { $0 + Point(5, 0) }])
    #expect(abs(area(cut) - 96) < 0.02)
}

@Test func searching() {
    let roads = ["a": ["b": 1, "c": 5], "b": ["c": 1, "d": 10], "c": ["d": 1], "d": [:]] as [String: [String: Float]]
    func path(_ start: String, _ goal: String) -> [String] {
        shortestPath(from: start, to: goal, neighbors: { roads[$0]!.keys.sorted() }, cost: { roads[$0]![$1]! }, estimate: { _, _ in 0 })
    }
    #expect(path("a", "d") == ["a", "b", "c", "d"])
    #expect(path("a", "a") == ["a"])
    #expect(path("d", "a").isEmpty)
}

/// Players take one to three from a pile in turn, and who takes the last wins.
private struct Pile: Game {
    func moves(in position: (left: Int, isOwn: Bool)) -> [Int] { Array(1..<(min(3, position.left) + 1)) }
    func position(after move: Int, in position: (left: Int, isOwn: Bool)) -> (left: Int, isOwn: Bool) { (position.left - move, !position.isOwn) }
    func isOwnTurn(in position: (left: Int, isOwn: Bool)) -> Bool { position.isOwn }
    func score(of position: (left: Int, isOwn: Bool)) -> Int { 0 }
    func hasWon(in position: (left: Int, isOwn: Bool)) -> Bool? { position.left == 0 ? !position.isOwn : nil }
}

@Test func strategies() {
    let scores = minimaxScores(of: [1, 2, 3], in: (7, true), game: Pile(), depth: 9)
    #expect(scores[2] > 0 && scores[0] < 0 && scores[1] < 0)
    #expect(minimaxScores(of: [1, 2, 3], in: (7, true), game: Pile(), depth: 1) == [0, 0, 0])
    // Winning now is better than later.
    let near = minimaxScores(of: [1, 2, 3], in: (3, true), game: Pile(), depth: 5)
    #expect(near[2] == near.max())
    let generator = MersenneTwister(seed: 3)
    let move = monteCarloMove(in: (6, true), game: Pile(), budget: 3000, exploration: 2) { Int(generator.below(UInt($0))) }
    #expect(move == 1)
    #expect(monteCarloMove(in: (0, true), game: Pile(), budget: 10, exploration: 2) { _ in 0 } == nil)
}

@Test func learning() {
    let tree = LearnedTree(examples: [[0, 1], [0, 0], [1, 1], [1, 0]], actions: [7, 7, 8, 7])
    #expect(tree == .question(0, answer: 0, examples: 4, yes: .action(7, examples: 2),
                              no: .question(1, answer: 1, examples: 2, yes: .action(8, examples: 1), no: .action(7, examples: 1))))
    #expect(LearnedTree(examples: [[0], [0], [0]], actions: [1, 2, 2]) == .action(2, examples: 3))
}

@Test func regions() {
    func box(_ values: Float...) -> Region { Region(SIMD3(values[0], values[1], 0), SIMD3(values[2], values[3], 0)) }
    let cells = CellTree<String>(region: box(0, 0, 16, 16), minimumSize: 1)
    let corner = cells.add("a", in: box(1, 1, 1, 1))
    #expect(corner.region == box(1, 1, 2, 2))
    #expect(cells.add("wide", in: box(7, 7, 9, 9)) === cells.root)
    cells.add("b", in: box(1.2, 1.2, 1.2, 1.2))
    #expect(cells.elements(at: SIMD3(1.1, 1.1, 0)) == ["a", "b"])
    #expect(cells.elements(at: SIMD3(8, 8, 0)) == ["wide"])
    #expect(cells.elements(at: SIMD3(4, 4, 0)).isEmpty)
    #expect(cells.elements(overlapping: box(0, 0, 8, 8)) { $0.overlaps(box(0, 0, 8, 8)) } == ["wide", "a", "b"])
    #expect(cells.remove("a", from: corner) && !cells.remove("a"))
    #expect(cells.remove("wide"))

    for split in [RectangleTree<Int>.Split.halve, .linear, .quadratic, .reduceOverlap] {
        let tree = RectangleTree<Int>(limit: 3)
        func place(_ number: Int) -> Region { box(Float(number * 7 % 50), Float(number * 13 % 50), Float(number * 7 % 50) + 2, Float(number * 13 % 50) + 2) }
        for number in 0..<200 { tree.add(number, in: place(number), split: split) }
        let area = box(10, 10, 30, 25)
        #expect(tree.elements(in: area).sorted() == (0..<200).filter { area.contains(place($0)) })
        for number in stride(from: 0, to: 200, by: 2) { #expect(tree.remove(number, in: place(number))) }
        #expect(!tree.remove(0, in: place(0)))
        #expect(tree.elements(in: area).sorted() == (0..<200).filter { $0 % 2 == 1 && area.contains(place($0)) })
        // Those partly inside are left out.
        #expect(tree.elements(in: box(place(1).minimum.x + 1, 0, 50, 50)).allSatisfy { $0 != 1 })
        for number in stride(from: 1, to: 200, by: 2) { tree.remove(number, in: place(number)) }
        #expect(tree.elements(in: box(0, 0, 100, 100)).isEmpty)
    }
}

@Test func noise() {
    func isClose(_ noise: Noise, _ expected: [(Double, Double, Double)]) -> Bool { expected.allSatisfy { abs(noise[$0.0, $0.1] - $0.2) < 1e-4 } }
    let spheres = Noise.spheres(frequency: 1)
    #expect(isClose(spheres, [(0.1, 0, 0.6), (0.5, 0, -1), (-2.3, 0, -0.2), (0.3, -0.4, -1)]))
    #expect(isClose(.cylinders(frequency: 1), [(0.3, -0.4, -1)]))
    #expect(isClose(.checkerboard(size: 0.5), [(0, 0, 1), (0.5, 0, -1), (-0.4, 0, -1), (0.6, 0.6, 1)]))
    #expect(Noise.constant(3)[0, 0] == 1)
    #expect(spheres.mapped { pow($0, 0.5) }[0.5, 0] == -1)
    #expect(isClose(spheres.moved { $0 + SIMD3(0.25, 0, 0) }, [(0.5, 0, 0), (0.1, 0, -0.4)]))
    #expect(isClose(spheres.moved { $0 + SIMD3(0.25, 0.1, 0.1) }.rotated(by: SIMD3(0.4, 0.5, 0.3)), [(-2.3, 0, 0.69862), (0.1, 0, -0.49036), (0.3, -2.3, -0.50609)]))
    #expect(isClose(spheres.moved { $0 + SIMD3(0.25, 0.1, 0.1) }.rotated(by: SIMD3(0.4, 0, 0)), [(0.1, 0, -0.44646)]))
    let constant = Noise.constant(0.4)
    #expect(isClose(spheres.displaced(x: constant, y: constant, z: constant), [(0, 0, -0.22872), (5, 1, -0.22872)]))

    for shape in [Noise.Shape.perlin, .billow, .ridged] {
        let noise = Noise.coherent(shape, frequency: 1, octaves: 6, persistence: 0.5, lacunarity: 2, seed: 4)
        let other = Noise.coherent(shape, frequency: 1, octaves: 6, persistence: 0.5, lacunarity: 2, seed: 5)
        let values = (0..<900).map { noise[Double($0 % 30) * 0.137, Double($0 / 30) * 0.0917] }
        #expect(values.min()! < -0.4 && values.max()! > 0.25, "\(shape) \(values.min()!) \(values.max()!)")
        #expect(noise[0.3, 0.4] == noise[0.3, 0.4] && noise[0.3, 0.4] != other[0.3, 0.4])
        #expect(abs(noise[0.3, 0.4] - noise[0.30001, 0.4]) < 0.01)
    }
    #expect(abs(Noise.coherent(.perlin, frequency: 1, octaves: 3, persistence: 0.5, lacunarity: 2, seed: 4)[2, 3]) < 1e-9)
    let cells = Noise.voronoi(frequency: 1, displacement: 1, addsDistance: false, seed: 0)
    #expect(Set((0..<100).map { cells[Double($0) * 0.1, 0] }).count < 30)

    let line = Noise { $0.x }
    let curve = line.curved(through: [(-1, 0), (0, 0.2), (0.5, 0.7), (1, 1)])
    #expect(isClose(curve, [(-1, 0, 0), (0, 0, 0.2), (0.5, 0, 0.7), (1, 0, 1), (-3, 0, 0)]) && curve[0.25, 0] > 0.3 && curve[0.25, 0] < 0.6)
    #expect(isClose(line.terraced(at: [-1, 0, 1], inverted: false), [(0, 0, 0), (0.5, 0, 0.25), (1, 0, 1), (-0.5, 0, -0.75)]))
    #expect(isClose(line.terraced(at: [-1, 0, 1], inverted: true), [(0.5, 0, 0.75)]))
    let chosen = Noise.selected([.constant(-1), .constant(0), .constant(1)], by: line, boundaries: [-1.0 / 3, 1.0 / 3], blends: [0, 0.1])
    #expect(isClose(chosen, [(-0.5, 0, -1), (0, 0, 0), (1.0 / 3, 0, 0.5), (0.5, 0, 1)]))
}

@Test func noiseMaps() {
    let spheres = Noise.spheres(frequency: 1)
    var grid = NoiseGrid(spheres, size: SIMD2(2, 3), origin: SIMD2(0.5, 0), columns: 4, rows: 3, isSeamless: false)
    let expected: [Float] = [-1, 1, -1, 1, -0.6754, 0.2111, 0.5147, -1, 0.8345, 0.3509, -0.4164, -0.5778]
    #expect(zip(grid.values, expected).allSatisfy { abs($0 - $1) < 1e-3 })
    #expect(abs(grid.value(at: SIMD2(1.25, 1.5)) - 0.223036) < 1e-4)
    #expect(grid[9, 9] == grid[3, 2])
    grid[1, 1] = 7
    #expect(grid[1, 1] == 1)
    let seamless = NoiseGrid(.coherent(.perlin, frequency: 3, octaves: 2, persistence: 0.5, lacunarity: 2, seed: 1), size: SIMD2(1, 1), origin: .zero, columns: 5, rows: 5, isSeamless: true)
    #expect((0..<5).allSatisfy { abs(seamless[0, $0] - seamless[4, $0]) < 1e-5 && abs(seamless[$0, 0] - seamless[$0, 4]) < 1e-5 })
    #expect(NoiseGrid(nil, size: .one, origin: .zero, columns: 2, rows: 2, isSeamless: false)[0, 0] == 0)
}

@Test func imageOutlines() {
    func trace(_ rows: [String], _ tolerance: Float = 0) -> [[SIMD2<Float>]] {
        outlines(of: rows.reversed().flatMap { $0.map { $0 == "#" } }, width: rows[0].count, height: rows.count, tolerance: tolerance)
    }
    #expect(trace(["....", ".##.", ".##.", "...."]) == [[SIMD2(1, 1), SIMD2(3, 1), SIMD2(3, 3), SIMD2(1, 3)]])
    #expect(trace(["##", "##"]) == [[SIMD2(0, 0), SIMD2(2, 0), SIMD2(2, 2), SIMD2(0, 2)]])
    // Parts that touch at a corner are two, and a hole is not an outline.
    #expect(trace(["#.", ".#"]).count == 2)
    #expect(trace(["###", "#.#", "###"]) == [[SIMD2(0, 0), SIMD2(3, 0), SIMD2(3, 3), SIMD2(0, 3)]])
    let corner = ["#...", "#...", "####"]
    #expect(trace(corner) == [[SIMD2(0, 0), SIMD2(4, 0), SIMD2(4, 1), SIMD2(1, 1), SIMD2(1, 3), SIMD2(0, 3)]])
    #expect(trace(corner, 1.5)[0].count < 6)
    #expect(trace(["..", ".."]).isEmpty)
    let disc = (0..<32).map { y in String((0..<32).map { x in (x - 16) * (x - 16) + (y - 16) * (y - 16) < 200 ? "#" : "." }) }
    let polygon = trace(disc, 1)[0]
    #expect(polygon.count > 6 && polygon.count < 20)
}
