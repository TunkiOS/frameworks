// Names of the user, the computer and languages, and what a character is, in
// the 32-bit CarbonCore off Apple platforms.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation

/// The user's name, short or full. The caller owns it.
@c(CSCopyUserName)
public func CSCopyUserName(_ useShortName: UInt8) -> UnsafeRawPointer? {
    let full = useShortName == 0 ? NSFullUserName() : ""
    return ownedString(full.isEmpty ? NSUserName() : full)
}

/// The computer's name. The caller owns it.
@c(CSCopyMachineName)
public func CSCopyMachineName() -> UnsafeRawPointer? { ownedString(ProcessInfo.processInfo.hostName) }

/// The name of a region's language, in that language and in its Mac encoding.
@c(LocaleGetRegionLanguageName)
public func LocaleGetRegionLanguageName(_ region: Int16, _ languageName: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let languageName, let name = CarbonCore.languageName(ofRegion: region),
          let encoding = EncodingNumber(script: -128, language: -128, region: region, font: nil), let codec = TextCodec(encoding.rawValue),
          let bytes = codec.bytes(Array(name.utf16)) else { return TextStatus.parameter }
    storePascal(bytes, languageName)
    return 0
}

/// A property of the first character of a text.
@c(UCGetCharProperty)
public func UCGetCharProperty(_ text: UnsafePointer<UInt16>?, _ length: UInt, _ property: Int32, _ value: UnsafeMutablePointer<UInt32>?) -> Int32 {
    guard let text, length > 0, let value else { return TextStatus.parameter }
    let units = UnsafeBufferPointer(start: text, count: Int(length))
    let scalar = String(decoding: units.prefix(characterLength(units, 0)), as: UTF16.self).unicodeScalars.first
    // Half a surrogate pair has only its category, and lies with the text around it.
    let isHalf = characterLength(units, 0) == 1 && (0xD800...0xDFFF).contains(text[0])
    value.pointee = 0
    guard let scalar else { return TextStatus.parameter }
    switch property {
    case 1: value.pointee = isHalf ? 3 : CharacterProperties.category(scalar)
    case 2: value.pointee = isHalf ? 0 : CharacterProperties.combiningClass(scalar)
    case 3: value.pointee = isHalf ? 1 : CharacterProperties.direction(scalar)
    case 4:
        guard !isHalf, let digit = CharacterProperties.digit(scalar) else { return TextStatus.parameter }
        value.pointee = digit
    default: return -192
    }
    return 0
}
#endif
