import Foundation
import CoreGraphics
import CoreAutoLayout

// The anchors constraints are made from, as the system's on macOS 27.0 and Mac Catalyst 27.0.

/// Whether an anchor's name and item may be read: the SDK has them for macOS only.
private var readsNames: Bool {
    #if targetEnvironment(macCatalyst)
    return testsThisRepository
    #else
    return true
    #endif
}

func runAnchorTests() {
    let parent = makeView(), a = makeView(in: parent), b = makeView(in: parent)
    let leading: NSLayoutXAxisAnchor = anchor(a, "leading"), trailing: NSLayoutXAxisAnchor = anchor(b, "trailing")
    let top: NSLayoutYAxisAnchor = anchor(a, "top"), bottom: NSLayoutYAxisAnchor = anchor(b, "bottom")
    let width: NSLayoutDimension = anchor(a, "width"), height: NSLayoutDimension = anchor(b, "height")
    check(leading.isEqual(anchor(a, "leading", as: NSLayoutXAxisAnchor.self)) && !leading.isEqual(anchor(b, "leading", as: NSLayoutXAxisAnchor.self))
            && !leading.isEqual(anchor(a, "trailing", as: NSLayoutXAxisAnchor.self)), "anchors are equal by item and attribute")
    check((leading.copy() as AnyObject) === leading, "an anchor's copy is the anchor")

    if readsNames {
        let names = ["left", "right", "top", "bottom", "leading", "trailing", "width", "height", "centerX", "centerY", "lastBaseline", "firstBaseline"]
        let read = names.map { anchor(a, $0, as: NSObject.self).value(forKey: "name") as? String ?? "?" }
        check(read == names, "an anchor is named after its attribute: \(read)")
        check((width.item as AnyObject?) === a && !width.hasAmbiguousLayout && width.constraintsAffectingLayout.isEmpty, "an anchor has its item, and no constraints at first")
    }

    func values(_ made: NSLayoutConstraint) -> [CGFloat] { [CGFloat(made.relation), made.multiplier, made.constant] }
    check(values(leading.constraint(equalTo: trailing)) == [0, 1, 0] && values(leading.constraint(greaterThanOrEqualTo: trailing)) == [1, 1, 0]
            && values(leading.constraint(lessThanOrEqualTo: trailing)) == [-1, 1, 0], "an anchor's constraints to another")
    check(values(top.constraint(equalTo: bottom, constant: 3)) == [0, 1, 3] && values(top.constraint(greaterThanOrEqualTo: bottom, constant: 3)) == [1, 1, 3]
            && values(top.constraint(lessThanOrEqualTo: bottom, constant: 3)) == [-1, 1, 3], "an anchor's constraints to another plus a constant")
    check(values(leading.constraint(equalToSystemSpacingAfter: trailing, multiplier: 2)) == [0, 1, 16]
            && values(leading.constraint(greaterThanOrEqualToSystemSpacingAfter: trailing, multiplier: 1)) == [1, 1, 8]
            && values(leading.constraint(lessThanOrEqualToSystemSpacingAfter: trailing, multiplier: 0.5)) == [-1, 1, 4],
          "the standard space across is 8 points times the multiplier, as the constant")
    check(values(top.constraint(equalToSystemSpacingBelow: bottom, multiplier: 1.5)) == [0, 1, 12]
            && values(top.constraint(greaterThanOrEqualToSystemSpacingBelow: bottom, multiplier: 1)) == [1, 1, 8]
            && values(top.constraint(lessThanOrEqualToSystemSpacingBelow: bottom, multiplier: 1)) == [-1, 1, 8], "the standard space down is the same")
    check(values(width.constraint(equalToConstant: 7)) == [0, 1, 7] && values(width.constraint(greaterThanOrEqualToConstant: 7)) == [1, 1, 7]
            && values(width.constraint(lessThanOrEqualToConstant: 7)) == [-1, 1, 7], "a dimension's constraints to a constant")
    check(values(width.constraint(equalTo: height, multiplier: 0.5)) == [0, 0.5, 0] && values(width.constraint(greaterThanOrEqualTo: height, multiplier: 0.5)) == [1, 0.5, 0]
            && values(width.constraint(lessThanOrEqualTo: height, multiplier: 0.5)) == [-1, 0.5, 0], "a dimension's constraints to another times a multiplier")
    check(values(width.constraint(equalTo: height, multiplier: 0.5, constant: 4)) == [0, 0.5, 4]
            && values(width.constraint(greaterThanOrEqualTo: height, multiplier: 0.5, constant: 4)) == [1, 0.5, 4]
            && values(width.constraint(lessThanOrEqualTo: height, multiplier: 0.5, constant: 4)) == [-1, 0.5, 4], "and plus a constant")
    let sized = width.constraint(equalTo: height, multiplier: 0.5)
    check(sized.firstItem === a && sized.secondItem === b && sized.firstAttribute == 7 && sized.secondAttribute == 8, "a dimension's constraint names both items")

    let gap = leading.anchorWithOffset(to: anchor(b, "leading", as: NSLayoutXAxisAnchor.self))
    let drop = top.anchorWithOffset(to: bottom)
    check((gap as AnyObject) is NSLayoutDimension && (drop as AnyObject) is NSLayoutDimension, "the distance between two anchors is a dimension")
    check(!gap.isEqual(leading.anchorWithOffset(to: anchor(b, "leading", as: NSLayoutXAxisAnchor.self))), "two distances between the same anchors are not equal")
    if readsNames { check(gap.item == nil && gap.name == "", "a distance has no item and no name") }
    if testsThisRepository {
        check(gap._compatAttribute == Int.min && (gap._compatItem as? [AnyObject])?.first === leading && leading._compatAttribute == 5 && (leading._compatItem as AnyObject?) === a,
              "the layout reads an anchor's item and attribute, and a distance's two anchors")
    }
}
