import CoreGraphics
import Foundation
import UIKit

// Lines whose spacing does not fit their container: those that go on to the next one, those whose rectangles end with
// it, and in text blocks the strips left empty there and the text that is left out. What is expected is in `recorded`,
// written down from the system's UIKit on Mac Catalyst 27.0 by the same functions; this file passes against it as well
// as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)

private func paragraph(_ text: String, block: CGFloat? = nil, _ change: (NSMutableParagraphStyle) -> Void = { _ in }) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    change(style)
    if let block {
        let made = NSTextBlock()
        made.setContentWidth(block, type: .absolute)
        made.setWidth(3, type: .absolute, for: .padding)
        style.textBlocks = [made]
    }
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

private func joined(_ parts: [NSAttributedString]) -> NSAttributedString { parts.reduce(into: NSMutableAttributedString()) { $0.append($1) } }

private func tenth(_ value: CGFloat) -> String { String(Double((value * 10).rounded() / 10)) }

/// The lines of each container: the characters, where the line starts and how high it is, and the same of the part used. A line
/// that takes no room is left out.
private func lines(_ text: NSAttributedString, _ sizes: [CGSize]) -> String {
    let storage = NSTextStorage(attributedString: text), manager = NSLayoutManager()
    let containers = sizes.map(NSTextContainer.init(size:))
    containers.forEach(manager.addTextContainer)
    storage.addLayoutManager(manager)
    manager.ensureLayout(forCharacterRange: NSRange(location: 0, length: text.length))
    return containers.map { container in
        let glyphs = manager.glyphRange(for: container)
        var found: [String] = [], at = glyphs.location
        while at < NSMaxRange(glyphs) {
            var line = NSRange()
            let rect = manager.lineFragmentRect(forGlyphAt: at, effectiveRange: &line), used = manager.lineFragmentUsedRect(forGlyphAt: at, effectiveRange: nil)
            guard line.length > 0 else { break }
            let characters = (text.string as NSString).substring(with: line).replacingOccurrences(of: "\n", with: "/").replacingOccurrences(of: " ", with: "_")
            if rect.height > 0 { found.append("\(characters) \(tenth(rect.minY)) \(tenth(rect.height)) \(tenth(used.minY)) \(tenth(used.height))") }
            at = NSMaxRange(line)
        }
        return found.joined(separator: " | ")
    }.joined(separator: " // ")
}

private func compare(_ name: String, _ got: String) {
    check(recorded[name] == got, "\(name) is\n\(recorded[name] ?? "not recorded")\nand not\n\(got)")
}

func runLineRoomTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: lines whose spacing does not fit, without Menlo") }
    let after = paragraph("a\nb\nc\nd") { $0.paragraphSpacing = 10 }, between = paragraph("a b c d") { $0.lineSpacing = 5 }
    let both = paragraph("a b\nc d\ne") { ($0.lineSpacing, $0.paragraphSpacing, $0.paragraphSpacingBefore) = (3, 6, 4) }
    for height in [2, 8, 9.5, 9.9, 10, 10.5, 11, 12, 16, 21, 22, 26, 27, 31.9, 32, 41.9, 42, 43, 60] as [CGFloat] {
        func containers(_ width: CGFloat) -> [CGSize] { [CGSize(width: width, height: height), CGSize(width: width, height: height), CGSize(width: width, height: 500)] }
        compare("after, \(tenth(height))", lines(after, containers(100)))
        compare("between, \(tenth(height))", lines(between, containers(23)))
        compare("both, \(tenth(height))", lines(both, containers(23)))
    }
    let spaced = paragraph("a\nb\nc\nd\n", block: 20) { $0.paragraphSpacing = 10 }, leaded = paragraph("a b c d\n", block: 13) { $0.lineSpacing = 5 }
    for height in [20, 22, 26, 28, 32, 38, 44, 49, 60, 90] as [CGFloat] {
        compare("block after, \(tenth(height))", lines(spaced, [CGSize(width: 100, height: height)]))
        compare("block between, \(tenth(height))", lines(leaded, [CGSize(width: 100, height: height)]))
        let containers = [CGSize(width: 100, height: height), CGSize(width: 100, height: 300)]
        compare("block that moves, \(tenth(height))", lines(joined([paragraph("x\n"), spaced, paragraph("Z")]), containers))
    }
    // The empty strip, from 24 down, draws nothing.
    let storage = NSTextStorage(attributedString: spaced), manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: 100, height: 26))
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    var pixels = [UInt8](repeating: 255, count: 100 * 60 * 4)
    guard let context = CGContext(data: &pixels, width: 100, height: 60, bitsPerComponent: 8, bytesPerRow: 400, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return check(false, "a bitmap") }
    context.translateBy(x: 0, y: 60)
    context.scaleBy(x: 1, y: -1)
    UIGraphicsPushContext(context)
    manager.drawGlyphs(forGlyphRange: NSRange(location: 0, length: storage.length), at: .zero)
    UIGraphicsPopContext()
    let ink = (0..<60).filter { row in (0..<100).contains { pixels[(row * 100 + $0) * 4] < 128 } }
    check(!ink.isEmpty && ink.allSatisfy { $0 < 24 }, "a strip without its text draws nothing: \(ink)")
}

private let recorded = [
    "after, 2.0": "a/ 0.0 2.0 0.0 0.0 // b/ 0.0 2.0 0.0 0.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 2.0": "a_ 0.0 2.0 0.0 2.0 // b_ 0.0 2.0 0.0 2.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 2.0": "a_ 0.0 2.0 0.0 2.0 // b/ 0.0 2.0 0.0 0.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 8.0": "a/ 0.0 8.0 0.0 0.0 // b/ 0.0 8.0 0.0 0.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 8.0": "a_ 0.0 8.0 0.0 8.0 // b_ 0.0 8.0 0.0 8.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 8.0": "a_ 0.0 8.0 0.0 8.0 // b/ 0.0 8.0 0.0 2.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 9.5": "a/ 0.0 9.5 0.0 0.0 // b/ 0.0 9.5 0.0 0.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 9.5": "a_ 0.0 9.5 0.0 9.5 // b_ 0.0 9.5 0.0 9.5 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 9.5": "a_ 0.0 9.5 0.0 9.5 // b/ 0.0 9.5 0.0 3.5 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 9.9": "a/ 0.0 9.9 0.0 0.0 // b/ 0.0 9.9 0.0 0.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 9.9": "a_ 0.0 9.9 0.0 9.9 // b_ 0.0 9.9 0.0 9.9 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 9.9": "a_ 0.0 9.9 0.0 9.9 // b/ 0.0 9.9 0.0 3.9 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 10.0": "a/ 0.0 10.0 0.0 1.0 // b/ 0.0 10.0 0.0 1.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 10.0": "a_ 0.0 10.0 0.0 10.0 // b_ 0.0 10.0 0.0 10.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 10.0": "a_ 0.0 10.0 0.0 10.0 // b/ 0.0 10.0 0.0 4.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 10.5": "a/ 0.0 10.5 0.0 0.5 // b/ 0.0 10.5 0.0 0.5 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 10.5": "a_ 0.0 10.5 0.0 10.5 // b_ 0.0 10.5 0.0 10.5 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 10.5": "a_ 0.0 10.5 0.0 10.5 // b/ 0.0 10.5 0.0 4.5 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 11.0": "a/ 0.0 11.0 0.0 1.0 // b/ 0.0 11.0 0.0 1.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 11.0": "a_ 0.0 11.0 0.0 11.0 // b_ 0.0 11.0 0.0 11.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 11.0": "a_ 0.0 11.0 0.0 11.0 // b/ 0.0 11.0 0.0 5.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 12.0": "a/ 0.0 12.0 0.0 2.0 // b/ 0.0 12.0 0.0 2.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 12.0": "a_ 0.0 12.0 0.0 12.0 // b_ 0.0 12.0 0.0 12.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 12.0": "a_ 0.0 12.0 0.0 12.0 // b/ 0.0 12.0 0.0 6.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 16.0": "a/ 0.0 16.0 0.0 6.0 // b/ 0.0 16.0 0.0 6.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 16.0": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 16.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 16.0 0.0 10.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 21.0": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 21.0": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 21.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 22.0": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 22.0": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 22.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 26.0": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 26.0": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 26.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 27.0": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 27.0": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 27.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 31.9": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 31.9": "a_ 0.0 16.0 0.0 16.0 // b_ 0.0 16.0 0.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0",
    "both, 31.9": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 32.0": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 32.0": "a_ 0.0 16.0 0.0 16.0 | b_ 16.0 16.0 16.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0 // ",
    "both, 32.0": "a_ 0.0 14.0 0.0 14.0 // b/ 0.0 20.0 0.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 | e 34.0 15.0 38.0 11.0",
    "after, 41.9": "a/ 0.0 21.0 0.0 11.0 // b/ 0.0 21.0 0.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0",
    "between, 41.9": "a_ 0.0 16.0 0.0 16.0 | b_ 16.0 16.0 16.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0 // ",
    "both, 41.9": "a_ 0.0 14.0 0.0 14.0 | b/ 14.0 20.0 14.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 // e 0.0 11.0 0.0 11.0",
    "after, 42.0": "a/ 0.0 21.0 0.0 11.0 | b/ 21.0 21.0 21.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0 // ",
    "between, 42.0": "a_ 0.0 16.0 0.0 16.0 | b_ 16.0 16.0 16.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0 // ",
    "both, 42.0": "a_ 0.0 14.0 0.0 14.0 | b/ 14.0 20.0 14.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 // e 0.0 11.0 0.0 11.0",
    "after, 43.0": "a/ 0.0 21.0 0.0 11.0 | b/ 21.0 21.0 21.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0 // ",
    "between, 43.0": "a_ 0.0 16.0 0.0 16.0 | b_ 16.0 16.0 16.0 16.0 // c_ 0.0 16.0 0.0 16.0 | d 16.0 11.0 16.0 11.0 // ",
    "both, 43.0": "a_ 0.0 14.0 0.0 14.0 | b/ 14.0 20.0 14.0 14.0 // c_ 0.0 14.0 0.0 14.0 | d/ 14.0 20.0 14.0 14.0 // e 0.0 11.0 0.0 11.0",
    "after, 60.0": "a/ 0.0 21.0 0.0 11.0 | b/ 21.0 21.0 21.0 11.0 // c/ 0.0 21.0 0.0 11.0 | d 21.0 11.0 21.0 11.0 // ",
    "between, 60.0": "a_ 0.0 16.0 0.0 16.0 | b_ 16.0 16.0 16.0 16.0 | c_ 32.0 16.0 32.0 16.0 | d 48.0 11.0 48.0 11.0 //  // ",
    "both, 60.0": "a_ 0.0 14.0 0.0 14.0 | b/ 14.0 20.0 14.0 14.0 | c_ 34.0 18.0 38.0 14.0 // d/ 0.0 20.0 0.0 14.0 | e 20.0 15.0 24.0 11.0 // ",
    "block after, 20.0": "a/ 3.0 17.0 3.0 7.0",
    "block between, 20.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 1.0 19.0 1.0",
    "block that moves, 20.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 22.0": "a/ 3.0 19.0 3.0 9.0",
    "block between, 22.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 3.0 19.0 3.0",
    "block that moves, 22.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 26.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 2.0 0.0 0.0",
    "block between, 26.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 7.0 19.0 7.0",
    "block that moves, 26.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 28.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 4.0 0.0 0.0",
    "block between, 28.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 9.0 19.0 9.0",
    "block that moves, 28.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 32.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 8.0 0.0 0.0",
    "block between, 32.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 13.0 19.0 13.0",
    "block that moves, 32.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 38.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 14.0 24.0 4.0",
    "block between, 38.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 16.0 19.0 16.0 | c_ 35.0 3.0 35.0 3.0",
    "block that moves, 38.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 44.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 20.0 24.0 10.0",
    "block between, 44.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 16.0 19.0 16.0 | c_ 35.0 9.0 35.0 9.0",
    "block that moves, 44.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 49.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 4.0 0.0 0.0",
    "block between, 49.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 16.0 19.0 16.0 | c_ 35.0 14.0 35.0 14.0",
    "block that moves, 49.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 60.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 15.0 45.0 5.0",
    "block between, 60.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 16.0 19.0 16.0 | c_ 35.0 16.0 35.0 16.0 | d/ 51.0 9.0 51.0 9.0",
    "block that moves, 60.0": "x/ 0.0 11.0 0.0 11.0 // a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0 | Z 87.0 11.0 87.0 11.0",
    "block after, 90.0": "a/ 3.0 21.0 3.0 11.0 | b/ 24.0 21.0 24.0 11.0 | c/ 45.0 21.0 45.0 11.0 | d/ 66.0 21.0 66.0 11.0",
    "block between, 90.0": "a_ 3.0 16.0 3.0 16.0 | b_ 19.0 16.0 19.0 16.0 | c_ 35.0 16.0 35.0 16.0 | d/ 51.0 16.0 51.0 16.0",
    "block that moves, 90.0": "x/ 0.0 11.0 0.0 11.0 | a/ 14.0 21.0 14.0 11.0 | b/ 35.0 21.0 35.0 11.0 | c/ 56.0 21.0 56.0 11.0 | d/ 77.0 13.0 77.0 3.0 // Z 0.0 11.0 0.0 11.0",
]
