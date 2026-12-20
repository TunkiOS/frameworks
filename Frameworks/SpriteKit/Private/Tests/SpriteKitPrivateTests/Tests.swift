import SpriteCore
import SpriteGraph
import Testing
@testable import SpriteKitPrivate

// Direction values follow the SDK's declaration order: up, down, right, left.
@MainActor @Test func directionCodesFollowTheSDKOrder() {
    #expect(TransitionDirectionCode.up.rawValue == 0)
    #expect(TransitionDirectionCode.down.rawValue == 1)
    #expect(TransitionDirectionCode.right.rawValue == 2)
    #expect(TransitionDirectionCode.left.rawValue == 3)
    #expect(TransitionDirectionCode(rawValue: 3)?.engine == .left)
}

// Both pause flags default to true on every transition style.
@MainActor @Test func transitionsPauseBothScenesByDefault() {
    let style = TransitionStyle(.push(.left), duration: 0.5)
    #expect(style.pausesOutgoingScene && style.pausesIncomingScene)
    let engine = style.engine
    #expect(engine.effect == .push(.left))
    #expect(engine.duration == 0.5)
    #expect(engine.pausesOutgoingScene && engine.pausesIncomingScene)
}

@MainActor @Test func transitionFlagsAndNegativeDurationsConvert() {
    var style = TransitionStyle(.doorway, duration: -1)
    style.pausesIncomingScene = false
    let engine = style.engine
    #expect(engine.duration == 0)
    #expect(engine.pausesOutgoingScene)
    #expect(!engine.pausesIncomingScene)
}

// The bit values and the eight-neighbour mask are those declared in the SDK.
@Test func adjacencyBitsMatchTheSDK() {
    #expect(TileAdjacency.up.rawValue == 1)
    #expect(TileAdjacency.upperLeft.rawValue == 128)
    #expect(TileAdjacency.all.rawValue == 255)
}

@Test func adjacencyIsReadFromFilledNeighbours() {
    let filled: Set<[Int]> = [[1, 2], [2, 1], [0, 0]]
    let pattern = TileRuleResolver.adjacency(column: 1, row: 1) { filled.contains([$0, $1]) }
    #expect(pattern == [.up, .right, .lowerLeft])
}

@Test func ruleMatchesOnlyTheExactPattern() {
    let rules = [
        TileRule(adjacency: .all, definitions: ["inner"]),
        TileRule(adjacency: [.up, .down], definitions: ["column"]),
        TileRule(adjacency: [.up, .down], definitions: ["shadowed"]),
    ]
    #expect(TileRuleResolver.rule(in: rules, matching: [.up, .down])?.definitions == ["column"])
    #expect(TileRuleResolver.rule(in: rules, matching: [.up]) == nil)
    #expect(TileRuleResolver.rule(in: rules, matching: .all)?.definitions == ["inner"])
}
