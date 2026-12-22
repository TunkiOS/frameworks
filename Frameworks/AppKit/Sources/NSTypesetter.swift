#if os(macOS)
import Foundation
import CoreText

// Typesetters keep their settings and work out the lines of whole
// paragraphs: CoreText breaks the lines to the width of the current
// container, and each line is as tall as the tallest of its fonts' default
// line heights. The layout manager lays its own text out; a typesetter reads
// and records glyphs and layout through it. What a typesetter reports while
// it lays out (paragraph ranges, the paragraph style, the separators that end
// a paragraph, which include U+2028 and the form feed) was read from the system's typesetter
// (macOS 27.0.1) and is pinned by TypesetterTests.

/// The behavior typesetters and layout managers start with.
/// QUIRK: the system reports NSTypesetterBehavior_10_4 (4) as the default behavior and as the behavior of new
/// typesetters and layout managers, not NSTypesetterLatestBehavior; observed on macOS 27.0.1, pinned by TextKitTests.
let defaultBehavior = NSLayoutManager.TypesetterBehavior.behavior_10_4

nonisolated(unsafe) private var sharedConcreteTypesetter: NSATSTypesetter?

@objc @implementation
extension NSTypesetter {
    private var leading = true
    private var behavior = defaultBehavior
    private var hyphenation: Float = 0
    private var padding: CGFloat = 0
    private var bidi = true
    @objc(_compatTypesetterText) private weak var textRef: NSAttributedString?
    @objc(_compatTypesetterLayoutManager) private weak var managerRef: NSLayoutManager?
    @objc(_compatTypesetterContainer) private weak var containerRef: NSTextContainer?
    private var paragraphGlyphs = NSRange(location: 0, length: 0)
    private var separatorGlyphs = NSRange(location: 0, length: 0)
    private var paragraphStyleValue: NSParagraphStyle?

    /// Whether font leading is used.
    @objc var usesFontLeading: Bool {
        get { leading }
        set { leading = newValue }
    }
    /// The behavior version.
    @objc var typesetterBehavior: NSLayoutManager.TypesetterBehavior {
        get { behavior }
        set { behavior = newValue }
    }
    /// The hyphenation factor.
    @objc var hyphenationFactor: Float {
        get { hyphenation }
        set { hyphenation = newValue }
    }
    /// The line fragment padding.
    @objc var lineFragmentPadding: CGFloat {
        get { padding }
        set { padding = newValue }
    }
    /// Whether bidirectional processing is on.
    @objc var bidiProcessingEnabled: Bool {
        get { bidi }
        set { bidi = newValue }
    }

    /// A typesetter with the default settings.
    @objc public override init() { super.init() }

    /// The shared concrete typesetter.
    @objc class var sharedSystemTypesetter: NSTypesetter { NSATSTypesetter.shared }

    /// The shared concrete typesetter; there is one behavior here.
    @objc(sharedSystemTypesetterForBehavior:) class func sharedSystemTypesetter(for behavior: NSLayoutManager.TypesetterBehavior) -> Any {
        NSATSTypesetter.shared
    }

    /// The 10.4 behavior, as the system reports.
    @objc class var defaultTypesetterBehavior: NSLayoutManager.TypesetterBehavior { defaultBehavior }

    @objc(substituteFontForFont:) func substituteFont(for originalFont: NSFont) -> NSFont { originalFont }

    /// QUIRK: the direction does not matter, and with no tab stop left nil comes back rather than a default interval stop; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(textTabForGlyphLocation:writingDirection:maxLocation:) func textTab(forGlyphLocation glyphLocation: CGFloat, writingDirection direction: NSWritingDirection, maxLocation: CGFloat) -> NSTextTab? {
        paragraphStyleValue?.tabStops.first { $0.location > glyphLocation && $0.location <= maxLocation }
    }

    @objc(setParagraphGlyphRange:separatorGlyphRange:) func setParagraphGlyphRange(_ paragraphRange: NSRange, separatorGlyphRange paragraphSeparatorRange: NSRange) {
        paragraphGlyphs = paragraphRange
        separatorGlyphs = paragraphSeparatorRange
        if let text = textRef, paragraphRange.location < text.length {
            paragraphStyleValue = text.attribute(.paragraphStyle, at: characterRange(forGlyphRange: paragraphRange, actualGlyphRange: nil).location, effectiveRange: nil) as? NSParagraphStyle ?? NSParagraphStyle.default
        }
    }

    @objc var paragraphGlyphRange: NSRange { paragraphGlyphs }
    @objc var paragraphSeparatorGlyphRange: NSRange { separatorGlyphs }
    @objc var paragraphCharacterRange: NSRange { characterRange(forGlyphRange: paragraphGlyphs, actualGlyphRange: nil) }
    @objc var paragraphSeparatorCharacterRange: NSRange { characterRange(forGlyphRange: separatorGlyphs, actualGlyphRange: nil) }

    @objc(layoutParagraphAtPoint:) func layoutParagraph(at lineFragmentOrigin: NSPointPointer) -> UInt {
        beginParagraph()
        let characters = paragraphCharacterRange
        let style = paragraphStyleValue ?? NSParagraphStyle.default
        let width = max(1, (containerRef?.size.width ?? 10_000_000) - 2 * (containerRef?.lineFragmentPadding ?? padding) - style.headIndent + min(style.tailIndent, 0))
        var y = lineFragmentOrigin.pointee.y + style.paragraphSpacingBefore
        if let text = textRef, characters.length > 0, NSMaxRange(characters) <= text.length {
            let paragraph = text.attributedSubstring(from: characters)
            let typesetter = CTTypesetterCreateWithAttributedString(paragraph)
            var start = 0
            while start < paragraph.length {
                let count = max(1, CTTypesetterSuggestLineBreak(typesetter, start, Double(width)))
                beginLine(withGlyphAt: UInt(characters.location + start))
                y += lineHeight(in: paragraph, range: NSRange(location: start, length: count)) + style.lineSpacing
                endLine(withGlyphRange: NSRange(location: characters.location + start, length: count))
                start += count
            }
        } else {
            y += lineHeight(in: textRef, range: NSRange(location: characters.location, length: 0)) + style.lineSpacing
        }
        lineFragmentOrigin.pointee.y = y + style.paragraphSpacing
        endParagraph()
        return UInt(NSMaxRange(separatorGlyphs.length > 0 ? separatorGlyphs : paragraphGlyphs))
    }

    /// The height of a line holding the characters: the tallest default line height of their fonts.
    @nonobjc private final func lineHeight(in text: NSAttributedString?, range: NSRange) -> CGFloat {
        var fonts: [NSFont] = []
        if let text, text.length > 0 {
            if range.length > 0 {
                text.enumerateAttribute(.font, in: range, options: []) { value, _, _ in if let font = value as? NSFont { fonts.append(font) } }
            } else if let font = text.attribute(.font, at: min(range.location, text.length - 1), effectiveRange: nil) as? NSFont {
                fonts.append(font)
            }
        }
        if fonts.isEmpty, let font = NSFont.userFont(ofSize: 12) { fonts.append(font) }
        let manager = managerRef ?? NSLayoutManager()
        return fonts.map { manager.defaultLineHeight(for: $0) }.max() ?? 0
    }

    @objc func beginParagraph() {}
    @objc func endParagraph() {}
    @objc(beginLineWithGlyphAtIndex:) func beginLine(withGlyphAt glyphIndex: UInt) {}
    @objc(endLineWithGlyphRange:) func endLine(withGlyphRange lineGlyphRange: NSRange) {}

    /// The paragraph style of the glyph's character.
    @nonobjc private final func style(atGlyph glyphIndex: UInt) -> NSParagraphStyle {
        guard let text = textRef, text.length > 0 else { return paragraphStyleValue ?? NSParagraphStyle.default }
        let character = min(characterRange(forGlyphRange: NSRange(location: Int(glyphIndex), length: 0), actualGlyphRange: nil).location, text.length - 1)
        return text.attribute(.paragraphStyle, at: character, effectiveRange: nil) as? NSParagraphStyle ?? NSParagraphStyle.default
    }

    @objc(lineSpacingAfterGlyphAtIndex:withProposedLineFragmentRect:) func lineSpacing(afterGlyphAt glyphIndex: UInt, withProposedLineFragmentRect rect: NSRect) -> CGFloat {
        style(atGlyph: glyphIndex).lineSpacing
    }
    @objc(paragraphSpacingBeforeGlyphAtIndex:withProposedLineFragmentRect:) func paragraphSpacing(beforeGlyphAt glyphIndex: UInt, withProposedLineFragmentRect rect: NSRect) -> CGFloat {
        style(atGlyph: glyphIndex).paragraphSpacingBefore
    }
    @objc(paragraphSpacingAfterGlyphAtIndex:withProposedLineFragmentRect:) func paragraphSpacing(afterGlyphAt glyphIndex: UInt, withProposedLineFragmentRect rect: NSRect) -> CGFloat {
        style(atGlyph: glyphIndex).paragraphSpacing
    }

    /// QUIRK: the used width is the padding at both ends; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(getLineFragmentRect:usedRect:forParagraphSeparatorGlyphRange:atProposedOrigin:) func getLineFragmentRect(_ lineFragmentRect: NSRectPointer, usedRect lineFragmentUsedRect: NSRectPointer, forParagraphSeparatorGlyphRange paragraphSeparatorGlyphRange: NSRange, atProposedOrigin lineOrigin: NSPoint) {
        let character = characterRange(forGlyphRange: NSRange(location: paragraphSeparatorGlyphRange.location, length: 0), actualGlyphRange: nil).location
        let height = lineHeight(in: textRef, range: NSRange(location: character, length: 0))
        let side = containerRef?.lineFragmentPadding ?? padding
        lineFragmentRect.pointee = NSRect(x: lineOrigin.x, y: lineOrigin.y, width: containerRef?.size.width ?? 0, height: height)
        lineFragmentUsedRect.pointee = NSRect(x: lineOrigin.x, y: lineOrigin.y, width: 2 * side, height: height)
    }

    /// QUIRK: the attributes of the last character, its font at least; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc var attributesForExtraLineFragment: [NSAttributedString.Key: Any] {
        guard let text = textRef, text.length > 0 else { return [.font: NSFont.userFont(ofSize: 12) as Any] }
        return text.attributes(at: text.length - 1, effectiveRange: nil).filter { $0.key == .font || $0.key == .paragraphStyle }
    }

    @objc var currentParagraphStyle: NSParagraphStyle? { paragraphStyleValue }

    @objc(setHardInvalidation:forGlyphRange:) func setHardInvalidation(_ flag: Bool, forGlyphRange glyphRange: NSRange) {}

    /// The glyphs of the paragraph from the glyph, and of its separator: U+2028 and a form feed end a paragraph here as a line break does.
    @nonobjc private final func paragraph(from glyphIndex: Int) -> (NSRange, NSRange) {
        guard let text = textRef else { return (NSRange(location: glyphIndex, length: 0), NSRange(location: glyphIndex, length: 0)) }
        let ns = text.string as NSString
        let start = characterRange(forGlyphRange: NSRange(location: glyphIndex, length: 0), actualGlyphRange: nil).location
        guard start < ns.length else { return (NSRange(location: glyphIndex, length: 0), NSRange(location: glyphIndex, length: 0)) }
        var end = 0, contentsEnd = 0
        ns.getLineStart(nil, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: start, length: 0))
        let pageBreak = ns.range(of: "\u{0C}", options: .literal, range: NSRange(location: start, length: contentsEnd - start))
        if pageBreak.location != NSNotFound {
            contentsEnd = pageBreak.location
            end = NSMaxRange(pageBreak)
        }
        let body = glyphRange(forCharacterRange: NSRange(location: start, length: contentsEnd - start), actualCharacterRange: nil)
        let separator = glyphRange(forCharacterRange: NSRange(location: contentsEnd, length: end - contentsEnd), actualCharacterRange: nil)
        return (body, NSRange(location: NSMaxRange(body), length: separator.length))
    }

    /// QUIRK: one whole paragraph is laid out, from the glyph to the end of the paragraph, whatever the number of lines; observed on
    /// macOS 27.0.1, pinned by TypesetterTests.
    @objc(layoutGlyphsInLayoutManager:startingAtGlyphIndex:maxNumberOfLineFragments:nextGlyphIndex:) func layoutGlyphs(in layoutManager: NSLayoutManager, startingAtGlyphIndex startGlyphIndex: UInt, maxNumberOfLineFragments maxNumLines: UInt, nextGlyphIndex nextGlyph: UnsafeMutablePointer<UInt>) {
        managerRef = layoutManager
        textRef = layoutManager.textStorage
        let total = Int(layoutManager.numberOfGlyphs)
        let glyph = Int(startGlyphIndex)
        containerRef = layoutManager.textContainer(forGlyphAt: UInt(min(glyph, max(total - 1, 0))), effectiveRange: nil) ?? layoutManager.textContainers.first
        let (body, separator) = paragraph(from: glyph)
        setParagraphGlyphRange(body, separatorGlyphRange: separator)
        var origin = NSPoint.zero
        nextGlyph.pointee = layoutParagraph(at: &origin)
    }

    @objc(layoutCharactersInRange:forLayoutManager:maximumNumberOfLineFragments:) func layoutCharacters(in characterRange: NSRange, for layoutManager: NSLayoutManager, maximumNumberOfLineFragments maxNumLines: UInt) -> NSRange {
        let start = layoutManager.glyphIndexForCharacter(at: UInt(characterRange.location))
        var next: UInt = 0
        layoutGlyphs(in: layoutManager, startingAtGlyphIndex: start, maxNumberOfLineFragments: maxNumLines, nextGlyphIndex: &next)
        let end = layoutManager.characterIndexForGlyph(at: next)
        let last = next >= layoutManager.numberOfGlyphs ? UInt((layoutManager.textStorage?.length ?? 0)) : end
        return NSRange(location: characterRange.location, length: Int(last) - characterRange.location)
    }

    @objc(printingAdjustmentInLayoutManager:forNominallySpacedGlyphRange:packedGlyphs:count:) class func printingAdjustment(in layoutMgr: NSLayoutManager, forNominallySpacedGlyphRange nominallySpacedGlyphsRange: NSRange, packedGlyphs: UnsafePointer<UInt8>, count packedGlyphsCount: UInt) -> NSSize {
        .zero
    }

    /// QUIRK: measured from the bottom of the line; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(baselineOffsetInLayoutManager:glyphIndex:) func baselineOffset(in layoutMgr: NSLayoutManager, glyphIndex: UInt) -> CGFloat {
        guard let text = layoutMgr.textStorage, text.length > 0 else { return 0 }
        let character = min(Int(layoutMgr.characterIndexForGlyph(at: glyphIndex)), text.length - 1)
        let font = text.attribute(.font, at: character, effectiveRange: nil) as? NSFont ?? NSFont.userFont(ofSize: 12)!
        return layoutMgr.defaultLineHeight(for: font) - layoutMgr.defaultBaselineOffset(for: font)
    }
}

@objc(NSLayoutPhaseInterface) @implementation
extension NSTypesetter {
    @objc(willSetLineFragmentRect:forGlyphRange:usedRect:baselineOffset:) func willSetLineFragmentRect(_ lineRect: NSRectPointer, forGlyphRange glyphRange: NSRange, usedRect: NSRectPointer, baselineOffset: UnsafeMutablePointer<CGFloat>) {}
    @objc(shouldBreakLineByWordBeforeCharacterAtIndex:) func shouldBreakLine(byWordBeforeCharacterAt charIndex: UInt) -> Bool { true }
    @objc(shouldBreakLineByHyphenatingBeforeCharacterAtIndex:) func shouldBreakLine(byHyphenatingBeforeCharacterAt charIndex: UInt) -> Bool { true }

    @objc(hyphenationFactorForGlyphAtIndex:) func hyphenationFactor(forGlyphAt glyphIndex: UInt) -> Float {
        guard let text = textRef, text.length > 0 else { return hyphenationFactor }
        let character = min(characterRange(forGlyphRange: NSRange(location: Int(glyphIndex), length: 0), actualGlyphRange: nil).location, text.length - 1)
        let own = (text.attribute(.paragraphStyle, at: character, effectiveRange: nil) as? NSParagraphStyle)?.hyphenationFactor ?? 0
        return own > 0 ? own : hyphenationFactor
    }

    /// QUIRK: U+2010 HYPHEN; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(hyphenCharacterForGlyphAtIndex:) func hyphenCharacter(forGlyphAt glyphIndex: UInt) -> UTF32Char { 0x2010 }

    @objc(boundingBoxForControlGlyphAtIndex:forTextContainer:proposedLineFragment:glyphPosition:characterIndex:) func boundingBox(forControlGlyphAt glyphIndex: UInt, for textContainer: NSTextContainer, proposedLineFragment proposedRect: NSRect, glyphPosition: NSPoint, characterIndex charIndex: UInt) -> NSRect {
        .zero
    }
}

@objc(NSGlyphStorageInterface) @implementation
extension NSTypesetter {
    /// One character for each glyph when there is no layout manager.
    @objc(characterRangeForGlyphRange:actualGlyphRange:) func characterRange(forGlyphRange glyphRange: NSRange, actualGlyphRange: NSRangePointer?) -> NSRange {
        guard let manager = managerRef else { actualGlyphRange?.pointee = glyphRange; return glyphRange }
        return manager.characterRange(forGlyphRange: glyphRange, actualGlyphRange: actualGlyphRange)
    }

    @objc(glyphRangeForCharacterRange:actualCharacterRange:) func glyphRange(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) -> NSRange {
        guard let manager = managerRef else { actualCharRange?.pointee = charRange; return charRange }
        return manager.glyphRange(forCharacterRange: charRange, actualCharacterRange: actualCharRange)
    }

    /// QUIRK: the rectangle is cut to the container's width, nothing is left over, and the used rectangle starts after the space before; observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(getLineFragmentRect:usedRect:remainingRect:forStartingGlyphAtIndex:proposedRect:lineSpacing:paragraphSpacingBefore:paragraphSpacingAfter:)
    func getLineFragmentRect(_ lineFragmentRect: NSRectPointer!, usedRect lineFragmentUsedRect: NSRectPointer!, remaining remainingRect: NSRectPointer!, forStartingGlyphAt startingGlyphIndex: UInt, proposedRect: NSRect, lineSpacing: CGFloat, paragraphSpacingBefore: CGFloat, paragraphSpacingAfter: CGFloat) {
        var rect = proposedRect
        if let container = containerRef { rect.size.width = min(rect.width, max(0, container.size.width - rect.minX)) }
        let height = rect.height + lineSpacing + paragraphSpacingBefore + paragraphSpacingAfter
        lineFragmentRect?.pointee = NSRect(x: rect.minX, y: rect.minY, width: rect.width, height: height)
        lineFragmentUsedRect?.pointee = NSRect(x: rect.minX, y: rect.minY + paragraphSpacingBefore, width: rect.width, height: rect.height + lineSpacing)
        remainingRect?.pointee = .zero
    }

    @objc(setLineFragmentRect:forGlyphRange:usedRect:baselineOffset:) func setLineFragmentRect(_ fragmentRect: NSRect, forGlyphRange glyphRange: NSRange, usedRect: NSRect, baselineOffset: CGFloat) {
        managerRef?.setLineFragmentRect(fragmentRect, forGlyphRange: glyphRange, usedRect: usedRect)
    }

    @objc(setNotShownAttribute:forGlyphRange:) func setNotShownAttribute(_ flag: Bool, forGlyphRange glyphRange: NSRange) {
        for glyph in glyphRange.location..<NSMaxRange(glyphRange) { managerRef?.setNotShownAttribute(flag, forGlyphAt: UInt(glyph)) }
    }

    @objc(setDrawsOutsideLineFragment:forGlyphRange:) func setDrawsOutsideLineFragment(_ flag: Bool, forGlyphRange glyphRange: NSRange) {
        for glyph in glyphRange.location..<NSMaxRange(glyphRange) { managerRef?.setDrawsOutsideLineFragment(flag, forGlyphAt: UInt(glyph)) }
    }

    @objc(setLocation:withAdvancements:forStartOfGlyphRange:) func setLocation(_ location: NSPoint, withAdvancements advancements: UnsafePointer<CGFloat>!, forStartOfGlyphRange glyphRange: NSRange) {
        managerRef?.setLocation(location, forStartOfGlyphRange: glyphRange)
    }

    @objc(setAttachmentSize:forGlyphRange:) func setAttachmentSize(_ attachmentSize: NSSize, forGlyphRange glyphRange: NSRange) {
        managerRef?.setAttachmentSize(attachmentSize, forGlyphRange: glyphRange)
    }

    @objc(setBidiLevels:forGlyphRange:) func setBidiLevels(_ levels: UnsafePointer<UInt8>!, forGlyphRange glyphRange: NSRange) {}
}

@objc(NSTypesetter_Deprecated) @implementation
extension NSTypesetter {
    /// QUIRK: every character that is not a tab or a break reads as taking no advance, and a newline or a form feed also reads as a line
    /// break (a paragraph or container break with the line break bit); observed on macOS 27.0.1, pinned by TypesetterTests.
    @objc(actionForControlCharacterAtIndex:) func actionForControlCharacter(at charIndex: UInt) -> NSTypesetterControlCharacterAction {
        guard let text = textRef, Int(charIndex) < text.length else { return .zeroAdvancementAction }
        switch (text.string as NSString).character(at: Int(charIndex)) {
        case 0x09: return .horizontalTabAction
        case 0x2028: return .lineBreakAction
        case 0x0A, 0x0D, 0x2029, 0x85: return [.paragraphBreakAction, .lineBreakAction]
        case 0x0C: return [.containerBreakAction, .lineBreakAction]
        default: return .zeroAdvancementAction
        }
    }

    @objc(getGlyphsInRange:glyphs:characterIndexes:glyphInscriptions:elasticBits:bidiLevels:) func getGlyphs(in glyphsRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>!, characterIndexes charIndexBuffer: UnsafeMutablePointer<UInt>!, glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>!, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>!, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>!) -> UInt {
        managerRef?.getGlyphs(in: glyphsRange, glyphs: glyphBuffer, characterIndexes: charIndexBuffer, glyphInscriptions: inscribeBuffer, elasticBits: elasticBuffer, bidiLevels: bidiLevelBuffer) ?? 0
    }

    @objc(substituteGlyphsInRange:withGlyphs:) func substituteGlyphs(in glyphRange: NSRange, withGlyphs glyphs: UnsafeMutablePointer<NSGlyph>!) {
        guard let manager = managerRef, let glyphs else { return }
        for offset in 0..<glyphRange.length { manager.replaceGlyph(at: UInt(glyphRange.location + offset), withGlyph: glyphs[offset]) }
    }

    @objc(insertGlyph:atGlyphIndex:characterIndex:) func insertGlyph(_ glyph: NSGlyph, atGlyphIndex glyphIndex: UInt, characterIndex: UInt) {
        managerRef?.insertGlyph(glyph, atGlyphIndex: glyphIndex, characterIndex: characterIndex)
    }

    @objc(deleteGlyphsInRange:) func deleteGlyphs(in glyphRange: NSRange) {
        managerRef?.deleteGlyphs(in: glyphRange)
    }
}

@objc @implementation
extension NSATSTypesetter {
    /// A typesetter with the default settings.
    @objc public override init() { super.init() }

    /// The shared typesetter.
    @objc(sharedTypesetter) class var shared: NSATSTypesetter {
        if let sharedConcreteTypesetter { return sharedConcreteTypesetter }
        let typesetter = (NSATSTypesetter.self as NSObject.Type).init() as! NSATSTypesetter
        sharedConcreteTypesetter = typesetter
        return typesetter
    }
}
#endif
