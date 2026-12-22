import Foundation
import UIKit

// TextKit: text storage, containers, layout managers, the TextKit 2 classes,
// lists, blocks and tables. Expected values were recorded by running the same
// calls against the system's UIKit on Mac Catalyst (Darwin 27.0); values
// marked QUIRK are ones the documentation does not give.

private let underline = NSAttributedString.Key("NSUnderline")

func runTextKitTests() {
    runTextStorageTests()
    runTextContainerTests()
    runLayoutManagerTests()
    runTextKit2Tests()
    runTextBlockTests()
}

private final class StorageDelegate: NSObject, NSTextStorageDelegate {
    var log: [String] = []
    func textStorage(_ t: NSTextStorage, willProcessEditing m: NSTextStorage.EditActions, range r: NSRange, changeInLength d: Int) { log.append("will \(m.rawValue) \(r.location),\(r.length) \(d)") }
    func textStorage(_ t: NSTextStorage, didProcessEditing m: NSTextStorage.EditActions, range r: NSRange, changeInLength d: Int) { log.append("did \(m.rawValue) \(r.location),\(r.length) \(d)") }
}

private final class UnderliningDelegate: NSObject, NSTextStorageDelegate {
    func textStorage(_ t: NSTextStorage, willProcessEditing m: NSTextStorage.EditActions, range r: NSRange, changeInLength d: Int) {
        t.addAttribute(underline, value: 1, range: r)
    }
}

private func runTextStorageTests() {
    let delegate = StorageDelegate()
    let storage = NSTextStorage(string: "Hello world")
    storage.delegate = delegate
    let center = NotificationCenter.default
    let will = center.addObserver(forName: Notification.Name("NSTextStorageWillProcessEditingNotification"), object: storage, queue: nil) { _ in delegate.log.append("N will") }
    let did = center.addObserver(forName: Notification.Name("NSTextStorageDidProcessEditingNotification"), object: storage, queue: nil) { _ in delegate.log.append("N did") }
    defer { center.removeObserver(will); center.removeObserver(did) }

    check(storage.string == "Hello world" && storage.length == 11, "string and length")
    check((storage.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.fontName == "Helvetica" && (storage.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 12, "QUIRK: characters get Helvetica 12 as their font")
    check(storage.fixesAttributesLazily && storage.layoutManagers.isEmpty, "fixes lazily, no layout managers")

    storage.replaceCharacters(in: NSRange(location: 0, length: 5), with: "Bye")
    check(delegate.log == ["N will", "will 2 0,3 -2", "N did", "did 2 0,3 -2"], "QUIRK: replacing characters reports editedCharacters with the new range; the notification comes before the delegate: \(delegate.log)")
    check(storage.string == "Bye world" && storage.editedMask.rawValue == 0 && storage.editedRange.location == NSNotFound && storage.changeInLength == 0, "nothing is pending afterwards")
    delegate.log = []
    storage.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 0, length: 3))
    check(delegate.log == ["N will", "will 1 0,3 0", "N did", "did 1 0,3 0"], "attributes are an edit of mask 1: \(delegate.log)")
    delegate.log = []
    storage.beginEditing()
    storage.replaceCharacters(in: NSRange(location: 0, length: 1), with: "X")
    storage.addAttribute(.kern, value: 1, range: NSRange(location: 2, length: 2))
    check(delegate.log.isEmpty && storage.editedMask.rawValue == 3 && storage.editedRange == NSRange(location: 0, length: 4) && storage.changeInLength == 0, "editing is gathered between begin and end")
    storage.endEditing()
    check(delegate.log == ["N will", "will 3 0,4 0", "N did", "did 3 0,4 0"], "one report for the gathered edits: \(delegate.log)")
    delegate.log = []
    storage.append(NSAttributedString(string: "!!"))
    check(delegate.log.last == "did 3 9,2 2" || delegate.log.last == "did 2 9,2 2", "appending is an edit of the end: \(delegate.log)")
    delegate.log = []
    storage.setAttributedString(NSAttributedString(string: "new"))
    check(delegate.log.last == "did 3 0,3 -8", "QUIRK: setAttributedString reports both kinds over the new range: \(delegate.log)")
    delegate.log = []
    storage.edited(.editedAttributes, range: NSRange(location: 0, length: 2), changeInLength: 0)
    check(delegate.log == ["N will", "will 1 0,2 0", "N did", "did 1 0,2 0"], "edited() outside of editing is processed at once")
    delegate.log = []
    storage.mutableString.append("abc")
    check(storage.string == "newabc" && delegate.log.last == "did 2 3,3 3", "the mutable string edits the storage: \(delegate.log)")

    let underlined = UnderliningDelegate()
    storage.delegate = underlined
    storage.replaceCharacters(in: NSRange(location: 0, length: 1), with: "Z")
    check(Set(storage.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSFont", "NSUnderline"], "the delegate may change attributes while the edit is processed")

    check(NSTextStorage().string.isEmpty && NSTextStorage.supportsSecureCoding && storage.isKind(of: NSMutableAttributedString.self), "empty, secure, a mutable attributed string")
    let withKern = NSTextStorage(string: "a", attributes: [.kern: 2])
    check(Set(withKern.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSFont", "NSKern"], "given attributes keep, and get a font")
    check(type(of: storage.attributedSubstring(from: NSRange(location: 0, length: 2))) != NSTextStorage.self && storage.attributedSubstring(from: NSRange(location: 0, length: 2)).string == "Ze", "a substring is a plain attributed string")

    // Layout managers
    let manager = NSLayoutManager()
    storage.addLayoutManager(manager)
    storage.addLayoutManager(manager)
    check(storage.layoutManagers.count == 2 && manager.textStorage === storage, "QUIRK: adding twice lists the manager twice, and gives the manager its text")
    storage.removeLayoutManager(manager)
    check(storage.layoutManagers.count == 1 && manager.textStorage == nil, "QUIRK: removing takes one entry away and the manager's text")
}

private func runTextContainerTests() {
    let plain = NSTextContainer()
    check(plain.size == CGSize(width: 10_000_000, height: 10_000_000) && plain.lineFragmentPadding == 5, "QUIRK: a container has no limit and padding 5")
    check(!plain.widthTracksTextView && !plain.heightTracksTextView && plain.lineBreakMode == .byWordWrapping && plain.maximumNumberOfLines == 0 && plain.exclusionPaths.isEmpty, "container defaults")
    check(plain.isSimpleRectangularTextContainer && plain.layoutManager == nil, "simple, no manager")

    let box = NSTextContainer(size: CGSize(width: 50, height: 60))
    check(box.size == CGSize(width: 50, height: 60), "sized")
    var remaining = CGRect.zero
    var rect = box.lineFragmentRect(forProposedRect: CGRect(x: 0, y: 0, width: 100, height: 10), at: 0, writingDirection: .leftToRight, remaining: &remaining)
    check(rect == CGRect(x: 0, y: 0, width: 50, height: 10) && remaining == .zero, "a rectangle is cut to the container")
    rect = box.lineFragmentRect(forProposedRect: CGRect(x: 0, y: 55, width: 100, height: 10), at: 0, writingDirection: .leftToRight, remaining: &remaining)
    check(rect == .zero && remaining == .zero, "one below the container is empty")
    box.exclusionPaths = [UIBezierPath(rect: CGRect(x: 20, y: 0, width: 10, height: 100))]
    check(!box.isSimpleRectangularTextContainer, "an exclusion path makes it not simple")
    rect = box.lineFragmentRect(forProposedRect: CGRect(x: 0, y: 0, width: 50, height: 10), at: 0, writingDirection: .leftToRight, remaining: &remaining)
    check(rect == CGRect(x: 0, y: 0, width: 20, height: 10) && remaining == CGRect(x: 30, y: 0, width: 20, height: 10), "an exclusion splits the line")
    box.lineFragmentPadding = 2
    box.maximumNumberOfLines = 3
    box.widthTracksTextView = true
    check(box.lineFragmentPadding == 2 && box.maximumNumberOfLines == 3 && box.widthTracksTextView, "settings")

    let archive = try? NSKeyedArchiver.archivedData(withRootObject: box, requiringSecureCoding: true)
    var decoded: NSTextContainer?
    if let archive, let reader = try? NSKeyedUnarchiver(forReadingFrom: archive) {
        reader.requiresSecureCoding = true
        reader.setClass(NSTextContainer.self, forClassName: "NSTextContainer")
        decoded = reader.decodeObject(of: NSTextContainer.self, forKey: NSKeyedArchiveRootObjectKey)
    }
    check(decoded?.size == box.size && decoded?.lineFragmentPadding == 2 && decoded?.maximumNumberOfLines == 0 && decoded?.widthTracksTextView == true, "QUIRK: coding keeps the size, padding and tracking, not the line limit")
}

private var heldStorages: [NSTextStorage] = []

private func runLayoutManagerTests() {
    func layout(_ string: String, font: UIFont, width: CGFloat) -> (NSLayoutManager, NSTextContainer, NSTextStorage) {
        let storage = NSTextStorage(string: string, attributes: [.font: font])
        let manager = NSLayoutManager()
        let container = NSTextContainer(size: CGSize(width: width, height: 10_000))
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        heldStorages.append(storage)
        manager.ensureLayout(for: container)
        return (manager, container, storage)
    }
    let system = UIFont.systemFont(ofSize: 13), helvetica = UIFont(name: "Helvetica", size: 12)!, courier = UIFont(name: "Courier", size: 11)!

    let fresh = NSLayoutManager()
    check(fresh.usesFontLeading && !fresh.allowsNonContiguousLayout && !fresh.showsInvisibleCharacters && !fresh.showsControlCharacters && !fresh.usesDefaultHyphenation && fresh.textContainers.isEmpty && fresh.textStorage == nil, "layout manager defaults")

    // One line
    var (manager, container, _) = layout("Hello", font: system, width: 200)
    check(manager.numberOfGlyphs == 5 && manager.glyphRange(for: container) == NSRange(location: 0, length: 5), "one glyph for each character")
    var range = NSRange()
    var frame = manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: &range)
    let used = manager.lineFragmentUsedRect(forGlyphAt: 0, effectiveRange: nil)
    check(range == NSRange(location: 0, length: 5) && frame == CGRect(x: 0, y: 0, width: 200, height: 16), "QUIRK: a line's rectangle is as wide as the container: \(frame)")
    check(used.height == 16 && used.minX == 0, "QUIRK: the used rectangle takes the text and both paddings: \(used)")
    check(manager.location(forGlyphAt: 0) == CGPoint(x: 5, y: 13), "QUIRK: the glyph starts at the padding, on the baseline")
    check(manager.extraLineFragmentRect == CGRect(x: 0, y: 16, width: 0, height: 0) && manager.extraLineFragmentTextContainer == nil, "QUIRK: no extra line after text without a line break")
    check(abs(manager.usedRect(for: container).width - used.width) < 0.001 && manager.usedRect(for: container).height == 16, "container used rect")
    let bounds = manager.boundingRect(forGlyphRange: NSRange(location: 0, length: 5), in: container)
    check(bounds.minX == 5 && abs(used.width - bounds.width - 10) < 0.001 && bounds.height == 16, "QUIRK: the glyphs' bounding rectangle: \(bounds)")
    check(manager.textContainer(forGlyphAt: 2, effectiveRange: nil) === container && manager.firstUnlaidCharacterIndex() == 5, "container of a glyph, all laid out")

    // Wrapping
    (manager, container, _) = layout("Hello world foo", font: helvetica, width: 60)
    frame = manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: &range)
    check(range == NSRange(location: 0, length: 6) && frame == CGRect(x: 0, y: 0, width: 60, height: 14), "QUIRK: the first line breaks after the space: \(range) \(frame)")
    frame = manager.lineFragmentRect(forGlyphAt: 8, effectiveRange: &range)
    check(range == NSRange(location: 6, length: 9) && frame == CGRect(x: 0, y: 14, width: 60, height: 14), "second line")
    check(abs(manager.usedRect(for: container).width - 58.69140625) < 0.01 && manager.usedRect(for: container).height == 28, "used rect of two lines")
    let two = manager.boundingRect(forGlyphRange: NSRange(location: 0, length: 15), in: container)
    check(two == CGRect(x: 5, y: 0, width: 50, height: 28), "QUIRK: lines before the last reach the padding of the right edge: \(two)")
    check(manager.glyphRange(forBoundingRect: CGRect(x: 0, y: 15, width: 10, height: 5), in: container) == NSRange(location: 6, length: 9), "glyphs in a rectangle")

    // Line breaks and the extra line
    (manager, container, _) = layout("a\nb\n", font: helvetica, width: 100)
    check(manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: &range) == CGRect(x: 0, y: 0, width: 100, height: 14) && range == NSRange(location: 0, length: 2), "a line holds its line break")
    check(manager.lineFragmentRect(forGlyphAt: 2, effectiveRange: &range) == CGRect(x: 0, y: 14, width: 100, height: 14) && range == NSRange(location: 2, length: 2), "second line")
    check(manager.extraLineFragmentRect == CGRect(x: 0, y: 28, width: 100, height: 14) && manager.extraLineFragmentUsedRect == CGRect(x: 0, y: 28, width: 10, height: 14) && manager.extraLineFragmentTextContainer === container, "QUIRK: text that ends in a line break has an extra line")
    check(abs(manager.usedRect(for: container).width - 16.673828125) < 0.01 && manager.usedRect(for: container).height == 42, "the extra line counts in the used rect")
    check(manager.boundingRect(forGlyphRange: NSRange(location: 0, length: 4), in: container) == CGRect(x: 0, y: 0, width: 95, height: 42), "QUIRK: a range to the end takes in the extra line")

    // Empty
    (manager, container, _) = layout("", font: helvetica, width: 100)
    check(manager.numberOfGlyphs == 0 && manager.extraLineFragmentRect == CGRect(x: 0, y: 0, width: 100, height: 14) && manager.extraLineFragmentUsedRect == CGRect(x: 0, y: 0, width: 10, height: 14), "QUIRK: empty text has one extra line")
    check(manager.usedRect(for: container) == CGRect(x: 0, y: 0, width: 10, height: 14), "its used rect")

    // Other fonts
    (manager, container, _) = layout("Hello", font: courier, width: 100)
    check(manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil).height == 13 && manager.location(forGlyphAt: 0).y == 10 && abs(manager.usedRect(for: container).width - 43.00537109375) < 0.01, "Courier line")
    (manager, container, _) = layout("Hello", font: UIFont.systemFont(ofSize: 24), width: 100)
    check(manager.lineFragmentRect(forGlyphAt: 0, effectiveRange: nil).height == 28 && manager.location(forGlyphAt: 0).y == 23, "24 point line")

    // Points
    (manager, container, _) = layout("Hello world foo", font: helvetica, width: 60)
    check(manager.glyphIndex(for: CGPoint(x: 6, y: 5), in: container) == 0 && manager.glyphIndex(for: CGPoint(x: 6, y: 20), in: container) == 6, "the glyph at a point")
    check(manager.characterIndex(for: CGPoint(x: 6, y: 20), in: container, fractionOfDistanceBetweenInsertionPoints: nil) == 6 && manager.characterIndex(for: CGPoint(x: 1000, y: 20), in: container, fractionOfDistanceBetweenInsertionPoints: nil) == 14, "QUIRK: past the end of a line is its last character")
    check(manager.glyphIndex(for: CGPoint(x: 6, y: 5000), in: container) <= 14, "below the text is the last line")

    // Containers fill in order
    let storage = NSTextStorage(string: "aaa\nbbb\nccc", attributes: [.font: helvetica])
    let flow = NSLayoutManager()
    let first = NSTextContainer(size: CGSize(width: 100, height: 30)), second = NSTextContainer(size: CGSize(width: 100, height: 100))
    flow.addTextContainer(first); flow.addTextContainer(second)
    storage.addLayoutManager(flow)
    check(flow.glyphRange(for: first) == NSRange(location: 0, length: 8) && flow.glyphRange(for: second) == NSRange(location: 8, length: 3), "text flows into the next container: \(flow.glyphRange(for: first)) \(flow.glyphRange(for: second))")
    check(flow.textContainer(forGlyphAt: 9, effectiveRange: nil) === second && flow.lineFragmentRect(forGlyphAt: 9, effectiveRange: nil).minY == 0, "the next container starts at the top")
    flow.removeTextContainer(at: 0)
    check(flow.textContainers.count == 1 && first.layoutManager == nil && flow.glyphRange(for: second) == NSRange(location: 0, length: 11), "removing a container")
    storage.replaceCharacters(in: NSRange(location: 0, length: 3), with: "x")
    check(flow.numberOfGlyphs == 9 && flow.glyphRange(for: second) == NSRange(location: 0, length: 9), "editing drops the layout")
}

/// A content storage and TextKit 2 layout manager showing the text in a container of the width.
private func textKit2(_ string: String, width: CGFloat = 200) -> (NSTextContentStorage, NSTextLayoutManager, NSTextContainer) {
    let storage = NSTextContentStorage()
    let manager = NSTextLayoutManager()
    storage.addTextLayoutManager(manager)
    let container = NSTextContainer(size: CGSize(width: width, height: 1000))
    manager.textContainer = container
    let font = UIFont(name: "Helvetica", size: 12)!
    storage.textStorage?.setAttributedString(NSAttributedString(string: string, attributes: [.font: font]))
    return (storage, manager, container)
}

/// The offset of a location in the content storage's document.
private func at(_ storage: NSTextContentStorage, _ location: (any NSTextLocation)?) -> Int? {
    location.map { storage.offset(from: storage.documentRange.location, to: $0) }
}

/// The range of offsets of a text range.
private func span(_ storage: NSTextContentStorage, _ range: NSTextRange?) -> NSRange? {
    guard let range, let start = at(storage, range.location), let end = at(storage, range.endLocation) else { return nil }
    return NSRange(location: start, length: end - start)
}

/// A text range over offsets of the content storage.
private func range(_ storage: NSTextContentStorage, _ location: Int, _ length: Int) -> NSTextRange {
    let start = storage.location(storage.documentRange.location, offsetBy: location)!
    let end = storage.location(start, offsetBy: length)!
    return NSTextRange(location: start, end: end)!
}

private func close(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.05 }

private func runTextKit2Tests() {
    // Ranges
    let (storage, manager, container) = textKit2("Hello world\nSecond paragraph that wraps across the line here\nEnd")
    let five = range(storage, 0, 5), touching = range(storage, 5, 3), inside = range(storage, 1, 2)
    check(!five.intersects(touching) && five.intersection(touching) == nil, "QUIRK: ranges that only touch do not intersect")
    check(span(storage, five.union(touching)) == NSRange(location: 0, length: 8), "the union runs from the first start to the last end")
    check(span(storage, five.intersection(inside)) == NSRange(location: 1, length: 2) && five.contains(inside), "an inner range is contained and is the intersection")
    check(!five.contains(range(storage, 5, 0)) && five.contains(range(storage, 0, 0)), "QUIRK: an empty range at the end is not contained, one at the start is")
    check(five.contains(inside.location) && !five.contains(touching.location), "a range holds the locations before its end")
    let same = range(storage, 0, 5)
    check(five.isEqual(to: same) && five == same && five.hash == same.hash, "ranges over the same locations are equal")
    check(NSTextRange(location: five.location).isEmpty, "a range made from a location is empty")

    // Content storage
    check(storage.primaryTextLayoutManager == nil, "QUIRK: adding a layout manager does not make it the primary one")
    check(storage.automaticallySynchronizesTextLayoutManagers && !storage.automaticallySynchronizesToBackingStore, "layout managers are synchronized, the backing store is not")
    var inTransaction = false
    storage.performEditingTransaction { inTransaction = storage.hasEditingTransaction }
    check(inTransaction && !storage.hasEditingTransaction, "an editing transaction runs only inside the block")
    check(storage.attributedString?.string == storage.textStorage?.string, "the content storage's string is the text storage's")
    check(storage.adjustedRange(from: five, forEditingTextSelection: true) == nil, "a range of whole characters needs no adjusting")
    let elements = storage.textElements(for: storage.documentRange)
    check(elements.count == 3 && elements.allSatisfy { $0 is NSTextParagraph }, "the elements are the paragraphs")
    let first = elements.first as? NSTextParagraph
    check(span(storage, first?.elementRange) == NSRange(location: 0, length: 12) && first?.attributedString.string == "Hello world\n", "a paragraph holds its line break")
    check(span(storage, first?.paragraphContentRange) == NSRange(location: 0, length: 11) && span(storage, first?.paragraphSeparatorRange) == NSRange(location: 11, length: 1),
          "a paragraph's content and separator are told apart")
    check(span(storage, (elements.last as? NSTextParagraph)?.paragraphSeparatorRange)?.length == 0, "the last paragraph has no separator")
    check(storage.textElements(for: range(storage, 3, 0)).isEmpty, "QUIRK: an empty range has no elements")
    check(first?.textContentManager === storage && first?.isRepresentedElement == true && first?.childElements.isEmpty == true, "a paragraph belongs to the content storage")
    let loose = NSTextParagraph(attributedString: nil)
    check(loose.attributedString.length == 0 && loose.elementRange == nil && loose.paragraphContentRange == nil, "a paragraph made from nothing is empty and placed nowhere")
    check(storage.attributedString(for: first!)?.string == "Hello world\n" && (storage.textElement(for: NSAttributedString(string: "x")) as? NSTextParagraph)?.attributedString.string == "x",
          "the content storage turns paragraphs into text and back")

    // Layout
    check(manager.usesFontLeading && !manager.limitsLayoutForSuspiciousContents && !manager.usesHyphenation,
          "a layout manager's settings start as documented")
    check(manager.textSelections.isEmpty && manager.layoutQueue == nil && manager.delegate == nil, "no selections, queue or delegate to begin with")
    check(manager.usageBoundsForTextContainer == .zero, "QUIRK: nothing is used before layout")
    manager.ensureLayout(for: manager.documentRange)
    let usage = manager.usageBoundsForTextContainer
    check(usage.minX == 5 && usage.minY == 0 && usage.height > 28, "the text is laid out inside the padding")
    var fragments: [NSTextLayoutFragment] = []
    _ = manager.enumerateTextLayoutFragments(from: nil, options: [.ensuresLayout]) { fragments.append($0); return true }
    check(fragments.count == 3, "one layout fragment for each paragraph")
    let line = fragments.first?.textLineFragments.first
    check(fragments.first?.state == .layoutAvailable && fragments.first?.textLayoutManager === manager, "a laid out fragment belongs to the layout manager")
    check(fragments.first.map { $0.layoutFragmentFrame.minX == 5 && $0.layoutFragmentFrame.minY == 0 && close($0.layoutFragmentFrame.width, 59.36) && $0.layoutFragmentFrame.height == 14 } == true,
          "a fragment's frame holds its lines")
    check(line.map { $0.typographicBounds.origin == .zero && $0.typographicBounds.height == 14 && $0.glyphOrigin == CGPoint(x: 0, y: 11) } == true, "a line sits at the top of its fragment, its baseline 11 down")
    check(line?.characterRange == NSRange(location: 0, length: 12), "a line's range is in its paragraph's text")
    check(line.map { close($0.locationForCharacter(at: 1).x, 8.67) && $0.locationForCharacter(at: 1).y == 11 } == true, "a character's location is its leading edge on the baseline")
    check(line?.characterIndex(for: CGPoint(x: 20, y: 5)) == 2 || line?.characterIndex(for: CGPoint(x: 20, y: 5)) == 3, "the character under a point is found")
    let wrapped = fragments[1].textLineFragments
    check(wrapped.count >= 2 && wrapped[1].typographicBounds.minY == 14, "a long paragraph wraps onto lines 14 points apart")
    check(fragments[1].textLineFragment(forVerticalOffset: 20, requiresExactMatch: true) === wrapped[1], "the line at a height in a fragment is found")
    check(fragments[1].textLineFragment(forVerticalOffset: 500, requiresExactMatch: true) == nil, "no line far below the fragment")
    check(manager.textLayoutFragment(for: CGPoint(x: 0, y: 3000)) == nil && manager.textLayoutFragment(for: CGPoint(x: 0, y: 3)) === fragments[0],
          "the fragment at a point is found by its height")
    check(manager.textLayoutFragment(for: range(storage, 13, 0).location) === fragments[1], "the fragment holding a location is found")
    var visited = 0
    let stopped = manager.enumerateTextLayoutFragments(from: nil, options: []) { _ in visited += 1; return false }
    check(visited == 1 && at(storage, stopped) == 12, "QUIRK: stopping returns the end of the fragment it stopped at")
    var reversed: [Int] = []
    _ = manager.enumerateTextLayoutFragments(from: manager.documentRange.endLocation, options: [.reverse]) { reversed.append(at(storage, $0.rangeInElement.location) ?? -1); return true }
    check(reversed.first == span(storage, fragments.last?.rangeInElement)?.location && reversed.last == 0, "fragments are enumerated in reverse")

    let (endStorage, endManager, _) = textKit2("One\n")
    var endLines: [NSTextLineFragment] = []
    _ = endManager.enumerateTextLayoutFragments(from: nil, options: [.ensuresLayout]) { endLines += $0.textLineFragments; return true }
    check(endLines.count == 2 && endLines.last?.characterRange == NSRange(location: 4, length: 0) && endLines.last?.typographicBounds.minY == 14,
          "QUIRK: a document ending in a line break gets an empty last line")
    _ = endStorage

    // Standalone fragments
    let paragraph = NSTextParagraph(attributedString: NSAttributedString(string: "abc"))
    let standalone = NSTextLayoutFragment(textElement: paragraph, range: nil)
    check(standalone.state == .none && standalone.layoutFragmentFrame == .zero && standalone.textLineFragments.isEmpty && standalone.textLayoutManager == nil,
          "a fragment made alone is not laid out")
    check(standalone.textElement === paragraph && standalone.leadingPadding == 0 && standalone.topMargin == 0 && standalone.textAttachmentViewProviders.isEmpty,
          "a fragment keeps its element and has no padding or attachments")
    let lone = NSTextLineFragment(attributedString: NSAttributedString(string: "abc"), range: NSRange(location: 0, length: 3))
    check(lone.typographicBounds == .zero && lone.glyphOrigin == .zero && lone.characterRange == NSRange(location: 0, length: 3), "QUIRK: a line made alone has no place")

    // Rendering attributes
    let red: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.red]
    manager.setRenderingAttributes(red, for: range(storage, 2, 4))
    var runs: [(NSRange, Int)] = []
    manager.enumerateRenderingAttributes(from: manager.documentRange.location, reverse: false) { _, attributes, textRange in
        runs.append((span(storage, textRange) ?? NSRange(), attributes.count)); return true
    }
    check(runs.count == 1 && runs.first?.0 == NSRange(location: 2, length: 4), "rendering attributes cover their range")
    manager.removeRenderingAttribute(.foregroundColor, for: range(storage, 3, 1))
    runs = []
    manager.enumerateRenderingAttributes(from: manager.documentRange.location, reverse: false) { _, _, textRange in runs.append((span(storage, textRange) ?? NSRange(), 0)); return true }
    check(runs.map(\.0) == [NSRange(location: 2, length: 1), NSRange(location: 4, length: 2)], "removing an attribute splits the run")
    manager.invalidateRenderingAttributes(for: manager.documentRange)
    runs = []
    manager.enumerateRenderingAttributes(from: manager.documentRange.location, reverse: false) { _, _, textRange in runs.append((span(storage, textRange) ?? NSRange(), 0)); return true }
    check(runs.isEmpty, "invalidating removes the rendering attributes")
    let link = NSTextLayoutManager.linkRenderingAttributes
    check(link.count == 2 && link[.foregroundColor] is UIColor && link[underline] as? Int == NSUnderlineStyle.single.rawValue, "links are colored and underlined")
    check(manager.renderingAttributes(forLink: "x", at: manager.documentRange.location).count == 2, "without a delegate a link gets the standard attributes")

    // Segments
    var segments: [(NSRange?, CGRect, CGFloat)] = []
    manager.enumerateTextSegments(in: range(storage, 0, 12), type: .standard, options: []) { textRange, rect, baseline, _ in
        segments.append((span(storage, textRange), rect, baseline)); return true
    }
    check(segments.count == 1 && segments[0].1.minX == 5 && close(segments[0].1.width, 59.36) && segments[0].1.height == 14 && segments[0].2 == 11,
          "a standard segment covers the text")
    segments = []
    manager.enumerateTextSegments(in: range(storage, 0, 12), type: .selection, options: []) { textRange, rect, baseline, _ in
        segments.append((span(storage, textRange), rect, baseline)); return true
    }
    check(segments.count == 1 && segments[0].1.maxX == 195, "QUIRK: a selection running past its line reaches the container's edge less the padding")
    segments = []
    manager.enumerateTextSegments(in: range(storage, 15, 0), type: .standard, options: []) { textRange, rect, baseline, _ in
        segments.append((span(storage, textRange), rect, baseline)); return true
    }
    check(segments.count == 1 && segments[0].1.width == 0 && segments[0].1.minY == 14 && segments[0].1.minX > 20, "an empty range gives a caret")
    _ = container

    // Viewport
    let viewport = manager.textViewportLayoutController
    check(viewport.viewportBounds == .zero && viewport.viewportRange == nil, "QUIRK: no viewport without a delegate")
    viewport.layoutViewport()
    check(viewport.viewportRange == nil, "QUIRK: still none after a layout")
    check(viewport.relocateViewport(to: range(storage, 13, 0).location) == 14, "relocating returns the top of the location's fragment")

    // Selections
    let selection = NSTextSelection(range: range(storage, 5, 0), affinity: .downstream, granularity: .character)
    check(!selection.isTransient && selection.anchorPositionOffset == 0 && !selection.isLogical && selection.secondarySelectionLocation == nil && selection.typingAttributes.isEmpty,
          "a selection's settings start empty")
    check(selection.textSelection([range(storage, 1, 2)]).granularity == .character && selection.textSelection([range(storage, 1, 2)]).textRanges.count == 1, "a selection of other ranges keeps the granularity")

    // Navigation
    let navigation = manager.textSelectionNavigation
    check(navigation.allowsNonContiguousRanges && !navigation.rotatesCoordinateSystemForLayoutOrientation, "navigation allows several ranges and does not rotate")
    func moved(_ direction: NSTextSelectionNavigation.Direction, _ destination: NSTextSelectionNavigation.Destination, extending: Bool = false) -> NSRange? {
        span(storage, navigation.destinationSelection(for: selection, direction: direction, destination: destination, extending: extending, confined: false)?.textRanges.first)
    }
    let length = storage.textStorage?.length ?? 0
    check(moved(.forward, .character) == NSRange(location: 6, length: 0) && moved(.backward, .character) == NSRange(location: 4, length: 0), "a character move goes one character")
    check(moved(.forward, .word) == NSRange(location: 11, length: 0) && moved(.backward, .word) == NSRange(location: 0, length: 0), "a word move goes to the word's edge")
    let lineEnd = navigation.destinationSelection(for: selection, direction: .forward, destination: .line, extending: false, confined: false)
    check(span(storage, lineEnd?.textRanges.first) == NSRange(location: 11, length: 0) && lineEnd?.affinity == .upstream, "QUIRK: the end of a line is before its break, upstream")
    check(moved(.forward, .paragraph) == NSRange(location: 11, length: 0) && moved(.forward, .document) == NSRange(location: length, length: 0) && moved(.backward, .document) == NSRange(location: 0, length: 0),
          "paragraph and document moves")
    check(moved(.forward, .sentence) == NSRange(location: 12, length: 0), "a sentence move goes past the sentence")
    check(moved(.up, .character) == NSRange(location: 0, length: 0), "QUIRK: up from the first line goes to the start")
    check(moved(.down, .character)?.location ?? 0 > 12, "down goes to the next line")
    check(moved(.forward, .word, extending: true) == NSRange(location: 5, length: 6), "an extending move grows the selection")
    func grown(_ granularity: NSTextSelection.Granularity) -> NSRange? { span(storage, navigation.textSelection(for: granularity, enclosing: selection).textRanges.first) }
    check(grown(.character) == NSRange(location: 5, length: 1) && grown(.word) == NSRange(location: 5, length: 1), "QUIRK: a space is its own unit")
    check(grown(.paragraph) == NSRange(location: 0, length: 12) && grown(.line) == NSRange(location: 0, length: 12) && grown(.sentence) == NSRange(location: 0, length: 12), "larger units enclose the line")
    check(span(storage, navigation.textSelection(for: .word, enclosing: CGPoint(x: 30, y: 5), inContainerAt: manager.documentRange.location)?.textRanges.first) == NSRange(location: 0, length: 5),
          "the word under a point")
    check(at(storage, navigation.resolvedInsertionLocation(for: selection, writingDirection: .leftToRight)) == 5, "typing inserts at the selection")
    check(navigation.deletionRanges(for: selection, direction: .backward, destination: .character, allowsDecomposition: false).map { span(storage, $0) } == [NSRange(location: 4, length: 1)],
          "deleting back removes the character before")
    check(navigation.deletionRanges(for: selection, direction: .forward, destination: .word, allowsDecomposition: false).map { span(storage, $0) } == [NSRange(location: 5, length: 6)],
          "QUIRK: deleting a word forward reaches the next word's end")
    let clicked = navigation.textSelections(interactingAt: CGPoint(x: 30, y: 5), inContainerAt: manager.documentRange.location, anchors: [], modifiers: [], selecting: false, bounds: .zero)
    check(clicked.count == 1 && span(storage, clicked.first?.textRanges.first) == NSRange(location: 5, length: 0), "a click makes an insertion point at the nearest edge")
    let dragged = navigation.textSelections(interactingAt: CGPoint(x: 30, y: 20), inContainerAt: manager.documentRange.location, anchors: [selection], modifiers: [.extend], selecting: true, bounds: .zero)
    check(span(storage, dragged.first?.textRanges.first)?.location == 5 && (span(storage, dragged.first?.textRanges.first)?.length ?? 0) > 6, "extending grows from the anchor to the point")

    // List elements
    let list = NSTextList(markerFormat: .decimal, options: 0)
    let child = NSTextListElement(parent: nil, textList: list, contents: NSAttributedString(string: "child"), markerAttributes: nil, children: nil)
    let top = NSTextListElement(parent: nil, textList: list, contents: NSAttributedString(string: "item"), markerAttributes: [.foregroundColor: UIColor.red], children: [child])
    check(top.attributedString.string == "\t0\titem\n" && child.attributedString.string == "\t1\tchild\n", "QUIRK: a marker numbers an item by its place under its parent, 0 at the top")
    check(child.parent === top && top.childElements.count == 1 && top.textList === list && top.contents?.string == "item", "an item holds its children and list")
    check(top.attributedString.attribute(.foregroundColor, at: 1, effectiveRange: nil) as? UIColor == UIColor.red && top.attributedString.attribute(.foregroundColor, at: 4, effectiveRange: nil) == nil,
          "the marker attributes are on the marker only")
    check(NSTextListElement(contents: NSAttributedString(string: "x\n"), markerAttributes: nil, textList: list, children: nil).attributedString.string == "\t0\tx\n\n", "QUIRK: the line break is added even after one")
    let holder = NSTextListElement(children: [child], textList: list, nestingLevel: 0)
    check(holder?.contents == nil && holder?.attributedString.length == 0 && holder?.childElements.count == 1, "an item made from children has no contents")
    let nested = NSTextListElement(children: [top], textList: list, nestingLevel: 2)
    check(nested?.childElements.count == 1 && top.parent !== nested && top.parent?.parent?.parent === nested, "each nesting level adds an item between")
}

private func runTextBlockTests() {
    let list = NSTextList(markerFormat: .decimal, options: 0)
    // Lists
    check(list.markerFormat.rawValue == "{decimal}" && list.listOptions.rawValue == 0 && list.startingItemNumber == 1 && list.isOrdered && list.marker(forItemNumber: 3) == "3", "QUIRK: a decimal list")
    let markers: [(String, [String], Bool)] = [
        ("{box}", ["\u{25AB}"], false), ("{check}", ["\u{2713}"], false), ("{circle}", ["\u{25E6}"], false), ("{diamond}", ["\u{25C6}"], false),
        ("{disc}", ["\u{2022}"], false), ("{hyphen}", ["\u{2043}"], false), ("{square}", ["\u{25AA}"], false),
        ("{lower-hexadecimal}", ["1", "4", "1b", "1e"], true), ("{upper-hexadecimal}", ["1", "4", "1B", "1E"], true), ("{octal}", ["1", "4", "33", "36"], true),
        ("{lower-alpha}", ["a", "d", "a", "d"], true), ("{upper-latin}", ["A", "D", "A", "D"], true),
        ("{lower-roman}", ["i", "iv", "xxvii", "xxx"], true), ("{upper-roman}", ["I", "IV", "XXVII", "XXX"], true), ("{decimal}", ["1", "4", "27", "30"], true),
    ]
    for (format, expected, ordered) in markers {
        let made = NSTextList(markerFormat: NSTextList.MarkerFormat(rawValue: format), options: 0)
        let numbers = [1, 4, 27, 30].prefix(expected.count == 1 ? 1 : 4)
        check(made.isOrdered == ordered && numbers.map { made.marker(forItemNumber: $0) } == expected, "QUIRK: the markers of \(format)")
    }
    check(NSTextList(markerFormat: NSTextList.MarkerFormat(rawValue: "({decimal})"), options: 0).marker(forItemNumber: 2) == "(2)", "text around the token stays")
    check(NSTextList(markerFormat: NSTextList.MarkerFormat(rawValue: "x"), options: 0).marker(forItemNumber: 2) == "x", "QUIRK: a format without a token is its own marker")
    check(NSTextList(markerFormat: .decimal, options: 1).listOptions.rawValue == 1, "options are kept")
    // Blocks
    let block = NSTextBlock()
    check(block.contentWidth == 0 && block.contentWidthValueType == .absolute && block.value(for: .width) == 0 && block.verticalAlignment == .top, "QUIRK: an empty block")
    block.setValue(10, type: .percentage, for: .minimumWidth)
    check(block.value(for: .minimumWidth) == 10 && block.valueType(for: .minimumWidth) == .percentage, "a dimension")
    block.setContentWidth(50, type: .absolute)
    check(block.contentWidth == 50 && block.value(for: .width) == 50, "QUIRK: the content width is the width")
    block.setWidth(3, type: .absolute, for: .border)
    if #available(iOS 27.0, *) {
        check(block.width(for: .border, rectEdge: .minXEdge) == 3 && block.width(for: .border, rectEdge: .maxYEdge) == 3, "a width is set on every edge")
        block.setWidth(7, type: .percentage, for: .margin, rectEdge: .maxXEdge)
        check(block.width(for: .margin, rectEdge: .maxXEdge) == 7 && block.widthValueType(for: .margin, rectEdge: .maxXEdge) == .percentage, "a width on one edge")
        check(block.width(for: .margin, rectEdge: .minXEdge) == 0 && block.width(for: .border, rectEdge: .minYEdge) == 3, "other edges keep their widths")
        block.setBorderColor(.red, rectEdge: .minYEdge)
        check(block.borderColor(for: .minYEdge) == .red && block.borderColor(for: .maxYEdge) == nil, "a border color on one edge")
    }
    // Tables
    let table = NSTextTable()
    check(table.numberOfColumns == 0 && table.layoutAlgorithm == .automatic && !table.collapsesBorders && !table.hidesEmptyCells, "QUIRK: an empty table")
    let cell = NSTextTableBlock(table: table, startingRow: 1, rowSpan: 2, startingColumn: 3, columnSpan: 4)
    check(cell.table === table && cell.startingRow == 1 && cell.rowSpan == 2 && cell.startingColumn == 3 && cell.columnSpan == 4 && table.numberOfColumns == 0, "QUIRK: a cell does not change the table")
    table.numberOfColumns = 2
    check(table.numberOfColumns == 2, "the table keeps its columns")
}
