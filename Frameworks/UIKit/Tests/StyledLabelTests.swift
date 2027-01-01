import UIKit

// Where a label draws lines whose heights are a multiple with a fraction of their font's. Every value was recorded with UIKit on Mac
// Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 1000).rounded() / 1000) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

/// The baselines of lines of `H`, to a 40th of a point.
private func baselines(height: CGFloat, _ draw: () -> Void) -> String {
    let scale = 40, width = 14 * scale, rows = Int(height.rounded(.up) + 10) * scale
    var pixels = [UInt8](repeating: 0, count: width * rows)
    let found: [String] = pixels.withUnsafeMutableBytes { bytes in
        guard let bitmap = CGContext(data: bytes.baseAddress, width: width, height: rows, bitsPerComponent: 8, bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0) else { return [] }
        bitmap.translateBy(x: 0, y: CGFloat(rows))
        bitmap.scaleBy(x: CGFloat(scale), y: -CGFloat(scale))
        bitmap.translateBy(x: 0, y: 5)
        UIGraphicsPushContext(bitmap)
        draw()
        UIGraphicsPopContext()
        let inked = (0..<rows).map { row in (0..<width).contains { bytes[row * width + $0] > 127 } }
        return (1..<rows).filter { inked[$0 - 1] && !inked[$0] }.map { number(CGFloat($0) / CGFloat(scale) - 5) }
    }
    return found.joined(separator: " ")
}

@MainActor func runStyledLabelTests() {
    func label(_ name: String, _ size: CGFloat, _ multiple: CGFloat, lines: Int) -> UILabel {
        let style = NSMutableParagraphStyle()
        style.lineHeightMultiple = multiple
        let label = UILabel()
        label.numberOfLines = 0
        label.attributedText = NSAttributedString(string: [String](repeating: "HHH", count: lines).joined(separator: "\n"),
                                                  attributes: [.font: UIFont(name: name, size: size)!, .paragraphStyle: style, .foregroundColor: UIColor.white])
        return label
    }
    for (name, size, multiple, lines, wanted) in [
        ("Helvetica", 13, 1.1, 1, "14.5 | 55.5"), ("Helvetica", 13, 1.1, 2, "14.4 32 | 46.9 64.5"), ("Helvetica", 13, 1.1, 3, "14.8 32.4 50 | 38.3 55.9 73.5"), ("Helvetica", 13, 0.9, 1, "11.5 | 54.5"), ("Helvetica", 13, 0.9, 3, "11.2 25.6 40 | 39.7 54.1 68.5"),
        ("Helvetica", 13, 1.25, 2, "17 37 | 47 67"), ("Helvetica", 17, 1.47, 3, "25.2 54.6 84 | 31.2 60.6 90"), ("Helvetica", 20, 1.3, 2, "26.3 57.5 | 45.3 76.5"), ("Georgia", 13, 1.25, 1, "16 | 56.5"), ("Georgia", 15, 1.25, 3, "18.5 39.75 61 | 36.5 57.75 79"), ("Georgia", 20, 1.1, 2, "20.3 44.5 | 46.3 70.5"),
        ("Menlo-Regular", 13, 1.3, 2, "16.5 36 | 47 66.5"), ("Menlo-Regular", 20, 1.25, 3, "25 55 85 | 30 60 90"),
    ] as [(String, CGFloat, CGFloat, Int, String)] {
        let view = label(name, size, multiple, lines: lines), high = view.sizeThatFits(CGSize(width: 200, height: 1000)).height
        let places = [high, 100].map { height in
            view.frame = CGRect(x: 0, y: 0, width: 200, height: height)
            return baselines(height: height) { view.drawText(in: view.bounds) }
        }
        expect("\(lines) of \(name) \(number(size)) by \(number(multiple))", places.joined(separator: " | "), wanted)
    }
    let view = label("Helvetica", 13, 1.1, lines: 3)
    view.frame = CGRect(x: 0, y: 0, width: 200, height: 60)
    for (lines, wanted) in [(0, "18.3 35.9 53.5 | 18.3 35.9 53.5 | 18.8 36.4 54 | 18.8 36.4 54 | 18.8 36.4 54"), (2, "26.9 44.5 | 26.9 44.5 | 26.9 44.5 | 26.9 44.5 | 27.4 45")] {
        view.numberOfLines = lines
        let places = [0, 0.1, 0.2, 0.3, 0.4].map { top in baselines(height: 60) { view.drawText(in: CGRect(x: 0, y: top, width: 200, height: 60)) } }
        expect("\(lines) lines at five places", places.joined(separator: " | "), wanted)
    }
}
