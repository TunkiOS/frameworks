import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Guides held at the origin of their owner's content, as a scroll view's
// content guide is, next to a guide that is the owner's bounds, with the
// placements recorded from the system's UIKit on Mac Catalyst 27.0.

/// A root, a scrolled view in it, and one subview of the scrolled view placed by constraints.
private func scrolledModel() -> ConstraintModel {
    var model = ConstraintModel()
    model.views.append(.init(parent: nil, frame: CGRect(x: 0, y: 0, width: 300, height: 300)))
    var scrolled = ConstraintModel.View(parent: 0, frame: CGRect(x: 10, y: 10, width: 100, height: 200))
    scrolled.boundsOrigin = CGPoint(x: 5, y: 7)
    model.views.append(scrolled)
    var content = ConstraintModel.View(parent: 1, frame: CGRect(x: 0, y: 0, width: 0, height: 0))
    content.placedByConstraints = true
    model.views.append(content)
    model.guides = [.init(owner: 1, insets: nil, atContentOrigin: true), .init(owner: 1, insets: LayoutInsets())]
    return model
}

@Test func contentGuideStaysAtTheContentOrigin() {
    var m = scrolledModel()
    m.constraints = [
        .init(.view(2, 1), 0, .guide(0, 1)), .init(.view(2, 3), 0, .guide(0, 3), constant: 5),
        .init(.view(2, 7), 0, nil, constant: 10), .init(.view(2, 8), 0, nil, constant: 10),
    ]
    let solution = ConstraintLayout.solve(m)
    #expect(solution.frames[2] == CGRect(x: 0, y: 5, width: 10, height: 10))
    #expect(solution.guideFrames[0] == CGRect(x: 0, y: 0, width: 0, height: 0))
}

@Test func contentGuideTakesTheSizeOfWhatFillsIt() {
    var m = scrolledModel()
    m.constraints = [
        .init(.view(2, 1), 0, .guide(0, 1)), .init(.view(2, 3), 0, .guide(0, 3)),
        .init(.view(2, 2), 0, .guide(0, 2)), .init(.view(2, 4), 0, .guide(0, 4)),
        .init(.view(2, 7), 0, nil, constant: 500), .init(.view(2, 8), 0, nil, constant: 600),
    ]
    let solution = ConstraintLayout.solve(m)
    #expect(solution.guideFrames[0] == CGRect(x: 0, y: 0, width: 500, height: 600))
    #expect(solution.frames[2] == CGRect(x: 0, y: 0, width: 500, height: 600))
}

@Test func boundsGuideFollowsTheScrolledBounds() {
    var m = scrolledModel()
    m.constraints = [
        .init(.view(2, 1), 0, .guide(1, 1), constant: 3), .init(.view(2, 3), 0, .guide(1, 3)),
        .init(.view(2, 7), 0, .guide(1, 7)), .init(.view(2, 8), 0, nil, constant: 10),
    ]
    let solution = ConstraintLayout.solve(m)
    #expect(solution.guideFrames[1] == CGRect(x: 5, y: 7, width: 100, height: 200))
    #expect(solution.frames[2] == CGRect(x: 8, y: 7, width: 100, height: 10))
}
