#if os(macOS)
import Foundation
import CoreText

// The glyph-by-glyph side of the layout manager. Glyphs follow the text one
// for each UTF-16 unit (see NSLayoutManager.swift) until a program inserts,
// deletes or sets glyphs: from then on the layout manager keeps a list of
// its own, dropped again when the text changes or the glyphs are
// invalidated. What a typesetter records (containers, rectangles and
// locations) overrides the layout made here until layout is dropped.
// Defaults were read from macOS 27.0.1's layout manager and are pinned by
// LayoutManagerGlyphTests.

/// A glyph of the list a program changed.
struct GlyphEntry {
    var glyph: CGGlyph
    var character: Int
    var property: NSLayoutManager.GlyphProperty
    var notShown: Bool
    var drawsOutside = false
    var attachmentSize: NSSize?
    var flags: [Int: Int] = [:]
    var bidiLevel: UInt8 = 0
}

/// A line's rectangles a typesetter recorded.
struct RecordedLine {
    var range: NSRange
    var rect: NSRect
    var used: NSRect
}

/// What the glyph, temporary attribute and text block members keep for a layout manager.
final class LayoutManagerExtras {
    /// The glyphs once a program changed them; nil while they follow the text.
    var stream: [GlyphEntry]?
    /// Per-glyph settings made while the glyphs follow the text.
    var notShown: [Int: Bool] = [:]
    var drawsOutside: [Int: Bool] = [:]
    var attachmentSizes: [Int: NSSize] = [:]
    var flags: [Int: [Int: Int]] = [:]
    /// The temporary attributes, over a string as long as the text.
    let temporary = NSMutableAttributedString()
    /// What a typesetter recorded.
    var containers: [(range: NSRange, container: NSTextContainer)] = []
    var lines: [RecordedLine] = []
    var extraLine: (rect: NSRect, used: NSRect, container: NSTextContainer)?
    var locations: [Int: NSPoint] = [:]
    /// The text block rectangles, by block.
    var blockLayout: [(block: ObjectIdentifier, range: NSRange, rect: NSRect)] = []
    var blockBounds: [(block: ObjectIdentifier, range: NSRange, rect: NSRect)] = []
    /// The buffer the rectangle arrays are handed out in.
    var rects: UnsafeMutablePointer<NSRect>?
    var rectCapacity = 0
    var limitsSuspicious = false
    var generator: NSGlyphGenerator?
    /// Whether the glyphs are to be made again at the next drop of layout.
    var regenerate = false
    /// Called when layout is dropped, for the TextKit 2 layout manager kept over this one.
    var onDrop: (() -> Void)?

    deinit { rects?.deallocate() }

    /// Layout was dropped: what a typesetter recorded goes with it.
    func layoutDropped() {
        containers = []
        lines = []
        extraLine = nil
        locations = [:]
        if regenerate { stream = nil; regenerate = false }
        onDrop?()
    }

    /// The text changed: the glyphs follow it again, and the temporary attributes move with it.
    func textEdited(range: NSRange, changeInLength delta: Int) {
        stream = nil
        notShown = [:]
        drawsOutside = [:]
        attachmentSizes = [:]
        flags = [:]
        let oldLength = range.length - delta
        let replaced = NSRange(location: range.location, length: max(oldLength, 0))
        if NSMaxRange(replaced) <= temporary.length {
            temporary.replaceCharacters(in: replaced, with: String(repeating: " ", count: range.length))
            if range.length > 0 { temporary.setAttributes(nil, range: range) }
        }
    }

    /// The temporary attribute store, as long as the text.
    func temporaryAttributes(length: Int) -> NSMutableAttributedString {
        if temporary.length < length {
            temporary.append(NSAttributedString(string: String(repeating: " ", count: length - temporary.length)))
        } else if temporary.length > length {
            temporary.deleteCharacters(in: NSRange(location: length, length: temporary.length - length))
        }
        return temporary
    }

    /// A buffer of the rectangles that stays valid until the next call.
    func handOut(_ list: [NSRect]) -> UnsafeMutablePointer<NSRect>? {
        guard !list.isEmpty else { return nil }
        if rectCapacity < list.count {
            rects?.deallocate()
            rects = UnsafeMutablePointer<NSRect>.allocate(capacity: list.count)
            rectCapacity = list.count
        }
        for (i, rect) in list.enumerated() { rects![i] = rect }
        return rects
    }
}

extension NSLayoutManager {
    /// The default glyph of a unit of the text, and its property.
    @nonobjc final func defaultGlyph(at index: Int) -> GlyphEntry? {
        guard let storage = textStorage, index >= 0, index < storage.length else { return nil }
        let glyph = TextGlyphs.glyphs(of: storage, in: NSRange(location: index, length: 1))[0]
        let unit = (storage.string as NSString).character(at: index)
        var property = NSLayoutManager.GlyphProperty(rawValue: 0)
        var hidden = false
        if unit == 0x09 || unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029 || unit == 0x0c {
            property = .controlCharacter
            hidden = true
        } else if unit == 0x20 || unit == 0xa0 {
            property = .elastic
        } else if UTF16.isTrailSurrogate(unit) {
            property = .null
        }
        var entry = GlyphEntry(glyph: glyph, character: index, property: property, notShown: hidden)
        if let set = extras.notShown[index] { entry.notShown = set }
        if let set = extras.drawsOutside[index] { entry.drawsOutside = set }
        entry.attachmentSize = extras.attachmentSizes[index]
        entry.flags = extras.flags[index] ?? [:]
        return entry
    }

    /// The glyph at the index, from the program's list or the text.
    @nonobjc final func glyphEntry(at index: Int) -> GlyphEntry? {
        if let stream = extras.stream { return stream.indices.contains(index) ? stream[index] : nil }
        return defaultGlyph(at: index)
    }

    /// The program's list, made from the text the first time a glyph is changed.
    @nonobjc final func materializedGlyphs() -> [GlyphEntry] {
        if let stream = extras.stream { return stream }
        let count = textStorage?.length ?? 0
        let made = (0..<count).compactMap { defaultGlyph(at: $0) }
        extras.stream = made
        return made
    }

    /// Changes a glyph, in the list or in the settings kept beside the text.
    @nonobjc final func changeGlyph(at index: Int, _ change: (inout GlyphEntry) -> Void) {
        if extras.stream != nil {
            guard extras.stream!.indices.contains(index) else { return }
            change(&extras.stream![index])
            return
        }
        guard var entry = defaultGlyph(at: index) else { return }
        change(&entry)
        extras.notShown[index] = entry.notShown
        extras.drawsOutside[index] = entry.drawsOutside
        extras.attachmentSizes[index] = entry.attachmentSize
        extras.flags[index] = entry.flags
    }

    /// The rectangles around the glyphs of the range on each of their lines in the container: on lines before the last the selection runs to the container's right edge less the padding.
    @nonobjc final func enclosingRects(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> [NSRect] {
        guard glyphRange.location != NSNotFound, glyphRange.length > 0 else { return [] }
        var result: [NSRect] = []
        var glyph = glyphRange.location
        let end = min(NSMaxRange(glyphRange), Int(numberOfGlyphs))
        while glyph < end {
            var lineRange = NSRange()
            let rect = lineFragmentRect(forGlyphAt: UInt(glyph), effectiveRange: &lineRange)
            guard lineRange.length > 0, textContainer(forGlyphAt: UInt(glyph), effectiveRange: nil) === container else { break }
            let part = NSIntersectionRange(lineRange, glyphRange)
            let bounds = boundingRect(forGlyphRange: part, in: container)
            var box = NSRect(x: bounds.minX, y: rect.minY, width: bounds.width, height: rect.height)
            if NSMaxRange(glyphRange) > NSMaxRange(lineRange) || (NSMaxRange(part) == NSMaxRange(lineRange) && NSMaxRange(glyphRange) > NSMaxRange(lineRange) - 1 && lineEndsInBreak(lineRange)) {
                box.size.width = rect.maxX - container.lineFragmentPadding - box.minX
            }
            result.append(box)
            glyph = NSMaxRange(lineRange)
        }
        return result
    }

    /// Whether the line's last unit is a line break.
    @nonobjc final func lineEndsInBreak(_ lineRange: NSRange) -> Bool {
        guard let storage = textStorage, lineRange.length > 0, NSMaxRange(lineRange) <= storage.length else { return false }
        let unit = (storage.string as NSString).character(at: NSMaxRange(lineRange) - 1)
        return unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029
    }
}

@objc(NSLayoutManagerGlyphsAndDrawing) @implementation
extension NSLayoutManager {
    /// Whether suspicious text limits layout.
    @objc var limitsLayoutForSuspiciousContents: Bool {
        get { extras.limitsSuspicious }
        set { extras.limitsSuspicious = newValue }
    }

    /// The glyph generator.
    @objc var glyphGenerator: NSGlyphGenerator {
        get {
            if let generator = extras.generator { return generator }
            let made = NSGlyphGenerator()
            extras.generator = made
            return made
        }
        set { extras.generator = newValue }
    }

    // MARK: Glyphs

    @objc(setGlyphs:properties:characterIndexes:font:forGlyphRange:)
    func setGlyphs(_ glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<UInt>, font aFont: NSFont, forGlyphRange glyphRange: NSRange) {
        var list = materializedGlyphs()
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: list.count))
        let made = (0..<glyphRange.length).map { i in
            GlyphEntry(glyph: glyphs[i], character: Int(charIndexes[i]), property: props[i], notShown: props[i].contains(.controlCharacter) || props[i].contains(.null))
        }
        list.replaceSubrange(range.location..<NSMaxRange(range), with: made)
        extras.stream = list
    }

    @objc(CGGlyphAtIndex:isValidIndex:) func cgGlyph(at glyphIndex: UInt, isValidIndex: UnsafeMutablePointer<ObjCBool>?) -> CGGlyph {
        let entry = glyphEntry(at: Int(glyphIndex))
        isValidIndex?.pointee = ObjCBool(entry != nil)
        return entry?.glyph ?? 0
    }

    @objc(CGGlyphAtIndex:) func cgGlyph(at glyphIndex: UInt) -> CGGlyph { glyphEntry(at: Int(glyphIndex))?.glyph ?? 0 }

    @objc(propertyForGlyphAtIndex:) func propertyForGlyph(at glyphIndex: UInt) -> NSLayoutManager.GlyphProperty {
        glyphEntry(at: Int(glyphIndex))?.property ?? []
    }

    @objc(getGlyphsInRange:glyphs:properties:characterIndexes:bidiLevels:)
    func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<CGGlyph>?, properties props: UnsafeMutablePointer<NSLayoutManager.GlyphProperty>?,
                   characterIndexes charIndexBuffer: UnsafeMutablePointer<UInt>?, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>?) -> UInt {
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: Int(numberOfGlyphs)))
        for i in 0..<range.length {
            guard let entry = glyphEntry(at: range.location + i) else { continue }
            glyphBuffer?[i] = entry.glyph
            props?[i] = entry.property
            charIndexBuffer?[i] = UInt(entry.character)
            bidiLevelBuffer?[i] = entry.bidiLevel
        }
        return UInt(range.length)
    }

    @objc(glyphAtIndex:isValidIndex:) func glyph(at glyphIndex: UInt, isValidIndex: UnsafeMutablePointer<ObjCBool>?) -> NSGlyph {
        NSGlyph(cgGlyph(at: glyphIndex, isValidIndex: isValidIndex))
    }

    @objc(glyphAtIndex:) func glyph(at glyphIndex: UInt) -> NSGlyph { NSGlyph(cgGlyph(at: glyphIndex)) }

    @objc(getGlyphsInRange:glyphs:characterIndexes:glyphInscriptions:elasticBits:)
    func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>?, characterIndexes charIndexBuffer: UnsafeMutablePointer<UInt>?,
                   glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>?, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>?) -> UInt {
        getGlyphs(in: glyphRange, glyphs: glyphBuffer, characterIndexes: charIndexBuffer, glyphInscriptions: inscribeBuffer, elasticBits: elasticBuffer, bidiLevels: nil)
    }

    @objc(getGlyphsInRange:glyphs:characterIndexes:glyphInscriptions:elasticBits:bidiLevels:)
    func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<NSGlyph>?, characterIndexes charIndexBuffer: UnsafeMutablePointer<UInt>?,
                   glyphInscriptions inscribeBuffer: UnsafeMutablePointer<NSGlyphInscription>?, elasticBits elasticBuffer: UnsafeMutablePointer<ObjCBool>?,
                   bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>?) -> UInt {
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: Int(numberOfGlyphs)))
        for i in 0..<range.length {
            guard let entry = glyphEntry(at: range.location + i) else { continue }
            glyphBuffer?[i] = NSGlyph(entry.glyph)
            charIndexBuffer?[i] = UInt(entry.character)
            inscribeBuffer?[i] = .inscribeBase
            elasticBuffer?[i] = ObjCBool(entry.property.contains(.elastic))
            bidiLevelBuffer?[i] = entry.bidiLevel
        }
        return UInt(range.length)
    }

    @objc(getGlyphs:range:) func getGlyphs(_ glyphArray: UnsafeMutablePointer<NSGlyph>?, range glyphRange: NSRange) -> UInt {
        getGlyphs(in: glyphRange, glyphs: glyphArray, characterIndexes: nil, glyphInscriptions: nil, elasticBits: nil, bidiLevels: nil)
    }

    @objc(insertGlyphs:length:forStartingGlyphAtIndex:characterIndex:)
    func insertGlyphs(_ glyphs: UnsafePointer<NSGlyph>, length: UInt, forStartingGlyphAt glyphIndex: UInt, characterIndex charIndex: UInt) {
        var list = materializedGlyphs()
        let at = min(Int(glyphIndex), list.count)
        let made = (0..<Int(length)).map { GlyphEntry(glyph: CGGlyph(truncatingIfNeeded: glyphs[$0]), character: Int(charIndex), property: [], notShown: false) }
        list.insert(contentsOf: made, at: at)
        extras.stream = list
    }

    @objc(insertGlyph:atGlyphIndex:characterIndex:) func insertGlyph(_ glyph: NSGlyph, atGlyphIndex glyphIndex: UInt, characterIndex charIndex: UInt) {
        var value = glyph
        insertGlyphs(&value, length: 1, forStartingGlyphAt: glyphIndex, characterIndex: charIndex)
    }

    @objc(replaceGlyphAtIndex:withGlyph:) func replaceGlyph(at glyphIndex: UInt, withGlyph newGlyph: NSGlyph) {
        _ = materializedGlyphs()
        changeGlyph(at: Int(glyphIndex)) { $0.glyph = CGGlyph(truncatingIfNeeded: newGlyph) }
    }

    @objc(deleteGlyphsInRange:) func deleteGlyphs(in glyphRange: NSRange) {
        var list = materializedGlyphs()
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: list.count))
        list.removeSubrange(range.location..<NSMaxRange(range))
        extras.stream = list
    }

    @objc(setCharacterIndex:forGlyphAtIndex:) func setCharacterIndex(_ charIndex: UInt, forGlyphAt glyphIndex: UInt) {
        _ = materializedGlyphs()
        changeGlyph(at: Int(glyphIndex)) { $0.character = Int(charIndex) }
    }

    /// QUIRK: the value read back is 1 for any non-zero value set; observed on macOS 27.0.1 with tag 1 and value 5, pinned by LayoutManagerGlyphTests.
    @objc(setIntAttribute:value:forGlyphAtIndex:) func setIntAttribute(_ attributeTag: Int, value val: Int, forGlyphAt glyphIndex: UInt) {
        changeGlyph(at: Int(glyphIndex)) { $0.flags[attributeTag] = val != 0 ? 1 : 0 }
    }

    @objc(invalidateGlyphsOnLayoutInvalidationForGlyphRange:) func invalidateGlyphs(onLayoutInvalidationForGlyphRange glyphRange: NSRange) {
        extras.regenerate = true
    }

    @objc(setNotShownAttribute:forGlyphAtIndex:) func setNotShownAttribute(_ flag: Bool, forGlyphAt glyphIndex: UInt) {
        changeGlyph(at: Int(glyphIndex)) { $0.notShown = flag }
    }

    @objc(setDrawsOutsideLineFragment:forGlyphAtIndex:) func setDrawsOutsideLineFragment(_ flag: Bool, forGlyphAt glyphIndex: UInt) {
        changeGlyph(at: Int(glyphIndex)) { $0.drawsOutside = flag }
    }

    @objc(setAttachmentSize:forGlyphRange:) func setAttachmentSize(_ attachmentSize: NSSize, forGlyphRange glyphRange: NSRange) {
        for index in glyphRange.location..<NSMaxRange(glyphRange) { changeGlyph(at: index) { $0.attachmentSize = attachmentSize } }
    }

    @objc(notShownAttributeForGlyphAtIndex:) func notShownAttribute(forGlyphAt glyphIndex: UInt) -> Bool { glyphEntry(at: Int(glyphIndex))?.notShown ?? false }

    @objc(drawsOutsideLineFragmentForGlyphAtIndex:) func drawsOutsideLineFragment(forGlyphAt glyphIndex: UInt) -> Bool { glyphEntry(at: Int(glyphIndex))?.drawsOutside ?? false }

    @objc(attachmentSizeForGlyphAtIndex:) func attachmentSize(forGlyphAt glyphIndex: UInt) -> NSSize {
        glyphEntry(at: Int(glyphIndex))?.attachmentSize ?? NSSize(width: -1, height: -1)
    }

    @objc(truncatedGlyphRangeInLineFragmentForGlyphAtIndex:) func truncatedGlyphRange(inLineFragmentForGlyphAt glyphIndex: UInt) -> NSRange {
        NSRange(location: NSNotFound, length: 0)
    }

    /// QUIRK: a tab ends the run before it and starts no run of its own: in "Hello world<tab>x<newline>" the glyph at 3 gives {0, 11}; observed on macOS 27.0.1, pinned by LayoutManagerGlyphTests.
    @objc(rangeOfNominallySpacedGlyphsContainingIndex:) func range(ofNominallySpacedGlyphsContaining index: UInt) -> NSRange {
        let glyphIndex = Int(index)
        var lineRange = NSRange()
        _ = lineFragmentRect(forGlyphAt: index, effectiveRange: &lineRange)
        guard let storage = textStorage, lineRange.length > 0 else { return NSRange(location: glyphIndex, length: 0) }
        let text = storage.string as NSString
        func stops(_ i: Int) -> Bool { let u = text.character(at: i); return u == 0x09 || u == 0x0a || u == 0x0d || u == 0x2028 || u == 0x2029 }
        var start = glyphIndex
        while start > lineRange.location && !stops(start - 1) { start -= 1 }
        var end = glyphIndex
        while end < NSMaxRange(lineRange) && !stops(end) { end += 1 }
        return NSRange(location: start, length: end - start)
    }

    @objc(fractionOfDistanceThroughGlyphForPoint:inTextContainer:) func fractionOfDistanceThroughGlyph(for point: NSPoint, in container: NSTextContainer) -> CGFloat {
        var fraction: CGFloat = 0
        _ = glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: &fraction)
        return fraction
    }

    @objc(getLineFragmentInsertionPointsForCharacterAtIndex:alternatePositions:inDisplayOrder:positions:characterIndexes:)
    func getLineFragmentInsertionPoints(forCharacterAt charIndex: UInt, alternatePositions aFlag: Bool, inDisplayOrder dFlag: Bool,
                                        positions: UnsafeMutablePointer<CGFloat>?, characterIndexes charIndexes: UnsafeMutablePointer<UInt>?) -> UInt {
        var lineRange = NSRange()
        let rect = lineFragmentRect(forGlyphAt: charIndex, effectiveRange: &lineRange)
        guard lineRange.length > 0, let container = textContainer(forGlyphAt: charIndex, effectiveRange: nil) else { return 0 }
        let last = NSMaxRange(lineRange) - (lineEndsInBreak(lineRange) ? 1 : 0)
        var count = 0
        for index in lineRange.location...last {
            let x: CGFloat
            if index < NSMaxRange(lineRange) {
                x = rect.minX + location(forGlyphAt: UInt(index)).x + (lineFragmentUsedRect(forGlyphAt: UInt(index), effectiveRange: nil).minX - rect.minX)
            } else {
                x = boundingRect(forGlyphRange: NSRange(location: lineRange.location, length: index - lineRange.location), in: container).maxX
            }
            positions?[count] = x
            charIndexes?[count] = UInt(index)
            count += 1
        }
        return UInt(count)
    }

    @objc(enumerateLineFragmentsForGlyphRange:usingBlock:)
    func enumerateLineFragments(forGlyphRange glyphRange: NSRange, using block: @escaping (NSRect, NSRect, NSTextContainer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var glyph = glyphRange.location
        let end = min(NSMaxRange(glyphRange), Int(numberOfGlyphs))
        var stop: ObjCBool = false
        while glyph < end && !stop.boolValue {
            var lineRange = NSRange()
            let rect = lineFragmentRect(forGlyphAt: UInt(glyph), effectiveRange: &lineRange)
            guard lineRange.length > 0, let container = textContainer(forGlyphAt: UInt(glyph), effectiveRange: nil) else { break }
            let used = lineFragmentUsedRect(forGlyphAt: UInt(glyph), effectiveRange: nil)
            block(rect, used, container, lineRange, &stop)
            glyph = NSMaxRange(lineRange)
        }
    }

    @objc(enumerateEnclosingRectsForGlyphRange:withinSelectedGlyphRange:inTextContainer:usingBlock:)
    func enumerateEnclosingRects(forGlyphRange glyphRange: NSRange, withinSelectedGlyphRange selectedRange: NSRange, in textContainer: NSTextContainer,
                                 using block: @escaping (NSRect, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop: ObjCBool = false
        for rect in enclosingRects(forGlyphRange: glyphRange, in: textContainer) {
            block(rect, &stop)
            if stop.boolValue { break }
        }
    }

    @objc(rectArrayForCharacterRange:withinSelectedCharacterRange:inTextContainer:rectCount:)
    func rectArray(forCharacterRange charRange: NSRange, withinSelectedCharacterRange selCharRange: NSRange, in container: NSTextContainer, rectCount: UnsafeMutablePointer<UInt>) -> NSRectArray? {
        let list = enclosingRects(forGlyphRange: glyphRange(forCharacterRange: charRange, actualCharacterRange: nil), in: container)
        rectCount.pointee = UInt(list.count)
        return extras.handOut(list)
    }

    @objc(rectArrayForGlyphRange:withinSelectedGlyphRange:inTextContainer:rectCount:)
    func rectArray(forGlyphRange glyphRange: NSRange, withinSelectedGlyphRange selGlyphRange: NSRange, in container: NSTextContainer, rectCount: UnsafeMutablePointer<UInt>) -> NSRectArray? {
        let list = enclosingRects(forGlyphRange: glyphRange, in: container)
        rectCount.pointee = UInt(list.count)
        return extras.handOut(list)
    }

    // MARK: What a typesetter records

    @objc(setTextContainer:forGlyphRange:) func setTextContainer(_ container: NSTextContainer, forGlyphRange glyphRange: NSRange) {
        extras.containers.removeAll { NSIntersectionRange($0.range, glyphRange).length > 0 }
        extras.containers.append((glyphRange, container))
    }

    @objc(setLineFragmentRect:forGlyphRange:usedRect:) func setLineFragmentRect(_ fragmentRect: NSRect, forGlyphRange glyphRange: NSRange, usedRect: NSRect) {
        extras.lines.removeAll { NSIntersectionRange($0.range, glyphRange).length > 0 }
        extras.lines.append(RecordedLine(range: glyphRange, rect: fragmentRect, used: usedRect))
    }

    @objc(setExtraLineFragmentRect:usedRect:textContainer:) func setExtraLineFragmentRect(_ fragmentRect: NSRect, usedRect: NSRect, textContainer container: NSTextContainer) {
        extras.extraLine = (fragmentRect, usedRect, container)
    }

    @objc(setLocation:forStartOfGlyphRange:) func setLocation(_ location: NSPoint, forStartOfGlyphRange glyphRange: NSRange) {
        extras.locations[glyphRange.location] = location
    }

    @objc(setLocations:startingGlyphIndexes:count:forGlyphRange:)
    func setLocations(_ locations: NSPointArray, startingGlyphIndexes glyphIndexes: UnsafeMutablePointer<UInt>, count: UInt, forGlyphRange glyphRange: NSRange) {
        for i in 0..<Int(count) { extras.locations[Int(glyphIndexes[i])] = locations[i] }
    }

    // MARK: Text blocks

    @objc(setLayoutRect:forTextBlock:glyphRange:) func setLayoutRect(_ rect: NSRect, for block: NSTextBlock, glyphRange: NSRange) {
        extras.blockLayout.removeAll { $0.block == ObjectIdentifier(block) && $0.range == glyphRange }
        extras.blockLayout.append((ObjectIdentifier(block), glyphRange, rect))
    }

    @objc(setBoundsRect:forTextBlock:glyphRange:) func setBoundsRect(_ rect: NSRect, for block: NSTextBlock, glyphRange: NSRange) {
        extras.blockBounds.removeAll { $0.block == ObjectIdentifier(block) && $0.range == glyphRange }
        extras.blockBounds.append((ObjectIdentifier(block), glyphRange, rect))
    }

    @objc(layoutRectForTextBlock:glyphRange:) func layoutRect(for block: NSTextBlock, glyphRange: NSRange) -> NSRect {
        extras.blockLayout.last { $0.block == ObjectIdentifier(block) && $0.range == glyphRange }?.rect ?? .zero
    }

    @objc(boundsRectForTextBlock:glyphRange:) func boundsRect(for block: NSTextBlock, glyphRange: NSRange) -> NSRect {
        extras.blockBounds.last { $0.block == ObjectIdentifier(block) && $0.range == glyphRange }?.rect ?? .zero
    }

    @objc(layoutRectForTextBlock:atIndex:effectiveRange:) func layoutRect(for block: NSTextBlock, at index: UInt, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect {
        guard let found = extras.blockLayout.last(where: { $0.block == ObjectIdentifier(block) && NSLocationInRange(Int(index), $0.range) }) else {
            effectiveGlyphRange?.pointee = NSRange(location: NSNotFound, length: 0)
            return .zero
        }
        effectiveGlyphRange?.pointee = found.range
        return found.rect
    }

    @objc(boundsRectForTextBlock:atIndex:effectiveRange:) func boundsRect(for block: NSTextBlock, at index: UInt, effectiveRange effectiveGlyphRange: NSRangePointer?) -> NSRect {
        guard let found = extras.blockBounds.last(where: { $0.block == ObjectIdentifier(block) && NSLocationInRange(Int(index), $0.range) }) else {
            effectiveGlyphRange?.pointee = NSRange(location: NSNotFound, length: 0)
            return .zero
        }
        effectiveGlyphRange?.pointee = found.range
        return found.rect
    }

    // MARK: Temporary attributes

    @nonobjc private final var temporaryStore: NSMutableAttributedString { extras.temporaryAttributes(length: textStorage?.length ?? 0) }

    /// Clamps a range to the text.
    @nonobjc private final func clamped(_ range: NSRange) -> NSRange {
        NSIntersectionRange(range, NSRange(location: 0, length: textStorage?.length ?? 0))
    }

    @objc(temporaryAttributesAtCharacterIndex:effectiveRange:)
    func temporaryAttributes(atCharacterIndex index: UInt, effectiveRange effectiveCharRange: NSRangePointer?) -> [NSAttributedString.Key: Any] {
        let store = temporaryStore
        let charIndex = Int(index)
        guard charIndex < store.length else {
            effectiveCharRange?.pointee = NSRange(location: charIndex, length: 0)
            return [:]
        }
        return store.attributes(at: charIndex, effectiveRange: effectiveCharRange)
    }

    @objc(setTemporaryAttributes:forCharacterRange:) func setTemporaryAttributes(_ attrs: [NSAttributedString.Key: Any], forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.setAttributes(attrs, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @objc(addTemporaryAttributes:forCharacterRange:) func addTemporaryAttributes(_ attrs: [NSAttributedString.Key: Any], forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.addAttributes(attrs, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @objc(addTemporaryAttribute:value:forCharacterRange:) func addTemporaryAttribute(_ attrName: NSAttributedString.Key, value: Any, forCharacterRange charRange: NSRange) {
        addTemporaryAttributes([attrName: value], forCharacterRange: charRange)
    }

    @objc(removeTemporaryAttribute:forCharacterRange:) func removeTemporaryAttribute(_ attrName: NSAttributedString.Key, forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.removeAttribute(attrName, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @objc(temporaryAttribute:atCharacterIndex:effectiveRange:)
    func temporaryAttribute(_ attrName: NSAttributedString.Key, atCharacterIndex index: UInt, effectiveRange range: NSRangePointer?) -> Any? {
        let store = temporaryStore
        let location = Int(index)
        guard location < store.length else { return nil }
        return store.attribute(attrName, at: location, effectiveRange: range)
    }

    @objc(temporaryAttribute:atCharacterIndex:longestEffectiveRange:inRange:)
    func temporaryAttribute(_ attrName: NSAttributedString.Key, atCharacterIndex index: UInt, longestEffectiveRange range: NSRangePointer?, in rangeLimit: NSRange) -> Any? {
        let store = temporaryStore
        let location = Int(index)
        guard location < store.length else { return nil }
        return store.attribute(attrName, at: location, longestEffectiveRange: range, in: NSIntersectionRange(rangeLimit, NSRange(location: 0, length: store.length)))
    }

    @objc(temporaryAttributesAtCharacterIndex:longestEffectiveRange:inRange:)
    func temporaryAttributes(atCharacterIndex index: UInt, longestEffectiveRange range: NSRangePointer?, in rangeLimit: NSRange) -> [NSAttributedString.Key: Any] {
        let store = temporaryStore
        let location = Int(index)
        guard location < store.length else { return [:] }
        return store.attributes(at: location, longestEffectiveRange: range, in: NSIntersectionRange(rangeLimit, NSRange(location: 0, length: store.length)))
    }

    // MARK: Rulers and responders

    /// QUIRK: the indent markers come first, head then tail then first line, each at its indent plus the container's padding (the tail at the container's width less the padding when the indent is 0), followed by one marker for each tab stop; observed on macOS 27.0.1 with a 100 point wide text view, pinned by LayoutManagerGlyphTests.
    @objc(rulerMarkersForTextView:paragraphStyle:ruler:) func rulerMarkers(for view: NSTextView, paragraphStyle style: NSParagraphStyle, ruler: NSRulerView) -> [NSRulerMarker] {
        let padding = view.textContainer?.lineFragmentPadding ?? 0
        let width = view.textContainer?.size.width ?? view.bounds.width
        let origin = view.textContainerOrigin.x + padding
        func marker(_ at: CGFloat, _ image: NSImage, _ object: AnyObject, removable: Bool) -> NSRulerMarker {
            let made = NSRulerMarker(rulerView: ruler, markerLocation: at, image: image, imageOrigin: NSPoint(x: image.size.width / 2, y: 0))
            made.representedObject = object as? NSCopying & NSObjectProtocol
            made.isMovable = true
            made.isRemovable = removable
            return made
        }
        let indent = NSImage(size: NSSize(width: 9, height: 6)), first = NSImage(size: NSSize(width: 9, height: 10)), tab = NSImage(size: NSSize(width: 6, height: 9))
        let tail = style.tailIndent > 0 ? origin + style.tailIndent : view.textContainerOrigin.x + width - padding + style.tailIndent
        var result = [marker(origin + style.headIndent, indent, "NSHeadIndentRulerMarkerTag" as NSString, removable: false),
                      marker(tail, indent, "NSTailIndentRulerMarkerTag" as NSString, removable: false),
                      marker(origin + style.firstLineHeadIndent, first, "NSFirstLineHeadIndentRulerMarkerTag" as NSString, removable: false)]
        for stop in style.tabStops {
            result.append(marker(origin + stop.location, tab, NSNumber(value: Double(stop.location)), removable: true))
        }
        return result
    }

    /// A box that holds the ruler's controls.
    @objc(rulerAccessoryViewForTextView:paragraphStyle:ruler:enabled:)
    func rulerAccessoryView(for view: NSTextView, paragraphStyle style: NSParagraphStyle, ruler: NSRulerView, enabled isEnabled: Bool) -> NSView? {
        let box = NSBox(frame: NSRect(x: 0, y: 0, width: max(ruler.bounds.width, 1), height: 32))
        box.boxType = .custom
        box.borderWidth = 0
        box.titlePosition = .noTitle
        return box
    }

    @objc(layoutManagerOwnsFirstResponderInWindow:) func layoutManagerOwnsFirstResponder(in window: NSWindow) -> Bool {
        guard let view = window.firstResponder as? NSTextView else { return false }
        return view.layoutManager === self
    }

    // MARK: Drawing

    @objc(showCGGlyphs:positions:count:font:textMatrix:attributes:inContext:)
    func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<CGPoint>, count glyphCount: Int, font: NSFont, textMatrix: CGAffineTransform,
                      attributes: [NSAttributedString.Key: Any], in CGContext: CGContext) {
        guard glyphCount > 0 else { return }
        CGContext.saveGState()
        CGContext.setFillColor((attributes[.foregroundColor] as? NSColor ?? NSColor.black).cgColor)
        CGContext.textMatrix = textMatrix
        CTFontDrawGlyphs(coreTextFont(font), glyphs, positions, glyphCount, CGContext)
        CGContext.restoreGState()
    }

    @objc(showCGGlyphs:positions:count:font:matrix:attributes:inContext:)
    func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<NSPoint>, count glyphCount: UInt, font: NSFont, matrix textMatrix: AffineTransform,
                      attributes: [NSAttributedString.Key: Any], in graphicsContext: NSGraphicsContext) {
        let m = textMatrix
        showCGGlyphs(glyphs, positions: positions, count: Int(glyphCount), font: font,
                     textMatrix: CGAffineTransform(a: m.m11, b: m.m12, c: m.m21, d: m.m22, tx: m.tX, ty: m.tY), attributes: attributes, in: graphicsContext.cgContext)
    }

    @objc(showPackedGlyphs:length:glyphRange:atPoint:font:color:printingAdjustment:)
    func showPackedGlyphs(_ glyphs: UnsafeMutablePointer<CChar>, length glyphLen: UInt, glyphRange: NSRange, at point: NSPoint, font: NSFont, color: NSColor, printingAdjustment: NSSize) {
        guard let context = NSGraphicsContext.current, glyphLen >= 2 else { return }
        let count = Int(glyphLen) / 2
        let face = coreTextFont(font)
        var list = [CGGlyph](repeating: 0, count: count)
        for i in 0..<count { list[i] = CGGlyph(UInt8(bitPattern: glyphs[2 * i])) << 8 | CGGlyph(UInt8(bitPattern: glyphs[2 * i + 1])) }
        var advances = [CGSize](repeating: .zero, count: count)
        CTFontGetAdvancesForGlyphs(face, .horizontal, list, &advances, count)
        var x: CGFloat = 0
        let positions = advances.map { advance -> CGPoint in defer { x += advance.width + printingAdjustment.width }; return CGPoint(x: x, y: 0) }
        _ = context
        upright(at: point) { inner in
            self.showCGGlyphs(list, positions: positions, count: count, font: font, textMatrix: .identity, attributes: [.foregroundColor: color], in: inner.cgContext)
        }
    }

    @objc(fillBackgroundRectArray:count:forCharacterRange:color:)
    func fillBackgroundRectArray(_ rectArray: UnsafePointer<NSRect>, count rectCount: UInt, forCharacterRange charRange: NSRange, color: NSColor) {
        guard let context = NSGraphicsContext.current else { return }
        context.cgContext.setFillColor(color.cgColor)
        for i in 0..<Int(rectCount) { context.cgContext.fill(rectArray[i]) }
    }

    /// The left and right of the glyphs in their line, in the container.
    @nonobjc private final func span(of glyphRange: NSRange, lineGlyphRange: NSRange) -> (left: CGFloat, right: CGFloat)? {
        guard let container = textContainer(forGlyphAt: UInt(glyphRange.location), effectiveRange: nil) else { return nil }
        var part = NSIntersectionRange(glyphRange, lineGlyphRange)
        if lineEndsInBreak(lineGlyphRange), NSMaxRange(part) == NSMaxRange(lineGlyphRange) { part.length = max(part.length - 1, 0) }
        guard part.length > 0 else { return nil }
        let box = boundingRect(forGlyphRange: part, in: container)
        return (box.minX, box.minX + boundingRect(forGlyphRange: part, in: container).width)
    }

    /// The font of the first glyph of the range.
    @nonobjc private final func font(at glyphIndex: Int) -> NSFont {
        let index = characterIndexForGlyph(at: UInt(glyphIndex))
        return textStorage?.attribute(.font, at: Int(index), effectiveRange: nil) as? NSFont ?? NSFont.userFont(ofSize: 12)!
    }

    /// Draws a rule along the glyphs, `drop` below the baseline, in the color of the attribute or the text.
    @nonobjc private final func drawRule(_ style: NSUnderlineStyle, colorKey: NSAttributedString.Key, glyphRange: NSRange, baselineOffset: CGFloat, drop: CGFloat,
                                         lineRect: NSRect, lineGlyphRange: NSRange, origin: NSPoint) {
        guard style.rawValue != 0, let span = span(of: glyphRange, lineGlyphRange: lineGlyphRange), let storage = textStorage else { return }
        let index = Int(characterIndexForGlyph(at: UInt(glyphRange.location)))
        let face = coreTextFont(font(at: glyphRange.location))
        let color = (storage.attribute(colorKey, at: index, effectiveRange: nil) as? NSColor ?? storage.attribute(.foregroundColor, at: index, effectiveRange: nil) as? NSColor ?? .black).cgColor
        let thickness = max(CTFontGetUnderlineThickness(face), 0.5)
        let baseline = lineRect.minY + baselineOffset
        upright(at: NSPoint(x: origin.x, y: origin.y)) { inner in
            rule(inner.cgContext, style: style.rawValue, color: color, x: span.left, top: -(baseline + drop), width: span.right - span.left, thickness: thickness)
        }
    }

    @objc(drawUnderlineForGlyphRange:underlineType:baselineOffset:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func drawUnderline(forGlyphRange glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: NSRect,
                       lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) {
        let face = coreTextFont(font(at: glyphRange.location))
        drawRule(underlineVal, colorKey: .underlineColor, glyphRange: glyphRange, baselineOffset: baselineOffset, drop: (-CTFontGetUnderlinePosition(face)).rounded(.up),
                 lineRect: lineRect, lineGlyphRange: lineGlyphRange, origin: containerOrigin)
    }

    @objc(underlineGlyphRange:underlineType:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func underlineGlyphRange(_ glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange,
                             containerOrigin: NSPoint) {
        drawUnderline(forGlyphRange: glyphRange, underlineType: underlineVal, baselineOffset: location(forGlyphAt: UInt(glyphRange.location)).y, lineFragmentRect: lineRect,
                      lineFragmentGlyphRange: lineGlyphRange, containerOrigin: containerOrigin)
    }

    @objc(drawStrikethroughForGlyphRange:strikethroughType:baselineOffset:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func drawStrikethrough(forGlyphRange glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: NSRect,
                           lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: NSPoint) {
        let face = coreTextFont(font(at: glyphRange.location))
        drawRule(strikethroughVal, colorKey: .strikethroughColor, glyphRange: glyphRange, baselineOffset: baselineOffset, drop: -(CTFontGetXHeight(face) / 2).rounded(.up),
                 lineRect: lineRect, lineGlyphRange: lineGlyphRange, origin: containerOrigin)
    }

    @objc(strikethroughGlyphRange:strikethroughType:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func strikethroughGlyphRange(_ glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, lineFragmentRect lineRect: NSRect, lineFragmentGlyphRange lineGlyphRange: NSRange,
                                 containerOrigin: NSPoint) {
        drawStrikethrough(forGlyphRange: glyphRange, strikethroughType: strikethroughVal, baselineOffset: location(forGlyphAt: UInt(glyphRange.location)).y, lineFragmentRect: lineRect,
                          lineFragmentGlyphRange: lineGlyphRange, containerOrigin: containerOrigin)
    }

    @objc(showAttachmentCell:inRect:characterIndex:) func showAttachmentCell(_ cell: NSCell, in rect: NSRect, characterIndex index: UInt) {
        if let attachmentCell = cell as? NSTextAttachmentCell {
            attachmentCell.draw(withFrame: rect, in: firstTextView, characterIndex: index, layoutManager: self)
        } else if let view = firstTextView {
            cell.draw(withFrame: rect, in: view)
        }
    }

    // MARK: Invalidation, deprecated forms

    @objc(invalidateLayoutForCharacterRange:isSoft:actualCharacterRange:)
    func invalidateLayout(forCharacterRange charRange: NSRange, isSoft flag: Bool, actualCharacterRange actualCharRange: NSRangePointer?) {
        invalidateLayout(forCharacterRange: charRange, actualCharacterRange: actualCharRange)
    }

    @objc(textStorage:edited:range:changeInLength:invalidatedRange:)
    func textStorage(_ str: NSTextStorage, edited editedMask: UInt, range newCharRange: NSRange, changeInLength delta: Int, invalidatedRange invalidatedCharRange: NSRange) {
        processEditing(for: str, edited: NSTextStorageEditActions(rawValue: editedMask), range: newCharRange, changeInLength: delta, invalidatedRange: invalidatedCharRange)
    }
}
#endif
