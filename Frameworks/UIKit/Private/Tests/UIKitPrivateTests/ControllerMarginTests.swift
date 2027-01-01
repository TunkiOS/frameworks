import Foundation
import Testing
@testable import UIKitPrivate

@Test func controllerMarginsFollowTheWidth() {
    #expect(ControllerMargins.side(width: 375) == 16 && ControllerMargins.side(width: 402) == 16 && ControllerMargins.side(width: 403) == 20)
    #expect(ControllerMargins.side(width: 416, narrow: true) == 16)
}

@Test func controllerMarginsReachIntoAView() {
    #expect([0, 10, 20, 40].map { ControllerMargins.reach(20, gap: $0) } == [20, 10, 0, 0])
    #expect(ControllerMargins.reach(20, gap: -10) == 20)
}
