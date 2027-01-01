import Foundation
import CoreGraphics
import UIFoundation

// Paragraph styles and tab stops, as the system's on macOS 27.0 and Mac Catalyst 27.0.

/// The alignment numbers of this ABI: the Intel Mac numbers right before center, the rest center before right.
#if arch(x86_64) && (os(macOS) || targetEnvironment(macCatalyst))
private let rightAlignment = 1, centerAlignment = 2
#else
private let centerAlignment = 1, rightAlignment = 2
#endif
private let leftAlignment = 0, justifiedAlignment = 3, naturalAlignment = 4

func runParagraphStyleTests() {
    defaults()
    values()
    tabStops()
    tightening()
    listsAndBlocks()
    styleArchives()
    tabArchives()
}

private func defaults() {
    let style = NSParagraphStyle.default
    check(style.alignment == naturalAlignment && style.lineBreakMode == 0 && style.baseWritingDirection == -1, "the default style is natural, wraps by word and has no direction")
    check(style.lineSpacing == 0 && style.paragraphSpacing == 0 && style.paragraphSpacingBefore == 0 && style.headIndent == 0 && style.tailIndent == 0
            && style.firstLineHeadIndent == 0 && style.minimumLineHeight == 0 && style.maximumLineHeight == 0 && style.lineHeightMultiple == 0
            && style.defaultTabInterval == 0 && style.hyphenationFactor == 0, "the default style's numbers are 0")
    check(style.allowsDefaultTighteningForTruncation && !style.usesDefaultHyphenation && style.lineBreakStrategy == 0 && style.headerLevel == 0,
          "the default style allows tightening and has no strategy or heading level")
    // 0.05 in a UIKit process and 0 in an AppKit one.
    let factor: Float = ProcessInfo.processInfo.isMacCatalystApp ? 0.05 : 0
    check(style.tighteningFactorForTruncation == factor, "the default tightening factor is \(factor) here: \(style.tighteningFactorForTruncation)")
    let stops = style.tabStops ?? []
    check(stops.map(\.location) == (1...12).map { CGFloat($0 * 28) } && stops.allSatisfy { $0.alignment == leftAlignment && $0.options.isEmpty },
          "the default stops are twelve left stops 28 points apart")
    check(style.textLists.isEmpty && style.textBlocks.isEmpty, "the default style is in no list and no block")
    check(NSParagraphStyle().isEqual(style) && NSMutableParagraphStyle().isEqual(style), "new styles equal the default one")
    check(NSParagraphStyle.defaultWritingDirection(forLanguage: "ar") == 1 && NSParagraphStyle.defaultWritingDirection(forLanguage: "en") == 0,
          "Arabic is written right to left and English left to right")
}

private func values() {
    let style = NSMutableParagraphStyle()
    style.alignment = centerAlignment
    style.lineSpacing = 3
    style.headIndent = 7
    style.lineBreakMode = 4
    style.baseWritingDirection = 1
    style.hyphenationFactor = 0.5
    style.lineBreakStrategy = 1
    style.headerLevel = 2
    style.tighteningFactorForTruncation = 0.2
    check(style.alignment == centerAlignment && style.lineSpacing == 3 && style.headIndent == 7 && style.lineBreakMode == 4 && style.baseWritingDirection == 1
            && style.hyphenationFactor == 0.5 && style.lineBreakStrategy == 1 && style.headerLevel == 2 && style.tighteningFactorForTruncation == 0.2,
          "a mutable style keeps what it is given")
    let copy = style.copy() as? NSParagraphStyle
    check(copy != nil && !(copy is NSMutableParagraphStyle) && copy?.isEqual(style) == true && copy?.hash == style.hash, "a mutable style's copy is immutable and equal")
    let fixed = NSParagraphStyle()
    check(fixed.copy() as AnyObject === fixed, "an immutable style is its own copy")
    let mutable = fixed.mutableCopy() as? NSMutableParagraphStyle
    check(mutable != nil && mutable?.isEqual(fixed) == true, "a mutable copy has the same values")
    mutable?.setParagraphStyle(style)
    // The style is then not equal to the one it took the values of, though every value reads the same: see listsAndBlocks().
    check(mutable?.isEqual(style) == false, "a style that took another's values is not equal to it")
    check(mutable?.alignment == centerAlignment && mutable?.lineSpacing == 3 && mutable?.headIndent == 7 && mutable?.lineBreakMode == 4
            && mutable?.baseWritingDirection == 1 && mutable?.hyphenationFactor == 0.5 && mutable?.lineBreakStrategy == 1 && mutable?.headerLevel == 2
            && mutable?.tighteningFactorForTruncation == 0.2 && mutable?.isEqual(fixed) == false, "a style takes another's values")
    style.lineSpacing = 4
    check(copy?.isEqual(style) == false, "styles that differ in one value are not equal")
}

private func tabStops() {
    let style = NSMutableParagraphStyle()
    let right = NSTextTab(textAlignment: rightAlignment, location: 50, options: [:])
    style.addTabStop(right)
    let stops = style.tabStops ?? []
    check(stops.count == 13 && stops[1] === right && stops[0].location == 28 && stops[2].location == 56, "an added stop lands among the others by its location")
    style.removeTabStop(NSTextTab(textAlignment: rightAlignment, location: 50, options: [:]))
    check(style.tabStops.count == 12, "a stop equal to one of the style's is removed")
    let later = NSTextTab(textAlignment: leftAlignment, location: 90, options: [:]), sooner = NSTextTab(textAlignment: leftAlignment, location: 10, options: [:])
    style.tabStops = [later, sooner]
    check((style.tabStops as [NSTextTab]?).map { $0.count == 2 && $0[0] === later && $0[1] === sooner } == true, "stops set together keep their order")
    style.tabStops = []
    check(style.tabStops.isEmpty, "an empty list leaves no stops")
    style.tabStops = nil
    check(style.tabStops.count == 12, "nil brings the default stops back")

    check(right.alignment == rightAlignment && right.location == 50 && right.options.isEmpty && right.tabStopType == 1, "a right stop is of the right type")
    check(right.copy() as AnyObject === right, "a tab stop is its own copy")
    check(!right.isEqual(NSTextTab(textAlignment: centerAlignment, location: 50, options: [:])) && !right.isEqual(NSTextTab(textAlignment: rightAlignment, location: 51, options: [:])),
          "stops that differ in alignment or location are not equal")
    let keyed = { (key: String, value: String) in NSTextTab(textAlignment: leftAlignment, location: 5, options: [key: value]) }
    check(keyed("k", "v").isEqual(keyed("k", "v")) && keyed("k", "v").hash == keyed("k", "v").hash, "stops with the same options are equal")
    check(!keyed("k", "v").isEqual(keyed("z", "w")) && !keyed("k", "v").isEqual(keyed("k", "x")) && !keyed("k", "v").isEqual(NSTextTab(textAlignment: leftAlignment, location: 5, options: [:])),
          "stops that differ in an option's key or value, or in having options, are not equal")
    style.tabStops = [keyed("k", "v")]
    style.removeTabStop(keyed("z", "w"))
    check(style.tabStops.count == 1, "a stop with other options is not removed")
    style.removeTabStop(keyed("k", "v"))
    check(style.tabStops.isEmpty, "a stop with the same options is removed")
    let typed = (0...3).map { NSTextTab(type: UInt($0), location: 30) }
    check(typed.map(\.alignment) == [leftAlignment, rightAlignment, centerAlignment, naturalAlignment], "the old types are left, right, center and, for a decimal stop, natural")
    check(typed.map(\.tabStopType) == [0, 1, 2, 3], "a stop made of a type has it")
    check(typed[3].options["NSTabColumnTerminatorsAttributeName"] is CharacterSet && typed[0].options.isEmpty, "only a decimal stop has column terminators")
    check(NSTextTab(textAlignment: rightAlignment, location: 1, options: ["NSTabColumnTerminatorsAttributeName": CharacterSet(charactersIn: ".")]).tabStopType == 1,
          "a right stop with column terminators is still a right stop")
    check(NSTextTab(textAlignment: justifiedAlignment, location: 1, options: [:]).tabStopType == 0 && NSTextTab(textAlignment: naturalAlignment, location: 1, options: [:]).tabStopType == 0,
          "justified and natural stops are of the left type")
    check(NSTextTab.columnTerminators(for: Locale(identifier: "en_US")).contains(".") && NSTextTab.columnTerminators(for: Locale(identifier: "de_DE")).contains(","),
          "a locale's column terminators are its decimal separator")
}

/// A new style, changed.
private func made(_ change: (NSMutableParagraphStyle) -> Void) -> NSMutableParagraphStyle {
    let style = NSMutableParagraphStyle()
    change(style)
    return style
}

/// The tightening factor a style's archive holds, or nil when it holds none.
private func writtenFactor(_ style: NSParagraphStyle) -> Float? { (archived(style)["NSTighteningFactorForTruncation"] as? NSNumber)?.floatValue }

/// Whether a style's archive says it allows the default tightening.
private func writtenAllows(_ style: NSParagraphStyle) -> Bool { archived(style)["NSAllowsTighteningForTruncation"] as? Int == 1 }

// The tightening factor and the default tightening, as observed on macOS 27.0 and Mac Catalyst 27.0. The two
// differ in the factor a style has that was given none, 0 under AppKit and 0.05 under UIKit, and in that a
// factor of 0 under AppKit is not told from none.
private func tightening() {
    let uikit = ProcessInfo.processInfo.isMacCatalystApp
    let usual: Float = uikit ? 0.05 : 0
    let new = NSParagraphStyle()

    let off = made { $0.tighteningFactorForTruncation = 0 }
    check(!off.allowsDefaultTighteningForTruncation && off.tighteningFactorForTruncation == 0 && !off.isEqual(new), "a factor of 0 stops the default tightening")
    check(!writtenAllows(off) && writtenFactor(off) == (uikit ? 0 : nil), "a factor of 0 is written under UIKit only: \(String(describing: writtenFactor(off)))")
    let set = made { $0.tighteningFactorForTruncation = 0.2 }
    check(set.allowsDefaultTighteningForTruncation && writtenAllows(set) && writtenFactor(set) == 0.2 && !set.isEqual(new), "another factor leaves the default tightening and is written")
    check(set.isEqual(made { $0.tighteningFactorForTruncation = 0.2 }) && roundTrip(set)?.isEqual(set) == true && roundTrip(set)?.tighteningFactorForTruncation == 0.2,
          "styles with the same factor are equal, and the factor is read back")
    let copy = set.copy() as? NSParagraphStyle
    check(copy?.isEqual(set) == true && copy.flatMap(writtenFactor) == 0.2 && (copy?.mutableCopy() as? NSParagraphStyle).flatMap(writtenFactor) == 0.2, "copies keep the factor")
    let neither = made { $0.allowsDefaultTighteningForTruncation = false; $0.tighteningFactorForTruncation = 0.2 }
    check(!neither.allowsDefaultTighteningForTruncation && !writtenAllows(neither) && writtenFactor(neither) == 0.2 && !neither.isEqual(set), "a factor does not bring the default tightening back")
    let again = made { $0.tighteningFactorForTruncation = 0; $0.allowsDefaultTighteningForTruncation = true }
    check(again.allowsDefaultTighteningForTruncation && again.tighteningFactorForTruncation == 0 && writtenAllows(again), "the default tightening can be allowed again after a factor of 0")
    check(again.isEqual(new) == !uikit && writtenFactor(again) == (uikit ? 0 : nil), "the style is then a new one's equal under AppKit, where 0 is the factor of a new one")
    let same = made { $0.tighteningFactorForTruncation = $0.tighteningFactorForTruncation }
    check(same.tighteningFactorForTruncation == usual && same.allowsDefaultTighteningForTruncation == uikit && !same.isEqual(new) && writtenFactor(same) == (uikit ? usual : nil),
          "a style given the factor it has is not equal to a new one: \(String(describing: writtenFactor(same)))")
    let unallowed = made { $0.allowsDefaultTighteningForTruncation = false }
    check(unallowed.tighteningFactorForTruncation == usual && writtenFactor(unallowed) == nil && !writtenAllows(unallowed) && !unallowed.isEqual(new), "not allowing the default tightening leaves the factor")
    check(unallowed.isEqual(off) == !uikit, "under AppKit a factor of 0 and no default tightening are the same")
    check(made { $0.allowsDefaultTighteningForTruncation = false; $0.allowsDefaultTighteningForTruncation = true }.isEqual(new), "allowing it again gives a new style's equal")

    // Under UIKit the first of some values makes a style keep the usual factor as its own.
    let keeping: [(String, (NSMutableParagraphStyle) -> Void)] = [
        ("a paragraph spacing before", { $0.paragraphSpacingBefore = 2 }), ("a hyphenation factor", { $0.hyphenationFactor = 0.5 }),
        ("default hyphenation", { $0.usesDefaultHyphenation = true }), ("a heading level", { $0.headerLevel = 2 }), ("a line break strategy", { $0.lineBreakStrategy = 1 }),
        ("lists", { $0.textLists = [] }), ("blocks", { $0.textBlocks = [] })]
    for (name, change) in keeping {
        let style = made(change)
        check(writtenFactor(style) == (uikit ? usual : nil) && style.tighteningFactorForTruncation == usual && style.allowsDefaultTighteningForTruncation && roundTrip(style)?.isEqual(style) == true,
              "a style given \(name) writes the usual factor under UIKit: \(String(describing: writtenFactor(style)))")
    }
    let leaving: [(String, (NSMutableParagraphStyle) -> Void)] = [
        ("a line spacing", { $0.lineSpacing = 3 }), ("a paragraph spacing", { $0.paragraphSpacing = 3 }), ("an indent", { $0.headIndent = 3 }), ("a line height", { $0.minimumLineHeight = 3 }),
        ("a line break mode", { $0.lineBreakMode = 4 }), ("a direction", { $0.baseWritingDirection = 1 }), ("a tab interval", { $0.defaultTabInterval = 3 }), ("no stops", { $0.tabStops = [] }),
        ("no hyphenation factor", { $0.hyphenationFactor = 0 }), ("no paragraph spacing before", { $0.paragraphSpacingBefore = 0 }), ("no heading level", { $0.headerLevel = 0 }),
        ("no line break strategy", { $0.lineBreakStrategy = 0 }), ("no default hyphenation", { $0.usesDefaultHyphenation = false }), ("no lists", { $0.textLists = nil })]
    for (name, change) in leaving {
        check(writtenFactor(made(change)) == nil, "a style given \(name) writes no factor")
    }
    let back = made { $0.hyphenationFactor = 0.5; $0.hyphenationFactor = 0 }
    check(back.isEqual(new) == !uikit && writtenFactor(back) == (uikit ? usual : nil), "the factor a style came to keep stays when the value goes")
    check(writtenFactor(made { $0.tighteningFactorForTruncation = 0.2; $0.hyphenationFactor = 0.5 }) == 0.2, "a factor that was set is not replaced by the usual one")

    // Archives: the factor is the usual one when none is written, and a style read with one of the values above
    // and no factor keeps none, whatever it is given later.
    let none = unarchived(NSParagraphStyle.self) { _ in }
    check(none?.tighteningFactorForTruncation == usual && none.flatMap(writtenFactor) == nil, "an archive with no factor has the usual one, and writes none")
    let read = unarchived(NSParagraphStyle.self) { $0.encode(Float(0.3), forKey: "NSTighteningFactorForTruncation") }
    check(read?.tighteningFactorForTruncation == 0.3 && read?.allowsDefaultTighteningForTruncation == false && read.flatMap(writtenFactor) == 0.3, "an archive's factor is read, and written again")
    let both = unarchived(NSParagraphStyle.self) {
        $0.encode(Float(0), forKey: "NSTighteningFactorForTruncation")
        $0.encode(1, forKey: "NSAllowsTighteningForTruncation")
    }
    check(both?.tighteningFactorForTruncation == 0 && both?.allowsDefaultTighteningForTruncation == true && both.flatMap(writtenFactor) == (uikit ? 0 : nil),
          "an archive's factor of 0 leaves the default tightening it allows")
    let plain = unarchived(NSParagraphStyle.self) { _ in }?.mutableCopy() as? NSMutableParagraphStyle
    plain?.hyphenationFactor = 0.7
    check(plain.flatMap(writtenFactor) == (uikit ? usual : nil), "a style read with none of the values comes to keep the usual factor as a new one does")
    let hyphenated = unarchived(NSParagraphStyle.self) { $0.encode(Float(0.5), forKey: "NSHyphenationFactor") }?.mutableCopy() as? NSMutableParagraphStyle
    check(hyphenated?.hyphenationFactor == 0.5 && hyphenated.flatMap(writtenFactor) == nil, "a style read with a hyphenation factor and no tightening factor writes none")
    hyphenated?.hyphenationFactor = 0.7
    hyphenated?.lineBreakStrategy = 1
    check(hyphenated.flatMap(writtenFactor) == nil, "and writes none when it is given other values")
}

// The arrays of lists and blocks, as observed on macOS 27.0 and Mac Catalyst 27.0.
private func listsAndBlocks() {
    let uikit = ProcessInfo.processInfo.isMacCatalystApp
    let new = NSParagraphStyle()
    let listed = made { $0.textLists = [] }
    check(listed.textLists.isEmpty && archived(listed)["NSTextLists"] != nil && archived(new)["NSTextLists"] == nil, "an empty array of lists is written, and a new style writes none")
    check(listed.isEqual(new) == !uikit, "no lists are a new style's, but for the factor a UIKit style then keeps")
    let blocked = made { $0.textBlocks = [] }
    check(blocked.textBlocks.isEmpty && archived(blocked)["NSTextBlocks"] != nil && !blocked.isEqual(new) && !blocked.isEqual(listed), "a style given no blocks is not equal to one given no array")
    check(blocked.isEqual(made { $0.textBlocks = [] }) && roundTrip(blocked)?.isEqual(blocked) == true && archived(roundTrip(blocked) ?? new)["NSTextBlocks"] != nil,
          "styles given no blocks are equal, and the empty array is read back")
    let both = made { $0.textLists = []; $0.textBlocks = [] }
    check(both.isEqual(blocked), "lists given as none change no equality")
    let cleared = made { $0.textBlocks = []; $0.textBlocks = nil }
    check(cleared.textBlocks.isEmpty && archived(cleared)["NSTextBlocks"] == nil && cleared.isEqual(new) == !uikit, "nil takes the array of blocks away")
    let taken = NSMutableParagraphStyle()
    taken.setParagraphStyle(new)
    check(archived(taken)["NSTextLists"] != nil && archived(taken)["NSTextBlocks"] != nil && !taken.isEqual(new) && taken.isEqual(both),
          "a style that took a new one's values has empty arrays of lists and blocks")
    let source = made { $0.textLists = []; $0.textBlocks = []; $0.tighteningFactorForTruncation = 0.2; $0.lineSpacing = 3 }
    taken.setParagraphStyle(source)
    check(taken.isEqual(source) && taken.lineSpacing == 3 && taken.tighteningFactorForTruncation == 0.2, "and is equal to a style that has both arrays")
}

private func styleArchives() {
    var keys = archived(NSParagraphStyle())
    check(Set(keys.keys) == ["NSAlignment", "NSAllowsTighteningForTruncation", "NSTabStops"], "a default style writes three keys: \(keys.keys.sorted())")
    check(keys["NSAlignment"] as? Int == 4 && keys["NSAllowsTighteningForTruncation"] as? Int == 1 && keys["NSTabStops"] is NSNull,
          "a default style writes the natural alignment, the tightening and no stops")

    let style = NSMutableParagraphStyle()
    style.alignment = leftAlignment
    keys = archived(style)
    check(keys["NSAlignment"] == nil, "a left alignment is not written")
    for (alignment, number) in [(rightAlignment, 1), (centerAlignment, 2), (justifiedAlignment, 3), (naturalAlignment, 4)] {
        style.alignment = alignment
        check(archived(style)["NSAlignment"] as? Int == number, "alignment \(alignment) is written as \(number)")
    }
    for (direction, number) in [(-1, nil), (0, 1), (1, 2)] as [(Int, Int?)] {
        style.baseWritingDirection = direction
        check(archived(style)["NSWritingDirection"] as? Int == number, "direction \(direction) is written as \(String(describing: number))")
    }
    style.allowsDefaultTighteningForTruncation = false
    check(archived(style)["NSAllowsTighteningForTruncation"] == nil, "no tightening is not written")
    style.lineSpacing = 3
    style.headIndent = 7
    style.hyphenationFactor = 0.5
    style.lineBreakStrategy = 1
    style.lineBreakMode = 4
    style.tabStops = [NSTextTab(textAlignment: leftAlignment, location: 40, options: [:])]
    keys = archived(style)
    check(keys["NSLineSpacing"] as? Double == 3 && keys["NSHeadIndent"] as? Double == 7 && keys["NSHyphenationFactor"] as? Double == 0.5
            && keys["NSLineBreakStrategy"] as? Int == 1 && keys["NSLineBreakMode"] as? Int == 4 && keys["NSTabStops"] is [String: Any],
          "the values that are set are written under their keys: \(keys.keys.sorted())")
    check(keys["NSParagraphSpacing"] == nil && keys["NSTailIndent"] == nil && keys["NSMinLineHeight"] == nil && keys["NSHeaderLevel"] == nil, "numbers that are 0 are not written")
    check(roundTrip(style)?.isEqual(style) == true, "a style reads back equal")
    check(roundTrip(NSParagraphStyle())?.isEqual(NSParagraphStyle.default) == true, "the default style reads back equal")

    let empty = unarchived(NSParagraphStyle.self) { _ in }
    check(empty?.alignment == leftAlignment && empty?.baseWritingDirection == -1 && empty?.allowsDefaultTighteningForTruncation == false && empty?.tabStops.count == 12,
          "an archive with no keys is a left-aligned style with no tightening and the default stops")
    let odd = unarchived(NSParagraphStyle.self) {
        $0.encode(2, forKey: "NSWritingDirection")
        $0.encode(17, forKey: "NSAlignment")
        $0.encode(NSArray(), forKey: "NSTabStops")
    }
    check(odd?.baseWritingDirection == 1 && odd?.alignment == rightAlignment && odd?.tabStops.isEmpty == true, "only the alignment's low four bits count, and an empty list of stops is kept")
    let unknown = unarchived(NSParagraphStyle.self) {
        $0.encode(5, forKey: "NSWritingDirection")
        $0.encode(5, forKey: "NSAlignment")
        $0.encode(1, forKey: "NSParagraphStyle.LineBreakStrategy")
    }
    check(unknown?.baseWritingDirection == 0 && unknown?.alignment == 5 && unknown?.lineBreakStrategy == 0,
          "an unknown direction reads as left to right, an unknown alignment is kept, and the strategy has one key only")
}

private func tabArchives() {
    var keys = archived(NSTextTab(textAlignment: leftAlignment, location: 40, options: [:]))
    check(Set(keys.keys) == ["NSLocation", "NSTabOptions"] && keys["NSLocation"] as? Double == 40, "a left stop writes its location and its options: \(keys.keys.sorted())")
    for (alignment, number, type) in [(rightAlignment, 1, 1), (centerAlignment, 2, 2), (justifiedAlignment, 3, nil), (naturalAlignment, 4, nil)] as [(Int, Int, Int?)] {
        keys = archived(NSTextTab(textAlignment: alignment, location: 40, options: [:]))
        check(keys["NSTextAlignment"] as? Int == number && keys["NSType"] as? Int == type, "a stop of alignment \(alignment) writes \(number) and the type \(String(describing: type))")
    }
    keys = archived(NSTextTab(type: 3, location: 30))
    check(keys["NSTextAlignment"] as? Int == 4 && keys["NSType"] as? Int == 3, "a decimal stop writes the natural alignment and the type 3")
    let decimal = roundTrip(NSTextTab(type: 3, location: 30))
    check(decimal?.tabStopType == 3 && decimal?.alignment == naturalAlignment && decimal?.options.count == 1, "a decimal stop reads back as one")

    let old = unarchived(NSTextTab.self) {
        $0.encode(9.0, forKey: "NSLocation")
        $0.encode(["k": "v"] as NSDictionary, forKey: "NSTabOptions")
        $0.encode(3, forKey: "NSType")
    }
    check(old?.location == 9 && old?.options.count == 1 && old?.alignment == naturalAlignment && old?.tabStopType == 3, "the old type alone gives the alignment")
    let both = unarchived(NSTextTab.self) {
        $0.encode(17, forKey: "NSTextAlignment")
        $0.encode(2, forKey: "NSType")
    }
    check(both?.alignment == rightAlignment, "with both keys the alignment's wins, by its low four bits")
    let other = unarchived(NSTextTab.self) { $0.encode(["k": "v"] as NSDictionary, forKey: "NSOptions") }
    check(other?.options.isEmpty == true, "the options have one key only")
}

/// What styles and tab stops print for themselves.
func runParagraphDescriptionTests() {
    func stop(_ alignment: Int, _ location: CGFloat) -> NSTextTab { NSTextTab(textAlignment: alignment, location: location, options: [:]) }
    for (alignment, text) in [(leftAlignment, "28.25L"), (centerAlignment, "28.25C"), (rightAlignment, "28.25R"), (justifiedAlignment, "28.25J"), (naturalAlignment, "28.25N")] {
        check(stop(alignment, 28.25).description == text, "a stop is described as \(text): \(stop(alignment, 28.25))")
    }
    check(stop(leftAlignment, 1 / 3).description == "0.333333L", "a location has six digits: \(stop(leftAlignment, 1 / 3))")
    let option = NSTextTab(textAlignment: rightAlignment, location: 20, options: ["k": "v"])
    check(option.description == "20R{\n    k = v;\n}", "a stop's options follow: \(option)")
    check(NSTextTab(type: 3, location: 7.5).description.hasPrefix("7.5D{\n    NSTabColumnTerminatorsAttributeName = "), "a decimal stop is D: \(NSTextTab(type: 3, location: 7.5))")

    let style = NSMutableParagraphStyle()
    func text(_ start: String, _ stops: String, _ rest: String) -> String {
        "Alignment \(start), Tabs (\n\(stops)), \(rest)PresentationIntents (\n) ListIntentOrdinal 0 CodeBlockIntentLanguageHint ''"
    }
    func expect(_ style: NSParagraphStyle, _ text: String) { check(style.description == text, "QUIRK: a style is described as \(text) (here: \(style))") }
    let plain = "ParagraphSpacing 0, ParagraphSpacingBefore 0, HeadIndent 0, TailIndent 0, FirstLineHeadIndent 0, LineHeight 0/0, LineHeightMultiple 0"
    let stops = (1...12).map { "    \($0 * 28)L" }.joined(separator: ",\n") + "\n"
    let all = "Natural, LineSpacing 0, \(plain) LineBreakMode WordWrapping"
    let after = "DefaultTabInterval 0, Blocks (\n), Lists (\n), BaseWritingDirection Natural, HyphenationFactor 0, TighteningForTruncation YES, HeaderLevel 0 LineBreakStrategy 0 "
    expect(NSParagraphStyle.default, text(all, stops, after))
    expect(style, text(all, stops, after))

    style.tabStops = []
    let directions = ["LeftToRight", "RightToLeft", "Natural"], modes = ["WordWrapping", "CharWrapping", "Clipping", "TruncatingHead", "TruncatingTail", "TruncatingMiddle"]
    for (number, name) in modes.enumerated() {
        style.lineBreakMode = UInt(number)
        check(style.description.contains(" LineBreakMode \(name), Tabs (\n), "), "the line break mode \(number) is \(name)")
    }
    for (number, name) in [(0, directions[0]), (1, directions[1]), (-1, directions[2])] {
        style.baseWritingDirection = number
        check(style.description.contains(" BaseWritingDirection \(name), "), "the direction \(number) is \(name)")
    }
    style.alignment = centerAlignment
    style.lineSpacing = 1.5
    style.paragraphSpacing = 2
    style.paragraphSpacingBefore = 3
    style.headIndent = 4
    style.tailIndent = -5
    style.firstLineHeadIndent = 6
    style.minimumLineHeight = 7
    style.maximumLineHeight = 1_234_567.5
    style.lineHeightMultiple = 9.25
    style.hyphenationFactor = 0.5
    style.defaultTabInterval = 11
    style.allowsDefaultTighteningForTruncation = false
    style.lineBreakStrategy = 0xFFFF
    style.usesDefaultHyphenation = true
    expect(style, text("Center, LineSpacing 1.5, ParagraphSpacing 2, ParagraphSpacingBefore 3, HeadIndent 4, TailIndent -5, FirstLineHeadIndent 6, LineHeight 7/1.23457e+06, "
                       + "LineHeightMultiple 9.25 LineBreakMode TruncatingMiddle", "",
                       "DefaultTabInterval 11, Blocks (\n), Lists (\n), BaseWritingDirection Natural, HyphenationFactor 0.5, TighteningForTruncation NO, HeaderLevel 0 "
                       + "LineBreakStrategy 65535, UsesDefaultHyphenation YES "))
}
