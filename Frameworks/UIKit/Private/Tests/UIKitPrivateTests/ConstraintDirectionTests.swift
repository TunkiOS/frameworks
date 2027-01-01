import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Testing
@testable import UIKitPrivate

// Constraints held by a view whose content runs from right to left. A view 50 points wide was placed in one of 400 beside
// another of 50 that starts at 170, and its frame read, on Mac Catalyst 27.0.
@Suite struct ConstraintDirectionTests {
    typealias Constraint = ConstraintModel.Constraint

    /// Where the view stands from right to left.
    func x(_ constraints: Constraint..., children: Int = 2) -> Double {
        var model = ConstraintModel()
        model.views.append(.init(parent: nil, frame: CGRect(x: 0, y: 0, width: 400, height: 300)))
        for _ in 0..<children {
            var view = ConstraintModel.View(parent: 0, frame: .zero)
            view.placedByConstraints = true
            model.views.append(view)
        }
        let sizes = [Constraint(.view(1, 7), 0, nil, constant: 50), Constraint(.view(2, 7), 0, nil, constant: 50), Constraint(.view(2, 1), 0, .view(0, 1), constant: 170)]
        model.constraints = (constraints + sizes).map {
            var made = $0.turnedRightToLeft
            made.holder = 0
            return made
        }
        return ConstraintLayout.solve(model).frames[1].minX
    }

    @Test func edgesChangeSides() {
        #expect(x(Constraint(.view(1, 5), 0, .view(0, 5), constant: 10)) == 340)
        #expect(x(Constraint(.view(0, 5), 0, .view(1, 5), constant: -10)) == 340)
        #expect(x(Constraint(.view(1, 5), 0, .view(2, 6), constant: 10)) == 110)
        #expect(x(Constraint(.view(1, 6), 0, .view(0, 6), constant: -10)) == 10)
        #expect(x(Constraint(.view(1, 1), 0, .view(0, 1), constant: 10)) == 10)
    }

    @Test func centersKeepTheirConstant() {
        #expect(x(Constraint(.view(1, 9), 0, .view(0, 9), constant: 30)) == 205)
        #expect(x(Constraint(.view(1, 5), 0, .view(0, 9), constant: 10)) == 140)
        #expect(x(Constraint(.view(1, 9), 0, .view(0, 5), constant: 30)) == 345)
    }

    @Test func relationsTurn() {
        #expect(x(Constraint(.view(1, 5), 1, .view(0, 5), constant: 30), Constraint(.view(1, 5), 0, .view(0, 5), priority: 250)) == 320)
        #expect(x(Constraint(.view(1, 5), -1, .view(2, 5), constant: -30), Constraint(.view(1, 6), 0, .view(0, 6), priority: 250)) == 200)
    }

    @Test func multipliersCountFromTheLeft() {
        #expect(x(Constraint(.view(1, 5), 0, .view(0, 6), multiplier: 0.5, constant: 10)) == -60)
        #expect(x(Constraint(.view(1, 5), 0, .view(2, 6), multiplier: 0.5, constant: 10)) == 25)
        #expect(x(Constraint(.view(1, 6), 0, .view(0, 6), multiplier: 0.5, constant: 10)) == -10)
    }

    typealias Anchor = ConstraintModel.Anchor

    /// A distance in the turned view, whose other views run as said.
    func distance(_ from: Anchor, _ to: Anchor, turned: Bool = false, span: Bool = true, windowEdge: Double = 0) -> Anchor {
        func end(_ anchor: Anchor) -> Anchor.End {
            if case .view(0, _) = anchor { return .init(anchor, runsRightToLeft: span) }
            return .init(anchor, runsRightToLeft: turned)
        }
        return .distance(from: end(from), to: end(to), spanRunsRightToLeft: span, windowEdge: windowEdge)
    }

    @Test func distancesAreMeasuredTowardTheLeft() {
        let leading = distance(.view(0, 5), .view(1, 5))
        #expect(x(Constraint(leading, 0, nil, constant: 30)) == 370)
        #expect(x(Constraint(leading, 0, nil, constant: -30)) == 430)
        #expect(x(Constraint(distance(.view(1, 6), .view(0, 6)), 0, nil, constant: 30)) == -20)
        #expect(x(Constraint(distance(.view(2, 6), .view(1, 5)), 0, nil, constant: 30)) == 190)
        #expect(x(Constraint(distance(.view(0, 5), .view(1, 5), turned: true), 0, nil, constant: 30)) == 320)
        #expect(x(Constraint(distance(.view(0, 1), .view(1, 1)), 0, nil, constant: 30)) == 30)
    }

    @Test func distancesKeepConstantsAndRelations() {
        let leading = distance(.view(0, 5), .view(1, 5)), other = distance(.view(0, 5), .view(2, 5))
        let atLeading = Constraint(.view(1, 5), 0, .view(0, 5), priority: 250), atTrailing = Constraint(.view(1, 6), 0, .view(0, 6), priority: 250)
        #expect(x(Constraint(leading, 1, nil, constant: 30), atLeading) == 350)
        #expect(x(Constraint(leading, -1, nil, constant: 30), atTrailing) == 370)
        #expect(x(Constraint(leading, 0, .view(1, 7), constant: 10)) == 340)
        #expect(x(Constraint(.view(1, 7), 0, leading, constant: 10)) == 360)
        #expect(x(Constraint(.view(1, 7), 1, leading, constant: 10), atTrailing) == 360)
        #expect(x(Constraint(leading, 0, other, multiplier: 0.5, constant: 10)) == 275)
    }

    @Test func distancesBetweenCenters() {
        #expect(x(Constraint(distance(.view(0, 9), .view(1, 9), turned: true), 0, nil, constant: 30)) == 205)
        #expect(x(Constraint(distance(.view(0, 9), .view(1, 9)), 0, nil, constant: 30)) == -255)
        #expect(x(Constraint(distance(.view(0, 9), .view(1, 5)), 0, nil, constant: 30)) == -230)
        // A view 7 points from the window's edge.
        #expect(x(Constraint(distance(.view(0, 9), .view(1, 9), windowEdge: -7), 0, nil, constant: 30)) == -269)
    }

    /// A stack view's own distances are as long in either direction, and so are the lengths that are compared with them.
    @Test func lengthsStayAsLong() {
        let between = Constraint(.difference(.view(1, 6), .view(2, 5)), 0, nil, constant: 15)
        #expect(between.turnedRightToLeft.constant == 15 && x(between) == 235)
        let width = Constraint(.view(1, 7), 1, .difference(.view(0, 5), .view(0, 6)), constant: 15).turnedRightToLeft
        #expect(width.constant == 15 && width.relation == 1)
    }
}
