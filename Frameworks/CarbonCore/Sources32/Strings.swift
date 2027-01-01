// TextUtils.h, StringCompare.h and NumberFormatting.h's plain numbers in the
// 32-bit CarbonCore off Apple platforms, for the Roman script, over
// CarbonCorePrivate's RomanText and Graphite's Text Utilities.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation
import GraphiteCore

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: UnsafeBufferPointer(start: string + 1, count: Int(string.pointee)))
}

private func bytes(_ text: UnsafePointer<UInt8>?, _ count: Int) -> [UInt8] {
    guard let text, count > 0 else { return [] }
    return Array(UnsafeBufferPointer(start: text, count: count))
}

private func change(_ text: UnsafeMutablePointer<UInt8>?, _ count: Int, _ body: (UInt8) -> UInt8) {
    guard let text, count > 0 else { return }
    for index in 0 ..< count { text[index] = body(text[index]) }
}

// MARK: C strings and those with a length byte

/// Copies a C string as one with a length byte, as much as 255 bytes. The two may be in one place.
@c(c2pstrcpy)
public func c2pstrcpy(_ destination: UnsafeMutablePointer<UInt8>?, _ source: UnsafePointer<UInt8>?) {
    guard let destination, let source else { return }
    let count = strnlen(UnsafeRawPointer(source).assumingMemoryBound(to: CChar.self), 255)
    memmove(destination + 1, source, count)
    destination.pointee = UInt8(count)
}

/// Copies a string with a length byte as a C string. The two may be in one place.
@c(p2cstrcpy)
public func p2cstrcpy(_ destination: UnsafeMutablePointer<UInt8>?, _ source: UnsafePointer<UInt8>?) {
    guard let destination, let source else { return }
    let count = Int(source.pointee)
    memmove(destination, source + 1, count)
    destination[count] = 0
}

/// The same with the source first.
@c(CopyPascalStringToC)
public func copyPascalStringToC(_ source: UnsafePointer<UInt8>?, _ destination: UnsafeMutablePointer<UInt8>?) { p2cstrcpy(destination, source) }
@c(CopyCStringToPascal)
public func copyCStringToPascal(_ source: UnsafePointer<UInt8>?, _ destination: UnsafeMutablePointer<UInt8>?) { c2pstrcpy(destination, source) }

private func inPlace(_ string: UnsafeMutablePointer<UInt8>?, _ copy: (UnsafeMutablePointer<UInt8>?, UnsafePointer<UInt8>?) -> Void) -> UnsafeMutablePointer<UInt8>? {
    copy(string, string)
    return string
}

/// Changes a C string into one with a length byte, where it is.
@c(c2pstr) public func c2pstr(_ string: UnsafeMutablePointer<UInt8>?) -> UnsafeMutablePointer<UInt8>? { inPlace(string, c2pstrcpy) }
@c(C2PStr) public func c2PStr(_ string: UnsafeMutablePointer<UInt8>?) -> UnsafeMutablePointer<UInt8>? { inPlace(string, c2pstrcpy) }
/// Changes a string with a length byte into a C string, where it is.
@c(p2cstr) public func p2cstr(_ string: UnsafeMutablePointer<UInt8>?) -> UnsafeMutablePointer<UInt8>? { inPlace(string, p2cstrcpy) }
@c(P2CStr) public func p2CStr(_ string: UnsafeMutablePointer<UInt8>?) -> UnsafeMutablePointer<UInt8>? { inPlace(string, p2cstrcpy) }

// MARK: Numbers

/// A number in decimal digits.
@c(NumToString)
public func numToString(_ number: Int, _ string: UnsafeMutablePointer<UInt8>?) {
    let text = PascalString(number).lengthPrefixed
    string?.update(from: text, count: text.count)
}

/// The number that a text starts with.
@c(StringToNum)
public func stringToNum(_ string: UnsafePointer<UInt8>?, _ number: UnsafeMutablePointer<Int>?) { number?.pointee = Int(pascal(string).integerValue) }

// MARK: Case and accents

/// Makes letters small ones.
@c(LowercaseText)
public func lowercaseText(_ text: UnsafeMutablePointer<UInt8>?, _ count: Int16, _ script: Int16) { change(text, Int(count), RomanText.lowercase) }
/// Makes letters capitals.
@c(UppercaseText)
public func uppercaseText(_ text: UnsafeMutablePointer<UInt8>?, _ count: Int16, _ script: Int16) { change(text, Int(count), RomanText.uppercase) }
/// Takes the accents off letters.
@c(StripDiacritics)
public func stripDiacritics(_ text: UnsafeMutablePointer<UInt8>?, _ count: Int16, _ script: Int16) { change(text, Int(count), RomanText.withoutAccent) }
/// Makes letters capitals without accents.
@c(UppercaseStripDiacritics)
public func uppercaseStripDiacritics(_ text: UnsafeMutablePointer<UInt8>?, _ count: Int16, _ script: Int16) {
    change(text, Int(count)) { RomanText.uppercase(RomanText.withoutAccent($0)) }
}

/// Makes a string's letters capitals by the file system's rules.
@c(UpperString)
public func upperString(_ string: UnsafeMutablePointer<UInt8>?, _ keepsAccents: UInt8) {
    guard let string else { return }
    change(string + 1, Int(string.pointee)) { RomanText.fileSystemUppercase($0, keepingAccents: keepsAccents != 0) }
}
/// The same for a C string.
@c(upperstring)
public func upperCString(_ string: UnsafeMutablePointer<UInt8>?, _ keepsAccents: UInt8) {
    guard let string else { return }
    change(string, strlen(UnsafeRawPointer(string).assumingMemoryBound(to: CChar.self))) { RomanText.fileSystemUppercase($0, keepingAccents: keepsAccents != 0) }
}

// MARK: Comparing by the file system's rules

/// Whether two strings are the same.
@c(EqualString)
public func equalString(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ caseMatters: UInt8, _ accentsMatter: UInt8) -> UInt8 {
    TextUtilities.equalString(pascal(a), pascal(b), caseSensitive: caseMatters != 0, diacriticSensitive: accentsMatter != 0) ? 1 : 0
}
/// How two strings sort: -1, 0 or 1.
@c(RelString)
public func relString(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ caseMatters: UInt8, _ accentsMatter: UInt8) -> Int16 {
    TextUtilities.relString(pascal(a), pascal(b), caseSensitive: caseMatters != 0, diacriticSensitive: accentsMatter != 0)
}
/// The same for C strings, of which 255 bytes count.
@c(relstring)
public func relCString(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ caseMatters: UInt8, _ accentsMatter: UInt8) -> Int16 {
    func string(_ text: UnsafePointer<UInt8>?) -> PascalString {
        PascalString(bytes: bytes(text, text.map { strnlen(UnsafeRawPointer($0).assumingMemoryBound(to: CChar.self), 255) } ?? 0))
    }
    return TextUtilities.relString(string(a), string(b), caseSensitive: caseMatters != 0, diacriticSensitive: accentsMatter != 0)
}

// MARK: Comparing by the script's rules, whatever table a program gives

/// How two strings sort: -1, 0 or 1.
@c(CompareString)
public func compareString(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?) -> Int16 {
    RomanText.compare(pascal(a).bytes, pascal(b).bytes)
}
@c(CompareText)
public func compareText(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ aCount: Int16, _ bCount: Int16, _ table: UnsafeRawPointer?) -> Int16 {
    RomanText.compare(bytes(a, Int(aCount)), bytes(b, Int(bCount)))
}
/// 0 where two strings are the same but for case and accents, or 1.
@c(IdenticalString)
public func identicalString(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ table: UnsafeRawPointer?) -> Int16 {
    RomanText.isSame(pascal(a).bytes, pascal(b).bytes) ? 0 : 1
}
@c(IdenticalText)
public func identicalText(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ aCount: Int16, _ bCount: Int16, _ table: UnsafeRawPointer?) -> Int16 {
    RomanText.isSame(bytes(a, Int(aCount)), bytes(b, Int(bCount))) ? 0 : 1
}

/// How two scripts or languages sort, of which Roman and English are first.
@c(ScriptOrder) public func scriptOrder(_ a: Int16, _ b: Int16) -> Int16 { RomanText.compareCodes(a, b) }
@c(LanguageOrder) public func languageOrder(_ a: Int16, _ b: Int16) -> Int16 { RomanText.compareCodes(a, b) }

private func order(_ scripts: (Int16, Int16), _ languages: (Int16, Int16), _ text: () -> Int16) -> Int16 {
    let script = scriptOrder(scripts.0, scripts.1), language = languageOrder(languages.0, languages.1)
    return script != 0 ? script : language != 0 ? language : text()
}
/// How strings of two scripts and languages sort.
@c(StringOrder)
public func stringOrder(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ aScript: Int16, _ bScript: Int16, _ aLanguage: Int16, _ bLanguage: Int16) -> Int16 {
    order((aScript, bScript), (aLanguage, bLanguage)) { compareString(a, b, nil) }
}
@c(TextOrder)
public func textOrder(_ a: UnsafePointer<UInt8>?, _ b: UnsafePointer<UInt8>?, _ aCount: Int16, _ bCount: Int16,
                      _ aScript: Int16, _ bScript: Int16, _ aLanguage: Int16, _ bLanguage: Int16) -> Int16 {
    order((aScript, bScript), (aLanguage, bLanguage)) { compareText(a, b, aCount, bCount, nil) }
}

// MARK: Finding

/// Finds bytes in a handle from a place on and puts others there. Without the first the bytes at the place are taken, all
/// of them for a negative count; without the second nothing changes. Gives the place after the new bytes, or where the
/// bytes were, or -1.
@c(Munger)
public func mungerText(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ offset: Int, _ target: UnsafePointer<UInt8>?, _ targetCount: Int,
                       _ replacement: UnsafePointer<UInt8>?, _ replacementCount: Int) -> Int {
    guard var text = handleBytes(handle), offset >= 0, offset <= text.count else { return -1 }
    let length = targetCount < 0 ? text.count - offset : min(targetCount, text.count - offset)
    let wanted = target.map { bytes($0, targetCount) }, new = replacement.map { bytes($0, replacementCount) }
    guard let place = munger(&text, offset: offset, target: wanted, length: length, replacement: new) else { return -1 }
    if new != nil, setHandleBytes(handle, text) != 0 { return -1 }
    return place
}

/// Puts a substitute text in every place a key of as much as 15 bytes is found in a handle's text, a character at a time:
/// in the Roman script, a byte at a time. Gives how many places changed, or the Memory Manager's error for a handle that
/// can't be read or made the new size.
@c(ReplaceText)
public func replaceHandleText(_ base: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ substitute: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                              _ key: UnsafePointer<UInt8>?) -> Int16 {
    guard base != nil, substitute != nil else { return MemoryStatus.nilHandle }
    guard var text = handleBytes(base) else { return MemoryManager.shared.lastError }
    guard let new = handleBytes(substitute) else { return MemoryManager.shared.lastError }
    let changes = replaceText(&text, key: Array(pascal(key).bytes.prefix(15)), with: new)
    guard changes > 0 else { return 0 }
    let status = setHandleBytes(base, text)
    return status != 0 ? status : Int16(clamping: changes)
}

/// Finds the word at a place in a text: its start and end, and nothing for the two other ranges there is room for.
@c(FindWordBreaks)
public func findWordBreaks(_ text: UnsafePointer<UInt8>?, _ count: Int16, _ offset: Int16, _ isLeading: UInt8, _ table: UnsafeRawPointer?,
                           _ offsets: UnsafeMutablePointer<Int16>?, _ script: Int16) {
    let word = RomanText.word(in: bytes(text, Int(count)), at: Int(offset) - (isLeading != 0 ? 0 : 1))
    offsets?.update(from: [Int16(word.lowerBound), Int16(word.upperBound), 0, 0, 0, 0], count: 6)
}
#endif
