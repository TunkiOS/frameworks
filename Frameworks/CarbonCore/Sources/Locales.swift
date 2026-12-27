import CarbonCorePrivate
import CoreFoundation

// MacLocales.h: locales as opaque references. A reference is made once for each locale and lives as long as the program.

private final class LocaleRecord {
    let parts: LocaleParts
    /// The locale's identifier as Core Foundation writes it.
    let identifier: String
    init(_ parts: LocaleParts, _ identifier: String) { self.parts = parts; self.identifier = identifier }
}

private let records = Locked<[String: LocaleRecord]>([:])

private func reference(_ parts: LocaleParts, _ identifier: String) -> OpaquePointer {
    records.with { known in
        let key = parts.string(parts: 63)
        let record = known[key] ?? LocaleRecord(parts, identifier)
        known[key] = record
        return OpaquePointer(Unmanaged.passUnretained(record).toOpaque())
    }
}

private func record(_ locale: OpaquePointer?) -> LocaleRecord? {
    locale.map { Unmanaged<LocaleRecord>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// The locale a reference stands for. Without one, the user's.
func coreLocale(_ locale: OpaquePointer?) -> CFLocale {
    record(locale).flatMap { CFLocaleCreate(nil, localeIdentifier($0.identifier)) } ?? CFLocaleCopyCurrent()
}

/// Reads a locale identifier. `complete` is false when only its start makes sense.
private func parse(_ string: String) -> (parts: LocaleParts, identifier: String, complete: Bool) {
    let halves = string.split(separator: "_", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
    let tag = halves.first ?? "", region = halves.count > 1 ? halves[1] : nil
    let language = tag.isEmpty ? "" : (CFLocaleCreateCanonicalLanguageIdentifierFromString(nil, coreString(tag)).map(localeText) ?? tag)
    if let parts = LocaleParts(tag: language, region: region) { return (parts, region.map { language + "_" + $0 } ?? language, true) }
    let start = region.map { String($0.prefix { $0 != "." }) }
    if let parts = LocaleParts(tag: language, region: start) { return (parts, start.map { language + "_" + $0 } ?? language, false) }
    return (LocaleParts(tag: language, region: nil) ?? LocaleParts(), language, false)
}

/// The locale that an identifier such as `fr_CA` names.
@_cdecl("LocaleRefFromLocaleString")
public func LocaleRefFromLocaleString(_ localeString: UnsafePointer<CChar>?, _ locale: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let localeString, let locale else { return TextStatus.parameter }
    let found = parse(String(cString: localeString))
    locale.pointee = reference(found.parts, found.identifier)
    return found.complete ? 0 : TextStatus.parameter
}

/// The identifier that Core Foundation has for a language and a region of the Script Manager.
private func identifier(_ language: Int16?, _ region: Int16?) -> String? {
    guard language != nil || region != nil else { return nil }
    let found = CFLocaleCreateCanonicalLocaleIdentifierFromScriptManagerCodes(nil, language ?? -1, region ?? -1).map(localeText)
    return found?.isEmpty == false ? found : nil
}

/// The locale for a language and a region of the Script Manager. -128 leaves one of the two out.
// QUIRK: numbers that stand for no locale give an error, and still US English. Observed on macOS 27.0, pinned by TestLocales in Tests/main.m.
@_cdecl("LocaleRefFromLangOrRegionCode")
public func LocaleRefFromLangOrRegionCode(_ lang: Int16, _ region: Int16, _ locale: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let locale else { return TextStatus.parameter }
    let found = identifier(lang == -128 ? nil : lang, region == -128 ? nil : region)
    var (parts, name, _) = parse(found ?? "en_US")
    if found != nil, region == -128, parts.script.isEmpty {
        // These languages are the ones written in one script, where the name alone says another.
        if lang == 48 { parts.script = "Cy" } else if lang == 83 { parts.script = "La" }
    }
    if found != nil, region == 99, parts.script.isEmpty { parts.script = "Cy" }
    if found != nil, [6, 27].contains(region), parts.languageVariant.isEmpty { parts.languageVariant = "be" }
    locale.pointee = reference(parts, name)
    return found == nil ? TextStatus.parameter : 0
}

/// Writes some parts of a locale's name.
@_cdecl("LocaleRefGetPartString")
public func LocaleRefGetPartString(_ locale: OpaquePointer?, _ partMask: UInt32, _ maxStringLen: UInt, _ partString: UnsafeMutablePointer<CChar>?) -> Int32 {
    guard let partString else { return TextStatus.parameter }
    let text = record(locale)?.parts.string(parts: partMask) ?? ""
    guard text.utf8.count < Int(clamping: maxStringLen) else { return -30001 }
    for (index, byte) in text.utf8.enumerated() { partString[index] = CChar(bitPattern: byte) }
    partString[text.utf8.count] = 0
    return 0
}

/// The language of one of the Script Manager's regions, by the name that it has itself.
func languageName(ofRegion region: Int16) -> String? {
    guard region >= 0, let found = identifier(nil, region), let locale = CFLocaleCreate(nil, localeIdentifier(found)) else { return nil }
    let language = String(found.prefix { $0 != "_" })
    return CFLocaleCopyDisplayNameForPropertyValue(locale, identifierKey, coreString(language)).map { text(of: $0) }
}

private struct ScriptManagerNames {
    var languages: [String: Int16] = [:]
    var regions: [String: Int16] = [:]
    var regionOfLanguage: [Int16: Int16] = [:]

    init() {
        for language in Array(0...94) + Array(128...151) as [Int16] {
            if let name = identifier(language, nil), languages[name] == nil { languages[name] = language }
        }
        for region in 0...108 as ClosedRange<Int16> {
            // Croatia has two numbers, and the later one is in use.
            guard region != 25, let name = identifier(nil, region) else { continue }
            if regions[name] == nil { regions[name] = region }
            let spoken = parse(name).parts.language
            if !spoken.isEmpty, let language = languages[spoken], regionOfLanguage[language] == nil { regionOfLanguage[language] = region }
        }
        // Where the first region isn't the one that a language alone stands for, or the name differs.
        for (language, region) in [8: 71, 19: 53, 33: 52, 34: 6, 146: 81] as [Int16: Int16] { regionOfLanguage[language] = region }
        // These are written in one script, and may be named with it.
        languages["tk-Cyrl"] = 56
        languages["tt-Cyrl"] = 135
        languages["und"] = 32767
        languages["mul"] = 32767
    }
}
private let scriptManagerNames = ScriptManagerNames()

/// The Script Manager's numbers for the language and the region of a locale identifier.
@_cdecl("LocaleStringToLangAndRegionCodes")
public func LocaleStringToLangAndRegionCodes(_ localeString: UnsafePointer<CChar>?, _ lang: UnsafeMutablePointer<Int16>?, _ region: UnsafeMutablePointer<Int16>?) -> Int32 {
    lang?.pointee = -128
    region?.pointee = -128
    guard let localeString else { return TextStatus.parameter }
    let string = String(cString: localeString), names = scriptManagerNames, parts = parse(string).parts
    var tag = parts.language
    if let script = ["Ha-S": "Hans", "Ha-T": "Hant", "Mn": "Mong", "Lg": "Latg", "Ar": "Arab", "Cy": "Cyrl"][parts.string(parts: 12).replacingFirstDot] {
        if names.languages[tag + "-" + script] != nil { tag += "-" + script }
    }
    if tag == "nl", parts.languageVariant == "be" || parts.region == "BE" { tag = "nl-BE" }
    guard let language = names.languages[tag] ?? names.languages[parts.language] ?? (tag == "zh" ? 33 : nil) else { return TextStatus.parameter }
    let identifier = CFLocaleCreateCanonicalLocaleIdentifierFromString(nil, coreString(string)).map(localeText) ?? string
    let place = parts.region.isEmpty ? parts.languageVariant.uppercased() : parts.region
    lang?.pointee = language
    region?.pointee = names.regions[identifier] ?? (place.isEmpty ? nil : names.regions[parts.language + "_" + place]) ?? names.regionOfLanguage[language] ?? -128
    return 0
}

private extension String {
    var replacingFirstDot: String { first == "." ? String(dropFirst()) : self }
}

// MARK: Names

/// Copies text into a caller's array, or fails when it doesn't fit.
func copyUnits(_ text: String, _ room: UInt, _ count: UnsafeMutablePointer<UInt>?, _ units: UnsafeMutablePointer<UInt16>?) -> Int32 {
    let source = Array(text.utf16)
    guard source.count <= Int(clamping: room), let units else {
        count?.pointee = 0
        return -30001
    }
    for (index, unit) in source.enumerated() { units[index] = unit }
    count?.pointee = UInt(source.count)
    return 0
}

/// The languages that the system has data for, in the order of their names.
private let languages: [String] = {
    guard let identifiers = CFLocaleCopyAvailableLocaleIdentifiers() else { return [] }
    return (0..<CFArrayGetCount(identifiers)).compactMap { coreString(at: CFArrayGetValueAtIndex(identifiers, $0)).map { text(of: $0) } }
        .filter { !$0.contains("_") }.sorted()
}()

private func name(of locale: OpaquePointer?, in display: CFLocale) -> String? {
    guard let record = record(locale) else { return nil }
    if record.identifier.isEmpty { return "" }
    return CFLocaleCopyDisplayNameForPropertyValue(display, identifierKey, coreString(record.identifier)).map { text(of: $0) } ?? record.identifier
}

/// The name of a locale in the language of another, or in the user's.
@_cdecl("LocaleGetName")
public func LocaleGetName(_ locale: OpaquePointer?, _ opVariant: UInt32, _ nameMask: UInt32, _ displayLocale: OpaquePointer?, _ maxNameLen: UInt,
                          _ actualNameLen: UnsafeMutablePointer<UInt>?, _ displayName: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let text = name(of: locale, in: coreLocale(displayLocale)) else { return TextStatus.parameter }
    return copyUnits(text, maxNameLen, actualNameLen, displayName)
}

/// How many languages there is a name of a locale in.
@_cdecl("LocaleCountNames")
public func LocaleCountNames(_ locale: OpaquePointer?, _ opVariant: UInt32, _ nameMask: UInt32, _ nameCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard locale != nil, let nameCount else { return TextStatus.parameter }
    nameCount.pointee = UInt(languages.count)
    return 0
}

/// One of a locale's names, and the language it is in.
@_cdecl("LocaleGetIndName")
public func LocaleGetIndName(_ locale: OpaquePointer?, _ opVariant: UInt32, _ nameMask: UInt32, _ nameIndex: UInt, _ maxNameLen: UInt,
                             _ actualNameLen: UnsafeMutablePointer<UInt>?, _ displayName: UnsafeMutablePointer<UInt16>?, _ displayLocale: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard nameIndex < UInt(languages.count) else { return TextStatus.parameter }
    let found = parse(languages[Int(nameIndex)]), language = reference(found.parts, found.identifier)
    displayLocale?.pointee = language
    return LocaleGetName(locale, opVariant, nameMask, language, maxNameLen, actualNameLen, displayName)
}

// MARK: Operations

/// The names of what a locale can change: `ucol` is sorting, `ubrk` finding breaks in text.
private func operationName(_ operation: UInt32) -> String? {
    switch operation {
    case 0x7563_6F6C: return "Text sort order"
    case 0x7562_726B: return "Text boundaries: words, lines"
    default: return nil
    }
}

/// How many locales an operation knows.
@_cdecl("LocaleOperationCountLocales")
public func LocaleOperationCountLocales(_ opClass: UInt32, _ localeCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let localeCount else { return TextStatus.parameter }
    localeCount.pointee = operationName(opClass) == nil ? 0 : UInt(languages.count)
    return 0
}

/// The size of a record with a locale and a number for a variant, which are packed.
private let localeVariantSize = MemoryLayout<UInt>.size + 4

/// The locales that an operation knows.
@_cdecl("LocaleOperationGetLocales")
public func LocaleOperationGetLocales(_ opClass: UInt32, _ maxLocaleCount: UInt, _ actualLocaleCount: UnsafeMutablePointer<UInt>?, _ localeVariantList: UnsafeMutableRawPointer?) -> Int32 {
    guard let localeVariantList else { return TextStatus.parameter }
    let list = operationName(opClass) == nil ? [] : languages.prefix(Int(clamping: maxLocaleCount))
    for (index, language) in list.enumerated() {
        let found = parse(language)
        localeVariantList.storeBytes(of: UInt(bitPattern: reference(found.parts, found.identifier)), toByteOffset: index * localeVariantSize, as: UInt.self)
        localeVariantList.storeBytes(of: 0, toByteOffset: index * localeVariantSize + MemoryLayout<UInt>.size, as: UInt32.self)
    }
    actualLocaleCount?.pointee = UInt(list.count)
    return 0
}

/// The name of an operation. It has one in English.
@_cdecl("LocaleOperationGetName")
public func LocaleOperationGetName(_ opClass: UInt32, _ displayLocale: OpaquePointer?, _ maxNameLen: UInt, _ actualNameLen: UnsafeMutablePointer<UInt>?,
                                   _ displayName: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let text = operationName(opClass) else {
        actualNameLen?.pointee = 0
        return -192
    }
    return copyUnits(text, maxNameLen, actualNameLen, displayName)
}

/// How many languages an operation has a name in.
@_cdecl("LocaleOperationCountNames")
public func LocaleOperationCountNames(_ opClass: UInt32, _ nameCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let nameCount else { return TextStatus.parameter }
    guard operationName(opClass) != nil else { return -192 }
    nameCount.pointee = 1
    return 0
}

/// One of an operation's names, and the language it is in.
@_cdecl("LocaleOperationGetIndName")
public func LocaleOperationGetIndName(_ opClass: UInt32, _ nameIndex: UInt, _ maxNameLen: UInt, _ actualNameLen: UnsafeMutablePointer<UInt>?,
                                      _ displayName: UnsafeMutablePointer<UInt16>?, _ displayLocale: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard nameIndex == 0 else { return TextStatus.parameter }
    let english = parse("en")
    displayLocale?.pointee = reference(english.parts, english.identifier)
    return LocaleOperationGetName(opClass, nil, maxNameLen, actualNameLen, displayName)
}
