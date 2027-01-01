import UIKit

// A text laid out over two containers: what each answers of a range that goes over both, and the positions in the text views that
// show them. The rectangles were recorded with UIKit on Mac Catalyst 27.0.

private func number(_ value: CGFloat) -> String { String(format: "%g", (Double(value) * 100).rounded() / 100) }
private func box(_ rect: CGRect) -> String { "[\(number(rect.minX)) \(number(rect.minY)) \(number(rect.width)) \(number(rect.height))]" }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

private let latin = String(repeating: "Hello world this is some text ", count: 14)
private let arabic = String(repeating: "\u{645}\u{631}\u{62d}\u{628}\u{627} \u{628}\u{627}\u{644}\u{639}\u{627}\u{644}\u{645} ", count: 20)

/// A text in the first of some containers, and what does not fit it in the next.
private final class Linked {
    let storage: NSTextStorage, manager = NSLayoutManager(), containers: [NSTextContainer]
    init(_ string: String, _ sizes: [CGSize], font: String = "Helvetica", style: NSParagraphStyle = .default) {
        storage = NSTextStorage(string: string, attributes: [.font: UIFont(name: font, size: 12)!, .paragraphStyle: style])
        containers = sizes.map { NSTextContainer(size: $0) }
        for container in containers { manager.addTextContainer(container) }
        storage.addLayoutManager(manager)
    }

    /// The range of each container, and the rectangle around a range and those that make it up in it.
    func answers(_ range: NSRange? = nil) -> String {
        let range = range ?? NSRange(location: 0, length: storage.length)
        return containers.map { container in
            let own = manager.glyphRange(for: container)
            var parts: [String] = []
            manager.enumerateEnclosingRects(forGlyphRange: range, withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0), in: container) { rect, _ in parts.append(box(rect)) }
            return "\(own.location)+\(own.length) \(box(manager.boundingRect(forGlyphRange: range, in: container))) of \(parts.joined(separator: " "))"
        }.joined(separator: " | ")
    }
}

@MainActor func runLinkedTextTests() {
    let sizes = [CGSize(width: 300, height: 60), CGSize(width: 100, height: 500)]
    let plain = Linked(latin, sizes)
    expect("all of a text over two containers", plain.answers(), "0+222 [5 0 290 56] of [5 0 290 56] | 222+198 [5 0 90 182] of [5 0 90 168] [5 168 67.35 14]")
    let end = NSMaxRange(plain.manager.glyphRange(for: plain.containers[0]))
    expect("a part over the end of the first", plain.answers(NSRange(location: end - 4, length: 10)), "0+222 [270.42 42 24.58 14] of [270.42 42 24.58 14] | 222+198 [5 0 24.67 14] of [5 0 24.67 14]")
    expect("a part up to there", plain.answers(NSRange(location: end - 60, length: 60)), "0+222 [5 28 290 28] of [275.09 28 19.91 14] [5 42 282.09 14] | 222+198 [0 0 0 0] of ")
    expect("all of a text that runs right to left", Linked(arabic, sizes).answers(), "0+210 [-6.41 -3.34 361.59 55.04] of [5 0 278.22 16.63] [5 16.63 290 33.25] | 210+70 [-6.41 -3.34 167.52 71.67] of [5 0 79.82 16.63] [5 16.63 90 49.88]")
    expect("all of a text from a narrow container to a wide one", Linked(latin, [CGSize(width: 100, height: 60), CGSize(width: 300, height: 500)]).answers(), "0+60 [5 0 90 56] of [5 0 90 56] | 60+360 [5 0 290 98] of [5 0 290 84] [5 84 152.05 14]")
    let style = NSMutableParagraphStyle()
    (style.firstLineHeadIndent, style.headIndent, style.tailIndent) = (10, 20, -15)
    expect("all of a text with indents", Linked(latin, sizes, style: style).answers(), "0+192 [5 0 290 56] of [15 0 280 14] [5 14 290 42] | 192+228 [5 0 90 336] of [25 0 70 14] [5 14 90 308] [5 322 42.68 14]")

    // Positions in the text views. In the second the system has none at any point, in a window or without one; here they are those of its text.
    let words = (0..<60).map { "word\($0) " }.joined()
    func views(_ string: String) -> [UITextView] {
        let linked = Linked(string, [CGSize(width: 200, height: 60), CGSize(width: 200, height: 300)], font: "Menlo-Regular")
        return linked.containers.map { container in
            let view = UITextView(frame: CGRect(origin: .zero, size: container.size), textContainer: container)
            view.textContainerInset = .zero
            view.isScrollEnabled = false
            return view
        }
    }
    func places(_ view: UITextView, _ points: [(CGFloat, CGFloat)]) -> String {
        points.map { x, y in
            func offset(_ position: UITextPosition?) -> String { position.map { "\(view.offset(from: view.beginningOfDocument, to: $0))" } ?? "none" }
            let point = CGPoint(x: x, y: y)
            return offset(view.closestPosition(to: point)) + " " + (view.characterRange(at: point).map { offset($0.start) + "-" + offset($0.end) } ?? "none")
        }.joined(separator: ", ")
    }
    let points: [(CGFloat, CGFloat)] = [(50, 12), (100, 40), (100, -5), (5, 2), (199, 2), (100, 55), (100, 150), (100, 290)]
    let pair = views(words), broken = views("one\ntwo\nthree\nfour\nfive\nsix\n")
    expect("the places in the first of two text views", places(pair[0], points), "6 5-6, 61 60-61, 0 none, 0 none, 24 23-24, 87 86-87, 95 94-95, 95 94-95")
    expect("those in the first where its text ends in a break", places(broken[0], points), "3 2-3, 13 12-13, 0 none, 0 none, 3 2-3, 18 17-18, 18 17-18, 18 17-18")
    expect("those in the second", places(pair[1], points), "101 100-101, 150 149-150, 95 none, 95 none, 116 115-116, 171 170-171, 318 317-318, 410 409-410")
    expect("those in the second where the text ends in a break", places(broken[1], points), "23 22-23, 28 27-28, 19 none, 19 none, 23 22-23, 28 27-28, 28 27-28, 28 27-28")

    // Under the lines of a text that has no room for all of it.
    expect("the places under two lines of a longer text", [(true, .byWordWrapping), (true, .byTruncatingTail), (true, .byClipping), (false, .byWordWrapping), (false, .byTruncatingTail)].map { (old: Bool, mode: NSLineBreakMode) in
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 60))
        if old { _ = view.layoutManager }
        view.textContainer.maximumNumberOfLines = 2
        view.textContainer.lineBreakMode = mode
        view.font = UIFont(name: "Helvetica", size: 12)
        view.text = latin
        view.textContainerInset = .zero
        view.isScrollEnabled = false
        return places(view, [(60, 5), (60, 40)])
    }.joined(separator: "; "),
       "10 9-10, 72 71-72; 10 9-10, 420 419-420; 10 9-10, 420 419-420; 10 9-10, 420 419-420; 10 9-10, 420 419-420")

    // Glyph questions of a long text take time by its length, not by its square: this took minutes.
    let long = Linked(String(repeating: "Hello world this is some text. ", count: 1016), [CGSize(width: 300, height: 1e7)])
    let turned = Linked(String(repeating: arabic + "\n", count: 100), [CGSize(width: 300, height: 1e7)])
    for text in [long, turned] { text.manager.ensureLayout(for: text.containers[0]) }
    let start = Date()
    for text in [long, turned] {
        let all = NSRange(location: 0, length: text.storage.length)
        for y in 0..<200 { _ = text.manager.glyphRange(forBoundingRect: CGRect(x: 0, y: CGFloat(y), width: 300, height: 600), in: text.containers[0]) }
        for _ in 0..<20 { _ = text.manager.boundingRect(forGlyphRange: all, in: text.containers[0]) }
    }
    check(Date().timeIntervalSince(start) < 15, "glyph questions of long texts are answered in time, not \(Date().timeIntervalSince(start)) seconds")
}
