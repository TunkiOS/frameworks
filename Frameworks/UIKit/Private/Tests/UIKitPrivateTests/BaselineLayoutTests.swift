import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Alignment rectangles and baselines in the constraint layout, and the stacks that line views up by them. The values are
// those of Helvetica labels of 12, 20 and 30 points (14, 24 and 36 points high, baselines at 11, 19 and 29) on Mac
// Catalyst 27.0.

private let heights: [Double: (height: Double, baseline: Double)] = [12: (14, 11), 20: (24, 19), 30: (36, 29)]

/// The places of labels of some font sizes in a stack, and its height; a negative size is a plain square view.
private func stack(_ sizes: [Double], alignment: Int = 0, vertical: Bool = false, spacing: Double? = nil, height: Double? = nil,
                   distribution: Int = 0) -> (height: Double, tops: [Double]) {
    var model = ConstraintModel()
    model.views = [.init(parent: nil, frame: CGRect(x: 0, y: 0, width: 300, height: 300)), .init(parent: 0, frame: .zero)]
    model.views[1].placedByConstraints = true
    var description = StackDescription(stack: 1, arranged: [])
    for size in sizes {
        var view = ConstraintModel.View(parent: 1, frame: .zero)
        view.placedByConstraints = true
        view.intrinsicWidth = 20
        view.intrinsicHeight = heights[size]?.height ?? -size
        if let line = heights[size] {
            (view.firstBaseline, view.lastBaseline) = (line.baseline, line.height - line.baseline)
            description.withText.insert(model.views.count)
        } else {
            model.constraints.append(.init(.view(model.views.count, 8), 0, nil, constant: -size))
        }
        description.arranged.append(model.views.count)
        model.views.append(view)
    }
    description.alignment = alignment
    description.vertical = vertical
    description.distribution = distribution
    description.baselineRelative = spacing != nil
    description.spacingAfter = sizes.map { _ in spacing ?? 0 }
    model.constraints += [.init(.view(1, 3), 0, .view(0, 3)), .init(.view(1, 1), 0, .view(0, 1))]
    if let height { model.constraints.append(.init(.view(1, 8), 0, nil, constant: height)) }
    model.constraints += StackArrangement.constraints(description)
    let frames = ConstraintLayout.solve(model).frames.map { ConstraintLayout.pixelAligned($0, scale: 2) }
    return (frames[1].height, frames.dropFirst(2).map { Double($0.minY) })
}

@Test func stackBaselineAlignment() {
    // First baselines.
    #expect(stack([20, 30, 12], alignment: 2) == (26, [0, -10, 8]))
    #expect(stack([30, 20, 12], alignment: 2) == (36, [0, 10, 18]))
    #expect(stack([12, 20, 30], alignment: 2) == (18, [0, -8, -18]))
    #expect(stack([20, 30, 12], alignment: 2, height: 60) == (60, [34, 24, 42]))
    // Last baselines.
    #expect(stack([20, 30, 12], alignment: 5) == (34, [10, 0, 18]))
    #expect(stack([12, 20, 30], alignment: 5) == (32, [18, 10, 0]))
    #expect(stack([20, 30, 12], alignment: 5, height: 60) == (60, [10, 0, 18]))
    // Views without text keep to an edge of the first that has some.
    #expect(stack([-10, 20, 30], alignment: 2) == (26, [0, 0, -10]))
    #expect(stack([20, -40], alignment: 2) == (40, [0, 0]))
    #expect(stack([-10, 20, 30], alignment: 5) == (34, [24, 10, 0]))
    #expect(stack([20, -40], alignment: 5) == (40, [16, 0]))
}

@Test func stackBaselineSpacing() {
    #expect(stack([20, 30, 12], vertical: true, spacing: 40) == (102, [0, 30, 88]))
    #expect(stack([20, 30, 12], vertical: true, spacing: 0) == (22, [0, -10, 8]))
    #expect(stack([20, -20, 30, 12], vertical: true, spacing: 40) == (162, [0, 59, 90, 148]))
    #expect(stack([20, 30, 12], vertical: true, spacing: 40, height: 300, distribution: 3) == (300, [0, 129, 286]))
}

@Test func alignmentRectangles() {
    var model = ConstraintModel()
    model.views = [.init(parent: nil, frame: CGRect(x: 0, y: 0, width: 300, height: 300))]
    for parent in [0, 0, 1] {
        var view = ConstraintModel.View(parent: parent, frame: .zero)
        view.placedByConstraints = true
        model.views.append(view)
    }
    model.views[1].alignment = LayoutInsets(top: 3, left: 4, bottom: 5, right: 6)
    (model.views[1].intrinsicWidth, model.views[1].intrinsicHeight) = (50, 40)
    model.constraints = [.init(.view(1, 3), 0, .view(0, 3), constant: 100), .init(.view(1, 1), 0, .view(0, 1), constant: 100)]
    // A view below and beside it, as large; and one in it that fills its margins.
    model.constraints += [.init(.view(2, 3), 0, .view(1, 4)), .init(.view(2, 1), 0, .view(1, 2)), .init(.view(2, 7), 0, .view(1, 7)), .init(.view(2, 8), 0, .view(1, 8))]
    model.constraints += [(3, 15), (1, 13), (4, 16), (2, 14)].map { .init(.view(3, $0.0), 0, .view(1, $0.1)) }
    let frames = ConstraintLayout.solve(model).frames
    #expect(frames[1] == CGRect(x: 96, y: 97, width: 60, height: 48))
    #expect(frames[2] == CGRect(x: 150, y: 140, width: 50, height: 40))
    #expect(frames[3] == CGRect(x: 12, y: 11, width: 34, height: 24))
}
