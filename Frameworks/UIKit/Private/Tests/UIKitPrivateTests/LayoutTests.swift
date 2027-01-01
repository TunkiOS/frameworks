import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// The constraint layout, the visual format language and stack arrangement,
// with the expectations recorded from the system's UIKit on Mac Catalyst
// 27.0 where the documentation leaves a doubt.

private typealias Anchor = ConstraintModel.Anchor
private typealias Constraint = ConstraintModel.Constraint

/// A root view of a size with subviews placed by constraints.
private func model(root: CGSize, children: Int) -> ConstraintModel {
    var model = ConstraintModel()
    model.views.append(.init(parent: nil, frame: CGRect(origin: CGPoint(x: 0, y: 0), size: root)))
    for _ in 0..<children {
        var view = ConstraintModel.View(parent: 0, frame: CGRect(x: 0, y: 0, width: 0, height: 0))
        view.placedByConstraints = true
        model.views.append(view)
    }
    return model
}

@Test func centeredHalfWidth() {
    var m = model(root: CGSize(width: 200, height: 100), children: 1)
    m.constraints = [
        Constraint(.view(1, 9), 0, .view(0, 9)),
        Constraint(.view(1, 10), 0, .view(0, 10)),
        Constraint(.view(1, 7), 0, .view(0, 7), multiplier: 0.5),
        Constraint(.view(1, 8), 0, nil, constant: 20),
    ]
    let solved = ConstraintLayout.solve(m)
    #expect(solved.frames[1] == CGRect(x: 50, y: 40, width: 100, height: 20))
}

@Test func marginsAndGuides() {
    var m = model(root: CGSize(width: 200, height: 100), children: 1)
    m.guides = [.init(owner: 0, insets: LayoutInsets(top: 8, left: 8, bottom: 8, right: 8)), .init(owner: 0, insets: .zero)]
    m.constraints = [
        Constraint(.view(1, 5), 0, .guide(0, 5)),
        Constraint(.view(1, 3), 0, .guide(0, 3)),
        Constraint(.view(1, 6), 0, .guide(0, 6)),
        Constraint(.view(1, 4), 0, .guide(1, 4)),
    ]
    let solved = ConstraintLayout.solve(m)
    #expect(solved.frames[1] == CGRect(x: 8, y: 8, width: 184, height: 92))
    #expect(solved.guideFrames[0] == CGRect(x: 8, y: 8, width: 184, height: 84))
}

@Test func marginAttributes() {
    var m = model(root: CGSize(width: 100, height: 60), children: 1)
    m.views[0].margins = LayoutInsets(top: 1, left: 2, bottom: 3, right: 4)
    m.constraints = [
        Constraint(.view(1, 5), 0, .view(0, 17)), Constraint(.view(1, 6), 0, .view(0, 18)),
        Constraint(.view(1, 3), 0, .view(0, 15)), Constraint(.view(1, 4), 0, .view(0, 16)),
    ]
    #expect(ConstraintLayout.solve(m).frames[1] == CGRect(x: 2, y: 1, width: 94, height: 56))
}

@Test func customGuide() {
    var m = model(root: CGSize(width: 100, height: 60), children: 0)
    m.guides = [.init(owner: 0, insets: nil)]
    m.constraints = [Constraint(.guide(0, 5), 0, .view(0, 5), constant: 10), Constraint(.guide(0, 7), 0, nil, constant: 30)]
    let frame = ConstraintLayout.solve(m).guideFrames[0]
    #expect(frame.minX == 10 && frame.width == 30 && frame.height == 0)
}

@Test func intrinsicSizeAndPriorities() {
    var m = model(root: CGSize(width: 300, height: 100), children: 2)
    m.views[1].intrinsicWidth = 50
    m.views[2].intrinsicWidth = 50
    m.views[2].hugging.0 = 200
    m.constraints = [
        Constraint(.view(1, 5), 0, .view(0, 5)), Constraint(.view(2, 5), 0, .view(1, 6)), Constraint(.view(2, 6), 0, .view(0, 6)),
    ]
    let solved = ConstraintLayout.solve(m)
    #expect(solved.frames[1].width == 50)
    #expect(solved.frames[2].width == 250)
}

@Test func fittingSize() {
    // A host whose subview is 40 by 30 with insets of 5, 7, 1 and 2: the compressed size is 52 by 33, and a required
    // width wins over the constraints, as the system's does.
    var m = model(root: CGSize(width: 0, height: 0), children: 1)
    m.constraints = [
        Constraint(.view(1, 7), 0, nil, constant: 40), Constraint(.view(1, 8), 0, nil, constant: 30),
        Constraint(.view(1, 5), 0, .view(0, 5), constant: 5), Constraint(.view(1, 6), 0, .view(0, 6), constant: -7),
        Constraint(.view(1, 3), 0, .view(0, 3), constant: 1), Constraint(.view(1, 4), 0, .view(0, 4), constant: -2),
    ]
    let compressed = ConstraintLayout.solve(m, target: .fitting(width: 0, widthPriority: 50, height: 0, heightPriority: 50))
    #expect(compressed.rootSize == CGSize(width: 52, height: 33))
    let forced = ConstraintLayout.solve(m, target: .fitting(width: 100, widthPriority: 1000, height: 100, heightPriority: 50))
    #expect(forced.rootSize == CGSize(width: 100, height: 33))
}

@Test func autoresizingSubviewFollowsResizedParent() {
    var m = model(root: CGSize(width: 200, height: 200), children: 1)
    var child = ConstraintModel.View(parent: 1, frame: CGRect(x: 10, y: 10, width: 80, height: 80))
    child.autoresizing = 2 | 16
    m.views.append(child)
    m.views[1].frame = CGRect(x: 0, y: 0, width: 100, height: 100)
    m.constraints = [Constraint(.view(1, 7), 0, nil, constant: 150), Constraint(.view(1, 8), 0, nil, constant: 150)]
    let solved = ConstraintLayout.solve(m)
    #expect(solved.frames[2] == CGRect(x: 10, y: 10, width: 130, height: 130))
}

@Test func differenceAnchor() {
    var m = model(root: CGSize(width: 200, height: 100), children: 2)
    m.constraints = [
        Constraint(.view(1, 5), 0, .view(0, 5), constant: 10), Constraint(.view(1, 7), 0, nil, constant: 20),
        Constraint(.view(2, 7), 0, nil, constant: 20),
        Constraint(.difference(.view(1, 6), .view(2, 5)), 0, nil, constant: 15),
    ]
    #expect(ConstraintLayout.solve(m).frames[2].minX == 45)
}

@Test func pixelAlignment() {
    #expect(ConstraintLayout.pixelAligned(CGRect(x: 0.3, y: 0, width: 63.33, height: 10), scale: 2) == CGRect(x: 0.5, y: 0, width: 63.5, height: 10))
}

// MARK: Visual format

private func read(_ format: String, options: UInt = 0, metrics: [String: Double] = [:]) throws -> [VisualFormatConstraint] {
    try VisualFormat.constraints(format, options: options, metrics: metrics, known: { ["a", "b", "c"].contains($0) })
}

@Test func visualFormatEdges() throws {
    let made = try read("H:|-[a]-[b]-|")
    #expect(made == [
        VisualFormatConstraint(first: .view("a"), firstAttribute: 5, relation: 0, second: .superview, secondAttribute: 17, constant: 0, priority: 1000),
        VisualFormatConstraint(first: .view("b"), firstAttribute: 5, relation: 0, second: .view("a"), secondAttribute: 6, constant: 8, priority: 1000),
        VisualFormatConstraint(first: .superview, firstAttribute: 18, relation: 0, second: .view("b"), secondAttribute: 6, constant: 0, priority: 1000),
    ])
    let vertical = try read("V:|-[a]-|")
    #expect(vertical.map(\.secondAttribute) == [15, 4] && vertical.map(\.firstAttribute) == [3, 16])
    let numbered = try read("H:|-(20)-[a]-0-|")
    #expect(numbered[0].secondAttribute == 5 && numbered[0].constant == 20 && numbered[1].firstAttribute == 6)
    let flush = try read("H:|[a][b]|")
    #expect(flush.map(\.constant) == [0, 0, 0] && flush[0].secondAttribute == 5)
}

@Test func visualFormatPredicates() throws {
    let made = try read("V:|-10-[a(>=20@500)]-(<=5)-[b(==a)]")
    #expect(made.count == 4)
    #expect(made[1] == VisualFormatConstraint(first: .view("a"), firstAttribute: 8, relation: 1, second: nil, secondAttribute: 0, constant: 20, priority: 500))
    #expect(made[2].relation == -1 && made[2].constant == 5)
    #expect(made[3].second == .view("a") && made[3].secondAttribute == 8)
    let metric = try read("H:[a(==m@p)]", metrics: ["m": 12, "p": 300])
    #expect(metric[0].constant == 12 && metric[0].priority == 300)
    let range = try read("H:[a]-(>=8,<=20)-[b]")
    #expect(range.map(\.relation) == [1, -1] && range.map(\.constant) == [8, 20])
}

@Test func visualFormatAlignment() throws {
    let made = try read("H:[a]-[b]-[c]", options: 1 << 10)
    #expect(made.count == 4)
    #expect(made[2].first == .view("a") && made[2].second == .view("b") && made[2].firstAttribute == 10)
    #expect(made[3].first == .view("b") && made[3].second == .view("c"))
    let ltr = try read("H:|-[a]", options: 1 << 16)
    #expect(ltr[0].firstAttribute == 1 && ltr[0].secondAttribute == 13)
}

@Test func visualFormatErrors() {
    #expect(throws: VisualFormatError.self) { try read("H:[a") }
    #expect(throws: VisualFormatError.self) { try read("H:[zz]") }
    #expect(throws: VisualFormatError.self) { try read("H:[a]x") }
}

// MARK: Stacks

/// A 200 by 50 row of three views with intrinsic sizes 20 by 10, 40 by 20 and 60 by 30, 5 points apart.
private func stack(distribution: Int = 0, alignment: Int = 0, vertical: Bool = false, size: CGSize = CGSize(width: 200, height: 50),
                   hidden: Set<Int> = [], spacing: [Double] = [5, 5, 5], ownSpacing: Double? = nil,
                   marginsRelative: Bool = false) -> [CGRect] {
    var m = model(root: size, children: 3)
    m.views[0].margins = LayoutInsets(top: 1, left: 2, bottom: 3, right: 4)
    let sizes = [(20.0, 10.0), (40.0, 20.0), (60.0, 30.0)]
    for (index, size) in sizes.enumerated() {
        m.views[index + 1].intrinsicWidth = size.0
        m.views[index + 1].intrinsicHeight = size.1
        m.views[index + 1].staysWhereItIs = false
    }
    var description = StackDescription(stack: 0, arranged: [1, 2, 3])
    description.vertical = vertical
    description.distribution = distribution
    description.alignment = alignment
    description.hidden = hidden
    description.spacingAfter = spacing
    description.spacing = ownSpacing
    description.marginsRelative = marginsRelative
    description.intrinsicLengths = sizes.map { vertical ? $0.1 : $0.0 }
    m.constraints = StackArrangement.constraints(description)
    let solved = ConstraintLayout.solve(m)
    return solved.frames.dropFirst().map { ConstraintLayout.pixelAligned($0, scale: 2) }
}

private func rects(_ values: [(Double, Double, Double, Double)]) -> [CGRect] {
    values.map { CGRect(x: $0.0, y: $0.1, width: $0.2, height: $0.3) }
}

/// The system lands the views of the equal and proportional fills within half a point of these: its origins are on
/// whole points.
@Test func stackDistributions() {
    #expect(stack() == rects([(0, 0, 90, 50), (95, 0, 40, 50), (140, 0, 60, 50)]))
    #expect(stack(distribution: 1) == rects([(0, 0, 63.5, 50), (68.5, 0, 63.5, 50), (136.5, 0, 63.5, 50)]))
    #expect(stack(distribution: 2) == rects([(0, 0, 31, 50), (36, 0, 61.5, 50), (102.5, 0, 97.5, 50)]))
    #expect(stack(distribution: 3) == rects([(0, 0, 20, 50), (60, 0, 40, 50), (140, 0, 60, 50)]))
    #expect(stack(distribution: 4) == rects([(0, 0, 20, 50), (70, 0, 40, 50), (140, 0, 60, 50)]))
}

@Test func stackAlignments() {
    #expect(stack(alignment: 1) == rects([(0, 0, 90, 10), (95, 0, 40, 20), (140, 0, 60, 30)]))
    #expect(stack(alignment: 2) == rects([(0, 20, 90, 10), (95, 20, 40, 20), (140, 20, 60, 30)]))
    #expect(stack(alignment: 3) == rects([(0, 20, 90, 10), (95, 15, 40, 20), (140, 10, 60, 30)]))
    #expect(stack(alignment: 4) == rects([(0, 40, 90, 10), (95, 30, 40, 20), (140, 20, 60, 30)]))
    #expect(stack(alignment: 5) == rects([(0, 20, 90, 10), (95, 10, 40, 20), (140, 0, 60, 30)]))
}

@Test func stackHiddenCustomAndMargins() {
    #expect(stack(hidden: [2]) == rects([(0, 0, 135, 50), (138, 0, 0, 50), (140, 0, 60, 50)]))
    #expect(stack(spacing: [30, 5, 5]) == rects([(0, 0, 65, 50), (95, 0, 40, 50), (140, 0, 60, 50)]))
    #expect(stack(marginsRelative: true) == rects([(2, 1, 84, 46), (91, 1, 40, 46), (136, 1, 60, 46)]))
}

/// A hidden view keeps its own size across the axis, where its alignment puts it, and does not count for the stack's.
@Test func stackHiddenAcross() {
    for (alignment, top) in [(1, 0.0), (3, 15), (4, 30)] {
        #expect(stack(alignment: alignment, hidden: [2])[1] == CGRect(x: 138, y: top, width: 0, height: 20))
    }
    var m = model(root: .zero, children: 2)
    for (index, size) in [(10.0, 5.0), (20.0, 35.0)].enumerated() {
        m.views[index + 1].intrinsicWidth = size.0
        m.views[index + 1].intrinsicHeight = size.1
        m.views[index + 1].staysWhereItIs = false
    }
    var description = StackDescription(stack: 0, arranged: [1, 2])
    description.alignment = 1
    description.hidden = [2]
    description.spacingAfter = [3, 3]
    m.constraints = StackArrangement.constraints(description)
    #expect(ConstraintLayout.solve(m, target: .fitting(width: 0, widthPriority: 50, height: 0, heightPriority: 50)).rootSize == CGSize(width: 10, height: 5))
}

/// A view's own space counts as the stack's in the shares of a proportional fill: 20, 40 and 60 of 130 points.
@Test func stackProportionsWithASpace() {
    let widths = stack(distribution: 2, spacing: [15, 5, 5], ownSpacing: 5).map(\.width)
    #expect(zip(widths, [30.8, 61.5, 87.7]).allSatisfy { abs(Double($0) - $1) <= 0.5 })
}

/// Views of 30, 50 and 20 with a space of 15 and one of 6 ask for 196 points, where each has its share of 112.
@Test func stackFitsItsProportions() {
    var m = model(root: .zero, children: 3)
    for (index, width) in [30.0, 50, 20].enumerated() {
        m.views[index + 1].intrinsicWidth = width
        m.views[index + 1].intrinsicHeight = 10
        m.views[index + 1].staysWhereItIs = false
    }
    var description = StackDescription(stack: 0, arranged: [1, 2, 3])
    (description.distribution, description.spacing, description.spacingAfter) = (2, 6, [15, 6, 6])
    description.intrinsicLengths = [30, 50, 20]
    m.constraints = StackArrangement.constraints(description)
    let size = ConstraintLayout.solve(m, target: .fitting(width: 0, widthPriority: 50, height: 0, heightPriority: 50)).rootSize
    #expect(abs(size.width - 196) < 0.01)
}

/// Centers stop being evenly spaced before views that resist it are pressed.
@Test func stackCenteringGivesWay() {
    let places = stack(distribution: 4, size: CGSize(width: 125, height: 50))
    #expect(places.map(\.width).reduce(0, +) == 115 && places[1].minX == places[0].maxX + 5 && places[2].minX == places[1].maxX + 5)
}

/// However many weaker constraints pull the other way, a stronger one is held first.
@Test func strongerConstraintsAreNotOutvoted() {
    let solver = LayoutSolver(), width = LayoutVariable()
    for _ in 0..<40 { solver.add(LayoutExpression(width), .equal, strength: LayoutSolver.strength(250)) }
    solver.add(LayoutExpression(width) + -100, .equal, strength: LayoutSolver.strength(251))
    solver.updateVariables()
    #expect(width.value == 100)
}

@Test func stackVertical() {
    let size = CGSize(width: 100, height: 200)
    #expect(stack(vertical: true, size: size) == rects([(0, 0, 100, 140), (0, 145, 100, 20), (0, 170, 100, 30)]))
    #expect(stack(distribution: 3, vertical: true, size: size) == rects([(0, 0, 100, 10), (0, 80, 100, 20), (0, 170, 100, 30)]))
    #expect(stack(distribution: 4, vertical: true, size: size) == rects([(0, 0, 100, 10), (0, 85, 100, 20), (0, 170, 100, 30)]))
}

@Test func stackFittingSize() {
    var m = model(root: CGSize(width: 0, height: 0), children: 2)
    for (index, size) in [(10.0, 5.0), (20.0, 7.0)].enumerated() {
        m.views[index + 1].intrinsicWidth = size.0
        m.views[index + 1].intrinsicHeight = size.1
    }
    var description = StackDescription(stack: 0, arranged: [1, 2])
    description.spacingAfter = [3, 3]
    m.constraints = StackArrangement.constraints(description)
    let fit = ConstraintLayout.solve(m, target: .fitting(width: 0, widthPriority: 50, height: 0, heightPriority: 50))
    #expect(fit.rootSize == CGSize(width: 33, height: 7))
    description.vertical = true
    m.constraints = StackArrangement.constraints(description)
    let tall = ConstraintLayout.solve(m, target: .fitting(width: 0, widthPriority: 50, height: 0, heightPriority: 50))
    #expect(tall.rootSize == CGSize(width: 20, height: 15))
}
