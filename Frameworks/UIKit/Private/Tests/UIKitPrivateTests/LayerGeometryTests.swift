import Foundation
import Testing
@testable import UIKitPrivate

// Rounded outlines and flattened depth, from their definitions.

@Test func circularCornersStartAtTheRadius() {
    let corners = RoundedOutline.corners(x: 0, y: 0, width: 100, height: 50, radius: 10, continuous: false)
    #expect(corners.count == 4)
    let topLeft = corners[0]!
    #expect(topLeft.start == (0, 10) && topLeft.end == (10, 0))
    #expect(abs(topLeft.control1.y - 10 * (1 - RoundedOutline.circularControl)) < 1e-9)
    let bottomRight = corners[2]!
    #expect(bottomRight.start == (100, 40) && bottomRight.end == (90, 50))
}

@Test func continuousCornersReachFartherButStayInside() {
    let corners = RoundedOutline.corners(x: 0, y: 0, width: 100, height: 100, radius: 10, continuous: true)
    #expect(abs(corners[0]!.end.x - 15.28) < 1e-9)
    let tight = RoundedOutline.corners(x: 0, y: 0, width: 20, height: 20, radius: 10, continuous: true)
    #expect(tight[1]!.start == (10, 0) && tight[1]!.end == (20, 10))
}

@Test func unmaskedAndZeroCornersAreSquare() {
    let corners = RoundedOutline.corners(x: 0, y: 0, width: 10, height: 10, radius: 3, continuous: false, masked: [true, false, true, false])
    #expect(corners[0] != nil && corners[1] == nil && corners[2] != nil && corners[3] == nil)
    #expect(RoundedOutline.corners(x: 0, y: 0, width: 10, height: 10, radius: 0, continuous: true).allSatisfy { $0 == nil })
}

@Test func flatteningKeepsPlanarTransforms() {
    let shift: [Double] = [2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 0, 5, 7, 0, 1]
    #expect(DepthFlattening.isPlanar(shift))
    #expect(DepthFlattening.affine(shift, aboutX: 4, y: 4, width: 10, height: 10) == [2, 0, 0, 3, 5, 7])
}

@Test func flatteningForeshortensARotationAboutY() {
    let angle = 1.0471975511965976 // 60 degrees
    let c = cos(angle), s = sin(angle)
    let turn: [Double] = [c, 0, -s, 0, 0, 1, 0, 0, s, 0, c, 0, 0, 0, 0, 1]
    #expect(!DepthFlattening.isPlanar(turn))
    let flat = DepthFlattening.affine(turn, aboutX: 0, y: 0, width: 10, height: 10)!
    #expect(abs(flat[0] - 0.5) < 1e-9 && flat[3] == 1)
    let behind: [Double] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1]
    #expect(DepthFlattening.affine(behind, aboutX: 0, y: 0, width: 10, height: 10) == nil)
}
