import Foundation
import UIKit

// What a layout manager's delegate changes of the lines while they are laid out. Expected values were
// recorded from the system's UIKit on Mac Catalyst 27.0, and this file passes against it as well as ours.

private final class SpacingDelegate: NSObject, NSLayoutManagerDelegate {
    func layoutManager(_ manager: NSLayoutManager, lineSpacingAfterGlyphAt index: Int, withProposedLineFragmentRect rect: CGRect) -> CGFloat { 6 }
    func layoutManager(_ manager: NSLayoutManager, paragraphSpacingBeforeGlyphAt index: Int, withProposedLineFragmentRect rect: CGRect) -> CGFloat { 5 }
    func layoutManager(_ manager: NSLayoutManager, paragraphSpacingAfterGlyphAt index: Int, withProposedLineFragmentRect rect: CGRect) -> CGFloat { 3 }
}

private final class WordDelegate: NSObject, NSLayoutManagerDelegate {
    func layoutManager(_ manager: NSLayoutManager, shouldBreakLineByWordBeforeCharacterAt index: Int) -> Bool { index != 10 }
}

private final class HyphenDelegate: NSObject, NSLayoutManagerDelegate {
    func layoutManager(_ manager: NSLayoutManager, shouldBreakLineByHyphenatingBeforeCharacterAt index: Int) -> Bool { false }
}

private final class RectDelegate: NSObject, NSLayoutManagerDelegate {
    var answer = true
    func layoutManager(_ manager: NSLayoutManager, shouldSetLineFragmentRect rect: UnsafeMutablePointer<CGRect>, lineFragmentUsedRect used: UnsafeMutablePointer<CGRect>,
                       baselineOffset: UnsafeMutablePointer<CGFloat>, in container: NSTextContainer, forGlyphRange range: NSRange) -> Bool {
        rect.pointee.size.height = 20
        used.pointee.size.height = 18
        baselineOffset.pointee = 12
        return answer
    }
}

/// The range, the top and height, the used top and height, and the baseline of each line, 60 points wide.
private func lines(_ text: String, _ delegate: NSLayoutManagerDelegate, hyphenated: Bool = false, heights: [CGFloat] = [10000]) -> [String] {
    let style = NSMutableParagraphStyle()
    if hyphenated { style.hyphenationFactor = 1 } else { (style.lineSpacing, style.paragraphSpacing, style.paragraphSpacingBefore) = (2, 7, 9) }
    let font = UIFont(name: "Menlo-Regular", size: 10) ?? UIFont.systemFont(ofSize: 10)
    let storage = NSTextStorage(string: text, attributes: [.font: font, .paragraphStyle: style]), manager = NSLayoutManager()
    manager.delegate = delegate
    for height in heights { manager.addTextContainer(NSTextContainer(size: CGSize(width: 70, height: height))) }
    storage.addLayoutManager(manager)
    var made: [String] = []
    manager.enumerateLineFragments(forGlyphRange: NSRange(location: 0, length: text.utf16.count)) { rect, used, _, range, _ in
        let place = [rect.minY, rect.height, used.minY, used.height, manager.location(forGlyphAt: numericCast(range.location)).y].map { String(Int($0.rounded())) }
        made.append("\(range.location)+\(range.length): " + place.joined(separator: " "))
    }
    let extra = manager.extraLineFragmentRect
    if extra.height > 0 { made.append("extra: \(Int(extra.minY)) \(Int(extra.height))") }
    return made
}

func runLayoutDelegateTests() {
    guard UIFont(name: "Menlo-Regular", size: 10) != nil else { return print("not run: the layout manager's delegate, without Menlo") }
    let text = "aaaa bbbb cccc\ndd\n"
    let spaced = lines(text, SpacingDelegate())
    check(spaced == ["0+10: 0 22 5 17 14", "10+5: 22 20 22 17 9", "15+3: 42 25 47 17 14", "extra: 67 16"], "QUIRK: the delegate's spacing stands in place of the style's, over the first paragraph too: \(spaced)")
    let pages = lines("aa\nbb\ncc\ndd", SpacingDelegate(), heights: [50, 10000])
    check(pages == ["0+3: 0 25 5 17 14", "3+3: 25 25 30 17 14", "6+3: 0 25 5 17 14", "9+2: 25 22 30 17 14"], "it is over what starts a container after a full one: \(pages)")
    let moved = lines("aa\nbb\ncc\ndd", SpacingDelegate(), heights: [64, 10000])
    check(moved == ["0+3: 0 25 5 17 14", "3+3: 25 25 30 17 14", "6+3: 0 20 0 17 9", "9+2: 20 22 25 17 14"], "QUIRK: but not over a line that it moved there: \(moved)")
    let words = lines("aaaa bbbb cccc dddd eeee", WordDelegate()).map { $0.split(separator: ":")[0] }
    check(words == ["0+5", "5+10", "15+9"], "a line does not break where the delegate says no: \(words)")
    let whole = lines("international organization", HyphenDelegate(), hyphenated: true).map { $0.split(separator: ":")[0] }
    check(whole == ["0+9", "9+5", "14+9", "23+3"], "nor is a word hyphenated: \(whole)")
    let delegate = RectDelegate()
    let set = lines(text, delegate)
    check(set == ["0+10: 0 20 0 18 12", "10+5: 20 20 20 18 12", "15+3: 40 20 49 18 12", "extra: 60 20"], "the delegate sets the rectangles and the baseline: \(set)")
    delegate.answer = false
    check(lines(text, delegate) == set, "QUIRK: and does so when it answers no: \(lines(text, delegate))")
}
