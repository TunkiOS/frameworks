import UIKit

// What autoresizing does to a view whose layer's anchor point is not in its middle, and how faint a view may be to be touched. Every value was recorded with UIKit on Mac
// Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 1000).rounded() / 1000 + 0) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

@MainActor func runAnchoredResizeTests() {
    func sizes(_ mask: UIView.AutoresizingMask, _ anchor: CGPoint) -> String {
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 80)), child = UIView(frame: CGRect(x: 15, y: 10, width: 30, height: 40))
        child.layer.anchorPoint = anchor
        parent.addSubview(child)
        child.autoresizingMask = mask
        return [CGSize(width: 200, height: 94), CGSize(width: 50, height: 80)].map { size in
            parent.bounds.size = size
            return [child.frame.minX, child.frame.minY, child.frame.width, child.frame.height, child.center.x, child.center.y].map(number).joined(separator: " ")
        }.joined(separator: ", ")
    }
    expect("a view hung at its corner", sizes([.flexibleWidth, .flexibleLeftMargin, .flexibleHeight], .zero), "80 30 80 54 80 30, 5 30 5 40 5 30")
    expect("one hung at its far corner", sizes([.flexibleWidth, .flexibleRightMargin, .flexibleTopMargin], CGPoint(x: 1, y: 1)), "0 4 60 40 60 44, 0 -10 15 40 15 30")
    expect("one hung past it", sizes([.flexibleWidth, .flexibleHeight], CGPoint(x: -0.5, y: 1.5)), "45 -30 130 54 -20 51, 45 -30 0 40 45 30")
    expect("one hung at its middle", sizes([.flexibleLeftMargin, .flexibleHeight, .flexibleBottomMargin], CGPoint(x: 0.5, y: 0.5)), "115 10 30 48 130 34, -35 10 30 40 -20 30")

    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), faint = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    parent.addSubview(faint)
    let found = [0, 0.009, 0.01, 0.0101, 0.02].map { alpha -> String in
        faint.alpha = alpha
        return parent.hitTest(CGPoint(x: 5, y: 5), with: nil) === faint ? "itself" : "what is behind it"
    }
    expect("what a touch on a faint view hits", found.joined(separator: ", "), "what is behind it, what is behind it, what is behind it, itself, itself")
}
