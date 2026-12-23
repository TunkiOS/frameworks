import Foundation
internal import GameplayKitPrivate
import simd

// What the Objective-C classes call in the private module. Objects go out retained, as `NS_RETURNS_RETAINED` says.

typealias Handle = UnsafeMutableRawPointer
private func retained(_ object: some Any) -> Handle { Unmanaged.passRetained(object as AnyObject).toOpaque() }
private func points<Element>(_ start: UnsafePointer<Element>, _ count: Int) -> [Element] { Array(UnsafeBufferPointer(start: start, count: count)) }

// MARK: Random numbers

private func generator(_ object: AnyObject) -> any Generator { object as! any Generator }

@_cdecl("GKGeneratorSystem") func GKGeneratorSystem() -> Handle { retained(SystemGenerator()) }
@_cdecl("GKGeneratorLinear") func GKGeneratorLinear(_ state: UInt64) -> Handle { retained(LinearCongruentialGenerator(state: state)) }
@_cdecl("GKGeneratorTwister") func GKGeneratorTwister(_ seed: UInt64) -> Handle { retained(MersenneTwister(seed: seed)) }
@_cdecl("GKGeneratorARC4") func GKGeneratorARC4(_ seed: UnsafePointer<UInt8>, _ length: Int) -> Handle { retained(ARC4Generator(seed: points(seed, length))) }
@_cdecl("GKGeneratorCopy") func GKGeneratorCopy(_ object: AnyObject) -> Handle { retained(generator(object).copy()) }
@_cdecl("GKGeneratorNext") func GKGeneratorNext(_ object: AnyObject) -> UInt32 { generator(object).next() }
@_cdecl("GKGeneratorUniform") func GKGeneratorUniform(_ object: AnyObject) -> Float { generator(object).uniform() }
@_cdecl("GKGeneratorBool") func GKGeneratorBool(_ object: AnyObject) -> ObjCBool { ObjCBool(generator(object).bool()) }
@_cdecl("GKGeneratorBelow") func GKGeneratorBelow(_ object: AnyObject, _ bound: UInt) -> UInt { generator(object).below(bound) }
@_cdecl("GKGeneratorLinearState") func GKGeneratorLinearState(_ object: AnyObject) -> UInt64 { (object as! LinearCongruentialGenerator).state }

@_cdecl("GKGeneratorTwisterState") func GKGeneratorTwisterState(_ object: AnyObject, _ words: UnsafeMutablePointer<UInt64>) -> Int {
    let twister = object as! MersenneTwister
    words.update(from: twister.words, count: twister.words.count)
    return twister.index
}
@_cdecl("GKGeneratorTwisterFromState") func GKGeneratorTwisterFromState(_ words: UnsafePointer<UInt64>, _ index: Int) -> Handle? {
    MersenneTwister(words: points(words, 312), index: index).map { retained($0) }
}

@_cdecl("GKGeneratorARC4Mix") func GKGeneratorARC4Mix(_ object: AnyObject, _ seed: UnsafePointer<UInt8>, _ length: Int) {
    (object as! ARC4Generator).mix(points(seed, length))
}
@_cdecl("GKGeneratorARC4Drop") func GKGeneratorARC4Drop(_ object: AnyObject, _ count: UInt) { (object as! ARC4Generator).drop(count) }
@_cdecl("GKGeneratorARC4State")
func GKGeneratorARC4State(_ object: AnyObject, _ bytes: UnsafeMutablePointer<UInt8>, _ positions: UnsafeMutablePointer<UInt8>) {
    let arc4 = object as! ARC4Generator
    bytes.update(from: arc4.bytes, count: 256)
    (positions[0], positions[1]) = (arc4.first, arc4.second)
}
@_cdecl("GKGeneratorARC4FromState") func GKGeneratorARC4FromState(_ bytes: UnsafePointer<UInt8>, _ positions: UnsafePointer<UInt8>) -> Handle {
    retained(ARC4Generator(bytes: points(bytes, 256), first: positions[0], second: positions[1])!)
}

@_cdecl("GKShuffledOrder") func GKShuffledOrder(_ count: Int, _ order: UnsafeMutablePointer<Int>, _ below: @convention(block) (UInt) -> UInt) {
    order.update(from: withoutActuallyEscaping(below) { below in shuffledOrder(count: count) { below($0) } }, count: count)
}
@_cdecl("GKNormal") func GKNormal(_ first: Float, _ second: Float, _ mean: Float, _ deviation: Float) -> Double {
    normal(first, second, mean: mean, deviation: deviation)
}

// MARK: Agents

@_cdecl("GKVehicleReset") func GKVehicleReset(_ vehicle: UnsafeMutableRawPointer) { vehicle.storeBytes(of: Vehicle(), as: Vehicle.self) }
@_cdecl("GKVehicleTurn") func GKVehicleTurn(_ vehicle: UnsafeMutableRawPointer, _ direction: SIMD3<Float>) {
    vehicle.assumingMemoryBound(to: Vehicle.self).pointee.turn(to: direction)
}
@_cdecl("GKVehicleMove") func GKVehicleMove(_ vehicle: UnsafeMutableRawPointer, _ force: SIMD3<Float>, _ seconds: Float) {
    vehicle.assumingMemoryBound(to: Vehicle.self).pointee.move(under: force, for: seconds)
}
@_cdecl("GKVehicleSide") func GKVehicleSide(_ vehicle: UnsafeRawPointer) -> SIMD3<Float> { vehicle.load(as: Vehicle.self).side }

private final class Barriers { var list: [Barrier] = [] }

@_cdecl("GKRouteCreate") func GKRouteCreate(_ start: UnsafePointer<SIMD3<Float>>, _ count: Int, _ radius: Float, _ isCyclical: ObjCBool) -> Handle {
    retained(Route(points: points(start, count), radius: radius, isCyclical: isCyclical.boolValue))
}
@_cdecl("GKBarriersCreate") func GKBarriersCreate() -> Handle { retained(Barriers()) }
@_cdecl("GKBarriersAddSphere") func GKBarriersAddSphere(_ barriers: AnyObject, _ center: SIMD3<Float>, _ radius: Float) {
    (barriers as! Barriers).list.append(.sphere(center: center, radius: radius))
}
@_cdecl("GKBarriersAddPolygon") func GKBarriersAddPolygon(_ barriers: AnyObject, _ start: UnsafePointer<SIMD2<Float>>, _ count: Int) {
    (barriers as! Barriers).list.append(.polygon(points(start, count)))
}

@_cdecl("GKSteer")
func GKSteer(_ kind: Int, _ vehicle: UnsafeRawPointer, _ others: UnsafeRawPointer?, _ count: Int, _ first: Float, _ second: Float,
             _ isForward: ObjCBool, _ extra: AnyObject?) -> SIMD3<Float> {
    let others = (0..<count).map { others!.load(fromByteOffset: $0 * MemoryLayout<Vehicle>.stride, as: Vehicle.self) }
    let steering: Steering
    switch kind {
    case 0: steering = .seek(others[0])
    case 1: steering = .flee(others[0])
    case 2: steering = .avoidBarriers((extra as! Barriers).list, seconds: first)
    case 3: steering = .avoid(others, seconds: first)
    case 4: steering = .separate(others, distance: first, angle: second)
    case 5: steering = .align(others, distance: first, angle: second)
    case 6: steering = .cohere(others, distance: first, angle: second)
    case 7: steering = .speed(first)
    case 8: steering = .intercept(others[0], seconds: first)
    case 9: steering = .follow(extra as! Route, seconds: first, forward: isForward.boolValue)
    default: steering = .stay(extra as! Route, seconds: first)
    }
    return steering.force(on: vehicle.load(as: Vehicle.self))
}

// MARK: Graphs

@_cdecl("GKShortestPath")
func GKShortestPath(_ start: AnyObject, _ goal: AnyObject, _ neighbors: @convention(block) (AnyObject) -> NSArray,
                    _ cost: @convention(block) (AnyObject, AnyObject) -> Float, _ estimate: @convention(block) (AnyObject, AnyObject) -> Float) -> Handle {
    /// A node by what it is, whatever it says it is equal to.
    struct Node: Hashable {
        let object: AnyObject
        static func == (a: Node, b: Node) -> Bool { a.object === b.object }
        func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(object)) }
    }
    let path = shortestPath(from: Node(object: start), to: Node(object: goal), neighbors: { neighbors($0.object).map { Node(object: $0 as AnyObject) } },
                            cost: { cost($0.object, $1.object) }, estimate: { estimate($0.object, $1.object) })
    return retained(path.map(\.object) as NSArray)
}

@_cdecl("GKOutline") func GKOutline(_ start: UnsafePointer<SIMD2<Float>>, _ count: Int, _ radius: Float, _ result: UnsafeMutablePointer<SIMD2<Float>>) {
    result.update(from: outline(of: points(start, count), radius: radius), count: count)
}
@_cdecl("GKBlocks") func GKBlocks(_ polygon: UnsafePointer<SIMD2<Float>>, _ count: Int, _ start: SIMD2<Float>, _ end: SIMD2<Float>) -> ObjCBool {
    ObjCBool(blocks(points(polygon, count), from: start, to: end))
}
@_cdecl("GKContains") func GKContains(_ polygon: UnsafePointer<SIMD2<Float>>, _ count: Int, _ point: SIMD2<Float>) -> ObjCBool {
    ObjCBool(contains(points(polygon, count), point))
}
@_cdecl("GKTriangulate")
func GKTriangulate(_ minimum: SIMD2<Float>, _ maximum: SIMD2<Float>, _ start: UnsafePointer<SIMD2<Float>>, _ counts: UnsafePointer<Int>, _ holes: Int,
                   _ triangle: @convention(block) (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> Void) {
    var offset = 0
    let polygons = points(counts, holes).map { count in defer { offset += count }; return points(start + offset, count) }
    for (a, b, c) in triangulate(minimum: minimum, maximum: maximum, holes: polygons) { triangle(a, b, c) }
}

// MARK: Decisions

@_cdecl("GKLearnTree") func GKLearnTree(_ answers: UnsafePointer<Int>, _ actions: UnsafePointer<Int>, _ examples: Int, _ questions: Int) -> Handle {
    func list(_ tree: LearnedTree) -> NSArray {
        switch tree {
        case .action(let action, let examples): [action, examples]
        case .question(let question, let answer, let examples, let yes, let no): [question, examples, answer, list(yes), list(no)]
        }
    }
    return retained(list(LearnedTree(examples: (0..<examples).map { points(answers + $0 * questions, questions) }, actions: points(actions, examples))))
}

typealias MovesBlock = @convention(block) (AnyObject) -> NSArray
typealias MoveBlock = @convention(block) (AnyObject, AnyObject) -> AnyObject
typealias PositionBlock = @convention(block) (AnyObject) -> Int

/// A game whose positions and moves are the program's objects.
private struct ObjectGame: Game {
    let movesIn: MovesBlock, after: MoveBlock, ownTurn: PositionBlock, value: PositionBlock, outcome: PositionBlock
    func moves(in position: AnyObject) -> [AnyObject] { movesIn(position).map { $0 as AnyObject } }
    func position(after move: AnyObject, in position: AnyObject) -> AnyObject { after(position, move) }
    func isOwnTurn(in position: AnyObject) -> Bool { ownTurn(position) != 0 }
    func score(of position: AnyObject) -> Int { value(position) }
    func hasWon(in position: AnyObject) -> Bool? { let outcome = outcome(position); return outcome == 0 ? nil : outcome > 0 }
}

@_cdecl("GKMinimax")
func GKMinimax(_ position: AnyObject, _ moves: NSArray, _ depth: Int, _ scores: UnsafeMutablePointer<Int>, _ movesIn: @escaping MovesBlock,
               _ after: @escaping MoveBlock, _ ownTurn: @escaping PositionBlock, _ score: @escaping PositionBlock, _ outcome: @escaping PositionBlock) {
    let game = ObjectGame(movesIn: movesIn, after: after, ownTurn: ownTurn, value: score, outcome: outcome)
    scores.update(from: minimaxScores(of: moves.map { $0 as AnyObject }, in: position, game: game, depth: depth), count: moves.count)
}
@_cdecl("GKMonteCarlo")
func GKMonteCarlo(_ position: AnyObject, _ budget: Int, _ exploration: Double, _ below: @escaping @convention(block) (Int) -> Int,
                  _ movesIn: @escaping MovesBlock, _ after: @escaping MoveBlock, _ ownTurn: @escaping PositionBlock, _ outcome: @escaping PositionBlock) -> Int {
    let game = ObjectGame(movesIn: movesIn, after: after, ownTurn: ownTurn, value: { _ in 0 }, outcome: outcome)
    return monteCarloMove(in: position, game: game, budget: budget, exploration: exploration) { below($0) } ?? -1
}

// MARK: Trees

private typealias Cells = CellTree<NSObject>
private func flat(_ minimum: SIMD2<Float>, _ maximum: SIMD2<Float>) -> Region { Region(SIMD3(minimum, 0), SIMD3(maximum, 0)) }

@_cdecl("GKCellTreeCreate") func GKCellTreeCreate(_ minimum: SIMD3<Float>, _ maximum: SIMD3<Float>, _ minimumSize: Float) -> Handle {
    retained(Cells(region: Region(minimum, maximum), minimumSize: minimumSize))
}
@_cdecl("GKCellTreeAdd") func GKCellTreeAdd(_ tree: AnyObject, _ element: AnyObject, _ minimum: SIMD3<Float>, _ maximum: SIMD3<Float>) -> Handle {
    retained((tree as! Cells).add(element as! NSObject, in: Region(minimum, maximum)))
}
@_cdecl("GKCellTreeElements")
func GKCellTreeElements(_ tree: AnyObject, _ minimum: SIMD3<Float>, _ maximum: SIMD3<Float>, _ isWhole: ObjCBool) -> Handle {
    let region = Region(minimum, maximum)
    return retained((tree as! Cells).elements(overlapping: region) { isWhole.boolValue ? region.contains($0) : region.overlaps($0) } as NSArray)
}
@_cdecl("GKCellTreeElementsAtPoint") func GKCellTreeElementsAtPoint(_ tree: AnyObject, _ point: SIMD3<Float>) -> Handle {
    retained((tree as! Cells).elements(at: point) as NSArray)
}
@_cdecl("GKCellTreeRemove") func GKCellTreeRemove(_ tree: AnyObject, _ element: AnyObject, _ cell: AnyObject?) -> ObjCBool {
    let (tree, element) = (tree as! Cells, element as! NSObject)
    return ObjCBool(cell.map { tree.remove(element, from: $0 as! Cells.Cell) } ?? tree.remove(element))
}
@_cdecl("GKCellGetRegion")
func GKCellGetRegion(_ cell: AnyObject, _ minimum: UnsafeMutablePointer<SIMD3<Float>>, _ maximum: UnsafeMutablePointer<SIMD3<Float>>) {
    let region = (cell as! Cells.Cell).region
    (minimum.pointee, maximum.pointee) = (region.minimum, region.maximum)
}

private typealias Rectangles = RectangleTree<NSObject>

@_cdecl("GKRectangleTreeCreate") func GKRectangleTreeCreate(_ limit: Int) -> Handle { retained(Rectangles(limit: limit)) }
@_cdecl("GKRectangleTreeAdd")
func GKRectangleTreeAdd(_ tree: AnyObject, _ element: AnyObject, _ minimum: SIMD2<Float>, _ maximum: SIMD2<Float>, _ split: Int) {
    (tree as! Rectangles).add(element as! NSObject, in: flat(minimum, maximum), split: .init(rawValue: split) ?? .halve)
}
@_cdecl("GKRectangleTreeRemove") func GKRectangleTreeRemove(_ tree: AnyObject, _ element: AnyObject, _ minimum: SIMD2<Float>, _ maximum: SIMD2<Float>) {
    (tree as! Rectangles).remove(element as! NSObject, in: flat(minimum, maximum))
}
@_cdecl("GKRectangleTreeElements") func GKRectangleTreeElements(_ tree: AnyObject, _ minimum: SIMD2<Float>, _ maximum: SIMD2<Float>) -> Handle {
    retained((tree as! Rectangles).elements(in: flat(minimum, maximum)) as NSArray)
}

// MARK: Noise

private func noise(_ object: AnyObject) -> Noise { object as! Noise }

@_cdecl("GKNoiseConstant") func GKNoiseConstant(_ value: Double) -> Handle { retained(Noise.constant(value)) }
@_cdecl("GKNoiseSpheres") func GKNoiseSpheres(_ frequency: Double) -> Handle { retained(Noise.spheres(frequency: frequency)) }
@_cdecl("GKNoiseCylinders") func GKNoiseCylinders(_ frequency: Double) -> Handle { retained(Noise.cylinders(frequency: frequency)) }
@_cdecl("GKNoiseCheckerboard") func GKNoiseCheckerboard(_ size: Double) -> Handle { retained(Noise.checkerboard(size: size)) }
@_cdecl("GKNoiseCoherent")
func GKNoiseCoherent(_ shape: Int, _ frequency: Double, _ octaves: Int, _ persistence: Double, _ lacunarity: Double, _ seed: Int32) -> Handle {
    retained(Noise.coherent([.perlin, .billow, .ridged][shape], frequency: frequency, octaves: octaves, persistence: persistence, lacunarity: lacunarity, seed: seed))
}
@_cdecl("GKNoiseVoronoi") func GKNoiseVoronoi(_ frequency: Double, _ displacement: Double, _ addsDistance: ObjCBool, _ seed: Int32) -> Handle {
    retained(Noise.voronoi(frequency: frequency, displacement: displacement, addsDistance: addsDistance.boolValue, seed: seed))
}
@_cdecl("GKNoiseValue") func GKNoiseValue(_ object: AnyObject, _ x: Double, _ y: Double) -> Float { Float(noise(object)[x, y]) }

@_cdecl("GKNoiseChanged") func GKNoiseChanged(_ object: AnyObject, _ change: Int, _ x: Double, _ y: Double, _ z: Double, _ other: AnyObject?) -> Handle {
    let noise = noise(object), amount = SIMD3(x, y, z)
    func combined(_ change: @escaping (Double, Double) -> Double) -> Noise { other.map { noise.combined(with: $0 as! Noise, change) } ?? noise }
    let result: Noise
    switch change {
    case 0: result = noise.mapped { abs($0) }
    case 1: result = noise.mapped { min(max($0, x), y) }
    case 2: result = noise.mapped { pow($0, x) }
    case 3: result = noise.mapped { -$0 }
    case 4: result = noise.moved { $0 + amount }
    case 5: result = noise.moved { $0 * amount }
    case 6: result = noise.rotated(by: amount)
    case 7: result = combined { $0 + $1 }
    case 8: result = combined { $0 * $1 }
    case 9: result = combined { min($0, $1) }
    case 10: result = combined { max($0, $1) }
    default: result = combined { pow($0, $1) }
    }
    return retained(result)
}
@_cdecl("GKNoiseDisplaced") func GKNoiseDisplaced(_ object: AnyObject, _ x: AnyObject, _ y: AnyObject, _ z: AnyObject) -> Handle {
    retained(noise(object).displaced(x: noise(x), y: noise(y), z: noise(z)))
}
@_cdecl("GKNoiseTurbulent") func GKNoiseTurbulent(_ object: AnyObject, _ frequency: Double, _ power: Double, _ roughness: Int, _ seed: Int32) -> Handle {
    retained(noise(object).turbulent(frequency: frequency, power: power, roughness: roughness, seed: seed))
}
@_cdecl("GKNoiseCurved") func GKNoiseCurved(_ object: AnyObject, _ from: UnsafePointer<Double>, _ to: UnsafePointer<Double>, _ count: Int) -> Handle {
    retained(noise(object).curved(through: (0..<count).map { (from: from[$0], to: to[$0]) }))
}
@_cdecl("GKNoiseTerraced") func GKNoiseTerraced(_ object: AnyObject, _ peaks: UnsafePointer<Double>, _ count: Int, _ isInverted: ObjCBool) -> Handle {
    retained(noise(object).terraced(at: points(peaks, count), inverted: isInverted.boolValue))
}
@_cdecl("GKNoiseSelected")
func GKNoiseSelected(_ noises: NSArray, _ selection: AnyObject, _ boundaries: UnsafePointer<Double>, _ boundaryCount: Int, _ blends: UnsafePointer<Double>,
                     _ blendCount: Int) -> Handle {
    retained(Noise.selected(noises.map { $0 as! Noise }, by: noise(selection), boundaries: points(boundaries, boundaryCount), blends: points(blends, blendCount)))
}

private final class Grid {
    var values: NoiseGrid
    init(_ values: NoiseGrid) { self.values = values }
}

@_cdecl("GKNoiseGridCreate")
func GKNoiseGridCreate(_ object: AnyObject?, _ size: SIMD2<Double>, _ origin: SIMD2<Double>, _ samples: SIMD2<Int32>, _ isSeamless: ObjCBool) -> Handle {
    retained(Grid(NoiseGrid(object.map(noise), size: size, origin: origin, columns: Int(samples.x), rows: Int(samples.y), isSeamless: isSeamless.boolValue)))
}
@_cdecl("GKNoiseGridValue") func GKNoiseGridValue(_ grid: AnyObject, _ column: Int, _ row: Int) -> Float { (grid as! Grid).values[column, row] }
@_cdecl("GKNoiseGridSetValue") func GKNoiseGridSetValue(_ grid: AnyObject, _ column: Int, _ row: Int, _ value: Float) { (grid as! Grid).values[column, row] = value }
@_cdecl("GKNoiseGridInterpolated") func GKNoiseGridInterpolated(_ grid: AnyObject, _ place: SIMD2<Float>) -> Float { (grid as! Grid).values.value(at: place) }

// MARK: Images

@_cdecl("GKTraceOutlines")
func GKTraceOutlines(_ mask: UnsafePointer<UInt8>, _ width: Int, _ height: Int, _ tolerance: Float,
                     _ outline: @convention(block) (UnsafePointer<SIMD2<Float>>, Int) -> Void) {
    let isFilled = points(mask, width * height).map { $0 != 0 }
    for polygon in outlines(of: isFilled, width: width, height: height, tolerance: tolerance) { polygon.withUnsafeBufferPointer { outline($0.baseAddress!, $0.count) } }
}
