import Foundation
import CoreGraphics
import CoreAutoLayout

// A constraint, as the system's on macOS 27.0 and Mac Catalyst 27.0. Attributes are numbered as
// NSLayoutAttribute: left 1, right 2, top 3, bottom 4, leading 5, trailing 6, width 7, height 8, center x 9.

private func constraint(_ first: NSObject, _ firstAttribute: Int, _ second: NSObject?, _ secondAttribute: Int, multiplier: CGFloat = 1, constant: CGFloat = 0) -> NSLayoutConstraint {
    NSLayoutConstraint(item: first, attribute: firstAttribute, relatedBy: 0, toItem: second, attribute: secondAttribute, multiplier: multiplier, constant: constant)
}

func runConstraintTests() {
    runConstraintValueTests()
    runConstraintRefusalTests()
    runConstraintActivationTests()
}

private func runConstraintValueTests() {
    let parent = makeView(), a = makeView(in: parent), b = makeView(in: parent)
    let made = NSLayoutConstraint(item: a, attribute: 3, relatedBy: 1, toItem: b, attribute: 4, multiplier: 2, constant: 5)
    check(made.firstItem === a && made.secondItem === b && made.firstAttribute == 3 && made.secondAttribute == 4 && made.relation == 1
            && made.multiplier == 2 && made.constant == 5, "a constraint keeps what it is made with")
    check(made.priority == 1000 && !made.shouldBeArchived && made.identifier == nil && !made.isActive, "a new constraint is required, unnamed and not active")
    check(made.firstAnchor === made.firstAnchor && made.firstAnchor === anchor(a, "top", as: NSLayoutYAxisAnchor.self)
            && made.secondAnchor === anchor(b, "bottom", as: NSLayoutYAxisAnchor.self), "a constraint made from items reports its items' own anchors")

    let width = constraint(a, 7, nil, 7, multiplier: 2, constant: 5)
    check(width.secondItem == nil && width.secondAttribute == 0 && width.multiplier == 1 && width.constant == 5 && width.secondAnchor == nil,
          "a constraint to a constant has no second attribute and a multiplier of 1, whatever it was given")

    made.constant = 6
    made.identifier = "named"
    made.shouldBeArchived = true
    made.priority = 500
    check(made.constant == 6 && made.identifier == "named" && made.shouldBeArchived && made.priority == 500, "the constant, name, archiving and priority can be set")
    check(raises(.internalInconsistencyException) { made.priority = 0 } && raises(.internalInconsistencyException) { made.priority = 1001 } && made.priority == 500,
          "a priority of 0, or above 1000, raises")
    check(raises(nil) { made.priority = 1000 } && raises(nil) { made.priority = 1 }, "priorities from above 0 to 1000 are taken")
    check(!constraint(a, 7, nil, 0, constant: 7).isEqual(constraint(a, 7, nil, 0, constant: 7)), "two constraints of the same values are not equal")

    let fromAnchors = anchor(a, "leading", as: NSLayoutXAxisAnchor.self).constraint(equalTo: anchor(b, "trailing", as: NSLayoutXAxisAnchor.self), constant: 3)
    check(fromAnchors.firstAnchor === anchor(a, "leading", as: NSLayoutXAxisAnchor.self) && fromAnchors.secondAnchor === anchor(b, "trailing", as: NSLayoutXAxisAnchor.self)
            && fromAnchors.firstItem === a && fromAnchors.secondItem === b && fromAnchors.firstAttribute == 5 && fromAnchors.secondAttribute == 6,
          "a constraint made from anchors reports those anchors, their items and attributes")

    let gap = anchor(a, "leading", as: NSLayoutXAxisAnchor.self).anchorWithOffset(to: anchor(b, "leading", as: NSLayoutXAxisAnchor.self))
    let distance = gap.constraint(equalToConstant: 9)
    check(distance.firstItem == nil && distance.firstAttribute == 0 && distance.secondAttribute == 0 && distance.firstAnchor === gap && distance.secondAnchor == nil,
          "a distance's constraint has no first item or attribute, and the distance as its first anchor")
    if testsThisRepository {
        let pair = distance._compatFirstItem as? [AnyObject]
        check(distance._compatFirstAttribute == Int.min && pair?.count == 2 && pair?.first === anchor(a, "leading", as: NSLayoutXAxisAnchor.self)
                && pair?.last === anchor(b, "leading", as: NSLayoutXAxisAnchor.self), "the layout reads a distance's two anchors, the one it starts from first")
        check((made._compatFirstItem as AnyObject?) === a && made._compatFirstAttribute == 3 && (made._compatSecondItem as AnyObject?) === b && made._compatSecondAttribute == 4,
              "the layout reads a constraint's items and attributes")
    }
}

private func runConstraintRefusalTests() {
    let parent = makeView(), a = makeView(in: parent), b = makeView(in: parent)
    check(raises(.invalidArgumentException) { CALTestMakeConstraintWithoutFirstItem() }, "a constraint without a first item raises")
    check(raises(.invalidArgumentException) { _ = constraint(a, 0, nil, 0) } && raises(.invalidArgumentException) { _ = constraint(a, 7, b, 0) },
          "an item without an attribute raises")
    check(raises(.invalidArgumentException) { _ = constraint(a, 5, nil, 0, constant: 5) } && raises(.invalidArgumentException) { _ = constraint(a, 5, b, 5, multiplier: 0) },
          "a place equal to a constant raises: with no second item, or with a multiplier of 0")
    check(raises(.invalidArgumentException) { _ = constraint(a, 7, b, 5) }, "a width paired with an edge raises")
    check(raises(.invalidArgumentException) { _ = constraint(a, 5, b, 1) }, "a leading edge paired with a left one raises")
    check(raises(nil) { _ = constraint(a, 3, b, 5) } && raises(nil) { _ = constraint(a, 9, b, 1) } && raises(nil) { _ = constraint(a, 9, b, 5) }
            && raises(nil) { _ = constraint(a, 7, b, 8, multiplier: 0) } && raises(nil) { _ = constraint(a, 7, nil, 0, multiplier: 3) },
          "an edge across with one down, a center with any edge, and a width times 0 do not")
}

private func runConstraintActivationTests() {
    let parent = makeView(), a = makeView(in: parent), b = makeView(in: parent), lone = makeView()
    let between = anchor(a, "leading", as: NSLayoutXAxisAnchor.self).constraint(equalTo: anchor(b, "trailing", as: NSLayoutXAxisAnchor.self))
    check(raises(nil) { between.isActive = true } && between.isActive && held(parent).contains { $0 === between } && held(a).isEmpty,
          "an active constraint is held by the closest view above its items")
    between.isActive = true
    check(held(parent).filter { $0 === between }.count == 1, "activating twice holds the constraint once")
    between.isActive = false
    check(!between.isActive && held(parent).isEmpty, "deactivating takes the constraint from its view")

    let unrelated = anchor(a, "leading", as: NSLayoutXAxisAnchor.self).constraint(equalTo: anchor(lone, "leading", as: NSLayoutXAxisAnchor.self))
    check(raises(.genericException) { unrelated.isActive = true } && !unrelated.isActive, "activating a constraint whose items share no view raises")

    _ = parent.perform(NSSelectorFromString("addConstraint:"), with: between)
    check(between.isActive, "a constraint added to a view by hand is active")
    _ = parent.perform(NSSelectorFromString("removeConstraint:"), with: between)
    check(!between.isActive, "and inactive once removed")

    let width = anchor(a, "width", as: NSLayoutDimension.self).constraint(equalToConstant: 7)
    NSLayoutConstraint.activate([between, width])
    check(between.isActive && width.isActive && held(a).contains { $0 === width }, "a constraint of one view is held by that view")
    NSLayoutConstraint.deactivate([between, width])
    check(!between.isActive && !width.isActive && held(a).isEmpty && held(parent).isEmpty, "constraints are deactivated together")

    let gap = anchor(a, "leading", as: NSLayoutXAxisAnchor.self).anchorWithOffset(to: anchor(b, "leading", as: NSLayoutXAxisAnchor.self))
    let distance = gap.constraint(equalToConstant: 3)
    distance.isActive = true
    check(distance.isActive && held(parent).contains { $0 === distance }, "a distance's constraint is held by the view above both anchors' items")
    if testsThisRepository { check((distance._compatInstalledView as AnyObject?) === parent, "the layout reads the view that holds a constraint") }
    distance.isActive = false
}
