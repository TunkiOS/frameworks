import UIKit

private final class Sideways: NSTextContainer {
    override var layoutOrientation: NSLayoutManager.TextLayoutOrientation { .vertical }
}

// The fragments of TextKit 2 in a container with a height or a number of lines that ends the text, upright and vertical.
// Every value was read on Mac Catalyst 27.0.
@MainActor func runLimitedContainerTests() {
    func number(_ value: CGFloat) -> String {
        let rounded = (value * 100).rounded() / 100
        return rounded == rounded.rounded() ? "\(Int(rounded))" : "\(rounded)"
    }
    func box(_ rect: CGRect) -> String { "[\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))]" }
    func laid(_ text: String, _ container: NSTextContainer, lines: Int = 0, width: CGFloat = 100) -> String {
        let content = NSTextContentStorage(), manager = NSTextLayoutManager()
        content.addTextLayoutManager(manager)
        container.maximumNumberOfLines = lines
        manager.textContainer = container
        content.attributedString = NSAttributedString(string: text, attributes: [.font: UIFont(name: "HiraginoSans-W3", size: 14)!])
        manager.ensureLayout(for: manager.documentRange)
        let start = manager.documentRange.location
        var found = [box(manager.usageBoundsForTextContainer)]
        manager.enumerateTextLayoutFragments(from: start, options: [.ensuresLayout, .ensuresExtraLineFragment]) { fragment in
            let range = fragment.rangeInElement
            found.append("\(content.offset(from: start, to: range.location))-\(content.offset(from: start, to: range.endLocation)) \(box(fragment.layoutFragmentFrame)) \(fragment.textLineFragments.count)")
            return true
        }
        let ninth = content.location(start, offsetBy: 9).flatMap { manager.textLayoutFragment(for: $0) }
        if let next = content.location(start, offsetBy: 4), lines == 1 { found.append("4 in " + (manager.textLayoutFragment(for: next).map { box($0.layoutFragmentFrame) } ?? "none")) }
        found.append("9 in " + (ninth.map { box($0.layoutFragmentFrame) } ?? "none"))
        found.append("the end in " + (manager.textLayoutFragment(for: manager.documentRange.endLocation) == nil ? "none" : "one"))
        container.size = CGSize(width: width, height: 0)
        container.maximumNumberOfLines = 0
        manager.ensureLayout(for: manager.documentRange)
        found.append("then " + box(manager.usageBoundsForTextContainer))
        return found.joined(separator: ", ")
    }
    func expect(_ name: String, _ got: String, _ expected: String) {
        check(got == expected, "QUIRK: \(name) is\n\(got)\nand not\n\(expected)")
    }
    let four = "abc\ndef\nghi\njkl", long = "abc def ghi jkl mno pqr stu\nvwx"
    for isVertical in [false, true] {
        func container(_ width: CGFloat, _ height: CGFloat) -> NSTextContainer {
            let size = CGSize(width: width, height: height)
            return isVertical ? Sideways(size: size) : NSTextContainer(size: size)
        }
        let way = isVertical ? "sideways" : "upright"
        expect("without a limit, \(way)", laid(four, container(100, 0)), "[5 0 25.19 84], 0-4 [5 0 25.19 21] 1, 4-8 [5 21 23.11 21] 1, 8-12 [5 42 20.94 21] 1, 12-15 [5 63 15.01 21] 1, 9 in [5 42 20.94 21], the end in none, then [5 0 25.19 84]")
        expect("lower than a line, \(way)", laid(four, container(100, 20)), "[5 0 25.19 20], 0-4 [5 0 25.19 20] 1, 9 in [0 0 0 0], the end in none, then [5 0 25.19 84]")
        expect("room for two lines, \(way)", laid(four, container(100, 45)), "[5 0 25.19 42], 0-4 [5 0 25.19 21] 1, 4-8 [5 21 23.11 21] 1, 9 in [0 42 0 0], the end in none, then [5 0 25.19 84]")
        expect("room for a part of a paragraph, \(way)", laid(long, container(60, 45), width: 60), "[5 0 50 42], 0-12 [5 0 50 42] 2, 9 in [5 0 50 42], the end in none, then [5 0 50 147]")
        expect("one line, \(way)", laid(four, container(100, 0), lines: 1), "[5 0 25.19 21], 0-4 [5 0 25.19 21] 1, 4 in [0 21 0 0], 9 in [0 0 0 0], the end in none, then [5 0 25.19 84]")
        expect("three lines of a paragraph, \(way)", laid(long, container(60, 0), lines: 3, width: 60), "[5 0 50 63], 0-16 [5 0 50 63] 3, 9 in [5 0 50 63], the end in none, then [5 0 50 147]")
    }
    expect("a break at the end, upright", laid("abc\ndef\n", NSTextContainer(size: CGSize(width: 100, height: 45))), "[5 0 25.19 63], 0-4 [5 0 25.19 21] 1, 4-8 [5 21 23.11 42] 2, 9 in none, the end in none, then [5 0 25.19 63]")
    expect("a break at the last line, upright", laid("abc\ndef\n", NSTextContainer(size: CGSize(width: 100, height: 0)), lines: 2), "[5 0 25.19 63], 0-4 [5 0 25.19 21] 1, 4-8 [5 21 23.11 42] 2, 9 in none, the end in none, then [5 0 25.19 63]")
    expect("sideways", laid("abc\ndef\n", Sideways(size: CGSize(width: 100, height: 0)), lines: 2), "[5 0 25.19 42], 0-4 [5 0 25.19 21] 1, 4-8 [5 21 23.11 21] 1, 9 in none, the end in none, then [5 0 25.19 63]")
}
