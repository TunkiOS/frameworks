import Foundation

/// The way of the lowest cost between two nodes, with both of them, or nothing if there is none. An estimate that is never
/// more than the cost makes it faster.
public func shortestPath<Node: Hashable>(from start: Node, to goal: Node, neighbors: (Node) -> [Node], cost: (Node, Node) -> Float,
                                         estimate: (Node, Node) -> Float) -> [Node] {
    var costs: [Node: Float] = [start: 0], previous: [Node: Node] = [:], done: Set<Node> = []
    var open = Heap<Node>()
    open.insert(start, at: 0)
    while let node = open.removeFirst() {
        if node == goal {
            var path = [goal], last = goal
            while let node = previous[last] { path.append(node); last = node }
            return path.reversed()
        }
        guard done.insert(node).inserted else { continue }
        for next in neighbors(node) where !done.contains(next) {
            let total = costs[node]! + cost(node, next)
            guard total < costs[next] ?? .infinity else { continue }
            (costs[next], previous[next]) = (total, node)
            open.insert(next, at: total + estimate(next, goal))
        }
    }
    return []
}

/// Elements by priority, the lowest first, and those of the same in the order they came.
private struct Heap<Element> {
    private var items: [(priority: Float, order: Int, element: Element)] = []
    private var count = 0

    private func isBefore(_ a: Int, _ b: Int) -> Bool { (items[a].priority, items[a].order) < (items[b].priority, items[b].order) }

    mutating func insert(_ element: Element, at priority: Float) {
        items.append((priority, count, element))
        count += 1
        var index = items.count - 1
        while index > 0, isBefore(index, (index - 1) / 2) { items.swapAt(index, (index - 1) / 2); index = (index - 1) / 2 }
    }

    mutating func removeFirst() -> Element? {
        guard !items.isEmpty else { return nil }
        items.swapAt(0, items.count - 1)
        let first = items.removeLast().element
        var index = 0
        while true {
            let smallest = [index, index * 2 + 1, index * 2 + 2].filter { $0 < items.count }.min { isBefore($0, $1) }
            guard let smallest, smallest != index else { return first }
            items.swapAt(index, smallest)
            index = smallest
        }
    }
}

/// A game that a strategist looks ahead in. A position is what is there after some moves.
public protocol Game {
    associatedtype Position
    associatedtype Move
    /// The moves there are for whoever is next, none at the end.
    func moves(in position: Position) -> [Move]
    func position(after move: Move, in position: Position) -> Position
    /// Whether the player that the strategist thinks for is next.
    func isOwnTurn(in position: Position) -> Bool
    /// How good a position is for that player.
    func score(of position: Position) -> Int
    /// Whether that player has won or lost, or nil if it is not over.
    func hasWon(in position: Position) -> Bool?
}

/// The largest score, which is of a won game.
public let winningScore = 1 << 24

/// The scores of a player's moves, as far as looking so many moves ahead tells if both sides do their best.
public func minimaxScores<Rules: Game>(of moves: [Rules.Move], in position: Rules.Position, game: Rules, depth: Int) -> [Int] {
    func value(_ position: Rules.Position, _ depth: Int, _ low: Int, _ high: Int) -> Int {
        if let hasWon = game.hasWon(in: position) { return hasWon ? winningScore : -winningScore }
        guard depth > 0 else { return game.score(of: position) }
        let moves = game.moves(in: position)
        guard !moves.isEmpty else { return game.score(of: position) }
        let isOwn = game.isOwnTurn(in: position)
        var (low, high, best) = (low, high, isOwn ? Int.min : Int.max)
        for move in moves {
            let score = value(game.position(after: move, in: position), depth - 1, low, high)
            best = isOwn ? max(best, score) : min(best, score)
            if isOwn { low = max(low, best) } else { high = min(high, best) }
            if low >= high { break }
        }
        return best
    }
    return moves.map { value(game.position(after: $0, in: position), max(0, depth - 1), .min, .max) }
}

/// A position that a strategist tried, with what came of it.
private final class Branch<Rules: Game> {
    let position: Rules.Position, isOwnMove: Bool
    var moves: [Rules.Move], children: [Branch<Rules>] = []
    var visits = 0.0, wins = 0.0
    init(_ position: Rules.Position, _ game: Rules, isOwnMove: Bool) {
        (self.position, self.isOwnMove) = (position, isOwnMove)
        moves = game.hasWon(in: position) == nil ? game.moves(in: position) : []
    }
}

/// The index of the move that most of the games played at random, more of them on what looks good, went through.
public func monteCarloMove<Rules: Game>(in position: Rules.Position, game: Rules, budget: Int, exploration: Double, below: (Int) -> Int) -> Int? {
    let root = Branch(position, game, isOwnMove: false)
    guard !root.moves.isEmpty else { return nil }
    let total = root.moves.count
    for _ in 0..<max(budget, total) {
        var path = [root], branch = root
        // Down where the wins are, or where few games were yet, to a move that was not tried.
        while branch.moves.isEmpty, !branch.children.isEmpty {
            func promise(_ child: Branch<Rules>) -> Double { child.wins / child.visits + (exploration * log(branch.visits) / child.visits).squareRoot() }
            branch = branch.children.max { promise($0) < promise($1) }!
            path.append(branch)
        }
        if !branch.moves.isEmpty {
            let child = Branch(game.position(after: branch.moves.removeFirst(), in: branch.position), game, isOwnMove: game.isOwnTurn(in: branch.position))
            branch.children.append(child)
            branch = child
            path.append(child)
        }
        // A game that does not end is a draw.
        var position = branch.position, result = 0.5
        for _ in 0..<500 {
            if let hasWon = game.hasWon(in: position) { result = hasWon ? 1 : 0; break }
            let moves = game.moves(in: position)
            guard !moves.isEmpty else { break }
            position = game.position(after: moves[min(max(below(moves.count), 0), moves.count - 1)], in: position)
        }
        for branch in path {
            branch.visits += 1
            branch.wins += branch.isOwnMove ? result : 1 - result
        }
    }
    return root.children.indices.max { (root.children[$0].visits, root.children[$0].wins) < (root.children[$1].visits, root.children[$1].wins) }
}

/// A tree of questions that tells an action from answers. Questions, answers and actions are numbers.
public indirect enum LearnedTree: Equatable {
    case action(Int, examples: Int)
    /// Whether the answer to a question is the one here.
    case question(Int, answer: Int, examples: Int, yes: LearnedTree, no: LearnedTree)

    public var examples: Int {
        switch self { case .action(_, let examples), .question(_, _, let examples, _, _): examples }
    }

    /// The tree whose questions tell the most of the examples' actions, each example with its answers to all questions.
    public init(examples: [[Int]], actions: [Int]) {
        func disorder(_ rows: [Int]) -> Double {
            let counts = rows.reduce(into: [:]) { $0[actions[$1], default: 0] += 1 }
            return counts.values.reduce(0) { let share = Double($1) / Double(rows.count); return $0 - share * log2(share) }
        }
        func build(_ rows: [Int]) -> LearnedTree {
            var best: (question: Int, answer: Int, left: Double)?
            let now = disorder(rows)
            for question in examples.first?.indices ?? 0..<0 where now > 0 {
                var tried: Set<Int> = []
                for row in rows where tried.insert(examples[row][question]).inserted {
                    let answer = examples[row][question]
                    let yes = rows.filter { examples[$0][question] == answer }, no = rows.filter { examples[$0][question] != answer }
                    guard !no.isEmpty else { continue }
                    let left = (Double(yes.count) * disorder(yes) + Double(no.count) * disorder(no)) / Double(rows.count)
                    if left < (best?.left ?? .infinity) - 1e-12 { best = (question, answer, left) }
                }
            }
            guard let best else {
                // The most common action, or the first of those.
                var counts: [Int: Int] = [:]
                for row in rows { counts[actions[row], default: 0] += 1 }
                let most = counts.values.max() ?? 0
                return .action(rows.map { actions[$0] }.first { counts[$0] == most } ?? 0, examples: rows.count)
            }
            return .question(best.question, answer: best.answer, examples: rows.count,
                             yes: build(rows.filter { examples[$0][best.question] == best.answer }),
                             no: build(rows.filter { examples[$0][best.question] != best.answer }))
        }
        self = build(Array(examples.indices))
    }
}
