import CoreGraphics
import Foundation
import UIKit

// The tokens of a search field as they are shown: rounded boxes in the field's token color, and the places
// of the insertion point between them. The widths were read from the frames of the views the system's UIKit
// shows tokens with on Mac Catalyst 27.0; this file passes against it as well as ours.

/// The columns and the rows of a field's picture that hold red, in points; a gap of more than a point parts two spans of columns.
@MainActor private func redSpans(of view: UIView) -> (columns: [ClosedRange<CGFloat>], rows: ClosedRange<CGFloat>?) {
    let width = Int(view.bounds.width) * 2, height = Int(view.bounds.height) * 2
    var pixels = [UInt8](repeating: 0, count: width * height * 4)
    pixels.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 2, y: -2)
        view.layer.render(in: context)
    }
    func isRed(_ x: Int, _ y: Int) -> Bool {
        let at = (y * width + x) * 4
        return pixels[at] > 200 && pixels[at + 1] < 80 && pixels[at + 2] < 80
    }
    let columns = (0..<width).filter { x in (0..<height).contains { isRed(x, $0) } }, rows = (0..<height).filter { y in (0..<width).contains { isRed($0, y) } }
    var spans: [ClosedRange<Int>] = []
    for x in columns {
        if let last = spans.last, x - last.upperBound <= 2 { spans[spans.count - 1] = last.lowerBound...x } else { spans.append(x...x) }
    }
    return (spans.map { CGFloat($0.lowerBound) / 2...CGFloat($0.upperBound + 1) / 2 }, rows.isEmpty ? nil : CGFloat(rows[0]) / 2...CGFloat(rows[rows.count - 1] + 1) / 2)
}

// QUIRK: a token is a box of 4 points, its icon and 4 points, its name to half a point, and 4 points, 1.5 points from its
// neighbors, 3 from the text after them, and 4 points higher than the line.
@MainActor func runSearchTokenChipTests() {
    guard let font = UIFont(name: "Menlo-Regular", size: 14) else { return print("not run: search tokens, without Menlo") }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    let icon = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 10), format: format).image {
        UIColor(red: 0, green: 0, blue: 1, alpha: 1).setFill()
        $0.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
    }
    let field = UISearchTextField(frame: CGRect(x: 0, y: 0, width: 300, height: 40))
    field.borderStyle = .none
    field.font = font
    field.tokenBackgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    field.tokens = [UISearchToken(icon: nil, text: "abc"), UISearchToken(icon: icon, text: "B")]
    field.text = "abc"
    field.layoutIfNeeded()
    let edges = (0...3).compactMap { offset in field.position(from: field.beginningOfDocument, offset: offset).map { field.caretRect(for: $0).minX } }
    guard edges.count == 4 else { return check(false, "the text has a place for each token and letter: \(edges)") }
    let steps = zip(edges.dropFirst(), edges).map { $0 - $1 }
    check(zip(steps, [36.5, 35, 8.43]).allSatisfy { abs($0 - $1) <= 0.5 }, "QUIRK: the tokens take 36.5 and 35 points on the line: \(steps)")
    let (columns, rows) = redSpans(of: field)
    guard columns.count == 2, let rows else { return check(false, "two boxes are shown: \(columns)") }
    check(abs(columns[0].upperBound - columns[0].lowerBound - 33.5) <= 1 && abs(columns[1].upperBound - columns[1].lowerBound - 30.5) <= 1, "QUIRK: they are 33.5 and 30.5 wide: \(columns)")
    check(abs(columns[1].lowerBound - columns[0].upperBound - 3) <= 1, "3 points apart: \(columns)")
    check(abs(rows.upperBound - rows.lowerBound - 20) <= 1, "and 20 high: \(rows)")
}
