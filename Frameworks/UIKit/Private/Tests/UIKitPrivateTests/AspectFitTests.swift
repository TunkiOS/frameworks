import Foundation
import Testing
@testable import UIKitPrivate

// The frames of a window's aspect-fit guide, recorded on Mac Catalyst 27.0 at one pixel a point.

@Test(arguments: [
    (1.0, CGRect(x: 208, y: 41, width: 914, height: 915)), (2.0, CGRect(x: 0, y: 166, width: 1330, height: 665)),
    (0.5, CGRect(x: 437, y: 41, width: 456, height: 915)), (16.0 / 9, CGRect(x: 0, y: 125, width: 1330, height: 747)),
] as [(Double, CGRect)])
func aspectFitStaysInTheSafeAreaAroundTheMiddle(ratio: Double, expected: CGRect) {
    let window = CGRect(x: 0, y: 0, width: 1330, height: 997)
    #expect(AspectFit.frame(in: window, insets: LayoutInsets(top: 41), ratio: CGFloat(ratio), scale: 1) == expected)
}

@Test func aspectFitWithoutRoomIsEmpty() {
    let small = CGRect(x: 0, y: 0, width: 40, height: 40)
    #expect(AspectFit.frame(in: small, insets: LayoutInsets(top: 30), ratio: 1, scale: 2).size == .zero)
}
