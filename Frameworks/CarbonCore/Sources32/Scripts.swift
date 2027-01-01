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

/// The system's own table of tokens, which is made once.
nonisolated(unsafe) private var tokens: Handle?

/// A table of the script, by the number after 'itl': a program's own resource, or else the system's, which has only the tokens in 'itl4'.
@c(GetIntlResource)
public func getIntlResource(_ number: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    if let own = GetResource(0x6974_6C30 + UInt32(max(0, min(number, 9))), ScriptManager.romanScript) { return own }
    guard number == 4 else { return nil }
    if tokens == nil { tokens = makeHandle(TokensResource.roman.bytes) }
    return tokens
}

/// Where a table is in such a resource. The tables for words and lines, which would be in 'itl2', and the list of white space are nowhere.
@c(GetIntlResourceTable)
public func getIntlResourceTable(_ script: Int16, _ table: Int16, _ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                                 _ offset: UnsafeMutablePointer<Int>?, _ length: UnsafeMutablePointer<Int>?) {
    handle?.pointee = nil
    offset?.pointee = 0
    length?.pointee = 0
    guard isRoman(script), let table = TokensTable(rawValue: table), let found = getIntlResource(4), let bytes = handleBytes(found) else { return }
    let place = TokensResource.place(of: table, in: bytes)
    guard place.size > 0 else { return }
    handle?.pointee = UnsafeMutableRawPointer(found)
    offset?.pointee = place.offset
    length?.pointee = place.size
}

/// Forgets the tables that were found, which are never kept.
@c(ClearIntlResourceCache) public func clearIntlResourceCache() {}

/// Splits a program's text into tokens. The block, a TokenBlock, says what quotes and comments are; the tokens and their
/// texts are added to lists of the program's, as far as they have room. Without a resource, the characters are the Roman script's.
@c(IntlTokenize)
public func intlTokenize(_ block: UnsafeMutableRawPointer?) -> Int8 {
    guard let block else { return TokenizerResult.failed.rawValue }
    func long(_ offset: Int) -> Int { block.loadUnaligned(fromByteOffset: offset, as: Int.self) }
    func code(_ offset: Int, _ index: Int) -> Int16 { block.loadUnaligned(fromByteOffset: offset + 2 * index, as: Int16.self) }
    func pointer(_ offset: Int) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: long(offset)) }
    func flag(_ offset: Int) -> Bool { block.load(fromByteOffset: offset, as: UInt8.self) != 0 }

    var resource = TokensResource.roman
    if let handle = pointer(64) {
        guard let bytes = handleBytes(handle.assumingMemoryBound(to: UnsafeMutableRawPointer?.self)), let read = TokensResource(bytes) else { return TokenizerResult.failed.rawValue }
        resource = read
    }
    var tokenizer = TextTokenizer(resource: resource)
    let hasText = flag(32), isAdded = flag(33)
    tokenizer.lettersTakeDigits = flag(34)
    tokenizer.commentsNest = flag(35)
    tokenizer.quotes = (0 ..< 2).map { (left: code(36, $0), right: code(40, $0)) }.filter { $0.left != TokenCode.none }
    // The first token of a delimiter is the second in the block.
    func delimiter(_ offset: Int, _ index: Int) -> [Int16] { [code(offset, 2 * index + 1), code(offset, 2 * index)].filter { $0 != TokenCode.none } }
    tokenizer.comments = (0 ..< 2).map { (left: delimiter(44, $0), right: delimiter(52, $0)) }.filter { !$0.left.isEmpty }
    tokenizer.escape = code(60, 0)
    tokenizer.decimalPoint = code(62, 0)

    let source = pointer(0), text = source.map { Array(UnsafeRawBufferPointer(start: $0, count: max(long(4), 0))) } ?? []
    let (found, result) = tokenizer.tokens(of: text)
    var count = isAdded ? max(long(16), 0) : 0, used = isAdded && hasText ? max(long(28), 0) : 0
    defer {
        block.storeBytes(of: count, toByteOffset: 16, as: Int.self)
        if hasText { block.storeBytes(of: used, toByteOffset: 28, as: Int.self) }
    }
    for token in found {
        guard let list = pointer(8), count < long(12) else { return TokenizerResult.tooManyTokens.rawValue }
        var place: UnsafeMutableRawPointer?
        if hasText {
            let string = TextTokenizer.string(token.text)
            guard let strings = pointer(20), used + string.count <= long(24) else { return TokenizerResult.tooMuchText.rawValue }
            place = strings + used
            place?.copyMemory(from: string, byteCount: string.count)
            used += string.count
        }
        // A TokenRec: the code, where the token is in the text, its size, and its string.
        let record = list + 14 * count
        record.storeBytes(of: token.code, as: Int16.self)
        record.storeBytes(of: source! + token.range.lowerBound, toByteOffset: 2, as: UnsafeMutableRawPointer.self)
        record.storeBytes(of: token.range.count, toByteOffset: 6, as: Int.self)
        record.storeBytes(of: place, toByteOffset: 10, as: UnsafeMutableRawPointer?.self)
        count += 1
    }
    return result.rawValue
}
#endif
