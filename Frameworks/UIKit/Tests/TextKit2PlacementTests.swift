import Foundation
import UIKit

// Where TextKit 2 puts the lines of a text: the spacing between them, their indents and their side. Every
// expectation was recorded from the system's UIKit on Mac Catalyst 27.0, and this file passes against it
// as well as ours.

private let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)

private func paragraph(_ text: String, _ change: (NSMutableParagraphStyle) -> Void) -> NSAttributedString {
    let style = NSMutableParagraphStyle()
    change(style)
    return NSAttributedString(string: text, attributes: [.font: font, .paragraphStyle: style])
}

private func whole(_ rect: CGRect) -> [Int] { [rect.minX, rect.minY, rect.width, rect.height].map { Int($0.rounded()) } }

/// The frames of the fragments of a text in 100 points, each with the bounds of its lines and the falls of their baselines.
private func fragments(_ text: NSAttributedString) -> [[Int]] {
    let content = NSTextContentStorage(), manager = NSTextLayoutManager()
    manager.textContainer = NSTextContainer(size: CGSize(width: 100, height: 10000))
    content.addTextLayoutManager(manager)
    content.textStorage?.setAttributedString(text)
    manager.ensureLayout(for: manager.documentRange)
    var made: [[Int]] = []
    _ = manager.enumerateTextLayoutFragments(from: manager.documentRange.location, options: [.ensuresLayout, .ensuresExtraLineFragment]) { fragment in
        made.append(whole(fragment.layoutFragmentFrame))
        for line in fragment.textLineFragments { made.append(whole(line.typographicBounds) + [Int(line.glyphOrigin.y.rounded())]) }
        return true
    }
    return made
}

func runTextKit2PlacementTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: TextKit 2 lines, without Menlo") }
    func spaced(_ style: NSMutableParagraphStyle) { (style.lineSpacing, style.paragraphSpacing, style.paragraphSpacingBefore) = (4, 10, 20) }
    let text = NSMutableAttributedString(attributedString: paragraph("aa\n", spaced))
    text.append(paragraph("bbbb bbbb bbbb bbbb\n", spaced))
    let spacing = fragments(text)
    check(spacing == [[5, 0, 12, 21], [0, 0, 12, 11, 9], [5, 21, 90, 95], [0, 24, 90, 11, 9], [0, 39, 24, 11, 9], [0, 84, 0, 11, 9]],
          "QUIRK: the line spacing is over a line, and the lines' bounds leave all spacing out: \(spacing)")
    let indented = fragments(paragraph("bbbb bbbb bbbb bbbb") { ($0.firstLineHeadIndent, $0.headIndent) = (20, 10) })
    check(indented == [[15, 0, 70, 22], [10, 0, 60, 11, 9], [0, 11, 54, 11, 9]], "a line's left edge is measured from the fragment's: \(indented)")
    let right = fragments(paragraph("bbbb") { $0.alignment = .right })
    check(right == [[71, 0, 24, 11], [0, 0, 24, 11, 9]], "a line at the right: \(right)")
    let turned = fragments(paragraph("ii.") { $0.baseWritingDirection = .rightToLeft })
    check(turned == [[77, 0, 18, 11], [0, 0, 18, 11, 9]], "QUIRK: a natural line that runs right to left is at the right: \(turned)")
    let tall = fragments(paragraph("ii.\nb") { $0.lineHeightMultiple = 2 })
    check(tall == [[5, 0, 18, 22], [0, 0, 18, 22, 20], [5, 22, 6, 22], [0, 0, 6, 22, 20]], "a taller line has its text at the bottom: \(tall)")
}
