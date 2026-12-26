import Foundation
import QuartzCore
import UIKit

// Drawing views whose transforms have depth. What is expected follows from the documented matrix: a point (x, y) of a
// layer turned about the y axis with m34 = -1/d is seen at x cos / w and y / w, with w = 1 + x sin / d.

private func drawn(_ view: UIView) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true) }
}

/// The rows of a column that are red.
private func redRows(_ image: UIImage, _ x: Int) -> ClosedRange<Int>? {
    let rows = (0..<Int(image.size.height)).filter { let p = pixel(image, x, $0); return p[0] > 200 && p[1] < 60 }
    return rows.first.map { $0...rows.last! }
}

private func turned(_ angle: CGFloat, eye distance: CGFloat) -> CATransform3D {
    var transform = CATransform3DIdentity
    transform.m34 = -1 / distance
    return CATransform3DRotate(transform, angle, 0, 1, 0)
}

func runPerspectiveDrawingTests() {
    let ground = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    ground.backgroundColor = .white
    let card = UIView(frame: CGRect(x: 50, y: 50, width: 100, height: 100))
    card.backgroundColor = .red
    ground.addSubview(card)
    let angle = CGFloat.pi / 4, distance: CGFloat = 200
    card.transform3D = turned(angle, eye: distance)

    /// Checks the height of the card at a column against the documented matrix.
    func checkHeight(_ image: UIImage, _ x: Int, _ what: String) {
        // The point of the card seen at the column, about the middle: u = x cos / (1 + x sin / d).
        let u = Double(x) + 0.5 - 100, d = Double(distance), c = cos(Double(angle)), s = sin(Double(angle))
        let own = u / (c - u * s / d), w = 1 + own * s / d
        let wanted = 100 / w
        let rows = redRows(image, x)
        check(rows.map { abs(Double($0.count) - wanted) <= 2 && abs(Double($0.lowerBound + $0.upperBound) / 2 - 99.5) <= 1 } ?? false, "\(what): \(wanted) rows at \(x), not \(String(describing: rows))")
    }
    var image = drawn(ground)
    for x in [70, 100, 125] { checkHeight(image, x, "a turned view is seen in perspective") }
    check((redRows(image, 65)?.count ?? 0) > (redRows(image, 128)?.count ?? 999) + 20, "its near side is larger than its far side")

    // The same transform for the sublayers of the view around it.
    card.transform3D = CATransform3DMakeRotation(angle, 0, 1, 0)
    image = drawn(ground)
    check(redRows(image, 70)?.count == 100 && redRows(image, 125)?.count == 100, "a turned view alone is only narrower")
    var perspective = CATransform3DIdentity
    perspective.m34 = -1 / distance
    ground.layer.sublayerTransform = perspective
    image = drawn(ground)
    for x in [70, 100, 125] { checkHeight(image, x, "a superview's perspective applies") }

    // Moved away along z, a view is smaller, about the middle of the one around it.
    card.transform3D = CATransform3DMakeTranslation(0, 0, -distance)
    check(redRows(drawn(ground), 100).map { abs($0.count - 50) <= 1 } ?? false, "a view twice as far is half as large")
    card.layer.isDoubleSided = false
    card.transform3D = CATransform3DMakeRotation(.pi * 0.9, 0, 1, 0)
    check(redRows(drawn(ground), 100) == nil, "a single-sided layer's back is not seen")
    card.layer.isDoubleSided = true
    check(redRows(drawn(ground), 100) != nil, "a double-sided one's is")
}
