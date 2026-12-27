import CarbonCorePrivate
import CoreFoundation

// UnicodeUtilities.h: comparing text, finding breaks in it, and selecting by typing.

private func string(_ text: UnsafePointer<UInt16>?, _ length: UInt) -> CFString? {
    guard length > 0 else { return coreString("") }
    return text.flatMap { CFStringCreateWithCharacters(nil, $0, Int(length)) }
}

// MARK: Comparing

private struct CollateOptions {
    static let compose: UInt32 = 1 << 1, width: UInt32 = 1 << 2, caseless: UInt32 = 1 << 3, accentless: UInt32 = 1 << 4, punctuation: UInt32 = 1 << 15,
               digitsOverride: UInt32 = 1 << 16, digitsAsNumber: UInt32 = 1 << 17
}

private let ignorable: CFCharacterSet = {
    let set = CFCharacterSetCreateMutable(nil)!
    for kind in [CFCharacterSetPredefinedSet.punctuation, .whitespaceAndNewline, .control] { CFCharacterSetUnion(set, CFCharacterSetGetPredefined(kind)) }
    return set
}()

/// Text without punctuation and spaces, which sorting looks at last.
private func significant(_ text: CFString) -> CFString {
    let length = CFStringGetLength(text)
    var units = [UInt16](repeating: 0, count: length)
    CFStringGetCharacters(text, CFRange(location: 0, length: length), &units)
    let kept = units.filter { !CFCharacterSetIsCharacterMember(ignorable, $0) }
    return kept.count == length ? text : CFStringCreateWithCharacters(nil, kept, kept.count) ?? text
}

/// Compares text as a dictionary sorts it. The order is 2 for other letters, and 1 when only accents, case or punctuation differ.
func compare(_ a: CFString, _ b: CFString, _ options: UInt32, _ locale: CFLocale?) -> (order: Int32, isEqual: Bool) {
    var flags: CFStringCompareFlags = [.compareNonliteral, .compareLocalized]
    if options & (CollateOptions.digitsOverride | CollateOptions.digitsAsNumber) == CollateOptions.digitsOverride | CollateOptions.digitsAsNumber { flags.insert(.compareNumerically) }
    let whole = CFRange(location: 0, length: CFStringGetLength(a))
    func order(_ x: CFString, _ y: CFString, _ flags: CFStringCompareFlags) -> Int {
        CFStringCompareWithOptionsAndLocale(x, y, CFRange(location: 0, length: CFStringGetLength(x)), flags, locale).rawValue
    }
    let punctuationCounts = options & CollateOptions.punctuation != 0
    let x = punctuationCounts ? a : significant(a), y = punctuationCounts ? b : significant(b)
    let letters = order(x, y, flags.union([.compareCaseInsensitive, .compareDiacriticInsensitive, .compareWidthInsensitive]))
    if letters != 0 { return (Int32(letters * 2), false) }
    var strict = flags
    if options & CollateOptions.caseless != 0 { strict.insert(.compareCaseInsensitive) }
    if options & CollateOptions.accentless != 0 { strict.insert(.compareDiacriticInsensitive) }
    if options & CollateOptions.width != 0 { strict.insert(.compareWidthInsensitive) }
    let rest = order(x, y, strict)
    if rest != 0 { return (Int32(rest), false) }
    // Equal for the options. What they leave out still gives an order, so that sorting has one result.
    let full = order(a, b, flags), literal = full != 0 ? full : CFStringCompareWithOptions(a, b, whole, []).rawValue
    let insensitive = CollateOptions.compose | CollateOptions.width | CollateOptions.caseless | CollateOptions.accentless
    // QUIRK: without any of the options that leave out differences, only the same characters are equal, punctuation included. Observed on macOS
    // 27.0, pinned by TestCollation in Tests/main.m.
    if options & insensitive == 0 { return (Int32(literal), literal == 0) }
    if options & CollateOptions.width == 0 {
        // Wide letters and ligatures are other characters, though they sort with the plain ones.
        let plain = strict.subtracting(.compareLocalized)
        return (Int32(literal), CFStringCompareWithOptions(x, y, CFRange(location: 0, length: CFStringGetLength(x)), plain) == .compareEqualTo)
    }
    return (Int32(literal), true)
}

/// A character of an HFS+ name as names are compared: small letters for capitals, and nothing for the marks that only steer the display.
///
/// Names on such a volume are decomposed, so a letter with an accent in one character is left as it is.
private func folded(_ unit: UInt16) -> UInt16? {
    switch unit {
    case 0x41...0x5A: return unit + 32
    case 0..<0x80: return unit
    case 0x200C...0x200F, 0x202A...0x202E, 0x206A...0x206F, 0xFEFF: return nil
    default:
        guard let scalar = Unicode.Scalar(unit), let age = scalar.properties.age, age.major < 3 || age.major == 3 && age.minor <= 2 else { return unit }
        let small = Array(scalar.properties.lowercaseMapping.utf16)
        guard small.count == 1, small[0] != unit, Substitute.transformed([unit], .D) == [unit] else { return unit }
        return small[0]
    }
}

/// Compares names as HFS+ does: no difference in case, and no rules of a language. What the comparison leaves out still gives an order.
private func compareNames(_ a: CFString, _ b: CFString) -> (order: Int32, isEqual: Bool) {
    func order(_ x: [UInt16], _ y: [UInt16]) -> Int32 { x == y ? 0 : x.lexicographicallyPrecedes(y) ? -1 : 1 }
    let a = characters(of: a), b = characters(of: b), result = order(a.compactMap(folded), b.compactMap(folded))
    return result != 0 ? (result, false) : (order(a, b), true)
}

private func answer(_ result: (order: Int32, isEqual: Bool), _ equivalent: UnsafeMutablePointer<UInt8>?, _ order: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard equivalent != nil || order != nil else { return -50 }
    equivalent?.pointee = result.isEqual ? 1 : 0
    order?.pointee = result.order
    return 0
}

/// Compares text by the user's rules.
@_cdecl("UCCompareTextDefault")
public func UCCompareTextDefault(_ options: UInt32, _ text1Ptr: UnsafePointer<UInt16>?, _ text1Length: UInt, _ text2Ptr: UnsafePointer<UInt16>?, _ text2Length: UInt,
                                 _ equivalent: UnsafeMutablePointer<UInt8>?, _ order: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let a = string(text1Ptr, text1Length), let b = string(text2Ptr, text2Length), equivalent != nil || order != nil else { return -50 }
    return answer(compare(a, b, options, CFLocaleCopyCurrent()), equivalent, order)
}

/// Compares text by rules that no language changes. The options say which rules, and only those of HFS+ are there.
@_cdecl("UCCompareTextNoLocale")
public func UCCompareTextNoLocale(_ options: UInt32, _ text1Ptr: UnsafePointer<UInt16>?, _ text1Length: UInt, _ text2Ptr: UnsafePointer<UInt16>?, _ text2Length: UInt,
                                  _ equivalent: UnsafeMutablePointer<UInt8>?, _ order: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard options >> 24 == 1, let a = string(text1Ptr, text1Length), let b = string(text2Ptr, text2Length) else { return -50 }
    return answer(compareNames(a, b), equivalent, order)
}

/// The object behind a collator reference.
private final class Collator {
    let options: UInt32, locale: CFLocale
    init(_ options: UInt32, _ locale: CFLocale) { self.options = options; self.locale = locale }
}

/// Makes a collator for a locale, or for the user's.
@_cdecl("UCCreateCollator")
public func UCCreateCollator(_ locale: OpaquePointer?, _ opVariant: UInt32, _ options: UInt32, _ collatorRef: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let collatorRef else { return -50 }
    collatorRef.pointee = OpaquePointer(Unmanaged.passRetained(Collator(options, coreLocale(locale))).toOpaque())
    return 0
}

private func collator(_ reference: OpaquePointer?) -> Collator? {
    reference.map { Unmanaged<Collator>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// Compares text by a collator's rules.
@_cdecl("UCCompareText")
public func UCCompareText(_ collatorRef: OpaquePointer?, _ text1Ptr: UnsafePointer<UInt16>?, _ text1Length: UInt, _ text2Ptr: UnsafePointer<UInt16>?, _ text2Length: UInt,
                          _ equivalent: UnsafeMutablePointer<UInt8>?, _ order: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let collator = collator(collatorRef), let a = string(text1Ptr, text1Length), let b = string(text2Ptr, text2Length) else { return -50 }
    return answer(compare(a, b, collator.options, collator.locale), equivalent, order)
}

/// Frees a collator, and clears the caller's reference.
@_cdecl("UCDisposeCollator")
public func UCDisposeCollator(_ collatorRef: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let collatorRef, let reference = collatorRef.pointee else { return -50 }
    Unmanaged<Collator>.fromOpaque(UnsafeRawPointer(reference)).release()
    collatorRef.pointee = nil
    return 0
}

/// The order of kinds of character: spaces, punctuation, symbols, digits, letters.
private func weight(_ unit: UInt16) -> UInt32 {
    func isIn(_ kind: CFCharacterSetPredefinedSet) -> Bool { CFCharacterSetIsCharacterMember(CFCharacterSetGetPredefined(kind), unit) }
    let kind: UInt32 = isIn(.whitespaceAndNewline) || isIn(.control) ? 1 : isIn(.punctuation) ? 2 : isIn(.decimalDigit) ? 4 : isIn(.letter) ? 5 : 3
    return kind << 16 | UInt32(unit)
}

/// Numbers that sort as their texts do: the letters, then the accents, then the case, then everything. A zero ends each part.
private func collationKey(_ text: CFString, _ options: UInt32, _ locale: CFLocale) -> [UInt32] {
    let base = options & CollateOptions.punctuation != 0 ? text : significant(text)
    func fold(_ flags: CFStringCompareFlags) -> [UInt32] {
        guard let copy = CFStringCreateMutableCopy(nil, 0, base) else { return [] }
        CFStringFold(copy, flags, locale)
        return characters(of: copy).map(weight)
    }
    let letters = fold([.compareCaseInsensitive, .compareDiacriticInsensitive, .compareWidthInsensitive])
    let accents = options & CollateOptions.accentless != 0 ? [] : fold([.compareCaseInsensitive, .compareWidthInsensitive])
    // Small letters go before capitals.
    let cases: [UInt32] = options & CollateOptions.caseless != 0 ? [] : characters(of: base).map { CFCharacterSetIsCharacterMember(CFCharacterSetGetPredefined(.uppercaseLetter), $0) ? 2 : 1 }
    return letters + [0] + accents + [0] + cases + [0] + characters(of: text).map { UInt32($0) + 1 }
}

/// Makes a key for a text. Two keys compare faster than the texts.
@_cdecl("UCGetCollationKey")
public func UCGetCollationKey(_ collatorRef: OpaquePointer?, _ textPtr: UnsafePointer<UInt16>?, _ textLength: UInt, _ maxKeySize: UInt, _ actualKeySize: UnsafeMutablePointer<UInt>?,
                              _ collationKeyPtr: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let collator = collator(collatorRef), let text = string(textPtr, textLength), let actualKeySize else { return -50 }
    let key = collationKey(text, collator.options, collator.locale)
    actualKeySize.pointee = UInt(key.count)
    guard key.count <= Int(clamping: maxKeySize), let collationKeyPtr else { return -29506 }
    for (index, value) in key.enumerated() { collationKeyPtr[index] = value }
    return 0
}

/// Compares two texts by their keys, which one collator made.
@_cdecl("UCCompareCollationKeys")
public func UCCompareCollationKeys(_ key1Ptr: UnsafePointer<UInt32>?, _ key1Length: UInt, _ key2Ptr: UnsafePointer<UInt32>?, _ key2Length: UInt, _ equivalent: UnsafeMutablePointer<UInt8>?,
                                   _ order: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let key1Ptr, let key2Ptr else { return -50 }
    let a = UnsafeBufferPointer(start: key1Ptr, count: Int(key1Length)), b = UnsafeBufferPointer(start: key2Ptr, count: Int(key2Length))
    var part = 0
    for index in 0..<min(a.count, b.count) {
        if a[index] != b[index] { return answer((a[index] < b[index] ? (part == 0 ? -2 : -1) : (part == 0 ? 2 : 1), part == 3), equivalent, order) }
        if a[index] == 0 { part += 1 }
    }
    return answer((Int32((a.count - b.count).signum()), a.count == b.count || part == 3), equivalent, order)
}

// MARK: Breaks

/// The object behind a break locator: the kinds of break it finds, and the language.
private final class BreakLocator {
    let types: UInt32, locale: CFLocale
    init(_ types: UInt32, _ locale: CFLocale) { self.types = types; self.locale = locale }
}

private enum BreakType { static let character: UInt32 = 1, cluster: UInt32 = 4, word: UInt32 = 16, line: UInt32 = 64, paragraph: UInt32 = 256 }

/// Makes an object that finds some kinds of break.
@_cdecl("UCCreateTextBreakLocator")
public func UCCreateTextBreakLocator(_ locale: OpaquePointer?, _ opVariant: UInt32, _ breakTypes: UInt32, _ breakRef: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let breakRef else { return -50 }
    breakRef.pointee = OpaquePointer(Unmanaged.passRetained(BreakLocator(breakTypes, coreLocale(locale))).toOpaque())
    return 0
}

/// Frees a break locator, and clears the caller's reference.
@_cdecl("UCDisposeTextBreakLocator")
public func UCDisposeTextBreakLocator(_ breakRef: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let breakRef, let reference = breakRef.pointee else { return -50 }
    Unmanaged<BreakLocator>.fromOpaque(UnsafeRawPointer(reference)).release()
    breakRef.pointee = nil
    return 0
}

/// Every break of one kind from the start of a text to its end.
private func breaks(_ type: UInt32, _ text: UnsafeBufferPointer<UInt16>, _ locale: CFLocale?, backwards: Bool) -> [Int]? {
    var result = [0], index = 0
    switch type {
    case BreakType.character:
        while index < text.count { index += characterLength(text, index); result.append(index) }
        return result
    case BreakType.paragraph:
        while index < text.count {
            let unit = text[index]
            let length = unit == 0x0D && index + 1 < text.count && text[index + 1] == 0x0A ? 2 : 1
            // QUIRK: going backwards, a paragraph starts at the end of the one before, ahead of the return. Observed on macOS 27.0, pinned by
            // TestTextBreaks in Tests/main.m.
            if [0x0A, 0x0D, 0x2028, 0x2029, 0x85].contains(unit) { result.append(backwards ? index : index + length) }
            index += length
        }
        if result.last != text.count { result.append(text.count) }
        return result
    case BreakType.cluster, BreakType.word, BreakType.line: break
    default: return nil
    }
    guard let string = CFStringCreateWithCharacters(nil, text.baseAddress, text.count) else { return nil }
    if type == BreakType.cluster {
        while index < text.count {
            let range = CFStringGetRangeOfComposedCharactersAtIndex(string, index)
            index = max(index + 1, range.location + range.length)
            result.append(index)
        }
        return result
    }
    #if canImport(Darwin)
    let unit = type == BreakType.word ? kCFStringTokenizerUnitWordBoundary : kCFStringTokenizerUnitLineBreak
    guard let tokenizer = CFStringTokenizerCreate(nil, string, CFRange(location: 0, length: text.count), unit, locale) else { return nil }
    while CFStringTokenizerAdvanceToNextToken(tokenizer) != [] {
        let range = CFStringTokenizerGetCurrentTokenRange(tokenizer)
        for place in [range.location, range.location + range.length] where place > result[result.count - 1] { result.append(place) }
    }
    if result.last != text.count { result.append(text.count) }
    return result
    #else
    // Core Foundation has no tokenizer here, so no language's own rules are used.
    return type == BreakType.word ? TextBoundaries.words(Array(text)) : TextBoundaries.lines(Array(text))
    #endif
}

/// Finds the break before or after a place in a text.
@_cdecl("UCFindTextBreak")
public func UCFindTextBreak(_ breakRef: OpaquePointer?, _ breakType: UInt32, _ options: UInt32, _ textPtr: UnsafePointer<UInt16>?, _ textLength: UInt, _ startOffset: UInt,
                            _ breakOffset: UnsafeMutablePointer<UInt>?) -> Int32 {
    let locator = breakRef.map { Unmanaged<BreakLocator>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
    guard let textPtr, let breakOffset, textLength > 0, startOffset <= textLength else { return -50 }
    // Without a locator, there are only the breaks that no language changes.
    guard locator.map({ $0.types & breakType != 0 }) ?? (breakType == BreakType.character || breakType == BreakType.paragraph) else { return -50 }
    let isLeading = options & 1 != 0, backwards = options & 2 != 0, start = Int(startOffset)
    // The place is either the front of the character after it, or the back of the one before.
    guard isLeading ? start < Int(textLength) : start > 0 else { return -50 }
    guard let places = breaks(breakType, UnsafeBufferPointer(start: textPtr, count: Int(textLength)), locator?.locale, backwards: backwards) else { return -50 }
    let found = backwards ? places.last { isLeading ? $0 <= start : $0 < start } : places.first { isLeading ? $0 > start : $0 >= start }
    guard let found else { return -50 }
    breakOffset.pointee = UInt(found)
    return 0
}

// MARK: Selecting by typing

/// The object behind a type select reference: the keys typed so far, and how to compare them.
private final class TypeSelector {
    let options: UInt32, locale: CFLocale
    var typed = "", lastTime = 0.0

    init(_ options: UInt32, _ locale: CFLocale) { self.options = options; self.locale = locale }

    // QUIRK: a second without a key starts over. Observed on macOS 27.0, pinned by TestTypeSelect in Tests/main.m.
    func startsOver(at time: Double) -> Bool { !typed.isEmpty && time - lastTime > 1 }

    /// Where a text sorts next to what was typed, by letters alone.
    func order(_ text: CFString, _ other: CFString) -> Int32 { compare(text, other, options | CollateOptions.caseless | CollateOptions.punctuation, locale).order }

    func begins(_ text: CFString) -> Bool {
        CFStringFindWithOptionsAndLocale(text, coreString(typed), CFRange(location: 0, length: CFStringGetLength(text)),
                                         [.compareAnchored, .compareCaseInsensitive, .compareDiacriticInsensitive, .compareNonliteral], locale, nil)
    }
}

private func selector(_ reference: OpaquePointer?) -> TypeSelector? {
    reference.map { Unmanaged<TypeSelector>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// Makes an object that collects typed keys.
@_cdecl("UCTypeSelectCreateSelector")
public func UCTypeSelectCreateSelector(_ locale: OpaquePointer?, _ opVariant: UInt32, _ options: UInt32, _ newSelector: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let newSelector else { return -50 }
    newSelector.pointee = OpaquePointer(Unmanaged.passRetained(TypeSelector(options, coreLocale(locale))).toOpaque())
    return 0
}

/// Frees a selector, and clears the caller's reference.
@_cdecl("UCTypeSelectReleaseSelector")
public func UCTypeSelectReleaseSelector(_ ref: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let ref, let reference = ref.pointee else { return -50 }
    Unmanaged<TypeSelector>.fromOpaque(UnsafeRawPointer(reference)).release()
    ref.pointee = nil
    return 0
}

/// Forgets the keys typed so far.
@_cdecl("UCTypeSelectFlushSelectorData")
public func UCTypeSelectFlushSelectorData(_ ref: OpaquePointer?) -> Int32 {
    guard let selector = selector(ref) else { return -50 }
    selector.typed = ""
    selector.lastTime = 0
    return 0
}

/// Adds a typed key, and says whether the selection may change.
@_cdecl("UCTypeSelectAddKeyToSelector")
public func UCTypeSelectAddKeyToSelector(_ inRef: OpaquePointer?, _ inText: UnsafeRawPointer?, _ inEventTime: Double, _ updateFlag: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let selector = selector(inRef), let added = coreString(at: inText), let updateFlag else { return -50 }
    if selector.startsOver(at: inEventTime) { selector.typed = "" }
    selector.typed += text(of: added)
    selector.lastTime = inEventTime
    updateFlag.pointee = 1
    return 0
}

/// Whether a key at a time would start over rather than go on with the keys before.
@_cdecl("UCTypeSelectWouldResetBuffer")
public func UCTypeSelectWouldResetBuffer(_ inRef: OpaquePointer?, _ inText: UnsafeRawPointer?, _ inEventTime: Double) -> UInt8 {
    selector(inRef)?.startsOver(at: inEventTime) == true ? 1 : 0
}

/// Compares what was typed with a text.
@_cdecl("UCTypeSelectCompare")
public func UCTypeSelectCompare(_ ref: OpaquePointer?, _ inText: UnsafeRawPointer?, _ result: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let selector = selector(ref), let other = coreString(at: inText), let result else { return -50 }
    guard !selector.typed.isEmpty else { return -25342 }
    result.pointee = selector.order(coreString(selector.typed), other).signum()
    return 0
}

private typealias ListProc = @convention(c) (UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeRawPointer?>, UnsafeMutablePointer<UInt16>) -> UInt8

/// Reads a list through the caller's function. `nil` when an item can't be read.
private func items(_ count: UInt32, _ data: UnsafeMutableRawPointer?, _ info: UnsafeMutableRawPointer?, _ proc: UnsafeMutableRawPointer?) -> [CFString]? {
    guard let proc = proc.map({ unsafeBitCast($0, to: ListProc.self) }) else { return nil }
    var result: [CFString] = []
    for index in 0..<count {
        var text: UnsafeRawPointer?, options: UInt16 = 0
        guard proc(index, data, info, &text, &options) != 0, let string = coreString(at: text) else { return nil }
        result.append(string)
        // The caller gave this one away, and the list keeps a reference of its own.
        if options & 1 != 0, let text { Unmanaged<CFString>.fromOpaque(text).release() }
    }
    return result
}

/// Finds the item of a list that the typed keys mean: the first that begins with them, or the one that sorts next.
@_cdecl("UCTypeSelectFindItem")
public func UCTypeSelectFindItem(_ ref: OpaquePointer?, _ listSize: UInt32, _ listDataPtr: UnsafeMutableRawPointer?, _ refcon: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?,
                                 _ closestItem: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let selector = selector(ref), let closestItem, userUPP != nil, listSize > 0 else { return -50 }
    guard !selector.typed.isEmpty else { return -25342 }
    guard let list = items(listSize, listDataPtr, refcon, userUPP) else { return -25343 }
    func first(_ candidates: [Int]) -> Int? { candidates.min { selector.order(list[$0], list[$1]) < 0 } }
    let typed = coreString(selector.typed)
    let found = first(list.indices.filter { selector.begins(list[$0]) }) ?? first(list.indices.filter { selector.order(list[$0], typed) >= 0 }) ??
        list.indices.max { selector.order(list[$0], list[$1]) < 0 }
    closestItem.pointee = UInt32(found ?? 0)
    return 0
}

/// Finds the item that sorts next to a text, before or after it.
@_cdecl("UCTypeSelectWalkList")
public func UCTypeSelectWalkList(_ ref: OpaquePointer?, _ currSelect: UnsafeRawPointer?, _ direction: UInt16, _ listSize: UInt32, _ listDataPtr: UnsafeMutableRawPointer?,
                                 _ refcon: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?, _ closestItem: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let selector = selector(ref), let current = coreString(at: currSelect), let closestItem, userUPP != nil, listSize > 0 else { return -50 }
    guard let list = items(listSize, listDataPtr, refcon, userUPP) else { return -25343 }
    let sorted = list.indices.sorted { selector.order(list[$0], list[$1]) < 0 }
    let found = direction == 0 ? sorted.first { selector.order(list[$0], current) > 0 } ?? sorted.last : sorted.last { selector.order(list[$0], current) < 0 } ?? sorted.first
    closestItem.pointee = UInt32(found ?? 0)
    return 0
}
