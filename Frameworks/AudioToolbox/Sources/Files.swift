import AudioToolboxPrivate
import Foundation

/// What an `AudioFileID` stands for. Several threads can use a file.
final class FileObject {
    private let file: SoundFile, lock = NSLock()
    init(_ file: SoundFile) { self.file = file }
    func use<Result>(_ body: (SoundFile) throws -> Result) rethrows -> Result { try lock.withLock { try body(file) } }
}
/// The file of a reference. The system says that a file isn't open when there is no reference.
private func use<Result>(_ file: AudioFileID?, _ body: (SoundFile) throws -> Result) throws -> Result {
    guard file != nil else { throw AudioError(kAudioFileNotOpenError) }
    return try object(file, FileObject.self).use(body)
}

/// The bytes behind the functions of a program.
private final class CallbackStore: ByteStore {
    let context: UnsafeMutableRawPointer?, reader: AudioFile_ReadProc, writer: AudioFile_WriteProc?, sizer: AudioFile_GetSizeProc, resizer: AudioFile_SetSizeProc?
    init(_ context: UnsafeMutableRawPointer?, _ reader: AudioFile_ReadProc?, _ writer: AudioFile_WriteProc?, _ sizer: AudioFile_GetSizeProc?, _ resizer: AudioFile_SetSizeProc?) throws {
        guard let reader, let sizer else { throw AudioError.parameter }
        (self.context, self.reader, self.writer, self.sizer, self.resizer) = (context, reader, writer, sizer, resizer)
    }
    var isWritable: Bool { writer != nil }
    // The headers say that there is always something for the functions, but programs give nothing where they need nothing.
    private var client: UnsafeMutableRawPointer { unsafeBitCast(context, to: UnsafeMutableRawPointer.self) }
    var size: Int64 { max(0, sizer(client)) }
    func read(_ offset: Int64, _ count: Int) throws -> [UInt8] {
        let count = Int(min(Int64(count), size - offset))
        guard offset >= 0, count > 0 else { return [] }
        return try [UInt8](unsafeUninitializedCapacity: count) { buffer, filled in
            while filled < count {
                var got: UInt32 = 0
                let result = reader(client, offset + Int64(filled), UInt32(clamping: count - filled), buffer.baseAddress! + filled, &got)
                guard result == noErr || result == kAudioFileEndOfFileError else { throw AudioError(result) }
                if got == 0 { break }
                filled += min(Int(got), count - filled)
            }
        }
    }
    func write(_ offset: Int64, _ bytes: [UInt8]) throws {
        guard let writer else { throw AudioError(kAudioFilePermissionsError) }
        var done = 0
        while done < bytes.count {
            var got: UInt32 = 0
            try check(bytes.withUnsafeBytes { writer(client, offset + Int64(done), UInt32(clamping: bytes.count - done), $0.baseAddress! + done, &got) })
            guard got > 0 else { throw AudioError(kAudioFileUnspecifiedError) }
            done += Int(got)
        }
    }
    func resize(_ size: Int64) throws { if let resizer { try check(resizer(client, size)) } }
}

// MARK: - Opening

/// Makes a file and puts its reference where the caller wants it.
private func give(_ out: UnsafeMutablePointer<AudioFileID?>?, _ body: () throws -> SoundFile) throws {
    guard let out else { throw AudioError.parameter }
    out.pointee = nil
    out.pointee = reference(FileObject(try body()))
}
private func path(_ url: CFURL?) throws -> String {
    guard let url = url as URL?, url.isFileURL else { throw AudioError(url == nil ? kAudio_ParamError : kAudioFileUnspecifiedError) }
    return url.path
}

@_cdecl("AudioFileOpenURL")
public func openFile(_ url: CFURL?, _ permissions: Int8, _ hint: AudioFileTypeID, _ file: UnsafeMutablePointer<AudioFileID?>?) -> OSStatus {
    status { try give(file) { try SoundFile(opening: DiskStore(path(url), isWritable: permissions & 2 != 0), hint: hint) } }
}
@_cdecl("AudioFileCreateWithURL")
public func createFile(_ url: CFURL?, _ type: AudioFileTypeID, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ flags: UInt32, _ file: UnsafeMutablePointer<AudioFileID?>?) -> OSStatus {
    status {
        try give(file) {
            let format = try StreamFormat(format)
            // A file that can't be made leaves alone what was there.
            _ = try SoundFile(creating: MemoryStore(), kind: type, format: format)
            return try SoundFile(creating: DiskStore(path(url), isWritable: true, isNew: true, erases: flags & 1 != 0), kind: type, format: format, isAligned: flags & 2 == 0)
        }
    }
}
@_cdecl("AudioFileOpenWithCallbacks")
public func openFileWithCallbacks(_ context: UnsafeMutableRawPointer?, _ reader: AudioFile_ReadProc?, _ writer: AudioFile_WriteProc?, _ sizer: AudioFile_GetSizeProc?, _ resizer: AudioFile_SetSizeProc?,
                                  _ hint: AudioFileTypeID, _ file: UnsafeMutablePointer<AudioFileID?>?) -> OSStatus {
    status { try give(file) { try SoundFile(opening: CallbackStore(context, reader, writer, sizer, resizer), hint: hint) } }
}
@_cdecl("AudioFileInitializeWithCallbacks")
public func initializeFileWithCallbacks(_ context: UnsafeMutableRawPointer?, _ reader: AudioFile_ReadProc?, _ writer: AudioFile_WriteProc?, _ sizer: AudioFile_GetSizeProc?, _ resizer: AudioFile_SetSizeProc?,
                                        _ type: AudioFileTypeID, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ flags: UInt32, _ file: UnsafeMutablePointer<AudioFileID?>?) -> OSStatus {
    status {
        try give(file) {
            guard writer != nil, resizer != nil else { throw AudioError.parameter }
            return try SoundFile(creating: CallbackStore(context, reader, writer, sizer, resizer), kind: type, format: StreamFormat(format), isAligned: flags & 2 == 0)
        }
    }
}
@_cdecl("AudioFileClose") public func closeFile(_ file: AudioFileID?) -> OSStatus {
    status {
        // The reference is gone even if the file couldn't be written.
        let result = Result { try use(file) { try $0.close() } }
        if file != nil { try dispose(file, FileObject.self) }
        try result.get()
    }
}
/// Files are always written so that they can be read from the start on, but the last sizes may be missing.
@_cdecl("AudioFileOptimize") public func optimizeFile(_ file: AudioFileID?) -> OSStatus {
    status {
        try use(file) {
            guard $0.isWritable else { throw AudioError(kAudioFilePermissionsError) }
            try $0.finish()
        }
    }
}

// MARK: - Reading and writing

@_cdecl("AudioFileReadBytes")
public func readFileBytes(_ file: AudioFileID?, _ usesCache: Bool, _ start: Int64, _ count: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let count, let out else { throw AudioError.parameter }
        let wanted = Int(count.pointee)
        count.pointee = 0
        let bytes = try use(file) { try $0.readBytes(from: start, count: wanted) }
        bytes.withUnsafeBytes { if !$0.isEmpty { out.copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
        count.pointee = UInt32(bytes.count)
    }
}
@_cdecl("AudioFileWriteBytes")
public func writeFileBytes(_ file: AudioFileID?, _ usesCache: Bool, _ start: Int64, _ count: UnsafeMutablePointer<UInt32>?, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard let count, let data else { throw AudioError.parameter }
        let all = bytes(data, count.pointee)
        count.pointee = 0
        try use(file) { try $0.writeBytes(all, at: start) }
        count.pointee = UInt32(all.count)
    }
}

/// Reads packets where the caller wants them.
func read(_ file: SoundFile, from start: Int64, _ size: Size, capacity: Int, _ descriptions: Descriptions?, _ count: Size, _ out: UnsafeMutableRawPointer) throws {
    let wanted = Int(count.pointee)
    (size.pointee, count.pointee) = (0, 0)
    let reading = try file.read(from: start, count: wanted, capacity: capacity)
    reading.bytes.withUnsafeBytes { if !$0.isEmpty { out.copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
    for (index, packet) in reading.packets.enumerated() {
        descriptions?[index] = AudioStreamPacketDescription(mStartOffset: packet.offset, mVariableFramesInPacket: packet.frames, mDataByteSize: packet.size)
    }
    (size.pointee, count.pointee) = (UInt32(reading.bytes.count), UInt32(reading.count))
}
@_cdecl("AudioFileReadPacketData")
public func readPacketData(_ file: AudioFileID?, _ usesCache: Bool, _ size: UnsafeMutablePointer<UInt32>?, _ descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?, _ start: Int64,
                           _ count: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let size, let count, let out else { throw AudioError.parameter }
        try use(file) { try read($0, from: start, size, capacity: Int(size.pointee), descriptions, count, out) }
    }
}
@_cdecl("AudioFileReadPackets")
public func readPackets(_ file: AudioFileID?, _ usesCache: Bool, _ size: UnsafeMutablePointer<UInt32>?, _ descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?, _ start: Int64,
                        _ count: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let size, let count, let out else { throw AudioError.parameter }
        // How much room there is isn't said here, so it has to be enough.
        try use(file) { try read($0, from: start, size, capacity: .max, descriptions, count, out) }
    }
}
@_cdecl("AudioFileWritePackets")
public func writePackets(_ file: AudioFileID?, _ usesCache: Bool, _ size: UInt32, _ descriptions: UnsafePointer<AudioStreamPacketDescription>?, _ start: Int64,
                         _ count: UnsafeMutablePointer<UInt32>?, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard let count, let data else { throw AudioError.parameter }
        let wanted = Int(count.pointee)
        count.pointee = 0
        try use(file) { file in
            if file.format.bytesPerPacket > 0 {
                // Packets of one size are written as they are, as many as there are bytes for.
                let unit = file.format.bytesPerPacket, whole = min(UInt32(clamping: wanted), size / unit)
                guard start >= 0, start <= file.packetCount else { throw AudioError(kAudioFileInvalidPacketOffsetError) }
                try file.writeBytes(bytes(data, whole * unit), at: start * Int64(unit))
                count.pointee = whole
            } else {
                let all = try packets(data, bytes: Int(size), count: wanted, file.format, descriptions)
                try file.write(all, frames: (0..<wanted).map { descriptions?[$0].mVariableFramesInPacket ?? 0 }, from: start)
                count.pointee = UInt32(wanted)
            }
        }
    }
}
/// None of the files that are written here say which packets others need.
@_cdecl("AudioFileWritePacketsWithDependencies")
public func writePacketsWithDependencies(_ file: AudioFileID?, _ usesCache: Bool, _ size: UInt32, _ descriptions: UnsafePointer<AudioStreamPacketDescription>?,
                                         _ dependencies: UnsafePointer<AudioStreamPacketDependencyDescription>?, _ start: Int64, _ count: UnsafeMutablePointer<UInt32>?,
                                         _ data: UnsafeRawPointer?) -> OSStatus {
    writePackets(file, usesCache, size, descriptions, start, count, data)
}

// MARK: - A program's own parts

@_cdecl("AudioFileCountUserData")
public func countUserData(_ file: AudioFileID?, _ id: UInt32, _ count: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { count?.pointee = UInt32(try use(file) { try $0.userData(id).count }) } }
private func userData(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32) throws -> [UInt8] {
    let all = try use(file) { try $0.userData(id) }
    guard Int(index) < all.count else { throw AudioError(kAudioFileInvalidChunkError) }
    return all[Int(index)]
}
@_cdecl("AudioFileGetUserDataSize")
public func userDataSize(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus { status { size?.pointee = UInt32(try userData(file, id, index).count) } }
@_cdecl("AudioFileGetUserDataSize64")
public func userDataSize64(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32, _ size: UnsafeMutablePointer<UInt64>?) -> OSStatus { status { size?.pointee = UInt64(try userData(file, id, index).count) } }
@_cdecl("AudioFileGetUserData")
public func getUserData(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutableRawPointer?) -> OSStatus {
    getUserDataAtOffset(file, id, index, 0, size, out)
}
@_cdecl("AudioFileGetUserDataAtOffset")
public func getUserDataAtOffset(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32, _ offset: Int64, _ size: UnsafeMutablePointer<UInt32>?, _ out: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let size, let out else { throw AudioError.parameter }
        let all = try userData(file, id, index)
        guard offset >= 0, offset <= all.count else { throw AudioError(kAudioFilePositionError) }
        // As much as there is room for.
        let part = Array(all[Int(offset)...].prefix(Int(size.pointee)))
        part.withUnsafeBytes { if !$0.isEmpty { out.copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
        size.pointee = UInt32(part.count)
    }
}
@_cdecl("AudioFileSetUserData")
public func setUserData(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status { try use(file) { try $0.setUserData(id, Int(index), bytes(data, size)) } }
}
@_cdecl("AudioFileRemoveUserData")
public func removeUserData(_ file: AudioFileID?, _ id: UInt32, _ index: UInt32) -> OSStatus { status { try use(file) { try $0.removeUserData(id, Int(index)) } } }

// MARK: - Properties

/// The value of a property, and whether it can be set in this file.
private func value(_ file: SoundFile, _ property: UInt32) throws -> (value: PropertyValue, isSettable: Bool) {
    let format = file.format, canSet = file.isWritable
    func fixed(_ value: PropertyValue) -> (value: PropertyValue, isSettable: Bool) { (value, false) }
    switch text(of: property) {
    case "ffmt": return fixed(.word(file.kind))
    case "dfmt": return (.bytes(raw(format.description)), canSet && file.dataSize == 0)
    case "fnme": return fixed(.object(try FormatCatalog.name(format) as CFString))
    case "optm": return fixed(.word(file.isOptimized ? 1 : 0))
    case "mgic":
        // Kinds of file that could have settings of a codec have them empty; a WAVE or NeXT file has no place for them.
        guard !["WAVE", "NeXT"].contains(text(of: file.kind)) else { break }
        return (.bytes(file.cookie), canSet && !format.hasPlainSamples)
    case "bcnt": return fixed(.bytes(raw(file.dataSize)))
    case "pcnt": return fixed(.bytes(raw(file.packetCount)))
    case "psze", "pkub": return fixed(.word(file.largestPacket))
    case "doff": return fixed(.bytes(raw(file.dataOffset)))
    case "cmap":
        guard let layout = file.layout ?? (format.isPCM ? nil : ChannelLayout.usual(channels: Int(format.channels))) else { throw AudioError(kAudioFileInvalidChunkError) }
        return (.bytes(layout.bytes(isShort: true)), canSet)
    case "dszu": return (.word(file.defersSizes ? 1 : 0), canSet)
    case "mkls", "rgls": return fixed(.bytes([]))
    case "pkfr", "frpk", "pkby", "bypk", "prub": return fixed(.bytes([UInt8](repeating: 0, count: 24)))
    case "pkrl", "pind", "nind", "pkdp": return fixed(.bytes([UInt8](repeating: 0, count: 16)))
    case "rrap": return fixed(.word(0))
    case "chid":
        guard let ids = file.chunkIDs else { break }
        return fixed(.words(ids))
    case "info":
        var info = file.info
        // How long a file is is told to a thousandth of a second, as a text like all the others.
        if file.duration > 0 { info[kAFInfoDictionary_ApproximateDurationInSeconds] = "\((file.duration * 1000).rounded() / 1000)" }
        return (.object(info as CFDictionary), canSet)
    case "pnfo":
        guard let table = file.packetTable else { break }
        return (.bytes(raw(AudioFilePacketTableInfo(mNumberValidFrames: table.valid, mPrimingFrames: table.priming, mRemainderFrames: table.remainder))), canSet)
    case "flst":
        let layout = file.layout?.tag ?? (format.isPCM ? 0xffff0000 | format.channels : ChannelLayout.usual(channels: Int(format.channels)).tag)
        return fixed(.bytes(raw(AudioFormatListItem(mASBD: format.description, mChannelLayoutTag: layout))))
    case "edur": return fixed(.bytes(raw(file.duration)))
    case "brat": return fixed(.word(UInt32(clamping: Int(file.bitRate))))
    case "sbtd":
        guard file.bitDepth > 0 || format.isPCM else { break }
        return fixed(.word(file.bitDepth > 0 ? file.bitDepth : format.bits))
    case "atct": return fixed(.word(1))
    default: break
    }
    throw AudioError(kAudioFileUnsupportedPropertyError)
}

/// The properties that turn one kind of place in a file into another: the caller gives the one, and gets both.
func translated(_ file: any PacketPlaces, _ property: UInt32, _ data: UnsafeMutableRawPointer, _ size: Int) throws -> [UInt8]? {
    func given<Value: BitwiseCopyable>(_: Value.Type = Value.self) throws -> Value { try plain(bytes(data, UInt32(size))) }
    let error = AudioError(kAudioFileInvalidPacketOffsetError)
    switch text(of: property) {
    case "pkfr", "frpk":
        var place: AudioFramePacketTranslation = try given()
        if text(of: property) == "pkfr" {
            guard let frame = file.frame(ofPacket: place.mPacket) else { throw error }
            place.mFrame = frame
        } else {
            guard let found = file.packet(ofFrame: place.mFrame) else { throw error }
            (place.mPacket, place.mFrameOffsetInPacket) = found
        }
        return raw(place)
    case "pkby", "bypk":
        var place: AudioBytePacketTranslation = try given()
        if text(of: property) == "pkby" {
            guard let byte = file.byte(ofPacket: place.mPacket) else { throw error }
            place.mByte = byte
        } else {
            guard let found = file.packet(ofByte: place.mByte) else { throw error }
            (place.mPacket, place.mByteOffsetInPacket) = found
        }
        place.mFlags = AudioBytePacketTranslationFlags(rawValue: 0)
        return raw(place)
    case "pkrl":
        var place: AudioPacketRollDistanceTranslation = try given()
        place.mRollDistance = file.format.formatID == code("aac ") && place.mPacket > 0 ? 1 : 0
        return raw(place)
    case "pind", "nind":
        // Each packet can be decoded by itself.
        var place: AudioIndependentPacketTranslation = try given()
        place.mIndependentlyDecodablePacket = place.mPacket + (text(of: property) == "pind" ? -1 : 1)
        guard (0..<file.packetCount).contains(place.mIndependentlyDecodablePacket) else { throw error }
        return raw(place)
    case "pkdp":
        var place: AudioPacketDependencyInfoTranslation = try given()
        (place.mIsIndependentlyDecodable, place.mNumberPrerollPackets) = (1, 0)
        return raw(place)
    case "prub":
        var range: AudioPacketRangeByteCountTranslation = try given()
        guard range.mPacketCount >= 0 else { throw error }
        range.mByteCountUpperBound = min(range.mPacketCount, file.packetCount) * Int64(file.largestPacket)
        return raw(range)
    default: return nil
    }
}

@_cdecl("AudioFileGetPropertyInfo")
public func filePropertyInfo(_ file: AudioFileID?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let found = try use(file) { try value($0, property) }
        size?.pointee = UInt32(found.value.size)
        isWritable?.pointee = found.isSettable ? 1 : 0
    }
}
/// Gives a property of a file, which an extended file asks for too.
func give(_ property: UInt32, of file: SoundFile, _ size: Size?, _ data: UnsafeMutableRawPointer?) throws {
    guard let size, let data else { throw AudioError.parameter }
    if let place = try translated(file, property, data, Int(size.pointee)) { return try PropertyValue.bytes(place).give(size, data) }
    let value = try value(file, property).value
    if property == code("mgic"), value.size == 0 { throw AudioError(kAudioFileInvalidChunkError) }
    // A list can have more than there is room for.
    if ["flst", "chid"].contains(text(of: property)), case .bytes(let bytes) = value, size.pointee < bytes.count {
        let whole = Int(size.pointee) / (property == code("flst") ? 48 : 4) * (property == code("flst") ? 48 : 4)
        return try PropertyValue.bytes(Array(bytes.prefix(whole))).give(size, data)
    }
    try value.give(size, data)
}
@_cdecl("AudioFileGetProperty")
public func fileProperty(_ file: AudioFileID?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try use(file) { try give(property, of: $0, size, data) } }
}
@_cdecl("AudioFileSetProperty")
public func setFileProperty(_ file: AudioFileID?, _ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        guard let data else { throw AudioError.parameter }
        let all = bytes(data, size)
        try use(file) { file in
            guard file.isWritable else { throw AudioError(kAudioFilePermissionsError) }
            switch text(of: property) {
            case "dfmt": try file.set(format: StreamFormat(plain(all) as AudioStreamBasicDescription))
            case "mgic": try file.set(cookie: all)
            case "cmap": try file.set(layout: ChannelLayout(all, or: .badSize))
            case "dszu": file.defersSizes = try plain(all) as UInt32 != 0
            case "pnfo":
                let table: AudioFilePacketTableInfo = try plain(all)
                try file.set(primingFrames: Int(table.mPrimingFrames), remainderFrames: Int(table.mRemainderFrames))
            case "info":
                guard size == 8, let info = data.loadUnaligned(as: UnsafeRawPointer?.self) else { throw AudioError.badSize }
                let given = Unmanaged<CFDictionary>.fromOpaque(info).takeUnretainedValue() as NSDictionary
                var texts: [String: String] = [:]
                for (key, value) in given {
                    if let key = key as? String, key != kAFInfoDictionary_ApproximateDurationInSeconds { texts[key] = value as? String ?? (value as? NSNumber)?.stringValue }
                }
                try file.set(info: texts)
            // Room for what the file says of itself is found when it is written.
            case "rsrv": let _: Double = try plain(all)
            default:
                _ = try value(file, property)
                throw AudioError(kAudioFileOperationNotSupportedError)
            }
        }
    }
}

// MARK: - Kinds of file

private func global(_ property: UInt32, _ specifier: [UInt8]) throws -> PropertyValue {
    func kind(_ id: UInt32) throws -> FileKind {
        guard let kind = FileKind.named(id) else { throw AudioError(kAudioFileUnsupportedFileTypeError) }
        return kind
    }
    func kind() throws -> FileKind { try kind(plain(specifier)) }
    func list(_ values: [String]) -> PropertyValue { .object(values as CFArray) }
    /// The kinds that have a text, which the caller gives as an object.
    func kinds(_ texts: (FileKind) -> [String]) throws -> PropertyValue {
        let text: UnsafeRawPointer? = try plain(specifier)
        guard let object = text else { throw AudioError.badSize }
        let wanted = (Unmanaged<CFString>.fromOpaque(object).takeUnretainedValue() as String).lowercased()
        return .words(FileKind.all.filter { texts($0).contains { $0.lowercased() == wanted } }.map(\.id))
    }
    switch text(of: property) {
    case "afrf", "afwf": return .words(FileKind.all.map(\.id))
    case "ftnm": return .object(try kind().name as CFString)
    case "fmid": return .words(try kind().formats)
    case "sdid":
        let pair: (UInt32, UInt32) = try plain(specifier)
        guard try kind(pair.0).formats.contains(pair.1) else { throw AudioError.format }
        guard pair.1 == StreamFormat.linearPCM else { return .bytes(raw(AudioStreamBasicDescription(mSampleRate: 0, mFormatID: pair.1, mFormatFlags: 0, mBytesPerPacket: 0, mFramesPerPacket: 0, mBytesPerFrame: 0, mChannelsPerFrame: 0, mBitsPerChannel: 0, mReserved: 0))) }
        return .bytes(try kind(pair.0).samples.flatMap { raw(StreamFormat(0, pair.1, flags: $0.flags, framesPerPacket: 1, channels: 0, bits: $0.bits).description) })
    case "alxt": return list(Set(FileKind.all.flatMap(\.extensions)).sorted())
    case "auti": return list(Set(FileKind.all.flatMap(\.identifiers)).sorted())
    case "amim": return list(Set(FileKind.all.flatMap(\.types)).sorted())
    case "fext": return list(try kind().extensions)
    case "futi": return list(try kind().identifiers)
    case "fmim": return list(try kind().types)
    case "text": return try kinds(\.extensions)
    case "tuti": return try kinds(\.identifiers)
    case "tmim": return try kinds(\.types)
    // The four characters that the files of old had are the same as the codes of the kinds.
    case "ahfs": return .words(FileKind.all.map(\.id))
    case "fhfs": return .words([try kind().id])
    case "thfs": return .words(FileKind.named(try plain(specifier)).map { [$0.id] } ?? [])
    default: throw AudioError(kAudioFileUnsupportedPropertyError)
    }
}
@_cdecl("AudioFileGetGlobalInfoSize")
public func fileGlobalInfoSize(_ property: UInt32, _ specifierSize: UInt32, _ specifier: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status { size?.pointee = UInt32(try global(property, bytes(specifier, specifierSize)).size) }
}
@_cdecl("AudioFileGetGlobalInfo")
public func fileGlobalInfo(_ property: UInt32, _ specifierSize: UInt32, _ specifier: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status { try global(property, bytes(specifier, specifierSize)).give(size, data) }
}
