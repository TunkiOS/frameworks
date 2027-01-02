import CoreGraphics
import Foundation
import UIKit

// UIBezierPath: building, inspecting and drawing paths. The pictures were
// recorded from the system's UIKit as in DrawingTests, except the rounded
// corners, which are circular here and a longer curve there.

private func filled(_ size: CGFloat, _ path: UIBezierPath) -> String {
    picture(rendered(size, size) { _ in UIColor.red.setFill(); path.fill() })
}

func runBezierPathTests() {
    let empty = UIBezierPath()
    check(empty.isEmpty && empty.bounds.isNull && empty.currentPoint == .zero, "an empty path")
    check(empty.lineWidth == 1 && empty.miterLimit == 10 && abs(empty.flatness - 0.6) < 1e-9, "default attributes")
    check(empty.lineCapStyle == .butt && empty.lineJoinStyle == .miter && !empty.usesEvenOddFillRule, "default styles")

    let curve = UIBezierPath()
    curve.move(to: .zero)
    curve.addCurve(to: CGPoint(x: 10, y: 0), controlPoint1: CGPoint(x: 0, y: 10), controlPoint2: CGPoint(x: 10, y: 10))
    check(curve.bounds == CGRect(x: 0, y: 0, width: 10, height: 7.5), "bounds follow the curve")
    check(curve.cgPath.boundingBox == CGRect(x: 0, y: 0, width: 10, height: 10), "the control points are in the path")
    check(curve.contains(CGPoint(x: 5, y: 3)) && !curve.contains(CGPoint(x: 5, y: 9)), "containment")

    let moved = UIBezierPath(rect: CGRect(x: 1, y: 2, width: 3, height: 4))
    moved.apply(CGAffineTransform(scaleX: 2, y: 3))
    check(moved.bounds == CGRect(x: 2, y: 6, width: 6, height: 12) && moved.currentPoint == CGPoint(x: 2, y: 6), "a transform moves every point")
    check(moved.reversing().bounds == moved.bounds && moved.reversing().currentPoint == CGPoint(x: 2, y: 18), "a reversed path")
    let copy = moved.copy() as! UIBezierPath
    moved.removeAllPoints()
    check(moved.isEmpty && !copy.isEmpty, "a copy has elements of its own")
    moved.append(copy)
    check(moved.bounds == copy.bounds, "appending")
    check(UIBezierPath(cgPath: copy.cgPath).bounds == copy.bounds, "from a CGPath")

    check(filled(8, UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: 8, height: 8)))
            == "..+RR+../.RRRRRR./+RRRRRR+/RRRRRRRR/RRRRRRRR/+RRRRRR+/.RRRRRR./..+RR+../", "an oval")
    check(filled(12, UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 12, height: 12), cornerRadius: 4))
            .hasPrefix("...+RRRR+.../..RRRRRRRR../.RRRRRRRRRR./+RRRRRRRRRR+/RRRRRRRRRRRR/"), "rounded corners in a side that has no room for their curves")
    let one = filled(12, UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 12, height: 12), byRoundingCorners: .topLeft,
                                      cornerRadii: CGSize(width: 5, height: 5)))
    check(one.hasPrefix("..++RRRRRRRR/") && one.hasSuffix("/RRRRRRRRRRRR/"), "only the corners asked for are rounded")

    let wedge = UIBezierPath()
    wedge.move(to: CGPoint(x: 6, y: 6))
    wedge.addArc(withCenter: CGPoint(x: 6, y: 6), radius: 6, startAngle: 0, endAngle: .pi / 2, clockwise: true)
    wedge.close()
    check(wedge.contains(CGPoint(x: 8, y: 8)) && !wedge.contains(CGPoint(x: 8, y: 4)), "clockwise is as seen on screen")
    let other = UIBezierPath(arcCenter: CGPoint(x: 6, y: 6), radius: 6, startAngle: 0, endAngle: .pi / 2, clockwise: false)
    check(other.bounds.minY < 0.01, "the other way round goes over the top")

    let ring = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 8, height: 8))
    ring.append(UIBezierPath(rect: CGRect(x: 2, y: 2, width: 4, height: 4)))
    check(ring.contains(CGPoint(x: 4, y: 4)), "both wound the same way: inside")
    ring.usesEvenOddFillRule = true
    check(!ring.contains(CGPoint(x: 4, y: 4)), "a hole by the even-odd rule")
    check(filled(8, ring) == "RRRRRRRR/RRRRRRRR/RR....RR/RR....RR/RR....RR/RR....RR/RRRRRRRR/RRRRRRRR/", "filled with a hole")

    let line = UIBezierPath()
    line.move(to: CGPoint(x: 2, y: 3))
    line.addLine(to: CGPoint(x: 10, y: 3))
    line.lineWidth = 2
    line.lineCapStyle = .square
    check(picture(rendered(12, 6) { _ in UIColor.red.setStroke(); line.stroke() })
            == "............/............/.RRRRRRRRRR./.RRRRRRRRRR./............/............/", "square caps")

    let dashed = UIBezierPath()
    dashed.move(to: CGPoint(x: 0, y: 1))
    dashed.addLine(to: CGPoint(x: 12, y: 1))
    dashed.lineWidth = 2
    let pattern: [CGFloat] = [3, 1]
    dashed.setLineDash(pattern, count: 2, phase: 0)
    var lengths = [CGFloat](repeating: 0, count: 2)
    var count = 0
    var phase: CGFloat = 1
    dashed.getLineDash(&lengths, count: &count, phase: &phase)
    check(lengths == pattern && count == 2 && phase == 0, "the dash pattern reads back")
    check(picture(rendered(12, 2) { _ in UIColor.red.setStroke(); dashed.stroke() }) == "RRR.RRR.RRR./RRR.RRR.RRR./", "dashes")

    check(picture(rendered(6, 6) { _ in
        UIBezierPath(rect: CGRect(x: 0, y: 0, width: 3, height: 3)).addClip()
        UIColor.red.set()
        UIRectFill(CGRect(x: 0, y: 0, width: 6, height: 6))
    }) == "RRR.../RRR.../RRR.../....../....../....../", "clipping to a path")
    let faded = rendered(2, 2) { _ in
        UIColor.white.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 2, height: 2))
        UIColor.red.setFill()
        UIBezierPath(rect: CGRect(x: 0, y: 0, width: 2, height: 2)).fill(with: .normal, alpha: 0.5)
    }
    check(near(pixel(faded, 0, 0), [255, 127, 127, 255]), "fill with an opacity")
}
