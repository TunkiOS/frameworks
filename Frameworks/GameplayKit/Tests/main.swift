import AppKit
import GameplayKit
import SceneKit
import SpriteKit

// The numbers are what GameplayKit of macOS 27 gives for the same calls, unless a test says otherwise.

/// Stops at the first difference, or prints them all if REPORT_DIFFERENCES is set.
func check(_ condition: @autoclosure () throws -> Bool, _ note: String = "", line: UInt = #line) {
    if (try? condition()) == true { return }
    if ProcessInfo.processInfo.environment["REPORT_DIFFERENCES"] != nil { print("DIFF line \(line) \(note)") } else { preconditionFailure("line \(line) \(note)") }
}
func near(_ a: Float, _ b: Float, _ tolerance: Float = 1e-3) -> Bool { abs(a - b) <= tolerance }
func near(_ a: SIMD2<Float>, _ x: Float, _ y: Float, _ tolerance: Float = 1e-3) -> Bool { near(a.x, x, tolerance) && near(a.y, y, tolerance) }
func archived<Object: NSObject & NSSecureCoding>(_ object: Object) -> Object? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: Object.self, from: data)
}

// The names that the Swift overlay gives these, which the tests are built without.
extension GKEntity {
    func component<Kind: GKComponent>(ofType kind: Kind.Type) -> Kind? { __component(for: kind) as? Kind }
    func removeComponent(ofType kind: GKComponent.Type) { __removeComponent(for: kind) }
}
extension GKStateMachine {
    func state(forClass kind: GKState.Type) -> GKState? { perform(Selector(("stateForClass:")), with: kind)?.takeUnretainedValue() as? GKState }
}
func polygon(_ points: [SIMD2<Float>]) -> GKPolygonObstacle {
    var points = points
    return GKPolygonObstacle(__points: &points, count: points.count)
}

func randomSources() {
    let arc4 = GKARC4RandomSource(seed: Data("Key".utf8)), linear = GKLinearCongruentialRandomSource(seed: 5489), twister = GKMersenneTwisterRandomSource(seed: 5489)
    let first: [(GKRandomSource, [UInt32])] = [(arc4, [0xeb9f_7781, 0xb734_ca72, 0xa719_4a28, 0x67b6_4295]), (linear, [0x7de0_d578, 0x487c_136d, 0x6995_a832, 0xf7ee_b227]),
                                               (twister, [0xc96d_191c, 0x401f_7ac7, 0xb5ee_8cb6, 0xf258_d22d])]
    for (source, numbers) in first {
        check((0..<4).map { _ in UInt32(truncatingIfNeeded: source.nextInt()) } == numbers, "\(source)")
        // A copy and an archive go on from the same place.
        let copy = source.copy() as! GKRandomSource, next = source.nextInt()
        check(copy.nextInt() == next)
    }
    for source in [arc4, linear] { check(archived(source)?.nextInt() == source.nextInt()) }

    let bounded = GKMersenneTwisterRandomSource(seed: 5489)
    check((0..<6).map { _ in bounded.nextInt(upperBound: 100) } == [68, 71, 86, 45, 64, 70])
    check(bounded.nextInt(upperBound: 0) == 0 && bounded.nextInt(upperBound: 1) == 0)
    let uniform = GKMersenneTwisterRandomSource(seed: 5489)
    check(near(uniform.nextUniform(), 0.786821, 1e-6) && near(uniform.nextUniform(), 0.25048, 1e-6))
    let coin = GKMersenneTwisterRandomSource(seed: 5489)
    check((0..<8).map { _ in coin.nextBool() } == [true, false, true, true, false, false, false, false])
    check(GKMersenneTwisterRandomSource(seed: 5489).arrayByShufflingObjects(in: [0, 1, 2, 3, 4, 5]) as? [Int] == [5, 0, 1, 3, 4, 2])
    check((GKRandomSource.sharedRandom().arrayByShufflingObjects(in: [1, 2, 3]) as! [Int]).sorted() == [1, 2, 3] && ([1, 2, 3] as NSArray).shuffled().count == 3)

    // The seed of a linear source is where it is.
    let moving = GKLinearCongruentialRandomSource(seed: 1), before = moving.seed
    _ = moving.nextInt()
    check(before == 1 && moving.seed != 1)
    let dropped = GKARC4RandomSource(seed: Data("Key".utf8)), other = GKARC4RandomSource(seed: Data("Key".utf8))
    dropped.dropValues(3)
    for _ in 0..<3 { _ = other.nextBool() }
    check(dropped.seed == Data("Key".utf8))
}

func distributions() {
    let die = GKRandomDistribution.d6()
    check(die.lowestValue == 1 && die.highestValue == 6 && die.numberOfPossibleOutcomes == 6)
    check((0..<200).allSatisfy { _ in (1...6).contains(die.nextInt()) } && GKRandomDistribution.d20().highestValue == 20)
    check((0..<200).allSatisfy { _ in die.nextUniform() >= 0.16 })

    // No round starts with the number that ended the one before.
    let shuffled = GKShuffledDistribution(randomSource: GKMersenneTwisterRandomSource(seed: 1), lowestValue: 0, highestValue: 4)
    check((0..<15).map { _ in shuffled.nextInt() } == [0, 1, 4, 2, 3, 2, 4, 3, 0, 1, 3, 0, 2, 4, 1])

    let bell = GKGaussianDistribution(randomSource: GKMersenneTwisterRandomSource(seed: 1), lowestValue: 1, highestValue: 10000)
    check((0..<4).map { _ in bell.nextInt() } == [7188, 7085, 7048, 6827] && near(bell.mean, 5000.5, 1) && near(bell.deviation, 1666.5, 1))
    let given = GKGaussianDistribution(randomSource: GKRandomSource(), mean: 10, deviation: 2)
    check(given.lowestValue == 4 && given.highestValue == 16)
}

func agents() {
    let flat = GKAgent2D(), solid = GKAgent3D()
    check(flat.mass == 1 && flat.radius == 0.5 && flat.speed == 0 && flat.maxSpeed == 1 && flat.maxAcceleration == 1 && near(flat.rotation, .pi / 2) && flat.behavior == nil)
    check(solid.rightHanded && solid.rotation.columns.0 == [0, 0, 1] && solid.rotation.columns.1 == [0, 1, 0])
    flat.speed = 0.5
    flat.rotation = 1
    check(near(flat.velocity, 0.270151, 0.420735))
    flat.rotation = 7
    check(near(flat.rotation, 0.716815))

    func agent(_ x: Float, _ y: Float) -> GKAgent2D { let agent = GKAgent2D(); agent.position = [x, y]; return agent }
    let seeker = agent(0, 0), target = agent(10, 0)
    seeker.behavior = GKBehavior(goal: GKGoal(toSeekAgent: target), weight: 1)
    let way: [(Float, Float)] = [(0, 0.4), (0.398726, 1.008102), (1.239761, 1.549083), (2.199215, 1.830947)]
    for place in way { seeker.update(deltaTime: 1); check(near(seeker.position, place.0, place.1), "\(seeker.position)") }
    check(near(seeker.rotation, 0.285737) && near(seeker.speed, 1))

    // Fleeing gets farther away, and reaching a speed gets there.
    let runner = agent(0, 0)
    runner.behavior = GKBehavior(goals: [GKGoal(toFleeAgent: agent(1, 1)), GKGoal(toReachTargetSpeed: 0.8)])
    for _ in 0..<50 { runner.update(deltaTime: 0.1) }
    check(simd_distance(runner.position, [1, 1]) > 3)
    let walker = agent(0, 0)
    walker.behavior = GKBehavior(goal: GKGoal(toReachTargetSpeed: 0.7), weight: 1)
    for _ in 0..<60 { walker.update(deltaTime: 0.1) }
    check(near(walker.speed, 0.7, 0.05), "\(walker.speed)")

    // Around an obstacle, along a path and with others.
    let dodger = agent(0, 0)
    (dodger.rotation, dodger.speed, dodger.maxSpeed, dodger.maxAcceleration) = (0, 5, 5, 50)
    let rock = GKCircleObstacle(radius: 1)
    rock.position = [10, 0.1]
    dodger.behavior = GKBehavior(goal: GKGoal(toAvoid: [rock], maxPredictionTime: 3), weight: 100)
    var nearest = Float.infinity
    for _ in 0..<60 { dodger.update(deltaTime: 0.05); nearest = min(nearest, simd_distance(dodger.position, rock.position)) }
    check(nearest > 1 && dodger.position.x > 10, "\(nearest)")

    var places: [SIMD2<Float>] = [[0, 0], [10, 0], [10, 10]]
    let path = GKPath(__points: &places, count: places.count, radius: 0.5, cyclical: false), follower = agent(0, 1)
    (follower.maxSpeed, follower.maxAcceleration) = (2, 10)
    follower.behavior = GKBehavior(goals: [GKGoal(toFollow: path, maxPredictionTime: 1, forward: true), GKGoal(toReachTargetSpeed: 2)])
    for _ in 0..<300 { follower.update(deltaTime: 0.05) }
    check(follower.position.y > 5 && abs(follower.position.x - 10) < 3, "\(follower.position)")
    check(path.numPoints == 3 && path.radius == 0.5 && !path.isCyclical && path.float2(at: 1) == [10, 0] && path.float3(at: 1) == [10, 0, 0])

    // The delegate is told before and after.
    final class Watcher: NSObject, GKAgentDelegate {
        var calls = ""
        func agentWillUpdate(_ agent: GKAgent) { calls += "will " }
        func agentDidUpdate(_ agent: GKAgent) { calls += "did " }
    }
    let watcher = Watcher()
    flat.delegate = watcher
    flat.update(deltaTime: 1)
    check(watcher.calls == "will did ")
    check(near(archived(flat)!.rotation, flat.rotation))
}

func behaviors() {
    let one = GKGoal(toReachTargetSpeed: 1), two = GKGoal(toReachTargetSpeed: 1), behavior = GKBehavior(goals: [one, two])
    check(one != two && behavior.goalCount == 2 && behavior.weight(for: one) == 1)
    behavior.setWeight(3, for: two)
    behavior[one] = 0.5
    check(behavior[one] == 0.5 && behavior[two] == 3 && behavior.weight(for: GKGoal(toWander: 1)) == 0 && behavior[0] === one && behavior[1] === two)
    behavior.remove(one)
    let copy = behavior.copy() as! GKBehavior
    behavior.removeAllGoals()
    check(copy.goalCount == 1 && behavior.goalCount == 0)
    check(GKBehavior(goals: [one, one]).goalCount == 1 && GKBehavior(weightedGoals: [one: 2, two: 4]).weight(for: two) == 4)

    let group = GKCompositeBehavior(behaviors: [behavior, copy], andWeights: [1, 2])
    check(group.behaviorCount == 2 && group.goalCount == 0 && group.weight(for: copy) == 2 && group.weight(for: GKBehavior()) == 0 && group[GKBehavior()] == -1)
    group[behavior] = 4
    check(group[behavior] == 4 && group[0] === behavior)
    group.remove(behavior)
    check(group.behaviorCount == 1)
}

class Recorder: GKComponent {
    static var log: [String] = []
    var tag = 0
    override class var supportsSecureCoding: Bool { true }
    override func update(deltaTime seconds: TimeInterval) { Recorder.log.append("update \(tag) \(seconds)") }
    override func didAddToEntity() { Recorder.log.append("added \(tag) \(entity != nil)") }
    override func willRemoveFromEntity() { Recorder.log.append("removed \(tag) \(entity != nil)") }
}
final class OtherRecorder: Recorder {}

func entities() {
    func log() -> [String] { defer { Recorder.log = [] }; return Recorder.log }
    let entity = GKEntity(), first = Recorder(), other = OtherRecorder(), second = Recorder()
    (first.tag, other.tag, second.tag) = (1, 2, 3)
    for component in [other, first, second] { entity.addComponent(component) }
    // The third takes the place of the second, which is not told.
    check(log() == ["added 2 true", "added 1 true", "added 3 true"] && entity.components.count == 2)
    check(entity.component(ofType: Recorder.self) === second && entity.component(ofType: OtherRecorder.self) === other && entity.component(ofType: GKComponent.self) == nil)
    entity.update(deltaTime: 0.5)
    check(log() == ["update 2 0.5", "update 3 0.5"])
    entity.removeComponent(ofType: Recorder.self)
    check(log() == ["removed 3 true"] && entity.components.count == 1 && second.entity == nil)
    let copy = entity.copy() as! GKEntity
    check(copy.components.count == 1 && copy.components[0] !== other && copy.components[0].entity === copy && log().isEmpty)

    let system = GKComponentSystem(componentClass: Recorder.self), holder = GKEntity()
    holder.addComponent(second)
    system.addComponent(first)
    system.addComponent(foundIn: holder)
    system.addComponent(foundIn: entity)
    _ = log()
    system.update(deltaTime: 2)
    check(log() == ["update 1 2.0", "update 3 2.0"] && system.components.count == 2 && system[0] === first && system.componentClass == Recorder.self)
    system.removeComponent(foundIn: holder)
    system.removeComponent(first)
    check(system.components.isEmpty)
}

class Opening: GKState {
    static var log: [String] = []
    override func isValidNextState(_ next: AnyClass) -> Bool { next != type(of: self) }
    override func didEnter(from previous: GKState?) { Opening.log.append("\(type(of: self)) from \(previous.map { "\(type(of: $0))" } ?? "none")") }
    override func willExit(to next: GKState) { Opening.log.append("\(type(of: self)) exits") }
}
final class Playing: Opening { override func isValidNextState(_ next: AnyClass) -> Bool { true } }
final class Ended: Opening {}

func states() {
    let machine = GKStateMachine(states: [Opening(), Playing()])
    check(machine.currentState == nil && machine.canEnterState(Opening.self) && machine.enter(Opening.self) && !machine.enter(Opening.self) && machine.enter(Playing.self))
    check(Opening.log == ["Opening from none", "Opening exits", "Playing from Opening"] && machine.currentState is Playing)
    check(machine.state(forClass: Opening.self)?.stateMachine === machine && machine.state(forClass: Ended.self) == nil)
    check(GKState().isValidNextState(Ended.self))
}

func graphs() {
    func node(_ x: Float, _ y: Float) -> GKGraphNode2D { GKGraphNode2D(point: [x, y]) }
    let (a, b, c, d) = (node(0, 0), node(1, 0), node(2, 0), node(1, 5))
    a.addConnections(to: [b, d], bidirectional: true)
    c.addConnections(to: [b, d], bidirectional: true)
    check(a.findPath(to: c) == [a, b, c] && a.findPath(from: c) == [c, b, a] && a.findPath(to: a) == [a] && a.findPath(to: node(9, 9)).isEmpty)
    check(a.cost(to: d) == Float(26).squareRoot() && a.estimatedCost(to: b) == 1 && GKGraphNode().cost(to: GKGraphNode()) == 1)
    let graph = GKGraph([a, b, c, d]), e = node(3, 0)
    graph.connectToLowestCostNode(node: e, bidirectional: true)
    check(e.connectedNodes == [c] && c.connectedNodes.contains(e) && graph.nodes?.count == 5)
    graph.remove([b])
    check(graph.findPath(from: a, to: e) == [a, d, c, e] && b.connectedNodes.isEmpty)
    let copy = graph.copy() as! GKGraph, coded = archived(graph)
    for twin in [copy, coded!] {
        let nodes = twin.nodes as! [GKGraphNode2D]
        check(nodes.count == 4 && nodes[0] !== a && twin.findPath(from: nodes[0], to: nodes[3]).count == 4 && nodes[3].position == [3, 0])
    }

    let grid = GKGridGraph(fromGridStartingAt: [-1, 2], width: 4, height: 3, diagonalsAllowed: false)
    let start = grid.node(atGridPosition: [-1, 2])!, end = grid.node(atGridPosition: [2, 4])!, middle = grid.node(atGridPosition: [0, 3])!
    check(grid.nodes?.count == 12 && grid.gridWidth == 4 && grid.gridHeight == 3 && grid.gridOrigin == [-1, 2] && grid.node(atGridPosition: [9, 9]) == nil)
    check(middle.connectedNodes.count == 4 && start.findPath(to: end).count == 6 && near(start.estimatedCost(to: end), 3.60555))
    grid.remove([middle])
    check(grid.node(atGridPosition: [0, 3]) == nil && start.findPath(to: end).count == 6)
    let again = GKGridGraphNode(gridPosition: [0, 3])
    grid.connectToAdjacentNodes(node: again)
    check(again.connectedNodes.count == 4 && grid.nodes?.count == 12)
    let diagonal = GKGridGraph(fromGridStartingAt: [0, 0], width: 3, height: 3, diagonalsAllowed: true)
    check(diagonal.node(atGridPosition: [1, 1])!.connectedNodes.count == 8)
}

func obstacleGraphs() {
    let box = polygon([[4, -2], [6, -2], [6, 2], [4, 2]]), graph = GKObstacleGraph(obstacles: [box], bufferRadius: 0.5)
    let corners = graph.nodes as! [GKGraphNode2D]
    check(corners.count == 4 && corners.allSatisfy { $0.connectedNodes.count == 2 } && graph.nodes(for: box) == corners && graph.bufferRadius == 0.5 && graph.obstacles == [box])
    check(near(corners[0].position, 3.5, -2.5) && corners[0].position.x < 3.5)
    let start = GKGraphNode2D(point: [0, 0]), end = GKGraphNode2D(point: [10, 1])
    graph.connectUsingObstacles(node: start)
    graph.connectUsingObstacles(node: end)
    let path = graph.findPath(from: start, to: end) as! [GKGraphNode2D]
    check(path.count == 4 && near(path[1].position, 3.5, 2.5) && near(path[2].position, 6.5, 2.5))
    let inside = GKGraphNode2D(point: [5, 0])
    graph.connectUsingObstacles(node: inside)
    check(inside.connectedNodes.isEmpty)
    graph.remove([inside])
    graph.connectUsingObstacles(node: inside, ignoring: [box])
    check(inside.connectedNodes.count == 6)
    graph.remove([inside])

    graph.lockConnection(from: start, to: end)
    check(graph.isConnectionLocked(from: start, to: end) && !graph.isConnectionLocked(from: end, to: start))
    graph.unlockConnection(from: start, to: end)
    let second = polygon([[1, -1], [2, -1], [2, 1], [1, 1]])
    graph.addObstacles([second])
    check(graph.nodes?.count == 10 && (graph.findPath(from: start, to: end) as! [GKGraphNode2D])[1].position.x < 1)
    graph.removeObstacles([second])
    check(graph.nodes?.count == 6 && start.connectedNodes.count == 2)
    graph.removeAllObstacles()
    check(graph.nodes?.count == 2 && start.connectedNodes == [end])
    check(box.vertexCount == 4 && box.vertex(at: 1) == [6, -2] && box.vertex(at: 9) == [0, 0] && archived(box)?.vertex(at: 2) == [6, 2])
}

func meshGraphs() {
    let box = polygon([[4, -2], [6, -2], [6, 2], [4, 2]])
    // How many nodes there are for each choice, and how many connections all of them have.
    for (mode, nodes, connections) in [(1, 8, 32), (2, 8, 16), (4, 16, 48), (5, 24, 112), (6, 24, 96)] as [(UInt, Int, Int)] {
        let graph = GKMeshGraph(bufferRadius: 0, minCoordinate: [0, -5], maxCoordinate: [10, 5])
        check(graph.triangulationMode == .vertices && graph.triangleCount == 0)
        graph.triangulationMode = GKMeshGraphTriangulationMode(rawValue: mode)
        graph.addObstacles([box])
        graph.triangulate()
        check(graph.triangleCount == 8 && graph.nodes?.count == nodes, "mode \(mode) \(graph.nodes!.count)")
        check(graph.nodes!.reduce(0) { $0 + $1.connectedNodes.count } == connections, "mode \(mode) \(graph.nodes!.reduce(0) { $0 + $1.connectedNodes.count })")
        guard mode == 1 else { continue }
        let start = GKGraphNode2D(point: [0.5, 0]), end = GKGraphNode2D(point: [9.5, 0])
        graph.connectUsingObstacles(node: start)
        graph.connectUsingObstacles(node: end)
        check(start.connectedNodes.count == 3 && start.findPath(to: end).count >= 4)
        check(graph.obstacles == [box] && archived(graph)?.triangleCount == 8)
    }
}

func decisions() {
    let tree = GKDecisionTree(attribute: "rain" as NSString), root = tree.rootNode!
    root.createBranch(value: 1, attribute: "stay" as NSString)
    let wind = root.createBranch(value: 0, attribute: "wind" as NSString)
    wind.createBranch(predicate: NSPredicate(format: "SELF > 10"), attribute: "kite" as NSString)
    wind.createBranch(predicate: NSPredicate(format: "SELF <= 10"), attribute: "walk" as NSString)
    func action(_ answers: [String: Int]) -> String? { tree.findAction(forAnswers: Dictionary(uniqueKeysWithValues: answers.map { (AnyHashable($0.key), $0.value as NSNumber) })) as? String }
    check(action(["rain": 1]) == "stay" && action(["rain": 0, "wind": 20]) == "kite" && action(["rain": 0, "wind": 5]) == "walk")
    check(action([:]) == nil && action(["rain": 7]) == nil && action(["rain": 0]) == nil)
    check(tree.description == "\nrain(depth:1, ex:0)\n\t1, stay(depth:1, ex:0)\n\t0, wind(depth:1, ex:0)\n\t\tSELF > 10, kite(depth:1, ex:0)\n\t\tSELF <= 10, walk(depth:1, ex:0)\n", tree.description)

    let chance = GKDecisionTree(attribute: "any" as NSString)
    chance.randomSource = GKMersenneTwisterRandomSource(seed: 1)
    chance.rootNode!.createBranch(weight: 1, attribute: "rare" as NSString)
    chance.rootNode!.createBranch(weight: 9, attribute: "often" as NSString)
    let often = (0..<200).filter { _ in chance.findAction(forAnswers: [:]) as? String == "often" }.count
    check((150..<200).contains(often))

    let examples = [("sunny", true), ("sunny", false), ("rainy", true), ("rainy", false)].map { [$0.0 as NSString, NSNumber(value: $0.1)] as [NSObjectProtocol] }, actions = ["play", "play", "stay", "play"] as [NSString]
    let learned = GKDecisionTree(examples: examples, actions: actions, attributes: ["outlook", "windy"] as [NSString])
    let place = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).tree")
    check(learned.export(to: place, error: nil))
    for tree in [learned, GKDecisionTree(url: place, error: nil)] {
        for (example, action) in zip(examples, actions) {
            check(tree.findAction(forAnswers: ["outlook" as NSString: example[0], "windy" as NSString: example[1]]) as? NSString == action)
        }
    }
    try? FileManager.default.removeItem(at: place)
}

final class Player: NSObject, GKGameModelPlayer {
    let playerId: Int
    init(_ id: Int) { playerId = id }
}
final class Take: NSObject, GKGameModelUpdate {
    var value = 0
    let count: Int
    init(_ count: Int) { self.count = count }
}
/// Players take one to three stones in turn, and who takes the last one wins.
class Stones: NSObject, GKGameModel {
    static let all = [Player(1), Player(2)]
    var left: Int, turn = 0
    required init(_ left: Int) { self.left = left }
    var players: [GKGameModelPlayer]? { Stones.all }
    var activePlayer: GKGameModelPlayer? { Stones.all[turn] }
    func copy(with zone: NSZone? = nil) -> Any { let copy = Self(left); copy.turn = turn; return copy }
    func setGameModel(_ model: GKGameModel) { (left, turn) = ((model as! Stones).left, (model as! Stones).turn) }
    func gameModelUpdates(for player: GKGameModelPlayer) -> [GKGameModelUpdate]? { left > 0 ? (1...min(3, left)).map(Take.init) : nil }
    func apply(_ update: GKGameModelUpdate) { left -= (update as! Take).count; turn = 1 - turn }
    func isWin(for player: GKGameModelPlayer) -> Bool { left == 0 && Stones.all[1 - turn].playerId == player.playerId }
    func isLoss(for player: GKGameModelPlayer) -> Bool { left == 0 && Stones.all[turn].playerId == player.playerId }
}

final class ScoredStones: Stones { func score(for player: GKGameModelPlayer) -> Int { 0 } }

func strategists() {
    let minmax = GKMinmaxStrategist()
    check(minmax.maxLookAheadDepth == 1 && minmax.bestMoveForActivePlayer() == nil)
    minmax.maxLookAheadDepth = 7
    minmax.gameModel = Stones(3)
    check(minmax.bestMoveForActivePlayer() == nil)
    for (left, best, value) in [(3, 3, 1), (4, 1, -1), (5, 1, 1), (6, 2, 1), (7, 3, 1)] {
        minmax.gameModel = ScoredStones(left)
        let move = minmax.bestMoveForActivePlayer() as? Take
        check(move?.count == best && move?.value == value << 24, "\(left) \(move?.value ?? 0)")
        check((minmax.randomMove(for: Stones.all[0], fromNumberOfBestMoves: 1) as? Take)?.count == best)
    }
    let chance = GKMonteCarloStrategist()
    check(chance.budget == 15 && chance.explorationParameter == 4)
    (chance.budget, chance.explorationParameter, chance.gameModel, chance.randomSource) = (2000, 1, Stones(3), GKMersenneTwisterRandomSource(seed: 1))
    check((chance.bestMoveForActivePlayer() as? Take)?.count == 3)
}

func trees() {
    // Cells hold what their regions hold, as documented.
    let quad = GKQuadtree<NSString>(boundingQuad: GKQuad(quadMin: [0, 0], quadMax: [16, 16]), minimumCellSize: 1)
    let node = quad.add("a", at: [1, 1])
    quad.add("b", in: GKQuad(quadMin: [2, 2], quadMax: [4, 4]))
    check(quad.elements(in: GKQuad(quadMin: [0, 0], quadMax: [16, 16])).count == 2 && quad.elements(in: GKQuad(quadMin: [0, 0], quadMax: [2, 2])) == ["a"])
    check(quad.elements(at: [3, 3]) == ["b"] && node.quad.quadMax.x > 0 && quad.remove("a", using: node) && !quad.remove("a") && quad.remove("b"))
    let space = GKOctree<NSString>(boundingBox: GKBox(boxMin: [0, 0, 0], boxMax: [16, 16, 16]), minimumCellSize: 1)
    let cell = space.add("a", at: [1, 1, 1])
    check(space.elements(in: GKBox(boxMin: [0, 0, 0], boxMax: [2, 2, 2])) == ["a"] && cell.box.boxMax.x > 0 && space.remove("a", using: cell))
    let rectangles = GKRTree<NSString>(maxNumberOfChildren: 3)
    check(rectangles.queryReserve == 1)
    for index in 0..<20 {
        rectangles.addElement("\(index)" as NSString, boundingRectMin: [Float(index), Float(index)], boundingRectMax: [Float(index) + 1.5, Float(index) + 1.5],
                              splitStrategy: GKRTreeSplitStrategy(rawValue: index % 4)!)
    }
    check(rectangles.elements(inBoundingRectMin: [3, 3], rectMax: [5, 5]) == ["3"])
    rectangles.removeElement("3", boundingRectMin: [3, 3], boundingRectMax: [4.5, 4.5])
    check(rectangles.elements(inBoundingRectMin: [3, 3], rectMax: [5, 5]).isEmpty && rectangles.elements(inBoundingRectMin: [-1, -1], rectMax: [99, 99]).count == 19)
}

func rules() {
    let system = GKRuleSystem()
    var log = ""
    func rule(_ name: String, _ salience: Int, _ test: @escaping (GKRuleSystem) -> Bool, _ action: @escaping (GKRuleSystem) -> Void) -> GKRule {
        let rule = GKRule(blockPredicate: { log += name; return test($0) }, action: { log += name.uppercased(); action($0) })
        rule.salience = salience
        return rule
    }
    system.add(rule("a", 0, { $0.grade(forFact: "x" as NSString) > 0 }) { $0.assertFact("y" as NSString, grade: 0.3) })
    system.add(rule("b", 0, { _ in true }) { $0.assertFact("x" as NSString) })
    system.add([rule("c", 5, { _ in false }) { _ in }, rule("d", 5, { _ in true }) { $0.assertFact("z" as NSString, grade: 0.25) }])
    check(system.agenda.count == 4)
    system.evaluate()
    // All are tested, then those that are true act, and each new fact tests the rest.
    check(log == "cdabDcaBcaAc" && system.executed.count == 3 && system.facts.count == 3 && near(system.grade(forFact: "y" as NSString), 0.3), log)
    check(system.minimumGrade(forFacts: ["x" as NSString, "z" as NSString]) == 0.25 && system.maximumGrade(forFacts: ["x" as NSString, "z" as NSString]) == 1)
    system.retractFact("x" as NSString, grade: 0.5)
    check(system.grade(forFact: "x" as NSString) == 0.5)
    system.retractFact("x" as NSString)
    check(system.facts.count == 2)
    system.assertFact("w" as NSString, grade: -1)
    check(system.grade(forFact: "w" as NSString) == -1)
    system.reset()
    check(system.facts.isEmpty && system.executed.isEmpty && system.agenda.count == 4 && system.rules.count == 4)

    let predicates = GKRuleSystem()
    predicates.state["k"] = 5
    predicates.add(GKRule(predicate: NSPredicate(format: "$k == 5"), assertingFact: "five" as NSString, grade: 0.75))
    predicates.add(GKRule(predicate: NSPredicate(format: "$k > 9"), assertingFact: "big" as NSString, grade: 1))
    predicates.evaluate()
    check(predicates.grade(forFact: "five" as NSString) == 0.75 && predicates.grade(forFact: "big" as NSString) == 0)
}

func noise() {
    func row(_ noise: GKNoise) -> [Float] { [noise.value(atPosition: [-1.6, 0.3]), noise.value(atPosition: [0.4, 0.7]), noise.value(atPosition: [1.9, -0.2])] }
    let spheres = GKNoise(GKSpheresNoiseSource(frequency: 1)), base = row(spheres)
    check(near(spheres.value(atPosition: [0, 0]), 1) && near(spheres.value(atPosition: [0.5, 0]), -1) && near(spheres.value(atPosition: [0.25, 0]), 0))
    check(GKNoise().value(atPosition: [3, 4]) == 0 && GKNoise(GKConstantNoiseSource(value: 0.4)).value(atPosition: [3, 4]) == 0.4)
    check(GKNoise(GKCheckerboardNoiseSource(squareSize: 1)).value(atPosition: [0.5, 0.5]) == -GKNoise(GKCheckerboardNoiseSource(squareSize: 1)).value(atPosition: [1.5, 0.5]))
    let changed = GKNoise(GKSpheresNoiseSource(frequency: 1))
    changed.invert()
    check(zip(row(changed), base).allSatisfy { near($0, -$1) })
    changed.applyAbsoluteValue()
    check(zip(row(changed), base).allSatisfy { near($0, abs($1)) })
    changed.add(GKNoise(GKConstantNoiseSource(value: -0.5)))
    changed.clamp(lowerBound: -0.1, upperBound: 0.2)
    check(zip(row(changed), base).allSatisfy { near($0, min(0.2, max(-0.1, abs($1) - 0.5))) })
    let doubled = GKNoise(GKSpheresNoiseSource(frequency: 1))
    doubled.scale(by: [2, 2, 2])
    check(near(doubled.value(atPosition: [0.125, 0]), spheres.value(atPosition: [0.0625, 0])) || near(doubled.value(atPosition: [0.125, 0]), spheres.value(atPosition: [0.25, 0])))

    // The numbers of coherent noise are ours, but the same seed gives the same ones.
    for make in [{ GKPerlinNoiseSource(frequency: 1, octaveCount: 4, persistence: 0.5, lacunarity: 2, seed: $0) }, { GKBillowNoiseSource(frequency: 1, octaveCount: 4, persistence: 0.5, lacunarity: 2, seed: $0) },
                 { GKRidgedNoiseSource(frequency: 1, octaveCount: 4, lacunarity: 2, seed: $0) }, { GKVoronoiNoiseSource(frequency: 1, displacement: 1, distanceEnabled: false, seed: $0) }] as [(Int32) -> GKNoiseSource] {
        let (one, same, other) = (row(GKNoise(make(1))), row(GKNoise(make(1))), row(GKNoise(make(2))))
        check(one == same && one != other && one.allSatisfy { (-1...1).contains($0) })
    }
    let source = GKPerlinNoiseSource()
    check(source.frequency == 1 && source.octaveCount == 6 && source.persistence == 0.5 && source.lacunarity == 2 && source.seed == 0)

    let map = GKNoiseMap(spheres, size: [1, 1], origin: [0, 0], sampleCount: [5, 3], seamless: false)
    check(map.sampleCount == [5, 3] && !map.isSeamless && near(map.value(at: [0, 0]), 1) && near(map.interpolatedValue(at: [0.5, 0]), (map.value(at: [0, 0]) + map.value(at: [1, 0])) / 2))
    map.setValue(0.25, at: [1, 1])
    check(map.value(at: [1, 1]) == 0.25 && GKNoiseMap().sampleCount == [100, 100])
}

func scenes() {
    let scene = GKScene(), entity = GKEntity()
    scene.addEntity(entity)
    scene.addGraph(GKGraph([GKGraphNode2D(point: [1, 2])]), name: "g")
    check(scene.entities.count == 1 && scene.graphs["g"]?.nodes?.count == 1 && scene.rootNode == nil)
    scene.rootNode = SKScene(size: CGSize(width: 10, height: 10))
    let copy = scene.copy() as! GKScene
    check(copy.entities.count == 1 && copy.entities[0] !== entity && copy.rootNode == nil && scene.rootNode is SKScene)
    scene.removeEntity(entity)
    scene.removeGraph("g")
    check(scene.entities.isEmpty && scene.graphs.isEmpty)
}

func nodeComponents() {
    let node = SKNode(), entity = GKEntity(), agent = GKAgent2D()
    node.position = CGPoint(x: 100, y: 50)
    node.entity = entity
    check(node.entity === entity)
    let component = GKSKNodeComponent(node: node)
    check(component.node === node && node.entity == nil)
    entity.addComponent(component)
    check(node.entity === entity)
    component.agentWillUpdate(agent)
    check(agent.position == [100, 50] && agent.rotation == 0)
    agent.position = [70, 80]
    agent.rotation = 2
    component.agentDidUpdate(agent)
    check(node.position == CGPoint(x: 70, y: 80) && near(Float(node.zRotation), 2))
    entity.removeComponent(ofType: GKSKNodeComponent.self)
    check(node.entity == nil)

    let solid = SCNNode(), solidComponent = GKSCNNodeComponent(node: solid), solidAgent = GKAgent3D()
    solid.position = SCNVector3(1, 2, 3)
    entity.addComponent(solidComponent)
    solidComponent.agentWillUpdate(solidAgent)
    check(solid.entity === entity && solidAgent.position == [1, 2, 3])
    solidAgent.position = [4, 5, 6]
    solidComponent.agentDidUpdate(solidAgent)
    check(solid.position.x == 4 && solid.position.z == 6 && near(abs(Float(solid.orientation.w)), 1))
}

func nodeObstacles() {
    func points(_ obstacles: [GKPolygonObstacle]) -> [SIMD2<Float>] { obstacles.flatMap { obstacle in (0..<obstacle.vertexCount).map { obstacle.vertex(at: $0) } } }
    func same(_ obstacles: [GKPolygonObstacle], _ expected: [SIMD2<Float>]) -> Bool {
        let points = points(obstacles)
        return points.count == expected.count && zip(points, expected).allSatisfy { near($0, $1.x, $1.y, 0.02) }
    }
    let root = SKNode(), sprite = SKSpriteNode(color: .red, size: CGSize(width: 10, height: 20))
    root.position = CGPoint(x: 5, y: 5)
    sprite.position = CGPoint(x: 100, y: 50)
    root.addChild(sprite)
    check(same(SKNode.obstacles(fromNodeBounds: [sprite]), [[100, 45], [110, 45], [110, 65], [100, 65]]))
    sprite.zRotation = 0.3
    check(same(SKNode.obstacles(fromNodeBounds: [sprite]), [[103.18, 43.97], [112.73, 46.92], [106.82, 66.03], [97.27, 63.08]]))
    sprite.zRotation = 0
    check(SKNode.obstacles(fromNodePhysicsBodies: [sprite]).isEmpty)
    let scene = SKScene(size: CGSize(width: 200, height: 200)), body = SKNode()
    body.position = CGPoint(x: 105, y: 55)
    scene.addChild(body)
    body.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 8, height: 6))
    check(same(SKNode.obstacles(fromNodePhysicsBodies: [body]), [[101, 52], [109, 52], [109, 58], [101, 58]]), "\(points(SKNode.obstacles(fromNodePhysicsBodies: [body])))")
    body.physicsBody = SKPhysicsBody(circleOfRadius: 5)
    check(same(SKNode.obstacles(fromNodePhysicsBodies: [body]), [[110, 55], [108.54, 58.54], [105, 60], [101.46, 58.54], [100, 55], [101.46, 51.46], [105, 50], [108.54, 51.46]]))

    // An image of which only the left half is not clear.
    let context = CGContext(data: nil, width: 20, height: 10, bitsPerComponent: 8, bytesPerRow: 80, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
    let picture = SKSpriteNode(texture: SKTexture(cgImage: context.makeImage()!)), outline = points(SKNode.obstacles(fromSpriteTextures: [picture], accuracy: 1))
    check(outline.count >= 4 && outline.allSatisfy { $0.x < 1.5 && $0.x > -11.5 && abs($0.y) < 6.5 }, "\(outline)")
}

func maps() {
    let gray = GKNoise(GKSpheresNoiseSource(frequency: 1)), map = GKNoiseMap(gray, size: [1, 1], origin: [0, 0], sampleCount: [5, 3], seamless: false)
    let texture = SKTexture(noiseMap: map), image = texture.cgImage()
    check(texture.size() == CGSize(width: 5, height: 3) && image.width == 5 && image.height == 3)
    let bytes = image.dataProvider!.data! as Data, lowest = image.bytesPerRow * 2
    // The first value is 1, which is white, and it is in the lowest row.
    check(bytes[lowest] == 255 && bytes[lowest + 2] == 255)

    let tile = SKTileDefinition(texture: texture), (floor, wall) = (SKTileGroup(tileDefinition: tile), SKTileGroup(tileDefinition: tile))
    let nodes = SKTileMapNode.tileMapNodes(tileSet: SKTileSet(tileGroups: [floor, wall]), columns: 5, rows: 3, tileSize: CGSize(width: 8, height: 8), from: map, tileTypeNoiseMapThresholds: [0])
    check(nodes.count == 2 && nodes[0].numberOfColumns == 5 && nodes[0].numberOfRows == 3 && nodes[1].enableAutomapping)
    for row in 0..<3 {
        for column in 0..<5 {
            check(nodes[0].tileGroup(atColumn: .init(column), row: .init(row)) === floor)
            check((nodes[1].tileGroup(atColumn: .init(column), row: .init(row)) === wall) == (map.value(at: [Int32(column), Int32(row)]) >= 0), "tile \(column) \(row)")
        }
    }
}

randomSources()
distributions()
agents()
behaviors()
entities()
states()
graphs()
obstacleGraphs()
meshGraphs()
decisions()
strategists()
trees()
rules()
noise()
scenes()
nodeComponents()
nodeObstacles()
maps()
print("GameplayKit passed")
