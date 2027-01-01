import Foundation
import Testing
#if canImport(CoreGraphics)
import CoreGraphics
#endif
@testable import UIKitPrivate

// The styles are numbered as UIModalPresentationStyle numbers them.

@Test func presentationsAdapt() {
    typealias A = PresentationAdaptation
    #expect(A.style(own: 7, answer: nil, compactWidth: true) == 2, "a popover in a compact width is a form sheet")
    #expect(A.style(own: 7, answer: nil, compactWidth: false) == -1)
    for own in [0, 1, 2, 3, 4, 5] { #expect(A.style(own: own, answer: nil, compactWidth: true) == -1, "nothing else adapts by itself") }
    for answer in [-1, 0, 2, 5] {
        #expect(A.style(own: 7, answer: answer, compactWidth: true) == answer && A.style(own: 1, answer: answer, compactWidth: false) == answer)
    }
    // Any other answer is none.
    for answer in [-2, 1, 3, 4, 6, 7] {
        #expect(A.style(own: 7, answer: answer, compactWidth: true) == 2 && A.style(own: 1, answer: answer, compactWidth: true) == -1)
    }
    #expect(!A.changes(own: 2, to: 2) && !A.changes(own: 7, to: -1) && A.changes(own: 1, to: 2))
}

@Test func groupsAreRepresented() {
    typealias Item = BarOverflow.Item
    func chosen(_ room: CGFloat, _ priorities: [Double] = [0, 0, 0, 0], always: Bool = false) -> Set<Int> {
        BarOverflow.represented(priorities.map { Item(width: 50, priority: $0) }, groups: [([0, 1], 40), ([2, 3], 40)], room: room, spacing: 10, button: 36, always: always)
    }
    #expect(chosen(230) == [] && chosen(229) == [1] && chosen(160) == [1] && chosen(159) == [0, 1] && chosen(10) == [0, 1])
    #expect(chosen(229, [0, 0, 0, 9]) == [0], "the group with an important item stays longer")
    #expect(chosen(230, always: true) == [1], "the overflow button takes room")
    #expect(BarOverflow.represented([Item(width: 50)], groups: [([], 40)], room: 0, spacing: 10, button: 36) == [], "a group that shows nothing is not represented")
}

@Test func sheetsOverTheirSource() {
    func place(_ source: CGPoint?, isPage: Bool = false, several: Bool = false, width: CGFloat = 1330) -> CGRect {
        let geometry = SheetGeometry(container: CGSize(width: width, height: 900), top: 41, bottom: 0, isPage: isPage, compactWidth: width < 700, hasSeveralHeights: several, source: source)
        return geometry.frame(height: several ? 481 : geometry.largest.height)
    }
    // As on Mac Catalyst 27.0.
    #expect(place(CGPoint(x: 100, y: 125)) == CGRect(x: 25, y: 51, width: 620, height: 700) && place(CGPoint(x: 1050, y: 625)) == CGRect(x: 685, y: 159, width: 620, height: 700))
    #expect(place(CGPoint(x: 100, y: 125), isPage: true) == CGRect(x: 25, y: 41, width: 960, height: 818))
    #expect(place(CGPoint(x: 1050, y: 625), several: true) == CGRect(x: 685, y: 419, width: 620, height: 481))
    #expect(place(CGPoint(x: 600, y: 450)).origin == CGPoint(x: 290, y: 100) && place(nil).origin == CGPoint(x: 355, y: 100))
    #expect(place(CGPoint(x: 10, y: 10), several: true, width: 390).minX == 0, "a sheet as wide as the window has no other place")
}

@Test func tabsAreReordered() {
    let all = ["a", "b", "c", "d"]
    #expect(TabSidebar.order(all, shown: all, from: 0, to: 2) == ["b", "c", "a", "d"] && TabSidebar.order(all, shown: all, from: 3, to: 0) == ["d", "a", "b", "c"])
    #expect(TabSidebar.order(all, shown: ["a", "c", "d"], from: 0, to: 2) == ["c", "b", "d", "a"], "a tab that is not shown keeps its place")
    #expect(TabSidebar.order(all, shown: ["a"], from: 0, to: 1) == all && TabSidebar.order(all, shown: [], from: 0, to: 0) == all)
}
