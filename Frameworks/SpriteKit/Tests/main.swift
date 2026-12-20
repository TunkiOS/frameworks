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
