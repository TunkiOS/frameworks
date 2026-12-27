// Script.h in the 32-bit CarbonCore off Apple platforms: a system with the
// Roman script alone, over Graphite's ScriptManager.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore

private let badVerb: Int16 = -1, badScript: Int16 = -2

nonisolated(unsafe) private var direction: Int16 = 0
/// The variables that a program has set.
nonisolated(unsafe) private var managerVariables: [Int16: Int] = [:]
nonisolated(unsafe) private var scriptVariables: [Int16: Int] = [:]

/// Whether a code is Roman's, or stands for the script of the system or of the font.
private func isRoman(_ script: Int16) -> Bool { (-2 ... 0).contains(script) }

/// The script of the font, of a font and of the international resources: Roman.
@c(FontScript) public func fontScript() -> Int16 { ScriptManager.romanScript }
@c(FontToScript) public func fontToScript(_ font: Int16) -> Int16 { ScriptManager.romanScript }
@c(IntlScript) public func intlScript() -> Int16 { ScriptManager.systemScript }

/// The direction of the system's text: 0, or -1 for right to left.
@c(GetSysDirection) public func getSysDirection() -> Int16 { direction }
/// Sets the direction of the system's text.
@c(SetSysDirection) public func setSysDirection(_ value: Int16) { direction = value }

/// A setting of the Script Manager.
@c(GetScriptManagerVariable)
public func getScriptManagerVariable(_ selector: Int16) -> Int {
    managerVariables[selector] ?? ScriptManager.managerVariable(ScriptManagerVariable(rawValue: selector))
}
/// Changes a setting of the Script Manager. The selectors are even numbers.
@c(SetScriptManagerVariable)
public func setScriptManagerVariable(_ selector: Int16, _ value: Int) -> Int16 {
    guard selector >= 0, selector % 2 == 0 else { return badVerb }
    managerVariables[selector] = value
    return 0
}

/// A setting of a script.
@c(GetScriptVariable)
public func getScriptVariable(_ script: Int16, _ selector: Int16) -> Int {
    guard isRoman(script) else { return 0 }
    return scriptVariables[selector] ?? ScriptManager.scriptVariable(script: ScriptManager.romanScript, selector: ScriptVariable(rawValue: selector))
}
/// Changes a setting of a script.
@c(SetScriptVariable)
public func setScriptVariable(_ script: Int16, _ selector: Int16, _ value: Int) -> Int16 {
    guard isRoman(script) else { return badScript }
    guard selector >= 0, selector % 2 == 0 else { return badVerb }
    scriptVariables[selector] = value
    return 0
}

/// Whether a byte is a character or half of one: always a character.
@c(CharacterByteType)
public func characterByteType(_ text: UnsafePointer<UInt8>?, _ offset: Int16, _ script: Int16) -> Int16 { 0 }
/// What kind a character is.
@c(CharacterType)
public func characterType(_ text: UnsafePointer<UInt8>?, _ offset: Int16, _ script: Int16) -> Int16 { text.map { RomanText.type(of: $0[Int(offset)]) } ?? 0 }

/// Marks the bytes that characters of two bytes start with: none.
@c(FillParseTable)
public func fillParseTable(_ table: UnsafeMutablePointer<UInt8>?, _ script: Int16) -> UInt8 {
    guard let table, let bytes = ScriptManager.parseTable(for: isRoman(script) ? ScriptManager.romanScript : script) else { return 0 }
    table.update(from: bytes, count: bytes.count)
    return 1
}

/// Changes the case of a handle's text into another handle. The Roman script has no other forms of its characters.
@c(TransliterateText)
public func transliterateText(_ source: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ destination: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                              _ target: Int16, _ sources: Int, _ script: Int16) -> Int16 {
    guard isRoman(script) else { return badScript }
    let isUpper = UInt16(bitPattern: target) & 0x8000 != 0, isLower = target & 0x4000 != 0
    let text = handleBytes(source) ?? []
    if MemError() != 0 { return MemError() }
    return setHandleBytes(destination, isUpper ? text.map(RomanText.uppercase) : isLower ? text.map(RomanText.lowercase) : text)
}

/// A table of the script, by the number after 'itl': a program's own resource, for there is no system's.
@c(GetIntlResource)
public func getIntlResource(_ number: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    GetResource(0x6974_6C30 + UInt32(max(0, min(number, 9))), ScriptManager.romanScript)
}
/// Where a table is in such a resource: nowhere.
@c(GetIntlResourceTable)
public func getIntlResourceTable(_ script: Int16, _ table: Int16, _ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                                 _ offset: UnsafeMutablePointer<Int>?, _ length: UnsafeMutablePointer<Int>?) {
    handle?.pointee = nil
    offset?.pointee = 0
    length?.pointee = 0
}
/// Forgets the tables that were found, which are never kept.
@c(ClearIntlResourceCache) public func clearIntlResourceCache() {}
#endif
