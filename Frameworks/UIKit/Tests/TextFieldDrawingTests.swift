import CoreGraphics
import Foundation
import UIKit

// Where a text field draws its placeholder and its text for each alignment. The columns were recorded
// from the system's UIKit on Mac Catalyst 27.0 by drawing into a gray bitmap and reading the columns
// that hold ink, and this file passes against it as well as ours. The field is 300 points wide, has no
// border and uses its default font; the program's layout direction is left to right.

/// The columns that hold ink after drawing into a bitmap 400 points wide.
private func inkColumns(_ draw: (CGContext) -> Void) -> ClosedRange<Int>? {
    let width = 400, height = 60
    var pixels = [UInt8](repeating: 255, count: width * height)
    return pixels.withUnsafeMutableBytes { buffer -> ClosedRange<Int>? in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(context)
        draw(context)
        UIGraphicsPopContext()
        let bytes = buffer.bindMemory(to: UInt8.self)
        var first = width, last = -1
        for y in 0..<height {
            for x in 0..<width where bytes[y * width + x] < 200 {
                first = min(first, x)
                last = max(last, x)
            }
        }
        return last < 0 ? nil : first...last
    }
}

private func covers(_ ink: ClosedRange<Int>?, _ columns: ClosedRange<Int>) -> Bool {
    ink.map { abs($0.lowerBound - columns.lowerBound) <= 2 && abs($0.upperBound - columns.upperBound) <= 2 } ?? false
}

func runTextFieldDrawingTests() {
    MainActor.assumeIsolated {
        let bounds = CGRect(x: 0, y: 0, width: 300, height: 30)
        let inner = CGRect(x: 40, y: 0, width: 200, height: 30)
        let cases: [(NSTextAlignment, whole: ClosedRange<Int>, inside: ClosedRange<Int>)] = [
            (.left, 0...27, 41...67), (.center, 136...163, 127...152), (.right, 271...298, 212...238),
        ]
        for (alignment, whole, inside) in cases {
            // A placeholder with attributes of its own: the field adds a paragraph style with its alignment.
            let field = UITextField(frame: bounds)
            field.textAlignment = alignment
            field.attributedPlaceholder = NSAttributedString(string: "abc", attributes: [.foregroundColor: UIColor.black])
            let placeholder = inkColumns { _ in field.drawPlaceholder(in: bounds) }
            check(covers(placeholder, whole), "an attributed placeholder, alignment \(alignment.rawValue): \(String(describing: placeholder))")

            // A plain placeholder, in the whole field and in a rectangle inside it.
            let plain = UITextField(frame: bounds)
            plain.textAlignment = alignment
            plain.placeholder = "abc"
            let drawn = inkColumns { _ in plain.drawPlaceholder(in: bounds) }
            check(covers(drawn, whole), "a placeholder, alignment \(alignment.rawValue): \(String(describing: drawn))")
            let within = inkColumns { _ in plain.drawPlaceholder(in: inner) }
            check(covers(within, inside), "a placeholder in a rectangle, alignment \(alignment.rawValue): \(String(describing: within))")

            // Attributed text whose paragraph style carries the alignment, and plain text, through the
            // field's layer: the system draws nothing in drawText(in:) itself.
            let style = NSMutableParagraphStyle()
            style.alignment = alignment
            field.attributedText = NSAttributedString(string: "abc", attributes: [.foregroundColor: UIColor.black, .paragraphStyle: style])
            field.textAlignment = alignment
            field.layoutIfNeeded()
            let attributed = inkColumns { context in field.layer.render(in: context) }
            check(covers(attributed, whole), "attributed text, alignment \(alignment.rawValue): \(String(describing: attributed))")
            plain.textColor = .black
            plain.text = "abc"
            plain.layoutIfNeeded()
            let text = inkColumns { context in plain.layer.render(in: context) }
            check(covers(text, whole), "text, alignment \(alignment.rawValue): \(String(describing: text))")
        }
    }
}
