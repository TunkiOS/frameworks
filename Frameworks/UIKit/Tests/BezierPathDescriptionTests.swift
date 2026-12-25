import CoreGraphics
import Foundation
import UIKit

// What a Bezier path prints for itself: its class, its address and its elements. Each text was
// recorded from the system's UIKit on Mac Catalyst 27.0 with `description`, and this file passes
// against it as well as ours.

private final class NamedPath: UIBezierPath {}

/// A path's description with its address replaced.
private func text(_ path: UIBezierPath) -> String {
    path.description.replacingOccurrences(of: #"0x[0-9a-f]+"#, with: "0xADDR", options: .regularExpression)
}

func runBezierPathDescriptionTests() {
    let empty = UIBezierPath()
    check(text(empty) == "<UIBezierPath: 0xADDR;>", "an empty path's description: \(text(empty))")
    check(empty.description.contains("0x" + String(UInt(bitPattern: Unmanaged.passUnretained(empty).toOpaque()), radix: 16) + ";"),
          "the address is the path's own: \(empty.description)")
    check(empty.debugDescription == empty.description, "the debug description is the same text")

    let moved = UIBezierPath()
    moved.move(to: CGPoint(x: 1, y: 2))
    check(text(moved) == "<UIBezierPath: 0xADDR; <MoveTo {1, 2}>", "one element ends the text with its own bracket: \(text(moved))")

    let lines = UIBezierPath()
    lines.move(to: CGPoint(x: 1.5, y: -2.25))
    lines.addLine(to: CGPoint(x: 1e7, y: 1.0 / 3))
    check(text(lines) == "<UIBezierPath: 0xADDR; <MoveTo {1.5, -2.25}>,\n <LineTo {10000000, 0.33333333333333331}>", "a line: \(text(lines))")

    let quadratic = UIBezierPath()
    quadratic.move(to: .zero)
    quadratic.addQuadCurve(to: CGPoint(x: 10, y: 0), controlPoint: CGPoint(x: 5, y: 5.5))
    check(text(quadratic) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <QuadCurveTo {10, 0} - {5, 5.5}>", "a quadratic curve, its end first: \(text(quadratic))")

    let cubic = UIBezierPath()
    cubic.move(to: .zero)
    cubic.addCurve(to: CGPoint(x: 10, y: 0), controlPoint1: CGPoint(x: 2, y: 5.5), controlPoint2: CGPoint(x: 8, y: -5.125))
    check(text(cubic) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <CurveTo {10, 0} {2, 5.5} {8, -5.125}>", "a cubic curve, its end first: \(text(cubic))")

    let several = UIBezierPath()
    several.move(to: .zero)
    several.addLine(to: CGPoint(x: 1, y: 1))
    several.close()
    several.move(to: CGPoint(x: 5, y: 5))
    several.addLine(to: CGPoint(x: 6, y: 6))
    several.move(to: CGPoint(x: 7, y: 7))
    several.close()
    check(text(several) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <LineTo {1, 1}>,\n <Close>,\n <MoveTo {5, 5}>,\n <LineTo {6, 6}>,\n <MoveTo {7, 7}>,\n <Close>",
          "several subpaths are one list: \(text(several))")

    let rectangle = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 3, height: 4))
    check(text(rectangle) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <LineTo {3, 0}>,\n <LineTo {3, 4}>,\n <LineTo {0, 4}>,\n <Close>", "a rectangle: \(text(rectangle))")
    rectangle.apply(CGAffineTransform(scaleX: 0.5, y: 1.0 / 3))
    check(text(rectangle) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>,\n <LineTo {1.5, 0}>,\n <LineTo {1.5, 1.3333333333333333}>,\n <LineTo {0, 1.3333333333333333}>,\n <Close>",
          "a transformed rectangle: \(text(rectangle))")

    let numbers = UIBezierPath()
    numbers.move(to: CGPoint(x: 0.1, y: 0.123456789))
    numbers.addLine(to: CGPoint(x: 123456.789, y: 1e-5))
    numbers.addLine(to: CGPoint(x: 1e20, y: -2.5e-9))
    numbers.addLine(to: CGPoint(x: 0.1 + 0.2, y: 2.0 / 3))
    numbers.addLine(to: CGPoint(x: 12345678.9, y: 0.99999999))
    check(text(numbers) == "<UIBezierPath: 0xADDR; <MoveTo {0.10000000000000001, 0.123456789}>,\n <LineTo {123456.789, 1.0000000000000001e-05}>,\n <LineTo {1e+20, -2.5000000000000001e-09}>,\n"
          + " <LineTo {0.30000000000000004, 0.66666666666666663}>,\n <LineTo {12345678.9, 0.99999998999999995}>", "numbers have seventeen significant digits: \(text(numbers))")

    // The attributes are not part of the text.
    let styled = UIBezierPath()
    styled.lineWidth = 3
    styled.usesEvenOddFillRule = true
    styled.move(to: .zero)
    check(text(styled) == "<UIBezierPath: 0xADDR; <MoveTo {0, 0}>", "the attributes are left out: \(text(styled))")

    // A subclass is named, with its module.
    let named = NamedPath()
    named.move(to: .zero)
    check(text(named) == "<\(NSStringFromClass(NamedPath.self)): 0xADDR; <MoveTo {0, 0}>", "a subclass's name: \(text(named))")

    // A copy has the same elements at another address.
    let copy = several.copy() as! UIBezierPath
    check(text(copy) == text(several) && copy.description != several.description, "a copy's description")
    several.removeAllPoints()
    check(text(several) == "<UIBezierPath: 0xADDR;>", "a path whose points were taken away")
}
