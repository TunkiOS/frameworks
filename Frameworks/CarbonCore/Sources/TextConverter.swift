import CarbonCorePrivate
import CoreFoundation

// TextEncodingConverter.h: a stream of bytes from one encoding to another, by way of Unicode, and guesses at an encoding.

/// The object behind a converter reference.
private final class StreamConverter {
    let source: TextCodec
    let destinations: [TextCodec]
    let path: [UInt32]
    var allowsFallbacks = true, allowsLoose = true
    var current = 0
    /// The escape sequence or shift that is in force, for encodings that switch between character sets.
    var inputEscape: [UInt8] = [], outputEscape: [UInt8] = []

    init(source: TextCodec, destinations: [TextCodec], path: [UInt32]) {
        self.source = source
        self.destinations = destinations
        self.path = path
    }

    func reset() {
        current = 0
        inputEscape = []
        outputEscape = []
    }

    // MARK: Encodings with escape sequences

    private static let toASCII: [UInt8] = [0x1B, 0x28, 0x42]

    /// How long the escape sequence at the start of some bytes is: escape, any of a range of bytes, and a last one.
    private static func escapeLength(_ bytes: ArraySlice<UInt8>) -> Int? {
        guard bytes.first == 0x1B else { return nil }
        var length = 1
        for byte in bytes.dropFirst() {
            length += 1
            if !(0x20...0x2F).contains(byte) { return length }
        }
        return nil
    }

    /// Reads a chunk of an encoding that switches. The switches of earlier chunks go before it.
    func decodeStateful(_ bytes: [UInt8]) -> (units: [UInt16], read: Int, status: Int32) {
        var end = bytes.count, escape = inputEscape, isDouble = !inputEscape.isEmpty, inPair = false, index = 0, lastWhole = 0
        while index < bytes.count {
            if bytes[index] == 0x1B {
                guard let length = Self.escapeLength(bytes[index...]) else { end = index; break }
                let sequence = Array(bytes[index..<index + length])
                index += length
                isDouble = sequence.count > 1 && sequence[1] == 0x24
                escape = sequence == Self.toASCII ? [] : sequence
            } else {
                index += 1
                if isDouble, bytes[index - 1] >= 0x21 { inPair.toggle() }
            }
            if !inPair { lastWhole = index }
        }
        var status: Int32 = end < bytes.count ? TextStatus.partial : 0
        if inPair, source.encoding.base >= 0x820, source.encoding.base <= 0x822 {
            end = min(end, lastWhole)
            status = TextStatus.partial
        }
        let chunk = Array(bytes[..<end])
        guard let units = source.decodeAll(inputEscape + chunk) else { return ([], 0, TextStatus.malformed) }
        // Only the Japanese encodings are remembered from one chunk to the next; the others begin every line afresh.
        if (0x820...0x822).contains(source.encoding.base) { inputEscape = escape }
        return (units, end, status)
    }

    /// The bytes to add for a character that Core Foundation wrote on its own, as escape, character, and escape back.
    func joined(_ bytes: [UInt8], to codec: TextCodec) -> [UInt8] {
        guard (0x820...0x822).contains(codec.encoding.base) else { return bytes }
        guard let length = Self.escapeLength(bytes[...]) else {
            defer { outputEscape = [] }
            return outputEscape.isEmpty ? bytes : Self.toASCII + bytes
        }
        let escape = Array(bytes[..<length])
        var text = Array(bytes[length...])
        if text.suffix(3) == Self.toASCII[...] { text.removeLast(3) }
        defer { outputEscape = escape }
        return outputEscape == escape ? text : escape + text
    }

    /// The bytes for one character, or something close to it.
    func encode(_ units: [UInt16], _ index: Int) -> [UInt8]? {
        let codec = destinations[index]
        if let bytes = codec.encode(units) { return bytes }
        if allowsLoose, let bytes = Substitute.loose(units, codec) { return bytes }
        return allowsFallbacks ? Substitute.fallback(units, codec) : nil
    }
}

private func converter(_ reference: OpaquePointer?) -> StreamConverter? {
    reference.map { Unmanaged<StreamConverter>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func make(_ reference: UnsafeMutablePointer<OpaquePointer?>?, _ path: [UInt32], to destinations: [UInt32]) -> Int32 {
    guard let reference, let first = path.first, !destinations.isEmpty else { return TextStatus.parameter }
    reference.pointee = nil
    let last = destinations.compactMap { TextCodec($0) }
    // QUIRK: the number for runs of several encodings is a wrong parameter, others that are no encoding are unsupported ones. Observed on macOS 27.0, pinned by TestTextConverter in Tests/main.m.
    guard let source = TextCodec(first), last.count == destinations.count else {
        return ([first] + destinations).contains { EncodingNumber($0).base == 0xFFF } ? TextStatus.parameter : TextStatus.unsupported
    }
    reference.pointee = OpaquePointer(Unmanaged.passRetained(StreamConverter(source: source, destinations: last, path: path)).toOpaque())
    return 0
}

/// Makes a converter from one encoding to another.
@_cdecl("TECCreateConverter")
public func TECCreateConverter(_ newEncodingConverter: UnsafeMutablePointer<OpaquePointer?>?, _ inputEncoding: UInt32, _ outputEncoding: UInt32) -> Int32 {
    make(newEncodingConverter, [inputEncoding, outputEncoding], to: [outputEncoding])
}

/// Makes a converter that goes through some encodings in order.
@_cdecl("TECCreateConverterFromPath")
public func TECCreateConverterFromPath(_ newEncodingConverter: UnsafeMutablePointer<OpaquePointer?>?, _ inPath: UnsafePointer<UInt32>?, _ inEncodings: UInt) -> Int32 {
    guard let inPath, inEncodings >= 2 else { return TextStatus.parameter }
    let path = (0..<Int(inEncodings)).map { inPath[$0] }
    return make(newEncodingConverter, path, to: [path[path.count - 1]])
}

/// Makes a converter to several encodings, the best one first.
@_cdecl("TECCreateOneToManyConverter")
public func TECCreateOneToManyConverter(_ newEncodingConverter: UnsafeMutablePointer<OpaquePointer?>?, _ inputEncoding: UInt32, _ numOutputEncodings: UInt, _ outputEncodings: UnsafePointer<UInt32>?) -> Int32 {
    guard let outputEncodings else { return TextStatus.parameter }
    let outputs = (0..<Int(numOutputEncodings)).map { outputEncodings[$0] }
    return make(newEncodingConverter, [inputEncoding] + outputs, to: outputs)
}

/// Frees a converter.
@_cdecl("TECDisposeConverter")
public func TECDisposeConverter(_ newEncodingConverter: OpaquePointer?) -> Int32 {
    guard let newEncodingConverter else { return TextStatus.parameter }
    Unmanaged<StreamConverter>.fromOpaque(UnsafeRawPointer(newEncodingConverter)).release()
    return 0
}

/// Makes a converter forget the text before.
@_cdecl("TECClearConverterContextInfo")
public func TECClearConverterContextInfo(_ encodingConverter: OpaquePointer?) -> Int32 {
    guard let converter = converter(encodingConverter) else { return TextStatus.parameter }
    converter.reset()
    return 0
}

/// Says whether a converter may put something close for characters that the new encoding hasn't got.
@_cdecl("TECSetBasicOptions")
public func TECSetBasicOptions(_ encodingConverter: OpaquePointer?, _ controlFlags: UInt32) -> Int32 {
    guard let converter = converter(encodingConverter) else { return TextStatus.parameter }
    converter.allowsFallbacks = controlFlags & 1 << 16 == 0
    converter.allowsLoose = controlFlags & 1 << 17 == 0
    return 0
}

/// The encodings that a converter goes through, in a handle.
@_cdecl("TECGetEncodingList")
public func TECGetEncodingList(_ encodingConverter: OpaquePointer?, _ numEncodings: UnsafeMutablePointer<UInt>?, _ encodingList: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int32 {
    guard let converter = converter(encodingConverter), let numEncodings, let list = encodingList?.pointee else { return TextStatus.parameter }
    let status = setHandleBytes(list, converter.path.withUnsafeBytes { Array($0) })
    numEncodings.pointee = status == 0 ? UInt(converter.path.count) : 0
    return Int32(status)
}

// MARK: Converting

private func convert(_ converter: StreamConverter, _ input: UnsafePointer<UInt8>?, _ length: UInt, _ output: UnsafeMutablePointer<UInt8>?, _ outputLength: UInt,
                     isRun: Bool, began: (Int, Int) -> Bool) -> (status: Int32, read: Int, written: Int) {
    guard let input, let output else { return (length == 0 ? 0 : TextStatus.parameter, 0, 0) }
    let bytes = UnsafeBufferPointer(start: input, count: Int(length)), room = Int(clamping: outputLength)
    let smallest = converter.destinations[0].encoding.isUnicode && converter.destinations[0].encoding.format == 0 ? 2 : 1
    if bytes.isEmpty { return (0, 0, 0) }
    if room < smallest { return (TextStatus.bufferTooSmall, 0, 0) }
    var read = 0, written = 0, last = -1

    /// Writes one character. `nil` when it is written.
    func write(_ units: [UInt16]) -> Int32? {
        var index = 0
        if isRun, let found = ([converter.current] + converter.destinations.indices.filter { $0 != converter.current }).first(where: { converter.destinations[$0].encode(units) != nil }) {
            index = found
        }
        let escape = converter.outputEscape
        guard let piece = converter.encode(units, index) else { return TextStatus.unmappable }
        let bytes = converter.joined(piece, to: converter.destinations[index])
        guard written + bytes.count <= room else {
            converter.outputEscape = escape
            return TextStatus.outputFull
        }
        if index != last {
            guard began(index, written) else { return TextStatus.arrayFull }
            last = index
            converter.current = index
        }
        for byte in bytes { output[written] = byte; written += 1 }
        return nil
    }

    // Encodings that shift between sets, other than the Japanese ones, and UTF-7, are written a chunk at a time.
    let destination = converter.destinations[0]
    let writesChunks = !destination.isStateless && !(0x820...0x822).contains(destination.encoding.base)
    var chunk: [UInt16] = [], status: Int32 = 0
    if !converter.source.isStateless {
        let decoded = converter.decodeStateful(Array(bytes))
        status = decoded.status
        if status == TextStatus.malformed { return (status, 0, 0) }
        if writesChunks { chunk = decoded.units } else {
            var index = 0
            while index < decoded.units.count {
                let count = decoded.units.withUnsafeBufferPointer { characterLength($0, index) }
                if let failure = write(Array(decoded.units[index..<index + count])) { return (failure, 0, written) }
                index += count
            }
        }
        read = decoded.read
    } else {
        loop: while read < bytes.count {
            let units: [UInt16], count: Int
            switch converter.source.decode(UnsafeBufferPointer(rebasing: bytes[read...])) {
            case .partial: status = TextStatus.partial; break loop
            // QUIRK: bytes that no character has become U+FFFD. Observed on macOS 27.0, pinned by TestTextConverter in Tests/main.m.
            case let .malformed(length): (units, count) = ([0xFFFD], length)
            case let .text(text, length): (units, count) = (text, length)
            }
            if writesChunks { chunk += units } else if let failure = write(units) { status = failure; break loop }
            read += count
        }
    }
    if writesChunks, !chunk.isEmpty {
        guard let made = destination.bytes(chunk) ?? destination.bytes(chunk.flatMap { destination.bytes([$0]) == nil ? [0x3F] : [$0] }) else { return (TextStatus.unmappable, 0, 0) }
        guard made.count <= room else { return (TextStatus.outputFull, 0, 0) }
        _ = began(0, 0)
        for byte in made { output[written] = byte; written += 1 }
    }
    return (status, read, written)
}

/// Converts the next piece of a text.
@_cdecl("TECConvertText")
public func TECConvertText(_ encodingConverter: OpaquePointer?, _ inputBuffer: UnsafePointer<UInt8>?, _ inputBufferLength: UInt, _ actualInputLength: UnsafeMutablePointer<UInt>?,
                           _ outputBuffer: UnsafeMutablePointer<UInt8>?, _ outputBufferLength: UInt, _ actualOutputLength: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let converter = converter(encodingConverter) else { return TextStatus.parameter }
    let result = convert(converter, inputBuffer, inputBufferLength, outputBuffer, outputBufferLength, isRun: false) { _, _ in true }
    actualInputLength?.pointee = UInt(result.read)
    actualOutputLength?.pointee = UInt(result.written)
    return result.status
}

/// Writes what a converter still holds at the end of a text.
@_cdecl("TECFlushText")
public func TECFlushText(_ encodingConverter: OpaquePointer?, _ outputBuffer: UnsafeMutablePointer<UInt8>?, _ outputBufferLength: UInt, _ actualOutputLength: UnsafeMutablePointer<UInt>?) -> Int32 {
    actualOutputLength?.pointee = 0
    guard let converter = converter(encodingConverter) else { return TextStatus.parameter }
    if !converter.outputEscape.isEmpty {
        guard outputBufferLength >= 3, let outputBuffer else { return TextStatus.outputFull }
        // The escape sequence back to ASCII.
        for (index, byte) in [0x1B, 0x28, 0x42].enumerated() { outputBuffer[index] = UInt8(byte) }
        actualOutputLength?.pointee = 3
    }
    converter.reset()
    return 0
}

/// Converts the next piece of a text to several encodings, and notes where each begins.
@_cdecl("TECConvertTextToMultipleEncodings")
public func TECConvertTextToMultipleEncodings(_ encodingConverter: OpaquePointer?, _ inputBuffer: UnsafePointer<UInt8>?, _ inputBufferLength: UInt, _ actualInputLength: UnsafeMutablePointer<UInt>?,
                                              _ outputBuffer: UnsafeMutablePointer<UInt8>?, _ outputBufferLength: UInt, _ actualOutputLength: UnsafeMutablePointer<UInt>?,
                                              _ outEncodingsBuffer: UnsafeMutableRawPointer?, _ maxOutEncodingRuns: UInt, _ actualOutEncodingRuns: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let converter = converter(encodingConverter), let outEncodingsBuffer else { return TextStatus.parameter }
    var runs = 0
    let result = convert(converter, inputBuffer, inputBufferLength, outputBuffer, outputBufferLength, isRun: true) { index, offset in
        guard runs < Int(clamping: maxOutEncodingRuns) else { return false }
        outEncodingsBuffer.storeBytes(of: UInt(offset), toByteOffset: runs * encodingRunSize, as: UInt.self)
        outEncodingsBuffer.storeBytes(of: converter.destinations[index].encoding.rawValue, toByteOffset: runs * encodingRunSize + MemoryLayout<UInt>.size, as: UInt32.self)
        runs += 1
        return true
    }
    actualInputLength?.pointee = UInt(result.read)
    actualOutputLength?.pointee = UInt(result.written)
    actualOutEncodingRuns?.pointee = UInt(runs)
    return result.status
}

/// Writes what a converter to several encodings still holds at the end of a text.
@_cdecl("TECFlushMultipleEncodings")
public func TECFlushMultipleEncodings(_ encodingConverter: OpaquePointer?, _ outputBuffer: UnsafeMutablePointer<UInt8>?, _ outputBufferLength: UInt, _ actualOutputLength: UnsafeMutablePointer<UInt>?,
                                      _ outEncodingsBuffer: UnsafeMutableRawPointer?, _ maxOutEncodingRuns: UInt, _ actualOutEncodingRuns: UnsafeMutablePointer<UInt>?) -> Int32 {
    actualOutEncodingRuns?.pointee = 0
    return TECFlushText(encodingConverter, outputBuffer, outputBufferLength, actualOutputLength)
}

// MARK: Guessing

/// The object behind a sniffer reference: the encodings to test for.
private final class Sniffer {
    let encodings: [UInt32]
    init(_ encodings: [UInt32]) { self.encodings = encodings }
}

/// Makes a sniffer that tests text for some encodings.
@_cdecl("TECCreateSniffer")
public func TECCreateSniffer(_ encodingSniffer: UnsafeMutablePointer<OpaquePointer?>?, _ testEncodings: UnsafePointer<UInt32>?, _ numTextEncodings: UInt) -> Int32 {
    guard let encodingSniffer, let testEncodings else { return TextStatus.parameter }
    encodingSniffer.pointee = OpaquePointer(Unmanaged.passRetained(Sniffer((0..<Int(numTextEncodings)).map { testEncodings[$0] })).toOpaque())
    return 0
}

/// Frees a sniffer.
@_cdecl("TECDisposeSniffer")
public func TECDisposeSniffer(_ encodingSniffer: OpaquePointer?) -> Int32 {
    guard let encodingSniffer else { return TextStatus.parameter }
    Unmanaged<Sniffer>.fromOpaque(UnsafeRawPointer(encodingSniffer)).release()
    return 0
}

/// Makes a sniffer forget the text before. It keeps nothing.
@_cdecl("TECClearSnifferContextInfo")
public func TECClearSnifferContextInfo(_ encodingSniffer: OpaquePointer?) -> Int32 { encodingSniffer == nil ? TextStatus.parameter : 0 }

/// Counts what is wrong with a text as one encoding, and the characters of more than one byte that speak for it.
private func examine(_ bytes: UnsafeBufferPointer<UInt8>, as encoding: UInt32) -> (errors: Int, features: Int)? {
    guard let codec = TextCodec(encoding) else { return nil }
    if !codec.isStateless {
        // These are written in ASCII bytes, with an escape or a shift before every other set.
        let isShifted = codec.encoding.base == 0xA05
        let escapes = bytes.indices.filter { bytes[$0] == (isShifted ? 0x7E : 0x1B) && $0 + 1 < bytes.count && (!isShifted || bytes[$0 + 1] == 0x7B) }.count
        return (bytes.filter { $0 >= 0x80 }.count, escapes)
    }
    var errors = 0, features = 0, index = 0
    while index < bytes.count {
        switch codec.decode(UnsafeBufferPointer(rebasing: bytes[index...])) {
        case let .text(_, count):
            if count > 1 { features += 1 }
            index += count
        case let .malformed(count):
            errors += 1
            index += count
        case .partial: index = bytes.count
        }
    }
    return (errors, features)
}

/// Orders encodings by how well a text fits them, and says how many errors and how many telling characters there are.
@_cdecl("TECSniffTextEncoding")
public func TECSniffTextEncoding(_ encodingSniffer: OpaquePointer?, _ inputBuffer: UnsafePointer<UInt8>?, _ inputBufferLength: UInt, _ testEncodings: UnsafeMutablePointer<UInt32>?,
                                 _ numTextEncodings: UInt, _ numErrsArray: UnsafeMutablePointer<UInt>?, _ maxErrs: UInt, _ numFeaturesArray: UnsafeMutablePointer<UInt>?, _ maxFeatures: UInt) -> Int32 {
    guard let encodingSniffer, let testEncodings, let inputBuffer else { return TextStatus.parameter }
    let sniffer = Unmanaged<Sniffer>.fromOpaque(UnsafeRawPointer(encodingSniffer)).takeUnretainedValue()
    let bytes = UnsafeBufferPointer(start: inputBuffer, count: Int(inputBufferLength))
    var results: [(encoding: UInt32, errors: UInt, features: UInt)] = []
    for index in 0..<Int(numTextEncodings) {
        let encoding = testEncodings[index]
        // An encoding that this sniffer doesn't test for comes last.
        guard sniffer.encodings.contains(encoding), let found = examine(bytes, as: encoding) else { results.append((encoding, .max, 0)); continue }
        results.append((encoding, min(UInt(found.errors), maxErrs), min(UInt(found.features), maxFeatures)))
    }
    let ordered = results.enumerated().sorted { ($0.element.errors, $1.element.features, $0.offset) < ($1.element.errors, $0.element.features, $1.offset) }.map(\.element)
    for (index, result) in ordered.enumerated() {
        testEncodings[index] = result.encoding
        numErrsArray?[index] = result.errors
        numFeaturesArray?[index] = result.features
    }
    return 0
}
