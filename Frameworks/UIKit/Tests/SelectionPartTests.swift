import CoreGraphics
import Foundation
import UIKit

// The rectangles of selections in text of both directions: several on a line where the characters selected are apart
// on it, with their order, their direction and the ends they hold, in text views with either layout manager; and those
// a layout manager gives for enclosing glyphs and fills for a background color. What is expected is in `recorded`,
// written down from the system's UIKit on Mac Catalyst 27.0 by the same functions; this file passes against it as well
// as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)
private let texts: [(name: String, text: String, direction: NSWritingDirection)] = [
    ("letters around Hebrew", "abc \u{5D0}\u{5D1}\u{5D2} def", .natural), ("Hebrew around letters", "\u{5D0}\u{5D1}\u{5D2} abc \u{5D3}\u{5D4}\u{5D5}", .natural),
    ("wrapped", "abc \u{5D0}\u{5D1}\u{5D2} def \u{5D3}\u{5D4}\u{5D5} ghi \u{5D0}\u{5D1}\u{5D2} jkl\nxy", .natural), ("lines of Hebrew", "\u{5D0}\u{5D1}\u{5D2} \u{5D3}\u{5D4}\u{5D5}\n\u{5D6}\u{5D7}\u{5D8}", .natural),
    ("letters around Hebrew right to left", "abc \u{5D0}\u{5D1}\u{5D2} def", .rightToLeft), ("letters", "abc def", .natural),
]

private func half(_ value: CGFloat) -> String { String(Double((value * 2).rounded() / 2)) }
private func describe(_ rect: CGRect) -> String { "\(half(rect.minX)) \(half(rect.minY)) \(half(rect.width)) \(half(rect.height))" }

@MainActor private func selection(_ view: UITextView, _ from: Int, _ to: Int) -> String {
    guard let start = view.position(from: view.beginningOfDocument, offset: from), let end = view.position(from: view.beginningOfDocument, offset: to),
          let range = view.textRange(from: start, to: end) else { return "none" }
    return view.selectionRects(for: range).map {
        describe($0.rect) + ($0.containsStart ? " start" : "") + ($0.containsEnd ? " end" : "") + ($0.writingDirection == .rightToLeft ? " turned" : "")
    }.joined(separator: " | ")
}

private func compare(_ name: String, _ got: String) {
    check(recorded[name] == got, "\(name) is\n\(recorded[name] ?? "not recorded")\nand not\n\(got)")
}

@MainActor func runSelectionPartTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: selections in text of both directions, without Menlo") }
    for (name, text, direction) in texts {
        let style = NSMutableParagraphStyle(), length = text.utf16.count
        style.baseWritingDirection = direction
        let ranges = [(0, length), (0, 5), (2, 5), (3, 6), (5, 9), (2, 9), (4, 7), (6, 11), (1, 16), (8, 24)].filter { $1 <= length }
        for usesTextKit2 in [false, true] {
            let view = UITextView(frame: CGRect(x: 0, y: 0, width: 120, height: 300))
            if !usesTextKit2 { _ = view.layoutManager }
            view.attributedText = NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
            view.layoutIfNeeded()
            for (from, to) in ranges { compare("\(name), TextKit \(usesTextKit2 ? 2 : 1), \(from)-\(to)", selection(view, from, to)) }
            guard !usesTextKit2 else { continue }
            for (from, to) in ranges {
                var rects: [String] = []
                view.layoutManager.enumerateEnclosingRects(forGlyphRange: NSRange(location: from, length: to - from), withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0),
                                                           in: view.textContainer) { rect, _ in rects.append(describe(rect)) }
                compare("\(name), enclosing \(from)-\(to)", rects.joined(separator: " | "))
            }
        }
    }
    background()
}

/// The columns a background color behind some of the characters fills.
@MainActor private func background() {
    let text = NSMutableAttributedString(string: texts[0].text, attributes: [.font: font, .foregroundColor: UIColor.white])
    text.addAttribute(NSAttributedString.Key("NSBackgroundColor"), value: UIColor.black, range: NSRange(location: 2, length: 3))
    let storage = NSTextStorage(attributedString: text), manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: 120, height: 100))
    manager.addTextContainer(container)
    storage.addLayoutManager(manager)
    var pixels = [UInt8](repeating: 255, count: 120 * 20 * 4)
    guard let context = CGContext(data: &pixels, width: 120, height: 20, bitsPerComponent: 8, bytesPerRow: 480, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return check(false, "a bitmap") }
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 120, height: 20))
    context.translateBy(x: 0, y: 20)
    context.scaleBy(x: 1, y: -1)
    UIGraphicsPushContext(context)
    manager.drawBackground(forGlyphRange: NSRange(location: 0, length: text.length), at: .zero)
    UIGraphicsPopContext()
    let dark = (0..<120).filter { pixels[(5 * 120 + $0) * 4] < 128 }
    let edges = dark.filter { !dark.contains($0 - 1) || !dark.contains($0 + 1) }
    compare("background", edges.map(String.init).joined(separator: " "))
}

private let recorded = [
    "letters around Hebrew, TextKit 1, 0-11": "5.0 7.0 66.0 12.5 | 5.5 7.0 0.0 12.5 start | 72.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 0-5": "5.0 7.0 24.0 12.5 | 41.0 7.0 6.0 12.5 | 5.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 2-5": "17.0 7.0 12.0 12.5 | 41.0 7.0 6.0 12.5 | 17.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 3-6": "23.0 7.0 6.0 12.5 | 35.0 7.0 12.0 12.5 | 23.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 5-9": "29.0 7.0 12.0 12.5 | 47.0 7.0 12.0 12.5 | 41.5 7.0 0.0 12.5 start | 60.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 2-9": "17.0 7.0 42.0 12.5 | 17.5 7.0 0.0 12.5 start | 60.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 4-7": "29.0 7.0 18.0 12.5 | 29.5 7.0 0.0 12.5 start | 48.0 7.0 0.0 12.5 end",
    "letters around Hebrew, TextKit 1, 6-11": "29.0 7.0 6.0 12.5 | 47.0 7.0 24.0 12.5 | 35.5 7.0 0.0 12.5 start | 72.0 7.0 0.0 12.5 end",
    "letters around Hebrew, enclosing 0-11": "5.0 0.0 66.0 11.0",
    "letters around Hebrew, enclosing 0-5": "5.0 0.0 24.0 11.0 | 41.0 0.0 6.0 11.0",
    "letters around Hebrew, enclosing 2-5": "17.0 0.0 12.0 11.0 | 41.0 0.0 6.0 11.0",
    "letters around Hebrew, enclosing 3-6": "23.0 0.0 6.0 11.0 | 35.0 0.0 12.0 11.0",
    "letters around Hebrew, enclosing 5-9": "29.0 0.0 12.0 11.0 | 47.0 0.0 12.0 11.0",
    "letters around Hebrew, enclosing 2-9": "17.0 0.0 42.0 11.0",
    "letters around Hebrew, enclosing 4-7": "29.0 0.0 18.0 11.0",
    "letters around Hebrew, enclosing 6-11": "29.0 0.0 6.0 11.0 | 47.0 0.0 24.0 11.0",
    "letters around Hebrew, TextKit 2, 0-11": "5.0 7.0 66.0 12.5 start end",
    "letters around Hebrew, TextKit 2, 0-5": "5.0 7.0 24.0 12.5 start | 41.0 7.0 6.0 12.5 end",
    "letters around Hebrew, TextKit 2, 2-5": "17.0 7.0 12.0 12.5 start | 41.0 7.0 6.0 12.5 end",
    "letters around Hebrew, TextKit 2, 3-6": "23.0 7.0 6.0 12.5 start | 35.0 7.0 12.0 12.5 end",
    "letters around Hebrew, TextKit 2, 5-9": "29.0 7.0 12.0 12.5 start | 47.0 7.0 12.0 12.5 end",
    "letters around Hebrew, TextKit 2, 2-9": "17.0 7.0 42.0 12.5 start end",
    "letters around Hebrew, TextKit 2, 4-7": "29.0 7.0 18.0 12.5 start end",
    "letters around Hebrew, TextKit 2, 6-11": "29.0 7.0 6.0 12.5 start | 47.0 7.0 24.0 12.5 end",
    "Hebrew around letters, TextKit 1, 0-11": "5.0 7.0 66.0 12.5 | 71.5 7.0 0.0 12.5 start | 6.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 0-5": "47.0 7.0 24.0 12.5 | 29.0 7.0 6.0 12.5 | 71.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 2-5": "47.0 7.0 12.0 12.5 | 29.0 7.0 6.0 12.5 | 59.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 3-6": "47.0 7.0 6.0 12.5 | 29.0 7.0 12.0 12.5 | 53.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 5-9": "35.0 7.0 12.0 12.5 | 17.0 7.0 12.0 12.5 | 35.5 7.0 0.0 12.5 start | 18.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 2-9": "17.0 7.0 42.0 12.5 | 59.5 7.0 0.0 12.5 start | 18.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 4-7": "29.0 7.0 18.0 12.5 | 47.5 7.0 0.0 12.5 start | 30.0 7.0 0.0 12.5 end",
    "Hebrew around letters, TextKit 1, 6-11": "41.0 7.0 6.0 12.5 | 5.0 7.0 24.0 12.5 | 41.5 7.0 0.0 12.5 start | 6.0 7.0 0.0 12.5 end",
    "Hebrew around letters, enclosing 0-11": "5.0 0.0 66.0 11.0",
    "Hebrew around letters, enclosing 0-5": "47.0 0.0 24.0 11.0 | 29.0 0.0 6.0 11.0",
    "Hebrew around letters, enclosing 2-5": "47.0 0.0 12.0 11.0 | 29.0 0.0 6.0 11.0",
    "Hebrew around letters, enclosing 3-6": "47.0 0.0 6.0 11.0 | 29.0 0.0 12.0 11.0",
    "Hebrew around letters, enclosing 5-9": "35.0 0.0 12.0 11.0 | 17.0 0.0 12.0 11.0",
    "Hebrew around letters, enclosing 2-9": "17.0 0.0 42.0 11.0",
    "Hebrew around letters, enclosing 4-7": "29.0 0.0 18.0 11.0",
    "Hebrew around letters, enclosing 6-11": "41.0 0.0 6.0 11.0 | 5.0 0.0 24.0 11.0",
    "Hebrew around letters, TextKit 2, 0-11": "49.0 7.0 66.0 12.5 start end turned",
    "Hebrew around letters, TextKit 2, 0-5": "73.0 7.0 6.0 12.5 end turned | 91.0 7.0 24.0 12.5 start turned",
    "Hebrew around letters, TextKit 2, 2-5": "73.0 7.0 6.0 12.5 end turned | 91.0 7.0 12.0 12.5 start turned",
    "Hebrew around letters, TextKit 2, 3-6": "73.0 7.0 12.0 12.5 end turned | 91.0 7.0 6.0 12.5 start turned",
    "Hebrew around letters, TextKit 2, 5-9": "61.0 7.0 12.0 12.5 end turned | 79.0 7.0 12.0 12.5 start turned",
    "Hebrew around letters, TextKit 2, 2-9": "61.0 7.0 42.0 12.5 start end turned",
    "Hebrew around letters, TextKit 2, 4-7": "73.0 7.0 18.0 12.5 start end turned",
    "Hebrew around letters, TextKit 2, 6-11": "49.0 7.0 24.0 12.5 end turned | 85.0 7.0 6.0 12.5 start turned",
    "wrapped, TextKit 1, 0-30": "5.0 7.0 110.0 12.0 | 5.0 19.0 110.0 11.0 | 5.0 30.0 12.0 11.5 | 5.5 7.0 0.0 12.5 start | 18.0 29.0 0.0 12.5 end",
    "wrapped, TextKit 1, 0-5": "5.0 7.0 24.0 12.5 | 41.0 7.0 6.0 12.5 | 5.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 2-5": "17.0 7.0 12.0 12.5 | 41.0 7.0 6.0 12.5 | 17.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 3-6": "23.0 7.0 6.0 12.5 | 35.0 7.0 12.0 12.5 | 23.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 5-9": "29.0 7.0 12.0 12.5 | 47.0 7.0 12.0 12.5 | 41.5 7.0 0.0 12.5 start | 60.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 2-9": "17.0 7.0 42.0 12.5 | 17.5 7.0 0.0 12.5 start | 60.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 4-7": "29.0 7.0 18.0 12.5 | 29.5 7.0 0.0 12.5 start | 48.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 6-11": "29.0 7.0 6.0 12.5 | 47.0 7.0 24.0 12.5 | 35.5 7.0 0.0 12.5 start | 72.0 7.0 0.0 12.5 end",
    "wrapped, TextKit 1, 1-16": "11.0 7.0 90.0 12.5 | 11.5 7.0 0.0 12.5 start | 6.0 18.0 0.0 12.5 end",
    "wrapped, TextKit 1, 8-24": "53.0 7.0 62.0 12.0 | 5.0 19.0 48.0 11.5 | 53.5 7.0 0.0 12.5 start | 54.0 18.0 0.0 12.5 end",
    "wrapped, enclosing 0-30": "5.0 0.0 110.0 11.0 | 5.0 11.0 110.0 11.0 | 5.0 22.0 12.0 11.0",
    "wrapped, enclosing 0-5": "5.0 0.0 24.0 11.0 | 41.0 0.0 6.0 11.0",
    "wrapped, enclosing 2-5": "17.0 0.0 12.0 11.0 | 41.0 0.0 6.0 11.0",
    "wrapped, enclosing 3-6": "23.0 0.0 6.0 11.0 | 35.0 0.0 12.0 11.0",
    "wrapped, enclosing 5-9": "29.0 0.0 12.0 11.0 | 47.0 0.0 12.0 11.0",
    "wrapped, enclosing 2-9": "17.0 0.0 42.0 11.0",
    "wrapped, enclosing 4-7": "29.0 0.0 18.0 11.0",
    "wrapped, enclosing 6-11": "29.0 0.0 6.0 11.0 | 47.0 0.0 24.0 11.0",
    "wrapped, enclosing 1-16": "11.0 0.0 90.0 11.0",
    "wrapped, enclosing 8-24": "53.0 0.0 62.0 11.0 | 5.0 11.0 48.0 11.0",
    "wrapped, TextKit 2, 0-30": "5.0 7.0 110.0 12.0 start | 5.0 19.0 66.0 11.0 | 71.0 19.0 44.0 11.0 | 5.0 30.0 12.0 11.5 end",
    "wrapped, TextKit 2, 0-5": "5.0 7.0 24.0 12.5 start | 41.0 7.0 6.0 12.5 end",
    "wrapped, TextKit 2, 2-5": "17.0 7.0 12.0 12.5 start | 41.0 7.0 6.0 12.5 end",
    "wrapped, TextKit 2, 3-6": "23.0 7.0 6.0 12.5 start | 35.0 7.0 12.0 12.5 end",
    "wrapped, TextKit 2, 5-9": "29.0 7.0 12.0 12.5 start | 47.0 7.0 12.0 12.5 end",
    "wrapped, TextKit 2, 2-9": "17.0 7.0 42.0 12.5 start end",
    "wrapped, TextKit 2, 4-7": "29.0 7.0 18.0 12.5 start end",
    "wrapped, TextKit 2, 6-11": "29.0 7.0 6.0 12.5 start | 47.0 7.0 24.0 12.5 end",
    "wrapped, TextKit 2, 1-16": "11.0 7.0 90.0 12.5 start end",
    "wrapped, TextKit 2, 8-24": "53.0 7.0 62.0 12.0 start | 5.0 19.0 48.0 11.5 end",
    "lines of Hebrew, TextKit 1, 0-11": "5.0 7.0 42.0 12.0 | 5.0 19.0 110.0 11.5 | 47.5 7.0 0.0 12.5 start | 6.0 18.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 0-5": "17.0 7.0 30.0 12.5 | 47.5 7.0 0.0 12.5 start | 18.0 7.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 2-5": "17.0 7.0 18.0 12.5 | 35.5 7.0 0.0 12.5 start | 18.0 7.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 3-6": "11.0 7.0 18.0 12.5 | 29.5 7.0 0.0 12.5 start | 12.0 7.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 5-9": "5.0 7.0 12.0 12.0 | 17.0 19.0 98.0 11.5 | 17.5 7.0 0.0 12.5 start | 18.0 18.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 2-9": "5.0 7.0 30.0 12.0 | 17.0 19.0 98.0 11.5 | 35.5 7.0 0.0 12.5 start | 18.0 18.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 4-7": "5.0 7.0 18.0 12.5 | 23.5 7.0 0.0 12.5 start | 6.0 7.0 0.0 12.5 end",
    "lines of Hebrew, TextKit 1, 6-11": "5.0 7.0 6.0 12.0 | 5.0 19.0 110.0 11.5 | 11.5 7.0 0.0 12.5 start | 6.0 18.0 0.0 12.5 end",
    "lines of Hebrew, enclosing 0-11": "5.0 0.0 42.0 11.0 | 5.0 11.0 110.0 11.0",
    "lines of Hebrew, enclosing 0-5": "17.0 0.0 30.0 11.0",
    "lines of Hebrew, enclosing 2-5": "17.0 0.0 18.0 11.0",
    "lines of Hebrew, enclosing 3-6": "11.0 0.0 18.0 11.0",
    "lines of Hebrew, enclosing 5-9": "5.0 0.0 12.0 11.0 | 17.0 11.0 98.0 11.0",
    "lines of Hebrew, enclosing 2-9": "5.0 0.0 30.0 11.0 | 17.0 11.0 98.0 11.0",
    "lines of Hebrew, enclosing 4-7": "5.0 0.0 18.0 11.0",
    "lines of Hebrew, enclosing 6-11": "5.0 0.0 6.0 11.0 | 5.0 11.0 110.0 11.0",
    "lines of Hebrew, TextKit 2, 0-11": "5.0 7.0 68.0 12.0 turned | 73.0 7.0 42.0 12.0 start turned | 97.0 19.0 18.0 11.5 end turned",
    "lines of Hebrew, TextKit 2, 0-5": "85.0 7.0 30.0 12.5 start end turned",
    "lines of Hebrew, TextKit 2, 2-5": "85.0 7.0 18.0 12.5 start end turned",
    "lines of Hebrew, TextKit 2, 3-6": "79.0 7.0 18.0 12.5 start end turned",
    "lines of Hebrew, TextKit 2, 5-9": "5.0 7.0 68.0 12.0 turned | 73.0 7.0 12.0 12.0 start turned | 109.0 19.0 6.0 11.5 end turned",
    "lines of Hebrew, TextKit 2, 2-9": "5.0 7.0 68.0 12.0 turned | 73.0 7.0 30.0 12.0 start turned | 109.0 19.0 6.0 11.5 end turned",
    "lines of Hebrew, TextKit 2, 4-7": "73.0 7.0 18.0 12.5 start end turned",
    "lines of Hebrew, TextKit 2, 6-11": "5.0 7.0 68.0 12.0 turned | 73.0 7.0 6.0 12.0 start turned | 97.0 19.0 18.0 11.5 end turned",
    "letters around Hebrew right to left, TextKit 1, 0-11": "49.0 7.0 66.0 12.5 | 115.5 7.0 0.0 12.5 start | 50.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 0-5": "85.0 7.0 30.0 12.5 | 115.5 7.0 0.0 12.5 start | 86.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 2-5": "109.0 7.0 6.0 12.5 | 85.0 7.0 12.0 12.5 | 109.5 7.0 0.0 12.5 start | 86.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 3-6": "79.0 7.0 18.0 12.5 | 97.5 7.0 0.0 12.5 start | 80.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 5-9": "67.0 7.0 18.0 12.5 | 49.0 7.0 6.0 12.5 | 85.5 7.0 0.0 12.5 start | 56.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 2-9": "109.0 7.0 6.0 12.5 | 67.0 7.0 30.0 12.5 | 49.0 7.0 6.0 12.5 | 109.5 7.0 0.0 12.5 start | 56.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 4-7": "73.0 7.0 18.0 12.5 | 91.5 7.0 0.0 12.5 start | 74.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, TextKit 1, 6-11": "49.0 7.0 30.0 12.5 | 79.5 7.0 0.0 12.5 start | 50.0 7.0 0.0 12.5 end",
    "letters around Hebrew right to left, enclosing 0-11": "49.0 0.0 66.0 11.0",
    "letters around Hebrew right to left, enclosing 0-5": "85.0 0.0 30.0 11.0",
    "letters around Hebrew right to left, enclosing 2-5": "109.0 0.0 6.0 11.0 | 85.0 0.0 12.0 11.0",
    "letters around Hebrew right to left, enclosing 3-6": "79.0 0.0 18.0 11.0",
    "letters around Hebrew right to left, enclosing 5-9": "67.0 0.0 18.0 11.0 | 49.0 0.0 6.0 11.0",
    "letters around Hebrew right to left, enclosing 2-9": "109.0 0.0 6.0 11.0 | 67.0 0.0 30.0 11.0 | 49.0 0.0 6.0 11.0",
    "letters around Hebrew right to left, enclosing 4-7": "73.0 0.0 18.0 11.0",
    "letters around Hebrew right to left, enclosing 6-11": "49.0 0.0 30.0 11.0",
    "letters around Hebrew right to left, TextKit 2, 0-11": "49.0 7.0 66.0 12.5 start end turned",
    "letters around Hebrew right to left, TextKit 2, 0-5": "85.0 7.0 30.0 12.5 start end turned",
    "letters around Hebrew right to left, TextKit 2, 2-5": "85.0 7.0 12.0 12.5 end turned | 109.0 7.0 6.0 12.5 start turned",
    "letters around Hebrew right to left, TextKit 2, 3-6": "79.0 7.0 18.0 12.5 start end turned",
    "letters around Hebrew right to left, TextKit 2, 5-9": "49.0 7.0 6.0 12.5 end turned | 67.0 7.0 18.0 12.5 start turned",
    "letters around Hebrew right to left, TextKit 2, 2-9": "49.0 7.0 6.0 12.5 end turned | 67.0 7.0 30.0 12.5 turned | 109.0 7.0 6.0 12.5 start turned",
    "letters around Hebrew right to left, TextKit 2, 4-7": "73.0 7.0 18.0 12.5 start end turned",
    "letters around Hebrew right to left, TextKit 2, 6-11": "49.0 7.0 30.0 12.5 start end turned",
    "letters, TextKit 1, 0-7": "5.0 7.0 42.0 12.5 | 5.5 7.0 0.0 12.5 start | 48.0 7.0 0.0 12.5 end",
    "letters, TextKit 1, 0-5": "5.0 7.0 30.0 12.5 | 5.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "letters, TextKit 1, 2-5": "17.0 7.0 18.0 12.5 | 17.5 7.0 0.0 12.5 start | 36.0 7.0 0.0 12.5 end",
    "letters, TextKit 1, 3-6": "23.0 7.0 18.0 12.5 | 23.5 7.0 0.0 12.5 start | 42.0 7.0 0.0 12.5 end",
    "letters, TextKit 1, 4-7": "29.0 7.0 18.0 12.5 | 29.5 7.0 0.0 12.5 start | 48.0 7.0 0.0 12.5 end",
    "letters, enclosing 0-7": "5.0 0.0 42.0 11.0",
    "letters, enclosing 0-5": "5.0 0.0 30.0 11.0",
    "letters, enclosing 2-5": "17.0 0.0 18.0 11.0",
    "letters, enclosing 3-6": "23.0 0.0 18.0 11.0",
    "letters, enclosing 4-7": "29.0 0.0 18.0 11.0",
    "letters, TextKit 2, 0-7": "5.0 7.0 42.0 12.5 start end",
    "letters, TextKit 2, 0-5": "5.0 7.0 30.0 12.5 start end",
    "letters, TextKit 2, 2-5": "17.0 7.0 18.0 12.5 start end",
    "letters, TextKit 2, 3-6": "23.0 7.0 18.0 12.5 start end",
    "letters, TextKit 2, 4-7": "29.0 7.0 18.0 12.5 start end",
    "background": "17 29 41 47",
]
