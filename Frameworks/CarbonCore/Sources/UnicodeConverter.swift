import CarbonCorePrivate
import CoreFoundation

// UnicodeConverter.h: text to Unicode and back, with offsets and fallbacks.

private enum ConversionFlags {
    static let fallbacks: UInt32 = 1, loose: UInt32 = 0x20, unterminated: UInt32 = 0x40, run: UInt32 = 0x80, keepEncoding: UInt32 = 0x100, lineFeed: UInt32 = 0x1000
}

private typealias FallbackProc = @convention(c) (UnsafeMutablePointer<UInt16>, UInt, UnsafeMutablePointer<UInt>, UnsafeMutablePointer<UInt8>, UInt, UnsafeMutablePointer<UInt>,
                                                 UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32

/// The object behind the three kinds of converter references.
private final class ConverterRecord {
    /// The Unicode side, whose variant says how accents are written.
    var unicode: TextCodec
    var codecs: [TextCodec]
    var scripts: [Int16]
    /// The encoding that the last conversion ended in.
    var current = 0
    var fallback: FallbackProc?
    var fallbackOrder: UInt32 = 0
    var fallbackInfo: UnsafeMutableRawPointer?

    init(unicode: TextCodec, codecs: [TextCodec], scripts: [Int16] = []) {
        self.unicode = unicode
        self.codecs = codecs
        self.scripts = scripts
    }
}

/// The live converters. A reference that isn't one of them is an error for the caller, not a crash.
private let converters = Locked<[OpaquePointer: ConverterRecord]>([:])

private func converter(_ reference: OpaquePointer?) -> ConverterRecord? { reference.flatMap { key in converters.with { $0[key] } } }

private typealias ReferencePointer = UnsafeMutablePointer<OpaquePointer?>

private func add(_ record: ConverterRecord, _ reference: ReferencePointer) -> Int32 {
    let key = OpaquePointer(Unmanaged.passUnretained(record).toOpaque())
    converters.with { $0[key] = record }
    reference.pointee = key
    return 0
}

private func dispose(_ reference: ReferencePointer?) -> Int32 {
    guard let reference, let key = reference.pointee, converters.with({ $0.removeValue(forKey: key) }) != nil else { return TextStatus.parameter }
    reference.pointee = nil
    return 0
}

/// A mapping's two encodings.
private func codecs(_ mapping: UnsafeRawPointer?) -> (unicode: TextCodec, other: TextCodec)? {
    guard let mapping, let unicode = TextCodec(mapping.loadUnaligned(as: UInt32.self)), unicode.encoding.isUnicode,
          let other = TextCodec(mapping.loadUnaligned(fromByteOffset: 4, as: UInt32.self)) else { return nil }
    return (unicode, other)
}

private func create(_ mapping: UnsafeRawPointer?, _ reference: ReferencePointer?) -> Int32 {
    guard let reference, mapping != nil else { return TextStatus.parameter }
    guard let (unicode, other) = codecs(mapping) else { return TextStatus.unsupported }
    return add(ConverterRecord(unicode: unicode, codecs: [other]), reference)
}

private func create(_ encoding: UInt32, _ reference: ReferencePointer?) -> Int32 {
    guard let reference else { return TextStatus.parameter }
    guard let unicode = TextCodec(0x100), let other = TextCodec(encoding) else { return TextStatus.unsupported }
    return add(ConverterRecord(unicode: unicode, codecs: [other]), reference)
}

private func change(_ reference: OpaquePointer?, _ mapping: UnsafeRawPointer?) -> Int32 {
    guard let record = converter(reference), mapping != nil else { return TextStatus.parameter }
    guard let (unicode, other) = codecs(mapping) else { return TextStatus.unsupported }
    record.unicode = unicode
    record.codecs = [other]
    record.current = 0
    return 0
}

// MARK: Making converters

/// Makes a converter to Unicode for a mapping.
@_cdecl("CreateTextToUnicodeInfo")
public func CreateTextToUnicodeInfo(_ iUnicodeMapping: UnsafeRawPointer?, _ oTextToUnicodeInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(iUnicodeMapping, oTextToUnicodeInfo)
}

/// Makes a converter to Unicode for an encoding.
@_cdecl("CreateTextToUnicodeInfoByEncoding")
public func CreateTextToUnicodeInfoByEncoding(_ iEncoding: UInt32, _ oTextToUnicodeInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(iEncoding, oTextToUnicodeInfo)
}

/// Makes a converter from Unicode for a mapping.
@_cdecl("CreateUnicodeToTextInfo")
public func CreateUnicodeToTextInfo(_ iUnicodeMapping: UnsafeRawPointer?, _ oUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(iUnicodeMapping, oUnicodeToTextInfo)
}

/// Makes a converter from Unicode for an encoding.
@_cdecl("CreateUnicodeToTextInfoByEncoding")
public func CreateUnicodeToTextInfoByEncoding(_ iEncoding: UInt32, _ oUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    create(iEncoding, oUnicodeToTextInfo)
}

/// Gives a converter to Unicode another mapping.
@_cdecl("ChangeTextToUnicodeInfo")
public func ChangeTextToUnicodeInfo(_ ioTextToUnicodeInfo: OpaquePointer?, _ iUnicodeMapping: UnsafeRawPointer?) -> Int32 { change(ioTextToUnicodeInfo, iUnicodeMapping) }

/// Gives a converter from Unicode another mapping.
@_cdecl("ChangeUnicodeToTextInfo")
public func ChangeUnicodeToTextInfo(_ ioUnicodeToTextInfo: OpaquePointer?, _ iUnicodeMapping: UnsafeRawPointer?) -> Int32 { change(ioUnicodeToTextInfo, iUnicodeMapping) }

/// Frees a converter to Unicode, and clears the caller's reference.
@_cdecl("DisposeTextToUnicodeInfo")
public func DisposeTextToUnicodeInfo(_ ioTextToUnicodeInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 { dispose(ioTextToUnicodeInfo) }

/// Frees a converter from Unicode, and clears the caller's reference.
@_cdecl("DisposeUnicodeToTextInfo")
public func DisposeUnicodeToTextInfo(_ ioUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 { dispose(ioUnicodeToTextInfo) }

/// Frees a converter to several encodings, and clears the caller's reference.
@_cdecl("DisposeUnicodeToTextRunInfo")
public func DisposeUnicodeToTextRunInfo(_ ioUnicodeToTextRunInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 { dispose(ioUnicodeToTextRunInfo) }

private func createRun(_ encodings: [TextCodec?], unicode: UInt32, scripts: [Int16] = [], _ reference: ReferencePointer?) -> Int32 {
    guard let reference else { return TextStatus.parameter }
    let found = encodings.compactMap { $0 }
    guard found.count == encodings.count, let unicode = TextCodec(unicode) else { return TextStatus.unsupported }
    return add(ConverterRecord(unicode: unicode, codecs: found, scripts: scripts), reference)
}

/// Every Mac encoding, for a caller that names none.
private var everyMacEncoding: [TextCodec?] { (0...0x20).map { TextCodec($0) }.filter { $0 != nil } }

/// Makes a converter from Unicode to the encodings of some mappings, the best one first.
@_cdecl("CreateUnicodeToTextRunInfo")
public func CreateUnicodeToTextRunInfo(_ iNumberOfMappings: UInt, _ iUnicodeMappings: UnsafeRawPointer?, _ oUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard iNumberOfMappings > 0 else { return createRun(everyMacEncoding, unicode: 0x100, oUnicodeToTextInfo) }
    guard let iUnicodeMappings else { return TextStatus.parameter }
    let encodings = (0..<Int(iNumberOfMappings)).map { TextCodec(iUnicodeMappings.loadUnaligned(fromByteOffset: $0 * 12 + 4, as: UInt32.self)) }
    return createRun(encodings, unicode: iUnicodeMappings.loadUnaligned(as: UInt32.self), oUnicodeToTextInfo)
}

/// Makes a converter from Unicode to some encodings, the best one first.
@_cdecl("CreateUnicodeToTextRunInfoByEncoding")
public func CreateUnicodeToTextRunInfoByEncoding(_ iNumberOfEncodings: UInt, _ iEncodings: UnsafePointer<UInt32>?, _ oUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard iNumberOfEncodings > 0 else { return createRun(everyMacEncoding, unicode: 0x100, oUnicodeToTextInfo) }
    guard let iEncodings else { return TextStatus.parameter }
    return createRun((0..<Int(iNumberOfEncodings)).map { TextCodec(iEncodings[$0]) }, unicode: 0x100, oUnicodeToTextInfo)
}

/// Makes a converter from Unicode to the encodings of some scripts, the best one first.
@_cdecl("CreateUnicodeToTextRunInfoByScriptCode")
public func CreateUnicodeToTextRunInfoByScriptCode(_ iNumberOfScriptCodes: UInt, _ iScripts: UnsafePointer<Int16>?, _ oUnicodeToTextInfo: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard iNumberOfScriptCodes > 0 else { return createRun(everyMacEncoding, unicode: 0x100, oUnicodeToTextInfo) }
    guard let iScripts else { return TextStatus.parameter }
    let scripts = (0..<Int(iNumberOfScriptCodes)).map { iScripts[$0] }
    let encodings = scripts.map { EncodingNumber(script: $0, language: -128, region: -128, font: nil).flatMap { TextCodec($0.rawValue) } }
    return createRun(encodings, unicode: 0x100, scripts: scripts, oUnicodeToTextInfo)
}

private func reset(_ reference: OpaquePointer?) -> Int32 {
    guard let record = converter(reference) else { return TextStatus.parameter }
    record.current = 0
    return 0
}

/// Makes a converter forget what it converted.
@_cdecl("ResetTextToUnicodeInfo")
public func ResetTextToUnicodeInfo(_ ioTextToUnicodeInfo: OpaquePointer?) -> Int32 { reset(ioTextToUnicodeInfo) }

/// Makes a converter forget what it converted.
@_cdecl("ResetUnicodeToTextInfo")
public func ResetUnicodeToTextInfo(_ ioUnicodeToTextInfo: OpaquePointer?) -> Int32 { reset(ioUnicodeToTextInfo) }

/// Makes a converter forget what it converted.
@_cdecl("ResetUnicodeToTextRunInfo")
public func ResetUnicodeToTextRunInfo(_ ioUnicodeToTextRunInfo: OpaquePointer?) -> Int32 { reset(ioUnicodeToTextRunInfo) }

private func setFallback(_ reference: OpaquePointer?, _ proc: UnsafeMutableRawPointer?, _ flags: UInt32, _ info: UnsafeMutableRawPointer?) -> Int32 {
    guard let record = converter(reference) else { return TextStatus.parameter }
    record.fallback = proc.map { unsafeBitCast($0, to: FallbackProc.self) }
    record.fallbackOrder = flags & 3
    record.fallbackInfo = info
    return 0
}

/// Sets what a converter calls for characters that the encoding hasn't got.
@_cdecl("SetFallbackUnicodeToText")
public func SetFallbackUnicodeToText(_ iUnicodeToTextInfo: OpaquePointer?, _ iFallback: UnsafeMutableRawPointer?, _ iControlFlags: UInt32, _ iInfoPtr: UnsafeMutableRawPointer?) -> Int32 {
    setFallback(iUnicodeToTextInfo, iFallback, iControlFlags, iInfoPtr)
}

/// Sets what a converter calls for characters that none of its encodings has.
@_cdecl("SetFallbackUnicodeToTextRun")
public func SetFallbackUnicodeToTextRun(_ iUnicodeToTextRunInfo: OpaquePointer?, _ iFallback: UnsafeMutableRawPointer?, _ iControlFlags: UInt32, _ iInfoPtr: UnsafeMutableRawPointer?) -> Int32 {
    setFallback(iUnicodeToTextRunInfo, iFallback, iControlFlags, iInfoPtr)
}

// MARK: Offsets

/// Follows places in the source to where they end up in the output.
private struct OffsetMap {
    let wanted: [UInt]
    var found: [UInt] = []

    init(_ count: UInt, _ offsets: UnsafePointer<UInt>?) { wanted = offsets.map { pointer in (0..<Int(count)).map { pointer[$0] } } ?? [] }

    /// Notes that the source up to `end` begins at `output`.
    mutating func pass(sourceEnd: Int, output: Int) {
        while found.count < wanted.count, wanted[found.count] < UInt(sourceEnd) { found.append(UInt(output)) }
    }

    mutating func finish(source: Int, output: Int, _ count: UnsafeMutablePointer<UInt>?, _ offsets: UnsafeMutablePointer<UInt>?) {
        while found.count < wanted.count, wanted[found.count] == UInt(source) { found.append(UInt(output)) }
        count?.pointee = UInt(found.count)
        for (index, offset) in found.enumerated() { offsets?[index] = offset }
    }
}

// MARK: To Unicode

/// Turns text into Unicode.
@_cdecl("ConvertFromTextToUnicode")
public func ConvertFromTextToUnicode(_ iTextToUnicodeInfo: OpaquePointer?, _ iSourceLen: UInt, _ iSourceStr: UnsafeRawPointer?, _ iControlFlags: UInt32, _ iOffsetCount: UInt,
                                     _ iOffsetArray: UnsafePointer<UInt>?, _ oOffsetCount: UnsafeMutablePointer<UInt>?, _ oOffsetArray: UnsafeMutablePointer<UInt>?,
                                     _ iOutputBufLen: UInt, _ oSourceRead: UnsafeMutablePointer<UInt>?, _ oUnicodeLen: UnsafeMutablePointer<UInt>?,
                                     _ oUnicodeStr: UnsafeMutablePointer<UInt16>?) -> Int32 {
    oSourceRead?.pointee = 0
    oUnicodeLen?.pointee = 0
    oOffsetCount?.pointee = 0
    // QUIRK: turning line feeds into returns is an error here, not in the other direction. Observed on macOS 27.0, pinned by TestUnicodeConverter in Tests/main.m.
    guard let record = converter(iTextToUnicodeInfo), iControlFlags & ConversionFlags.lineFeed == 0, let iSourceStr, let oUnicodeStr else { return TextStatus.parameter }
    let source = UnsafeBufferPointer(start: iSourceStr.assumingMemoryBound(to: UInt8.self), count: Int(iSourceLen)), room = Int(clamping: iOutputBufLen) / 2
    if source.isEmpty { return 0 }
    if room == 0 { return TextStatus.bufferTooSmall }
    let codec = record.codecs[0]
    var read = 0, written = 0, status: Int32 = 0, map = OffsetMap(iOffsetCount, iOffsetArray)
    if !codec.isStateless {
        guard let text = codec.decodeAll(Array(source)) else { return TextStatus.malformed }
        let units = record.unicode.normalized(text)
        guard units.count <= room else { return TextStatus.outputFull }
        for unit in units { oUnicodeStr[written] = unit; written += 1 }
        read = source.count
    }
    loop: while read < source.count {
        switch codec.decode(UnsafeBufferPointer(rebasing: source[read...])) {
        case .partial: status = TextStatus.partial; break loop
        case .malformed: status = TextStatus.malformed; break loop
        case let .text(text, count):
            let units = record.unicode.normalized(text)
            guard written + units.count <= room else { status = TextStatus.outputFull; break loop }
            map.pass(sourceEnd: read + count, output: written * 2)
            for unit in units { oUnicodeStr[written] = unit; written += 1 }
            read += count
        }
    }
    map.finish(source: read, output: written * 2, oOffsetCount, oOffsetArray)
    oSourceRead?.pointee = UInt(read)
    oUnicodeLen?.pointee = UInt(written * 2)
    return status
}

/// Turns a string with a length byte into Unicode.
@_cdecl("ConvertFromPStringToUnicode")
public func ConvertFromPStringToUnicode(_ iTextToUnicodeInfo: OpaquePointer?, _ iPascalStr: UnsafePointer<UInt8>?, _ iOutputBufLen: UInt, _ oUnicodeLen: UnsafeMutablePointer<UInt>?,
                                        _ oUnicodeStr: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let iPascalStr else { return TextStatus.parameter }
    return ConvertFromTextToUnicode(iTextToUnicodeInfo, UInt(iPascalStr.pointee), iPascalStr + 1, 0, 0, nil, nil, nil, iOutputBufLen, nil, oUnicodeLen, oUnicodeStr)
}

/// How much of a text can be cut off at a length without cutting a character.
@_cdecl("TruncateForTextToUnicode")
public func TruncateForTextToUnicode(_ iTextToUnicodeInfo: OpaquePointer?, _ iSourceLen: UInt, _ iSourceStr: UnsafeRawPointer?, _ iMaxLen: UInt, _ oTruncatedLen: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let record = converter(iTextToUnicodeInfo), let iSourceStr, let oTruncatedLen else { return TextStatus.parameter }
    let source = UnsafeBufferPointer(start: iSourceStr.assumingMemoryBound(to: UInt8.self), count: Int(iSourceLen)), limit = Int(clamping: iMaxLen)
    var end = 0
    while end < source.count {
        let step: Int
        switch record.codecs[0].decode(UnsafeBufferPointer(rebasing: source[end...])) {
        case let .text(_, count), let .malformed(count): step = count
        case .partial: step = source.count
        }
        if end + step > limit { break }
        end += step
    }
    oTruncatedLen.pointee = UInt(min(end, source.count))
    return 0
}

// MARK: From Unicode

/// One piece of output, and the encoding it is in.
private struct Piece { var bytes: [UInt8], codec: Int, usedFallback = false }

private extension ConverterRecord {
    /// The bytes for a character in the first encoding that has it.
    func exact(_ units: [UInt16], _ flags: UInt32, _ isRun: Bool) -> Piece? {
        let order: [Int]
        if !isRun { order = [0] } else if flags & ConversionFlags.keepEncoding != 0 { order = [current] + codecs.indices.filter { $0 != current } } else { order = Array(codecs.indices) }
        for index in order {
            if let bytes = codecs[index].encode(units) { return Piece(bytes: bytes, codec: index) }
        }
        return nil
    }

    /// Asks the caller's fallback.
    func custom(_ units: [UInt16], _ room: Int, _ index: Int) -> Piece? {
        guard let fallback else { return nil }
        var units = units, used: UInt = 0, made: UInt = 0, output = [UInt8](repeating: 0, count: max(1, min(room, 4096)))
        let size = UInt(units.count * 2), mapping = [unicode.encoding.rawValue, codecs[index].encoding.rawValue, UInt32(bitPattern: -1)]
        let status = mapping.withUnsafeBytes { fallback(&units, size, &used, &output, UInt(min(room, output.count)), &made, fallbackInfo, $0.baseAddress) }
        guard status == 0, made <= UInt(output.count) else { return nil }
        return Piece(bytes: Array(output.prefix(Int(made))), codec: index, usedFallback: true)
    }

    func substitute(_ units: [UInt16], _ room: Int, _ isRun: Bool) -> Piece {
        let index = isRun ? current : 0
        let standard = Substitute.fallback(units, codecs[index]), isStandard = standard != (codecs[index].encode([0x3F]) ?? [0x3F])
        let own = Piece(bytes: standard, codec: index, usedFallback: true)
        switch fallbackOrder {
        case 1, 3: return custom(units, room, index) ?? own
        case 2: return isStandard ? own : custom(units, room, index) ?? own
        default: return own
        }
    }
}

/// Turns Unicode into text. A new encoding in the output calls `began`, which says whether there is room to note it.
private func convert(_ record: ConverterRecord, _ source: UnsafeBufferPointer<UInt16>, _ flags: UInt32, _ map: inout OffsetMap, _ output: UnsafeMutablePointer<UInt8>, _ room: Int,
                     isRun: Bool, began: (Int, Int) -> Bool) -> (status: Int32, read: Int, written: Int) {
    var read = 0, written = 0, usedFallbacks = false, last = -1
    func finish(_ status: Int32) -> (Int32, Int, Int) { (status == 0 && usedFallbacks ? TextStatus.usedFallbacks : status, read, written) }
    // An unterminated text may go on with an accent for its last letter.
    var end = source.count
    if flags & ConversionFlags.unterminated != 0, end > 0 {
        end -= 1
        while end > 0, isAccent(source[end]) || source[end] & 0xFC00 == 0xDC00 { end -= 1 }
    }
    while read < end {
        if source[read] & 0xFC00 == 0xD800, read + 1 == source.count { return finish(TextStatus.partial) }
        var length = characterLength(source, read)
        var piece: Piece?
        let element = flags & ConversionFlags.loose != 0 ? elementLength(source, read) : length
        if element > length, let composed = Substitute.transformed(Array(source[read..<read + element]), .C), composed.count == 1,
           let found = record.exact(composed, flags, isRun) {
            piece = found
            length = element
        }
        var units = Array(source[read..<read + length])
        // QUIRK: only where loose mappings are wanted too. Observed on macOS 27.0, pinned by TestUnicodeConverter in Tests/main.m.
        if flags & ConversionFlags.lineFeed != 0, flags & ConversionFlags.loose != 0, units == [0x0A] { units = [0x0D] }
        if piece == nil { piece = record.exact(units, flags, isRun) }
        if piece == nil, flags & ConversionFlags.loose != 0 {
            let index = isRun ? record.current : 0
            piece = Substitute.loose(units, record.codecs[index]).map { Piece(bytes: $0, codec: index) }
        }
        if piece == nil {
            guard flags & ConversionFlags.fallbacks != 0 else { return finish(TextStatus.unmappable) }
            piece = record.substitute(units, room - written, isRun)
        }
        guard let piece else { return finish(TextStatus.unmappable) }
        guard written + piece.bytes.count <= room else { return finish(TextStatus.outputFull) }
        if piece.codec != last {
            guard began(piece.codec, written) else { return finish(TextStatus.arrayFull) }
            last = piece.codec
            record.current = piece.codec
        }
        if piece.usedFallback { usedFallbacks = true }
        map.pass(sourceEnd: (read + length) * 2, output: written)
        for byte in piece.bytes { output[written] = byte; written += 1 }
        read += length
    }
    return finish(end < source.count ? TextStatus.incomplete : 0)
}

/// Turns Unicode into text in one encoding.
@_cdecl("ConvertFromUnicodeToText")
public func ConvertFromUnicodeToText(_ iUnicodeToTextInfo: OpaquePointer?, _ iUnicodeLen: UInt, _ iUnicodeStr: UnsafePointer<UInt16>?, _ iControlFlags: UInt32, _ iOffsetCount: UInt,
                                     _ iOffsetArray: UnsafePointer<UInt>?, _ oOffsetCount: UnsafeMutablePointer<UInt>?, _ oOffsetArray: UnsafeMutablePointer<UInt>?,
                                     _ iOutputBufLen: UInt, _ oInputRead: UnsafeMutablePointer<UInt>?, _ oOutputLen: UnsafeMutablePointer<UInt>?, _ oOutputStr: UnsafeMutableRawPointer?) -> Int32 {
    oInputRead?.pointee = 0
    oOutputLen?.pointee = 0
    oOffsetCount?.pointee = 0
    guard let record = converter(iUnicodeToTextInfo), let iUnicodeStr, let oOutputStr else { return TextStatus.parameter }
    var map = OffsetMap(iOffsetCount, iOffsetArray)
    let source = UnsafeBufferPointer(start: iUnicodeStr, count: Int(iUnicodeLen / 2))
    let result = convert(record, source, iControlFlags, &map, oOutputStr.assumingMemoryBound(to: UInt8.self), Int(clamping: iOutputBufLen), isRun: false) { _, _ in true }
    map.finish(source: result.read * 2, output: result.written, oOffsetCount, oOffsetArray)
    oInputRead?.pointee = UInt(result.read * 2)
    oOutputLen?.pointee = UInt(result.written)
    return result.status
}

/// Turns Unicode into a string with a length byte, as much as fits, with something close for what the encoding hasn't got.
@_cdecl("ConvertFromUnicodeToPString")
public func ConvertFromUnicodeToPString(_ iUnicodeToTextInfo: OpaquePointer?, _ iUnicodeLen: UInt, _ iUnicodeStr: UnsafePointer<UInt16>?, _ oPascalStr: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let oPascalStr else { return TextStatus.parameter }
    var length: UInt = 0
    let status = ConvertFromUnicodeToText(iUnicodeToTextInfo, iUnicodeLen, iUnicodeStr, ConversionFlags.fallbacks | ConversionFlags.loose, 0, nil, nil, nil, 255, nil, &length, oPascalStr + 1)
    oPascalStr.pointee = UInt8(length)
    return status == TextStatus.usedFallbacks ? 0 : status
}

/// How much of a Unicode text can be cut off at a length without cutting a character or its accents.
@_cdecl("TruncateForUnicodeToText")
public func TruncateForUnicodeToText(_ iUnicodeToTextInfo: OpaquePointer?, _ iSourceLen: UInt, _ iSourceStr: UnsafePointer<UInt16>?, _ iControlFlags: UInt32, _ iMaxLen: UInt,
                                     _ oTruncatedLen: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard converter(iUnicodeToTextInfo) != nil, let iSourceStr, let oTruncatedLen else { return TextStatus.parameter }
    let source = UnsafeBufferPointer(start: iSourceStr, count: Int(iSourceLen / 2)), limit = Int(clamping: iMaxLen) / 2
    var end = 0
    while end < source.count {
        let length = elementLength(source, end)
        if end + length > limit { break }
        end += length
    }
    oTruncatedLen.pointee = UInt(end * 2)
    return 0
}

private func convertRuns(_ reference: OpaquePointer?, _ length: UInt, _ text: UnsafePointer<UInt16>?, _ flags: UInt32, _ map: inout OffsetMap, _ room: UInt, _ output: UnsafeMutableRawPointer?,
                         began: (ConverterRecord, Int, Int) -> Bool) -> (status: Int32, read: Int, written: Int) {
    // Staying in an encoding only means something when there may be several.
    guard let record = converter(reference), let text, let output,
          flags & (ConversionFlags.run | ConversionFlags.keepEncoding) != ConversionFlags.keepEncoding else { return (TextStatus.parameter, 0, 0) }
    record.current = 0
    return convert(record, UnsafeBufferPointer(start: text, count: Int(length / 2)), flags, &map, output.assumingMemoryBound(to: UInt8.self), Int(clamping: room),
                   isRun: flags & ConversionFlags.run != 0) { began(record, $0, $1) }
}

/// Turns Unicode into text in several encodings, and notes where each begins.
@_cdecl("ConvertFromUnicodeToTextRun")
public func ConvertFromUnicodeToTextRun(_ iUnicodeToTextInfo: OpaquePointer?, _ iUnicodeLen: UInt, _ iUnicodeStr: UnsafePointer<UInt16>?, _ iControlFlags: UInt32, _ iOffsetCount: UInt,
                                        _ iOffsetArray: UnsafePointer<UInt>?, _ oOffsetCount: UnsafeMutablePointer<UInt>?, _ oOffsetArray: UnsafeMutablePointer<UInt>?,
                                        _ iOutputBufLen: UInt, _ oInputRead: UnsafeMutablePointer<UInt>?, _ oOutputLen: UnsafeMutablePointer<UInt>?, _ oOutputStr: UnsafeMutableRawPointer?,
                                        _ iEncodingRunBufLen: UInt, _ oEncodingRunOutLen: UnsafeMutablePointer<UInt>?, _ oEncodingRuns: UnsafeMutableRawPointer?) -> Int32 {
    var map = OffsetMap(iOffsetCount, iOffsetArray), runs = 0
    let result = convertRuns(iUnicodeToTextInfo, iUnicodeLen, iUnicodeStr, iControlFlags, &map, iOutputBufLen, oOutputStr) { record, index, offset in
        guard runs < Int(clamping: iEncodingRunBufLen), let oEncodingRuns else { return oEncodingRuns == nil }
        oEncodingRuns.storeBytes(of: UInt(offset), toByteOffset: runs * encodingRunSize, as: UInt.self)
        oEncodingRuns.storeBytes(of: record.codecs[index].encoding.rawValue, toByteOffset: runs * encodingRunSize + MemoryLayout<UInt>.size, as: UInt32.self)
        runs += 1
        return true
    }
    map.finish(source: result.read * 2, output: result.written, oOffsetCount, oOffsetArray)
    oInputRead?.pointee = UInt(result.read * 2)
    oOutputLen?.pointee = UInt(result.written)
    oEncodingRunOutLen?.pointee = UInt(runs)
    return result.status
}

/// Turns Unicode into text in several scripts, and notes where each begins.
@_cdecl("ConvertFromUnicodeToScriptCodeRun")
public func ConvertFromUnicodeToScriptCodeRun(_ iUnicodeToTextInfo: OpaquePointer?, _ iUnicodeLen: UInt, _ iUnicodeStr: UnsafePointer<UInt16>?, _ iControlFlags: UInt32, _ iOffsetCount: UInt,
                                              _ iOffsetArray: UnsafePointer<UInt>?, _ oOffsetCount: UnsafeMutablePointer<UInt>?, _ oOffsetArray: UnsafeMutablePointer<UInt>?,
                                              _ iOutputBufLen: UInt, _ oInputRead: UnsafeMutablePointer<UInt>?, _ oOutputLen: UnsafeMutablePointer<UInt>?, _ oOutputStr: UnsafeMutableRawPointer?,
                                              _ iScriptRunBufLen: UInt, _ oScriptRunOutLen: UnsafeMutablePointer<UInt>?, _ oScriptCodeRuns: UnsafeMutableRawPointer?) -> Int32 {
    var map = OffsetMap(iOffsetCount, iOffsetArray), runs = 0
    let result = convertRuns(iUnicodeToTextInfo, iUnicodeLen, iUnicodeStr, iControlFlags, &map, iOutputBufLen, oOutputStr) { record, index, offset in
        guard runs < Int(clamping: iScriptRunBufLen), let oScriptCodeRuns else { return oScriptCodeRuns == nil }
        let script = record.scripts.isEmpty ? record.codecs[index].encoding.script?.script ?? 0 : record.scripts[index]
        oScriptCodeRuns.storeBytes(of: UInt(offset), toByteOffset: runs * scriptRunSize, as: UInt.self)
        oScriptCodeRuns.storeBytes(of: script, toByteOffset: runs * scriptRunSize + MemoryLayout<UInt>.size, as: Int16.self)
        runs += 1
        return true
    }
    map.finish(source: result.read * 2, output: result.written, oOffsetCount, oOffsetArray)
    oInputRead?.pointee = UInt(result.read * 2)
    oOutputLen?.pointee = UInt(result.written)
    oScriptRunOutLen?.pointee = UInt(runs)
    return result.status
}

private let scriptRunSize = MemoryLayout<UInt>.size + 2

// MARK: Mappings

/// The mappings between Unicode and other encodings that fit a filter.
private func mappings(_ filter: UInt32, _ pattern: UnsafeRawPointer?) -> [(unicode: UInt32, other: UInt32)] {
    let unicode = EncodingNumber(pattern?.loadUnaligned(as: UInt32.self) ?? 0), other = EncodingNumber(pattern?.loadUnaligned(fromByteOffset: 4, as: UInt32.self) ?? 0)
    func fits(_ candidate: EncodingNumber, _ wanted: EncodingNumber, _ shift: UInt32) -> Bool {
        let filter = filter >> shift
        return (filter & 1 == 0 || candidate.base == wanted.resolved.base) && (filter & 2 == 0 || candidate.variant == wanted.variant) && (filter & 4 == 0 || candidate.format == wanted.format)
    }
    return EncodingNumber.legacy.map(EncodingNumber.init).filter { fits($0, other, 3) }.flatMap { legacy in
        legacy.destinations.map(EncodingNumber.init).filter { $0.isUnicode && $0.format == 0 && fits($0, unicode, 0) }.reversed().map { ($0.rawValue, legacy.rawValue) }
    }
}

/// How many mappings fit a filter.
@_cdecl("CountUnicodeMappings")
public func CountUnicodeMappings(_ iFilter: UInt32, _ iFindMapping: UnsafeRawPointer?, _ oActualCount: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let oActualCount, iFilter == 0 || iFindMapping != nil else { return TextStatus.parameter }
    oActualCount.pointee = UInt(mappings(iFilter, iFindMapping).count)
    return 0
}

/// The mappings that fit a filter.
@_cdecl("QueryUnicodeMappings")
public func QueryUnicodeMappings(_ iFilter: UInt32, _ iFindMapping: UnsafeRawPointer?, _ iMaxCount: UInt, _ oActualCount: UnsafeMutablePointer<UInt>?, _ oReturnedMappings: UnsafeMutableRawPointer?) -> Int32 {
    guard let oActualCount, let oReturnedMappings, iFilter == 0 || iFindMapping != nil else { return TextStatus.parameter }
    let found = mappings(iFilter, iFindMapping)
    for (index, mapping) in found.prefix(Int(clamping: iMaxCount)).enumerated() {
        oReturnedMappings.storeBytes(of: mapping.unicode, toByteOffset: index * 12, as: UInt32.self)
        oReturnedMappings.storeBytes(of: mapping.other, toByteOffset: index * 12 + 4, as: UInt32.self)
        // The version of the mapping that HFS+ uses, which is the last for these.
        oReturnedMappings.storeBytes(of: 4, toByteOffset: index * 12 + 8, as: Int32.self)
    }
    oActualCount.pointee = UInt(min(found.count, Int(clamping: iMaxCount)))
    return found.count > Int(clamping: iMaxCount) ? TextStatus.arrayFull : 0
}
