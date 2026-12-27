import CarbonCorePrivate
import CoreFoundation

// TextCommon.h, and the parts of TextEncodingConverter.h that describe encodings.

enum TextStatus {
    static let unsupported: Int32 = -8738, malformed: Int32 = -8739, corrupt: Int32 = -8748, noPath: Int32 = -8749, bufferTooSmall: Int32 = -8750,
               arrayFull: Int32 = -8751, partial: Int32 = -8753, unmappable: Int32 = -8754, incomplete: Int32 = -8755, usedFallbacks: Int32 = -8783,
               outputFull: Int32 = -8785, parameter: Int32 = -50
}

typealias EncodingList = UnsafeMutablePointer<UInt32>

/// Fills a caller's array with as much of a list as it holds.
func fill<Value>(_ array: UnsafeMutablePointer<Value>?, _ room: UInt, _ count: UnsafeMutablePointer<UInt>?, with list: [Value]) -> Int32 {
    guard let count else { return TextStatus.parameter }
    let copied = array == nil ? 0 : min(list.count, Int(clamping: room))
    for index in 0..<copied { array?[index] = list[index] }
    count.pointee = UInt(copied)
    return 0
}

private func store(_ list: [UInt32]?, count: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let count, let list else { return TextStatus.parameter }
    count.pointee = UInt(list.count)
    return 0
}

/// The size of a record that says where a run begins and which encoding it is in. Its two numbers are packed.
let encodingRunSize = MemoryLayout<UInt>.size + 4

/// Copies text into a string with a length byte.
func storePascal(_ text: [UInt8], _ string: UnsafeMutablePointer<UInt8>?) {
    guard let string else { return }
    let bytes = text.prefix(255)
    string.pointee = UInt8(bytes.count)
    for (index, byte) in bytes.enumerated() { string[index + 1] = byte }
}

// MARK: Numbers

/// Puts an encoding's number together.
@_cdecl("CreateTextEncoding")
public func CreateTextEncoding(_ encodingBase: UInt32, _ encodingVariant: UInt32, _ encodingFormat: UInt32) -> UInt32 {
    // QUIRK: the encodings from 0xFF00 up are numbers with a meaning, and stay as they are. Observed on macOS 27.0, pinned by TestEncodings in Tests/main.m.
    encodingBase >= 0xFF00 ? encodingBase : EncodingNumber(base: encodingBase, variant: encodingVariant, format: encodingFormat).rawValue
}

/// The character set of an encoding.
@_cdecl("GetTextEncodingBase")
public func GetTextEncodingBase(_ encoding: UInt32) -> UInt32 { EncodingNumber(encoding).base }

/// Which variant of its character set an encoding is.
@_cdecl("GetTextEncodingVariant")
public func GetTextEncodingVariant(_ encoding: UInt32) -> UInt32 { EncodingNumber(encoding).variant }

/// How an encoding writes its characters as bytes.
@_cdecl("GetTextEncodingFormat")
public func GetTextEncodingFormat(_ encoding: UInt32) -> UInt32 { EncodingNumber(encoding).format }

/// The variant and version that an encoding's defaults stand for.
@_cdecl("ResolveDefaultTextEncoding")
public func ResolveDefaultTextEncoding(_ encoding: UInt32) -> UInt32 { EncodingNumber(encoding).resolved.rawValue }

// MARK: Scripts

/// The Mac encoding for a script, a language, a region and a font.
@_cdecl("UpgradeScriptInfoToTextEncoding")
public func UpgradeScriptInfoToTextEncoding(_ iTextScriptID: Int16, _ iTextLanguageID: Int16, _ iRegionID: Int16, _ iTextFontname: UnsafePointer<UInt8>?,
                                            _ oEncoding: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let font = iTextFontname.map { String(decoding: pascalBytes($0), as: UTF8.self) }
    guard let oEncoding, let encoding = EncodingNumber(script: iTextScriptID, language: iTextLanguageID, region: iRegionID, font: font) else { return TextStatus.parameter }
    oEncoding.pointee = encoding.rawValue
    return 0
}

/// The Mac encoding for a script, a language and a region.
@_cdecl("GetTextEncodingFromScriptInfo")
public func GetTextEncodingFromScriptInfo(_ iTextScriptID: Int16, _ iTextLanguageID: Int16, _ iTextRegionID: Int16, _ oEncoding: UnsafeMutablePointer<UInt32>?) -> Int32 {
    UpgradeScriptInfoToTextEncoding(iTextScriptID, iTextLanguageID, iTextRegionID, nil, oEncoding)
}

/// The script, language and font of a Mac encoding.
@_cdecl("RevertTextEncodingToScriptInfo")
public func RevertTextEncodingToScriptInfo(_ iEncoding: UInt32, _ oTextScriptID: UnsafeMutablePointer<Int16>?, _ oTextLanguageID: UnsafeMutablePointer<Int16>?,
                                           _ oTextFontname: UnsafeMutablePointer<UInt8>?) -> Int32 {
    let encoding = EncodingNumber(iEncoding)
    guard let oTextScriptID, let found = encoding.script else { return TextStatus.parameter }
    oTextScriptID.pointee = found.script
    oTextLanguageID?.pointee = found.language
    storePascal(Array((encoding.font ?? "").utf8), oTextFontname)
    return 0
}

/// The script and language of a Mac encoding.
@_cdecl("GetScriptInfoFromTextEncoding")
public func GetScriptInfoFromTextEncoding(_ iEncoding: UInt32, _ oTextScriptID: UnsafeMutablePointer<Int16>?, _ oTextLanguageID: UnsafeMutablePointer<Int16>?) -> Int32 {
    RevertTextEncodingToScriptInfo(iEncoding, oTextScriptID, oTextLanguageID, nil)
}

/// The Mac encodings that hold most of another encoding's text.
@_cdecl("NearestMacTextEncodings")
public func NearestMacTextEncodings(_ generalEncoding: UInt32, _ bestMacEncoding: UnsafeMutablePointer<UInt32>?, _ alternateMacEncoding: UnsafeMutablePointer<UInt32>?) -> Int32 {
    let encoding = EncodingNumber(generalEncoding), unknown: UInt32 = 0xFFFF
    // QUIRK: ISO Latin 1 gets the encoding number 0xFC, and Mac Roman as the other choice. Observed on macOS 27.0, pinned by TestEncodings.
    let best = encoding.base == 0x201 ? 0xFC : encoding.nearestMac
    bestMacEncoding?.pointee = best ?? unknown
    alternateMacEncoding?.pointee = encoding.base == 0x201 ? 0 : unknown
    if best != nil { return 0 }
    return encoding.isUnicode || encoding.base == 0x7E ? TextStatus.parameter : TextStatus.unsupported
}

// MARK: Names

/// Whether Core Foundation has a converter for a character set.
func hasConverter(_ encoding: UInt32) -> Bool {
    CFStringIsEncodingAvailable(encoding) || CFStringIsEncodingAvailable(EncodingNumber(encoding).base)
}

/// The encodings of a list that there is a converter for. On Apple platforms that is all of them.
private func convertible(_ encodings: [UInt32]) -> [UInt32] {
    #if canImport(Darwin)
    return encodings
    #else
    return encodings.filter { EncodingNumber($0).isUnicode || hasConverter($0) }
    #endif
}

/// The name of an encoding for people, in one encoding of the caller's choice.
@_cdecl("GetTextEncodingName")
public func GetTextEncodingName(_ iEncoding: UInt32, _ iNamePartSelector: UInt32, _ iPreferredRegion: Int16, _ iPreferredEncoding: UInt32, _ iOutputBufLen: UInt,
                                _ oNameLength: UnsafeMutablePointer<UInt>?, _ oActualRegion: UnsafeMutablePointer<Int16>?,
                                _ oActualEncoding: UnsafeMutablePointer<UInt32>?, _ oEncodingName: UnsafeMutablePointer<UInt8>?) -> Int32 {
    let encoding = EncodingNumber(iEncoding)
    oNameLength?.pointee = 0
    let name: String
    if let own = encoding.displayName { name = own } else {
        guard !encoding.isUnicode, let known = CFStringGetNameOfEncoding(iEncoding).map({ CarbonCore.text(of: $0) }), !known.isEmpty else {
            oActualEncoding?.pointee = 0
            return TextStatus.unsupported
        }
        name = known
    }
    var text = name
    // The base name goes without what is in the parentheses; the variant's and format's names are only that.
    if iNamePartSelector != 0, let open = name.firstIndex(of: "(") {
        text = iNamePartSelector == 1 ? String(name[..<open]).trimmingSpace : String(name[name.index(after: open)...].prefix { $0 != ")" })
    }
    let preferred = EncodingNumber(iPreferredEncoding), bytes: [UInt8]
    if preferred.isUnicode, preferred.format == 0 {
        bytes = text.utf16.flatMap(\.ownBytes)
        oActualEncoding?.pointee = iPreferredEncoding
    } else {
        bytes = Array(text.utf8)
        oActualEncoding?.pointee = preferred.isUnicode ? iPreferredEncoding : EncodingNumber(0).resolved.rawValue
    }
    oActualRegion?.pointee = 0
    let count = min(bytes.count, Int(clamping: iOutputBufLen))
    oNameLength?.pointee = UInt(count)
    for index in 0..<count { oEncodingName?[index] = bytes[index] }
    return 0
}

private extension String {
    var trimmingSpace: String {
        var result = Substring(self)
        while result.last == " " { result.removeLast() }
        return String(result)
    }
}

/// The name of an encoding on the internet.
@_cdecl("TECGetTextEncodingInternetName")
public func TECGetTextEncodingInternetName(_ textEncoding: UInt32, _ encodingName: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let encodingName else { return TextStatus.parameter }
    let found = EncodingNumber(textEncoding).internetName
    storePascal(Array((found?.name ?? "").utf8), encodingName)
    return found == nil ? TextStatus.unsupported : 0
}

/// The name of an encoding on the internet, and its number in the IANA registry.
@_cdecl("TECCopyTextEncodingInternetNameAndMIB")
public func TECCopyTextEncodingInternetNameAndMIB(_ textEncoding: UInt32, _ usage: UInt32, _ encodingNamePtr: UnsafeMutablePointer<UnsafeRawPointer?>?,
                                                  _ mibEnumPtr: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let found = EncodingNumber(textEncoding).internetName else {
        encodingNamePtr?.pointee = nil
        mibEnumPtr?.pointee = 0
        return TextStatus.unsupported
    }
    encodingNamePtr?.pointee = reference(to: coreString(found.name))
    mibEnumPtr?.pointee = found.number
    return 0
}

/// The encoding for a name used on the internet.
private func encoding(named name: String) -> UInt32? {
    if let known = EncodingNumber(internetName: name) { return known.rawValue }
    let found = CFStringConvertIANACharSetNameToEncoding(coreString(name))
    return found == kCFStringEncodingInvalidId ? nil : EncodingNumber(found).resolved.rawValue
}

/// The encoding for a name used on the internet.
@_cdecl("TECGetTextEncodingFromInternetName")
public func TECGetTextEncodingFromInternetName(_ textEncoding: UnsafeMutablePointer<UInt32>?, _ encodingName: UnsafePointer<UInt8>?) -> Int32 {
    guard let textEncoding, let encodingName else { return TextStatus.parameter }
    let found = encoding(named: String(decoding: pascalBytes(encodingName), as: UTF8.self))
    textEncoding.pointee = found ?? 0xFFFF
    return found == nil ? TextStatus.unsupported : 0
}

/// The encoding for a name used on the internet or, without one, for a number in the IANA registry.
@_cdecl("TECGetTextEncodingFromInternetNameOrMIB")
public func TECGetTextEncodingFromInternetNameOrMIB(_ textEncodingPtr: UnsafeMutablePointer<UInt32>?, _ usage: UInt32, _ encodingName: UnsafeRawPointer?, _ mibEnum: Int32) -> Int32 {
    guard let textEncodingPtr else { return TextStatus.parameter }
    let found = coreString(at: encodingName).map { encoding(named: text(of: $0)) } ?? EncodingNumber(registryNumber: mibEnum)?.rawValue
    textEncodingPtr.pointee = found ?? 0xFFFF
    return found == nil ? TextStatus.unsupported : 0
}

// MARK: Lists

/// How many encodings there are.
@_cdecl("TECCountAvailableTextEncodings")
public func TECCountAvailableTextEncodings(_ numberEncodings: UnsafeMutablePointer<UInt>?) -> Int32 { store(convertible(EncodingNumber.all), count: numberEncodings) }

/// The encodings there are.
@_cdecl("TECGetAvailableTextEncodings")
public func TECGetAvailableTextEncodings(_ availableEncodings: UnsafeMutablePointer<UInt32>?, _ maxAvailableEncodings: UInt, _ actualAvailableEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    fill(availableEncodings, maxAvailableEncodings, actualAvailableEncodings, with: convertible(EncodingNumber.all))
}

private let directConversions: [(UInt32, UInt32)] = convertible(EncodingNumber.all).flatMap { source in convertible(EncodingNumber(source).destinations).map { (source, $0) } }

/// How many conversions between two encodings take one step.
@_cdecl("TECCountDirectTextEncodingConversions")
public func TECCountDirectTextEncodingConversions(_ numberOfEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let numberOfEncodings else { return TextStatus.parameter }
    numberOfEncodings.pointee = UInt(directConversions.count)
    return 0
}

/// The conversions between two encodings that take one step.
@_cdecl("TECGetDirectTextEncodingConversions")
public func TECGetDirectTextEncodingConversions(_ availableConversions: UnsafeMutableRawPointer?, _ maxAvailableConversions: UInt, _ actualAvailableConversions: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let actualAvailableConversions else { return TextStatus.parameter }
    let count = availableConversions == nil ? 0 : min(directConversions.count, Int(clamping: maxAvailableConversions))
    for (index, pair) in directConversions.prefix(count).enumerated() {
        availableConversions?.storeBytes(of: pair.0, toByteOffset: index * 12, as: UInt32.self)
        availableConversions?.storeBytes(of: pair.1, toByteOffset: index * 12 + 4, as: UInt32.self)
        availableConversions?.storeBytes(of: 0, toByteOffset: index * 12 + 8, as: UInt32.self)
    }
    actualAvailableConversions.pointee = UInt(count)
    return 0
}

/// How many encodings text in one encoding turns into in one step.
@_cdecl("TECCountDestinationTextEncodings")
public func TECCountDestinationTextEncodings(_ inputEncoding: UInt32, _ numberOfEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    store(convertible(EncodingNumber(inputEncoding).resolved.destinations), count: numberOfEncodings)
}

/// The encodings that text in one encoding turns into in one step.
@_cdecl("TECGetDestinationTextEncodings")
public func TECGetDestinationTextEncodings(_ inputEncoding: UInt32, _ destinationEncodings: UnsafeMutablePointer<UInt32>?, _ maxDestinationEncodings: UInt,
                                           _ actualDestinationEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    fill(destinationEncodings, maxDestinationEncodings, actualDestinationEncodings, with: convertible(EncodingNumber(inputEncoding).resolved.destinations))
}

/// How many character sets an encoding switches between.
@_cdecl("TECCountSubTextEncodings")
public func TECCountSubTextEncodings(_ inputEncoding: UInt32, _ numberOfEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    store(EncodingNumber(inputEncoding).parts, count: numberOfEncodings)
}

/// The character sets that an encoding switches between.
@_cdecl("TECGetSubTextEncodings")
public func TECGetSubTextEncodings(_ inputEncoding: UInt32, _ subEncodings: UnsafeMutablePointer<UInt32>?, _ maxSubEncodings: UInt, _ actualSubEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    fill(subEncodings, maxSubEncodings, actualSubEncodings, with: EncodingNumber(inputEncoding).parts)
}

/// How many encodings the web pages of a region use.
@_cdecl("TECCountWebTextEncodings")
public func TECCountWebTextEncodings(_ locale: Int16, _ numberEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    store(EncodingNumber.common(region: locale, inMail: false), count: numberEncodings)
}

/// The encodings that the web pages of a region use.
@_cdecl("TECGetWebTextEncodings")
public func TECGetWebTextEncodings(_ locale: Int16, _ availableEncodings: UnsafeMutablePointer<UInt32>?, _ maxAvailableEncodings: UInt, _ actualAvailableEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let list = EncodingNumber.common(region: locale, inMail: false) else { return TextStatus.parameter }
    return fill(availableEncodings, maxAvailableEncodings, actualAvailableEncodings, with: list)
}

/// How many encodings the mail of a region uses.
@_cdecl("TECCountMailTextEncodings")
public func TECCountMailTextEncodings(_ locale: Int16, _ numberEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    store(EncodingNumber.common(region: locale, inMail: true), count: numberEncodings)
}

/// The encodings that the mail of a region uses.
@_cdecl("TECGetMailTextEncodings")
public func TECGetMailTextEncodings(_ locale: Int16, _ availableEncodings: UnsafeMutablePointer<UInt32>?, _ maxAvailableEncodings: UInt, _ actualAvailableEncodings: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let list = EncodingNumber.common(region: locale, inMail: true) else { return TextStatus.parameter }
    return fill(availableEncodings, maxAvailableEncodings, actualAvailableEncodings, with: list)
}

/// How many encodings text can be tested for.
@_cdecl("TECCountAvailableSniffers")
public func TECCountAvailableSniffers(_ numberOfEncodings: UnsafeMutablePointer<UInt>?) -> Int32 { store(convertible(EncodingNumber.detectable), count: numberOfEncodings) }

/// The encodings that text can be tested for.
@_cdecl("TECGetAvailableSniffers")
public func TECGetAvailableSniffers(_ availableSniffers: UnsafeMutablePointer<UInt32>?, _ maxAvailableSniffers: UInt, _ actualAvailableSniffers: UnsafeMutablePointer<UInt>?) -> Int32 {
    fill(availableSniffers, maxAvailableSniffers, actualAvailableSniffers, with: convertible(EncodingNumber.detectable))
}

/// Describes the converters in a new handle.
@_cdecl("TECGetInfo")
public func TECGetInfo(_ tecInfo: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int32 {
    guard let tecInfo else { return TextStatus.parameter }
    // Format 2, version 8.0, every fix of the shared functions, and no names or files.
    var info = [UInt8](repeating: 0, count: 84)
    info.withUnsafeMutableBytes { bytes in
        bytes.storeBytes(of: 2, toByteOffset: 0, as: UInt16.self)
        bytes.storeBytes(of: 0x800, toByteOffset: 2, as: UInt16.self)
        bytes.storeBytes(of: 0xFF, toByteOffset: 8, as: UInt32.self)
    }
    tecInfo.pointee = makeHandle(info)
    return tecInfo.pointee == nil ? Int32(MemError()) : 0
}
