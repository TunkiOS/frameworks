import Testing
@testable import UIKitPrivate

// Window scene orientation requests, by the rules UIKit documents for
// UIWindowScene.requestGeometryUpdate.

private let portrait: UInt = 1 << 1
private let upsideDown: UInt = 1 << 2
private let landscapeRight: UInt = 1 << 3
private let landscapeLeft: UInt = 1 << 4
private let allButUpsideDown = portrait | landscapeLeft | landscapeRight

@Test func orientationRequestKeepsASupportedCurrentOrientation() {
    #expect(OrientationRequest.resolve(requested: portrait | landscapeLeft, supported: allButUpsideDown, current: 4) == .turn(to: 4))
}

@Test func orientationRequestTurnsToTheFirstPreferred() {
    #expect(OrientationRequest.resolve(requested: landscapeLeft | landscapeRight, supported: allButUpsideDown, current: 1) == .turn(to: 3))
    #expect(OrientationRequest.resolve(requested: landscapeLeft, supported: allButUpsideDown, current: 1) == .turn(to: 4))
}

@Test func orientationRequestOutsideTheSupportedOnesIsDenied() {
    #expect(OrientationRequest.resolve(requested: upsideDown, supported: allButUpsideDown, current: 1) == .denied)
    #expect(OrientationRequest.resolve(requested: 0, supported: 0, current: 1) == .denied)
}

@Test func emptyOrientationRequestAcceptsAnySupported() {
    #expect(OrientationRequest.resolve(requested: 0, supported: landscapeRight, current: 1) == .turn(to: 3))
}
