import Foundation
import QTKitPrivate

/// The four characters of a code.
@_cdecl("QTStringForOSType")
public func stringForOSType(_ type: OSType) -> String {
    FourCharacterCode.text(type)
}

/// The code a text's first four characters spell.
///
/// QUIRK: text shorter than four characters is not padded, so its characters are the code's
/// low bytes, and no text at all gives zero. Observed by calling the function on macOS 27;
/// pinned by `FourCharacterCodeTests.code`.
@_cdecl("QTOSTypeForString")
public func typeForString(_ string: String?) -> OSType {
    string.map(FourCharacterCode.code) ?? 0
}
