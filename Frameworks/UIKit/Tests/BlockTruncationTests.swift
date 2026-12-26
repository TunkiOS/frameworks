import CoreGraphics
import Foundation
import UIKit

// String drawing that ends the last line that fits in an ellipsis, for text in blocks. The lines are those of the
// system's UIKit on Mac Catalyst 27.0 at heights of whole lines; between those it shows a part of the next line too,
// which is not done here.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)

private func paragraph(_ text: String, inBlock: Bool = false) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    if inBlock {
        let block = NSTextBlock()
        block.setContentWidth(40, type: .absolute)
        block.setWidth(2, type: .absolute, for: .padding)
        style.textBlocks = [block]
    }
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

/// How far to the right the ink of each run of rows reaches.
private func reach(_ text: NSAttributedString, height: CGFloat, truncates: Bool = true) -> [Int] {
    var pixels = [UInt8](repeating: 255, count: 100 * 100 * 4)
    guard let context = CGContext(data: &pixels, width: 100, height: 100, bitsPerComponent: 8, bytesPerRow: 400, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 100, height: 100))
    context.translateBy(x: 0, y: 100)
    context.scaleBy(x: 1, y: -1)
    UIGraphicsPushContext(context)
    text.draw(with: CGRect(x: 0, y: 0, width: 70, height: height), options: truncates ? [.usesLineFragmentOrigin, .truncatesLastVisibleLine] : .usesLineFragmentOrigin, context: nil)
    UIGraphicsPopContext()
    var made: [Int] = [], before = false
    for row in 0..<100 {
        let last = (0..<100).last { pixels[(row * 100 + $0) * 4] < 150 }
        if let last { if before { made[made.count - 1] = max(made[made.count - 1], last) } else { made.append(last) } }
        before = last != nil
    }
    return made
}

func runBlockTruncationTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: text in blocks that is cut, without Menlo") }
    let letters = "aa bb cc dd ee ff gg hh\n"
    let first = NSMutableAttributedString(attributedString: paragraph(letters, inBlock: true)), after = NSMutableAttributedString(attributedString: paragraph("X\n"))
    first.append(paragraph("Z"))
    after.append(paragraph(letters, inBlock: true))
    after.append(paragraph("Z"))
    for (name, text, height, lines) in [("one line", first, 13, [37]), ("two lines", first, 24, [30, 37]), ("three lines", first, 35, [30, 30, 37]), ("all", first, 70, [30, 30, 30, 30, 5]),
                                        ("a line after another", after, 24, [5, 37]), ("two after another", after, 35, [5, 30, 37])] as [(String, NSAttributedString, CGFloat, [Int])] {
        let got = reach(text, height: height)
        check(got.count == lines.count && zip(got, lines).allSatisfy { abs($0 - $1) <= 1 }, "\(name) of a cut block: \(got)")
    }
    let size = first.boundingRect(with: CGSize(width: 70, height: 24), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil).size
    check(abs(size.height - 24) < 0.01 && size.width < 44, "the bounds are those of what is shown: \(size)")
    check(reach(first, height: 24, truncates: false).first == 30, "without the option no line has an ellipsis")
}
