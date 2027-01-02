import Foundation
import Testing
@testable import UIKitPrivate

/// A transform in the plane as sixteen numbers.
private func flat(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ x: Double = 0, _ y: Double = 0) -> [Double] {
    [a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, x, y, 0, 1]
}

private func near(_ one: [Double], _ other: [Double]) -> Bool { zip(one, other).allSatisfy { abs($0 - $1) < 1e-9 } }

@Test func transformMixTurns() {
    // Half of a turn is a turn by half, and nothing shrinks on the way.
    let (still, turned) = (flat(1, 0, 0, 1), flat(cos(1), sin(1), -sin(1), cos(1), 10, 4))
    #expect(near(TransformMix.mix(still, turned, 0.5), flat(cos(0.5), sin(0.5), -sin(0.5), cos(0.5), 5, 2)))
    #expect(near(TransformMix.mix(still, turned, 0), still) && near(TransformMix.mix(still, turned, 1), turned))
    // From one side of a half turn to the other it goes the short way.
    let (left, right) = (flat(cos(3), sin(3), -sin(3), cos(3)), flat(cos(-3), sin(-3), -sin(-3), cos(-3)))
    #expect(near(TransformMix.mix(left, right, 0.5), flat(-1, 0, 0, -1)))
}

@Test func transformMixOfOthers() {
    #expect(near(TransformMix.mix(flat(1, 0, 0, 1), flat(3, 0, 1, 5), 0.5), flat(2, 0, 0.5, 3)))
    #expect(near(TransformMix.mix(flat(0, 0, 0, 0), flat(1, 0, 0, 1), 0.25), flat(0.25, 0, 0, 0.25)))
    var deep = flat(1, 0, 0, 1)
    deep[11] = -0.5
    #expect(TransformMix.mix(flat(1, 0, 0, 1), deep, 0.5)[11] == -0.25)
}
