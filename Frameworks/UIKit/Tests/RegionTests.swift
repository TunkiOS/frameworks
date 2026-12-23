import Foundation
import UIKit

// Regions, checked against the system's Mac Catalyst UIKit (macOS 27.0).

func runRegionTests() {
    let circle = UIRegion(radius: 10)
    check(circle.contains(.zero) && circle.contains(CGPoint(x: 10, y: 0)) && !circle.contains(CGPoint(x: 7.1, y: 7.1)),
          "a circle is around the origin, edge included")
    let box = UIRegion(size: CGSize(width: 20, height: 10))
    check(box.contains(CGPoint(x: -9, y: 0)) && !box.contains(CGPoint(x: 10, y: 0)) && !box.contains(CGPoint(x: 0, y: 5)),
          "a rectangle is centered on the origin, edge excluded")
    check(UIRegion.infinite === UIRegion.infinite && UIRegion.infinite.contains(CGPoint(x: 1e9, y: -1e9)), "the infinite region holds everything")
    check(!UIRegion.infinite.inverse().contains(.zero), "its inverse holds nothing")
    check(!circle.inverse().contains(CGPoint(x: 10, y: 0)) && circle.inverse().contains(CGPoint(x: 20, y: 0)), "an inverse is the outside")
    check(UIRegion(radius: 0).contains(CGPoint(x: 10, y: 0)) && UIRegion(radius: -5).contains(CGPoint(x: 100, y: 0)),
          "a circle of no radius holds everything")
    check(!UIRegion(size: .zero).contains(.zero), "a rectangle of no size holds nothing")
    let difference = circle.byDifference(from: box)
    check(difference.contains(CGPoint(x: 7, y: 7)) && !difference.contains(.zero), "a difference takes the other region out")
    check(circle.byUnion(with: box).contains(CGPoint(x: -9, y: 0)), "a union holds both")
    check(circle.byIntersection(with: box).contains(.zero) && !circle.byIntersection(with: box).contains(CGPoint(x: 7, y: 7)),
          "an intersection holds what both hold")
    let copy = circle.copy() as! UIRegion
    check(copy !== circle && copy.contains(CGPoint(x: 10, y: 0)) && !circle.isEqual(UIRegion(radius: 10)), "a copy is a new region")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: circle.byUnion(with: box), requiringSecureCoding: false)
    let back = try! NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(data) as! UIRegion
    check(back.contains(CGPoint(x: 10, y: 0)) && !back.contains(CGPoint(x: 7.1, y: 7.1)), "a region is archived")
}
