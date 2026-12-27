import Foundation
import Testing
@testable import UIKitPrivate

// Where a cell's background and its outline are, recorded on Mac Catalyst 27.0.

private let cell = CGRect(x: 0, y: 0, width: 200, height: 50)
private let margins = LayoutInsets(top: 8, left: 16, bottom: 9, right: 20)

@Test func backgroundKeepsItsInsets() {
    let insets: (CGFloat, CGFloat, CGFloat, CGFloat) = (1, 2, 3, 4)
    #expect(BackgroundPlacement.frame(in: cell, insets: insets, margins: margins, edges: 0, rightToLeft: false)
            == CGRect(x: 2, y: 1, width: 194, height: 46))
    #expect(BackgroundPlacement.frame(in: cell, insets: insets, margins: margins, edges: 0, rightToLeft: true)
            == CGRect(x: 4, y: 1, width: 194, height: 46))
}

@Test func backgroundAddsTheMarginsOfTheEdgesChosen() {
    let insets: (CGFloat, CGFloat, CGFloat, CGFloat) = (1, 2, 3, 4)
    #expect(BackgroundPlacement.frame(in: cell, insets: insets, margins: margins, edges: 1 | 4, rightToLeft: false)
            == CGRect(x: 2, y: 9, width: 194, height: 29))
    #expect(BackgroundPlacement.frame(in: cell, insets: insets, margins: margins, edges: 2, rightToLeft: false).minX == 18)
    let turned = BackgroundPlacement.frame(in: cell, insets: insets, margins: margins, edges: 2, rightToLeft: true)
    #expect(turned.minX == 4 && turned.maxX == 200 - 2 - 20)
}

@Test func outlineSitsOutsideTheBackground() {
    #expect(BackgroundPlacement.stroke(around: cell, outset: 3) == CGRect(x: -3, y: -3, width: 206, height: 56))
    #expect(BackgroundPlacement.stroke(around: cell, outset: -30).height == 0)
}
