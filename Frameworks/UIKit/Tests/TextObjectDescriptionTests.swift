import Foundation
import UIKit

// What the objects of text print for themselves, and a scene's geometry. Every line was recorded from the system's UIKit on
// Mac Catalyst 27.0, with P for an address.

@MainActor private func expect(_ object: NSObject?, _ text: String, _ what: String) {
    let found = object?.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression) ?? "nil"
    check(found == text, "QUIRK: \(what) is described as \(text) (here: \(found))")
}

@MainActor func runTextObjectDescriptionTests() {
    testFontDescriptions()
    testParagraphDescriptions()
    testLayoutDescriptions()
    testSceneAndEffectDescriptions()
}

@MainActor private func testFontDescriptions() {
    for (name, size, text) in [("Helvetica", 12, "Helvetica 12.00 pt. P [] (P) fobj=P, spc=3.33"), ("Menlo-Regular", 1000.5, "Menlo-Regular 1000.50 pt. P [] (P) fobj=P, spc=602.35"),
                               ("Helvetica-Oblique", 12.5, "Helvetica-Oblique 12.50 pt. P [] (P) fobj=P, spc=3.47"),
                               ("TimesNewRomanPS-BoldItalicMT", 10, "TimesNewRomanPS-BoldItalicMT 10.00 pt. P [] (P) fobj=P, spc=2.50")] as [(String, CGFloat, String)] {
        expect(UIFont(name: name, size: size), "\"\(text)\"", "\(name) at \(size)")
    }
    expect(UIFont.systemFont(ofSize: 34), "\".SFNS-Regular 34.00 pt. P [] (P) fobj=P, spc=7.35\"", "the system font")
    check(UIFont.boldSystemFont(ofSize: 12).description.hasPrefix("\".SFNS-Bold 12.00 pt. P [] (0x"), "the bold one: \(UIFont.boldSystemFont(ofSize: 12))")

    func key(_ name: String) -> UIFontDescriptor.AttributeName { UIFontDescriptor.AttributeName(rawValue: name) }
    expect(UIFontDescriptor(name: "Times New Roman", size: 12), "NSCTFontDescriptor <P> = {\n    NSFontNameAttribute = \"Times New Roman\";\n    NSFontSizeAttribute = 12;\n}", "a font descriptor")
    expect(UIFontDescriptor(fontAttributes: [key("NSFontFamilyAttribute"): "Helvetica", key("NSFontFaceAttribute"): "Bold"]),
           "NSCTFontDescriptor <P> = {\n    NSFontFaceAttribute = Bold;\n    NSFontFamilyAttribute = Helvetica;\n}", "one of a family")
    expect(UIFontDescriptor(fontAttributes: [:]), "NSCTFontDescriptor <P> = {\n}", "one that says nothing")
    expect(UIFontDescriptor(name: "Menlo", size: 0).withSize(3.5), "NSCTFontDescriptor <P> = {\n    NSFontNameAttribute = Menlo;\n    NSFontSizeAttribute = \"3.5\";\n}", "one of a size")
}

@MainActor private func testParagraphDescriptions() {
    let style = NSMutableParagraphStyle()
    style.tabStops = [NSTextTab(textAlignment: .right, location: 20.5, options: [:]), NSTextTab(textAlignment: .center, location: 30, options: [:])]
    style.alignment = .center
    style.lineSpacing = 1.5
    style.lineBreakMode = .byTruncatingMiddle
    style.baseWritingDirection = .rightToLeft
    let text = "Alignment Center, LineSpacing 1.5, ParagraphSpacing 0, ParagraphSpacingBefore 0, HeadIndent 0, TailIndent 0, FirstLineHeadIndent 0, LineHeight 0/0, "
        + "LineHeightMultiple 0 LineBreakMode TruncatingMiddle, Tabs (\n    \"20.5R\",\n    30C\n), DefaultTabInterval 0, Blocks (\n), Lists (\n), BaseWritingDirection RightToLeft, "
        + "HyphenationFactor 0, TighteningForTruncation YES, HeaderLevel 0 LineBreakStrategy 0 PresentationIntents (\n) ListIntentOrdinal 0 CodeBlockIntentLanguageHint ''"
    expect(style, text, "a paragraph style")
    expect(style.copy() as? NSObject, text, "and its copy")
    expect(NSTextTab(textAlignment: .justified, location: 28.25, options: [:]), "28.25J", "a tab stop")
}

@MainActor private func testLayoutDescriptions() {
    let container = NSTextContainer(size: CGSize(width: 100, height: 200.5))
    expect(container, "<NSTextContainer: P size = (100.000000,200.500000); widthTracksTextView = NO; heightTracksTextView = NO>; exclusionPaths = P; lineBreakMode = 0", "a container")
    container.widthTracksTextView = true
    container.lineBreakMode = .byTruncatingTail
    container.exclusionPaths = [UIBezierPath(rect: .zero)]
    expect(container, "<NSTextContainer: P size = (100.000000,200.500000); widthTracksTextView = YES; heightTracksTextView = NO>; exclusionPaths = P; lineBreakMode = 4", "one with more set")
    let manager = NSLayoutManager()
    func begins(_ containers: Int, _ count: Int, _ what: String) {
        let found = manager.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression)
        check(found.hasPrefix("<NSLayoutManager: P>\n    \(containers) containers, text backing has \(count) characters\n    Currently holding \(count) glyphs.\n"), "\(what) says what it has: \(found)")
    }
    begins(0, 0, "a new layout manager")
    manager.addTextContainer(container)
    let storage = NSTextStorage(string: "abc def")
    storage.addLayoutManager(manager)
    begins(1, 7, "one with text")

    let content = NSTextContentStorage()
    content.attributedString = NSAttributedString(string: "abc def\ngh")
    let range = content.documentRange
    for (granularity, word) in [(NSTextSelection.Granularity.character, "character"), (.word, "word"), (.line, "line"), (.paragraph, "paragraph"), (.sentence, "sentence")] {
        expect(NSTextSelection(range: range, affinity: .downstream, granularity: granularity),
               "NSTextSelection:<P> granularity=\(word), affinity=downstream, textRanges=(\n    \"0...10\"\n)", "a selection by \(word)")
    }
    let many = NSTextSelection([range, range], affinity: .upstream, granularity: .word)
    many.anchorPositionOffset = 3.5
    expect(many, "NSTextSelection:<P> granularity=word, affinity=upstream, anchor position offset=3.500000, textRanges=(\n    \"0...10\",\n    \"0...10\"\n)", "one of two ranges")
}

@MainActor private func testSceneAndEffectDescriptions() {
    let geometry = madeWithNothing(NSClassFromString("UIWindowSceneGeometry") as! NSObject.Type)
    expect(geometry, "<UIWindowSceneGeometry: P; coordinateSpace.bounds: {{0, 0}, {0, 0}}; interfaceOrientation: unknown (0); isInteractivelyResizing: NO>", "a scene's geometry made with nothing")
    expect(madeWithNothing(NSClassFromString("UIColorEffect") as! NSObject.Type), "<UIColorEffect: P>", "a color effect made with nothing")
    expect(UIBlurEffect(style: .dark), "<UIBlurEffect: P> style=UIBlurEffectStyleDark", "a blur")
    check(type(of: UIDeferredMenuElement { _ in }).supportsSecureCoding, "a deferred menu element says that it has secure coding")
}

/// A window scene's geometry names its orientation and prints the bounds of its space to the last digit. The values are set by
/// key, which the system's objects take as well.
@MainActor func runSceneGeometryDescriptionTests() {
    let geometry = madeWithNothing(NSClassFromString("UIWindowSceneGeometry") as! NSObject.Type)
    func expect(_ bounds: String, _ orientation: String, _ name: String) {
        let text = geometry.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression)
        check(text == "<UIWindowSceneGeometry: P; coordinateSpace.bounds: \(bounds); interfaceOrientation: \(orientation); isInteractivelyResizing: NO>", "\(name): \(text)")
    }
    let orientations: [(UIInterfaceOrientation, String)] = [
        (.unknown, "unknown (0)"), (.portrait, "portrait (1)"), (.portraitUpsideDown, "portraitUpsideDown (2)"),
        (.landscapeRight, "landscapeRight (3)"), (.landscapeLeft, "landscapeLeft (4)"),
    ]
    for (orientation, name) in orientations {
        geometry.setValue(orientation.rawValue, forKey: "interfaceOrientation")
        expect("{{0, 0}, {0, 0}}", name, "a geometry that is \(name)")
    }
    geometry.setValue(5, forKey: "interfaceOrientation")
    expect("{{0, 0}, {0, 0}}", "INVALID (5)", "a geometry of no orientation there is")
    geometry.setValue(UIInterfaceOrientation.landscapeLeft.rawValue, forKey: "interfaceOrientation")
    let space = UIView()
    geometry.setValue(space, forKey: "coordinateSpace")
    space.bounds = CGRect(x: 0, y: -10.25, width: 390.5, height: 844)
    expect("{{0, -10.25}, {390.5, 844}}", "landscapeLeft (4)", "a geometry with a space")
    space.bounds = CGRect(x: 0.1, y: 1.0 / 3, width: 1024, height: 1e7)
    expect("{{0.10000000000000001, 0.33333333333333331}, {1024, 10000000}}", "landscapeLeft (4)", "a geometry with bounds that are no whole numbers")
}
