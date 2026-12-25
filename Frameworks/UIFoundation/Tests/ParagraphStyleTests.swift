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
    // The system's style is then not equal to the one it took the values of, though every value reads the same
    // (macOS 27.0 and Mac Catalyst 27.0); what it compares beyond them is not known, so equality is not checked here.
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
