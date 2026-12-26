import Foundation
import UIKit

// Attachments and hyphens in laid out text. The rectangles and the lines were recorded from the system's UIKit on Mac
// Catalyst 27.0, in text views with TextKit 1 and TextKit 2.

private func picture(_ size: CGSize, _ color: UIColor) -> UIImage {
    UIGraphicsImageRenderer(size: size).image { context in
        color.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
}

/// The red, green and blue of a point of a view.
private func pixel(_ view: UIView, _ point: CGPoint) -> [UInt8] {
    var bytes: [UInt8] = [0, 0, 0, 0]
    let space = CGColorSpaceCreateDeviceRGB()
    guard let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
    context.translateBy(x: -point.x, y: 1 + point.y)
    context.scaleBy(x: 1, y: -1)
    UIGraphicsPushContext(context)
    view.draw(view.bounds)
    UIGraphicsPopContext()
    return Array(bytes[0..<3])
}

private func attachedView(_ size: CGSize, y: CGFloat = 0, textKit1: Bool = true) -> UITextView {
    let view = UITextView(usingTextLayoutManager: !textKit1)
    view.frame = CGRect(x: 0, y: 0, width: 300, height: 200)
    let attachment = NSTextAttachment()
    attachment.image = picture(size, .red)
    if y != 0 { attachment.bounds = CGRect(origin: CGPoint(x: 0, y: y), size: size) }
    let text = NSMutableAttributedString(string: "ab")
    text.append(NSAttributedString(attachment: attachment))
    text.append(NSAttributedString(string: "cd\nxy"))
    text.addAttribute(.font, value: UIFont(name: "Helvetica", size: 12)!, range: NSRange(location: 0, length: text.length))
    view.attributedText = text
    view.layoutIfNeeded()
    return view
}

func runTextAttachmentLayoutTests() {
    // Size and offset; the line's height, the attachment's point and how high the view asks to be.
    let recorded: [(CGFloat, CGFloat, CGFloat, line: CGFloat, y: CGFloat, fit: CGFloat)] = [
        (20, 30, 0, 33, 30, 63), (20, 5, 0, 14, 11, 44), (20, 30, -10, 30, 30, 60), (20, 4, -9, 20, 20, 50), (20, 30, -3.4, 30, 30, 60),
    ]
    for (width, height, y, line, below, fit) in recorded {
        let view = attachedView(CGSize(width: width, height: height), y: y)
        let layoutManager = view.layoutManager
        let name = "a \(width) by \(height) attachment at \(y)"
        check(layoutManager.lineFragmentRect(forGlyphAt: 2, effectiveRange: nil).height == line, "QUIRK: \(name) makes its line \(line) high: \(layoutManager.lineFragmentRect(forGlyphAt: 2, effectiveRange: nil))")
        let point = layoutManager.location(forGlyphAt: 2)
        check(abs(point.x - 18.34765625) < 0.01 && point.y == below, "QUIRK: \(name) has its lower edge at \(below): \(point)")
        check(layoutManager.attachmentSize(forGlyphAt: 2) == CGSize(width: width, height: height), "\(name) has its size")
        check(abs(layoutManager.location(forGlyphAt: 3).x - point.x - width) < 0.01, "\(name) is as wide as it is")
        for own in [view, attachedView(CGSize(width: width, height: height), y: y, textKit1: false)] {
            check(own.sizeThatFits(CGSize(width: 300, height: 1000)).height == fit, "\(name) in a view of \(fit): \(own.sizeThatFits(CGSize(width: 300, height: 1000)))")
        }
    }
    let shown = attachedView(CGSize(width: 20, height: 30))
    check(pixel(shown, CGPoint(x: 28, y: 20))[0] > 200 && pixel(shown, CGPoint(x: 28, y: 20))[1] < 60, "an attachment's picture is drawn: \(pixel(shown, CGPoint(x: 28, y: 20)))")
    check(pixel(shown, CGPoint(x: 60, y: 20)) == [0, 0, 0], "and nothing beside it")

    runAttachmentViewTests()
}

private final class BadgeProvider: NSTextAttachmentViewProvider {
    override func loadView() {
        let badge = BadgeView(frame: CGRect(x: 0, y: 0, width: 7, height: 7))
        view = badge
        tracksTextAttachmentViewBounds = (textAttachment?.contents?.first ?? 0) == 1
    }
}

private final class BadgeView: UIView {
    override var intrinsicContentSize: CGSize { CGSize(width: 60, height: 24) }
}

/// A provider that measures its text view before it has a view.
private final class MeasuringProvider: NSTextAttachmentViewProvider {
    static weak var measured: UITextView?
    static var loads = 0
    override func loadView() {
        Self.loads += 1
        guard Self.loads < 20, let text = Self.measured else { return }
        _ = text.sizeThatFits(CGSize(width: 200, height: 1000))
        _ = text.caretRect(for: text.endOfDocument)
        text.layoutIfNeeded()
        view = BadgeView(frame: CGRect(x: 0, y: 0, width: 7, height: 7))
        tracksTextAttachmentViewBounds = true
    }
}

private func runMeasuringProviderTests() {
    let type = "org.example.measuring"
    NSTextAttachment.registerViewProviderClass(MeasuringProvider.self, forFileType: type)
    for measuresFirst in [false, true] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        MeasuringProvider.measured = view
        MeasuringProvider.loads = 0
        let text = NSMutableAttributedString(string: "ab")
        text.append(NSAttributedString(attachment: NSTextAttachment(data: Data([1]), ofType: type)))
        view.attributedText = text
        if measuresFirst { _ = view.sizeThatFits(CGSize(width: 200, height: 1000)) }
        view.layoutIfNeeded()
        check(MeasuringProvider.loads == 1, "a view that measures its text as it is loaded is loaded once: \(MeasuringProvider.loads)")
        let badge = view.subviews.first { $0 is BadgeView }
        check(badge?.frame.size == CGSize(width: 60, height: 24), "and is as large as it asks: \(String(describing: badge?.frame))")
    }
}

private func runAttachmentViewTests() {
    runMeasuringProviderTests()
    let type = "org.example.badge"
    NSTextAttachment.registerViewProviderClass(BadgeProvider.self, forFileType: type)
    for tracks in [false, true] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        let text = NSMutableAttributedString(string: "ab")
        text.append(NSAttributedString(attachment: NSTextAttachment(data: Data([tracks ? 1 : 0]), ofType: type)))
        text.append(NSAttributedString(string: "cd"))
        view.attributedText = text
        view.layoutIfNeeded()
        let badges = view.subviews.compactMap { $0 as? BadgeView }
        let size = tracks ? CGSize(width: 60, height: 24) : CGSize(width: 32, height: 32)
        check(badges.count == 1 && badges.first?.frame.size == size, "a view stands for an attachment of its type, \(tracks ? "as large as it asks" : "as large as the attachment"): \(badges)")
        let place = view.caretRect(for: view.position(from: view.beginningOfDocument, offset: 2)!)
        check(abs((badges.first?.frame.minX ?? 0) - place.midX) < 2, "where its character is")
        check(ArchiveRecorder.written(view)["UISubviews"] == nil, "it is left out of the text view's archive")
        view.text = "none"
        view.layoutIfNeeded()
        check(!view.subviews.contains { $0 is BadgeView }, "and goes with it")
    }
}

func runHyphenationTests() {
    guard Locale.preferredLanguages.first?.hasPrefix("en") ?? false else {
        return print("skipped: hyphenation, which was recorded for English and is made for \(Locale.preferredLanguages.first ?? "no language")")
    }
    let text = "The extraordinary characterization of international communication requirements notwithstanding, representatives immediately acknowledged considerable organizational responsibilities and environmental considerations throughout the administrative reorganization, well-understood misunderstandings included."
    func lineEnds(_ width: CGFloat, _ change: (NSMutableParagraphStyle, NSLayoutManager) -> Void) -> [Int] {
        let view = UITextView(usingTextLayoutManager: false), style = NSMutableParagraphStyle()
        view.frame = CGRect(x: 0, y: 0, width: width, height: 400)
        view.textContainer.lineFragmentPadding = 0
        change(style, view.layoutManager)
        view.attributedText = NSAttributedString(string: text, attributes: [.font: UIFont(name: "Helvetica", size: 12)!, .paragraphStyle: style])
        view.layoutIfNeeded()
        var ends: [Int] = []
        let layoutManager = view.layoutManager
        layoutManager.enumerateLineFragments(forGlyphRange: layoutManager.glyphRange(for: view.textContainer)) { _, _, _, glyphs, _ in
            ends.append(NSMaxRange(layoutManager.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)))
        }
        return ends
    }
    let plain = [18, 38, 52, 66, 79, 96, 112, 124, 137, 150, 165, 186, 200, 215, 230, 245, 266, 277, 295, 304]
    let hyphenated = [18, 40, 59, 79, 99, 118, 137, 156, 177, 196, 215, 235, 255, 277, 297, 304]
    check(lineEnds(120) { _, _ in } == plain, "a paragraph is not hyphenated by itself")
    check(lineEnds(120) { style, _ in style.hyphenationFactor = 1 } == hyphenated, "QUIRK: with a factor of one its lines are filled with parts of words: \(lineEnds(120) { style, _ in style.hyphenationFactor = 1 })")
    check(lineEnds(120) { style, _ in style.usesDefaultHyphenation = true } == hyphenated, "QUIRK: the default hyphenation is a factor of one")
    check(lineEnds(120) { _, manager in manager.usesDefaultHyphenation = true } == hyphenated, "for the layout manager's too")
    check(lineEnds(74) { style, _ in style.hyphenationFactor = 0.4 } == [6, 18, 30, 38, 52, 61, 73, 79, 82, 96, 106, 118, 126, 137, 150, 162, 173, 186, 196, 209, 222, 230, 240, 253, 266, 277, 285, 295, 304],
          "QUIRK: with a small one only the emptiest lines are, and words longer than the line")

    // The hyphen: ink after the last letter of a line that ends inside a word, which the same letters on a line of their
    // own do not have.
    func inkAfterLine(_ text: String, _ range: NSRange, factor: Float) -> Int {
        let view = UITextView(usingTextLayoutManager: false), style = NSMutableParagraphStyle()
        view.frame = CGRect(x: 0, y: 0, width: 120, height: 400)
        view.textContainer.lineFragmentPadding = 0
        style.hyphenationFactor = factor
        view.attributedText = NSAttributedString(string: text, attributes: [.font: UIFont(name: "Helvetica", size: 12)!, .paragraphStyle: style, .foregroundColor: UIColor.red])
        view.layoutIfNeeded()
        let layoutManager = view.layoutManager
        var line = NSRange()
        _ = layoutManager.lineFragmentRect(forGlyphAt: range.location, effectiveRange: &line)
        check(line.location == range.location && NSMaxRange(line) >= NSMaxRange(range), "the letters are a line: \(line)")
        check(layoutManager.numberOfGlyphs == (text as NSString).length, "a hyphen is no glyph of the text")
        let last = layoutManager.boundingRect(forGlyphRange: NSRange(location: NSMaxRange(range) - 1, length: 1), in: view.textContainer).offsetBy(dx: 0, dy: view.textContainerInset.top)
        var count = 0
        for x in stride(from: last.maxX + 1, to: last.maxX + 5, by: 1) {
            for y in stride(from: last.minY, to: last.maxY, by: 1) where (pixel(view, CGPoint(x: x, y: y)).first ?? 0) > 60 { count += 1 }
        }
        return count
    }
    // With a factor of one the second line goes from 18 to 40, inside "characterization".
    let letters = NSRange(location: 18, length: 22)
    let hyphen = inkAfterLine(text, letters, factor: 1)
    let none = inkAfterLine((text as NSString).substring(with: letters) + "\n", NSRange(location: 0, length: 22), factor: 0)
    check(hyphen > 0 && none == 0, "a hyphen is drawn after the last letter: \(hyphen), and \(none) without")
}
