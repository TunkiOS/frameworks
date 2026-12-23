import AudioToolboxPrivate
import Foundation

/// What an `AudioFileStreamID` stands for.
private final class StreamObject {
    let stream = FileStream(), context: UnsafeMutableRawPointer, listener: AudioFileStream_PropertyListenerProc, receiver: AudioFileStream_PacketsProc
    init(_ context: UnsafeMutableRawPointer?, _ listener: @escaping AudioFileStream_PropertyListenerProc, _ receiver: @escaping AudioFileStream_PacketsProc) {
        // The header says that there is always something for the functions, but programs give nothing where they need nothing.
        self.context = unsafeBitCast(context, to: UnsafeMutableRawPointer.self)
        (self.listener, self.receiver) = (listener, receiver)
    }

    /// The properties that a kind of file tells of when its start was read, in the order the system does.
    private var told: [String] {
        guard let kind = stream.kind else { return [] }
        let hasTable = stream.packetTable != nil, hasLayout = stream.layout != nil, hasCookie = !stream.cookie.isEmpty
        switch text(of: kind) {
        case "caff": return ["dfmt"] + (hasCookie ? ["mgic"] : []) + (hasLayout ? ["cmap"] : []) + (hasTable ? ["pnfo", "psze"] : []) + ["bcnt", "doff"] + (hasTable ? [] : ["pcnt"]) + ["redy"]
        case "m4af", "m4bf", "mp4f": return ["rrap", "dfmt", "mgic", "flst", "bcnt", "pcnt", "psze", "doff"] + (hasTable ? ["pnfo"] : []) + ["redy"]
        case "adts", "MPG1", "MPG2", "MPG3": return (hasCookie ? ["mgic"] : []) + ["flst", "dfmt", "cmap", "doff", "redy"]
        default: return ["dfmt"] + (hasLayout ? ["cmap"] : []) + ["bcnt", "doff", "pcnt", "redy"]
        }
    }

    func parse(_ bytes: [UInt8], _ reference: AudioFileStreamID, isDiscontinuous: Bool) throws {
        try stream.parse(bytes, isDiscontinuous: isDiscontinuous, found: { isReady in
            for property in isReady ? told : ["ffmt"] {
                var flags = AudioFileStreamPropertyFlags(rawValue: 1)
                listener(context, reference, code(property), &flags)
            }
        }, packets: { reading in
            let descriptions = reading.packets.map { AudioStreamPacketDescription(mStartOffset: $0.offset, mVariableFramesInPacket: $0.frames, mDataByteSize: $0.size) }
            reading.bytes.withUnsafeBytes { bytes in
                guard let data = bytes.baseAddress else { return }
                descriptions.withUnsafeBufferPointer {
                    receiver(context, UInt32(bytes.count), UInt32(reading.count), data, descriptions.isEmpty ? nil : UnsafeMutablePointer(mutating: $0.baseAddress))
                }
            }
        })
    }

    func value(_ property: UInt32) throws -> PropertyValue {
        let name = text(of: property), unknown = AudioError(kAudioFileStreamError_ValueUnknown)
        let known = ["redy", "ffmt", "dfmt", "flst", "mgic", "bcnt", "pcnt", "psze", "doff", "cmap", "pkfr", "frpk", "rrap", "pkrl", "pind", "nind", "pkdp", "pkby", "bypk", "pnfo", "pkub", "abpp", "brat", "info"]
        guard known.contains(name) else { throw AudioError(kAudioFileStreamError_UnsupportedProperty) }
        if name == "redy" { return .word(stream.isReady ? 1 : 0) }
        guard let kind = stream.kind, name == "ffmt" || stream.isReady else { throw AudioError(kAudioFileStreamError_DataUnavailable) }
        let format = stream.format
        switch name {
        case "ffmt": return .word(kind)
        case "dfmt": return .bytes(raw(format.description))
        case "flst":
            guard !["WAVE", "AIFF", "AIFC", "NeXT", "caff"].contains(text(of: kind)) else { throw unknown }
            return .bytes(raw(AudioFormatListItem(mASBD: format.description, mChannelLayoutTag: ChannelLayout.usual(channels: Int(format.channels)).tag)))
        case "mgic" where !stream.cookie.isEmpty: return .bytes(stream.cookie)
        case "bcnt": return try .bytes(raw(stream.dataSize ?? { throw unknown }()))
        case "pcnt": return try .bytes(raw(stream.knownPacketCount ?? { throw unknown }()))
        case "psze": return .word(stream.largestPacket)
        case "doff": return .bytes(raw(stream.dataOffset))
        case "cmap": return try .bytes((stream.layout ?? { throw unknown }()).bytes(isShort: text(of: kind) != "adts"))
        case "pkfr", "frpk", "pkby", "bypk": return .bytes([UInt8](repeating: 0, count: 24))
        case "pkrl", "pind", "nind", "pkdp": return .bytes([UInt8](repeating: 0, count: 16))
        case "rrap": return .word(0)
        case "pnfo":
            guard let table = stream.packetTable else { throw unknown }
            return .bytes(raw(AudioFilePacketTableInfo(mNumberValidFrames: table.valid, mPrimingFrames: table.priming, mRemainderFrames: table.remainder)))
        case "abpp": return .bytes(raw(stream.averagePacketSize))
        case "brat":
            guard format.framesPerPacket > 0, stream.averagePacketSize > 0 else { throw AudioError(kAudioFileStreamError_DataUnavailable) }
            return .word(UInt32(clamping: Int(stream.averagePacketSize * 8 * format.sampleRate / Double(format.framesPerPacket))))
        case "info" where !stream.info.isEmpty: return .object(stream.info as CFDictionary)
        case "info": throw AudioError(kind == code("caff") ? kAudioFileStreamError_DataUnavailable : kAudioFileStreamError_UnsupportedProperty)
        default: throw unknown
        }
    }
}

@_cdecl("AudioFileStreamOpen")
public func openStream(_ context: UnsafeMutableRawPointer?, _ listener: AudioFileStream_PropertyListenerProc?, _ receiver: AudioFileStream_PacketsProc?, _ hint: AudioFileTypeID,
                       _ stream: UnsafeMutablePointer<AudioFileStreamID?>?) -> OSStatus {
    status {
        guard let stream, let listener, let receiver else { throw AudioError.parameter }
        stream.pointee = reference(StreamObject(context, listener, receiver))
    }
}
@_cdecl("AudioFileStreamParseBytes")
public func parseStreamBytes(_ stream: AudioFileStreamID?, _ size: UInt32, _ data: UnsafeRawPointer?, _ flags: AudioFileStreamParseFlags) -> OSStatus {
    status {
        let object: StreamObject = try object(stream)
        guard let stream, data != nil || size == 0 else { throw AudioError.parameter }
        // A function of the program's may close the stream.
        try withExtendedLifetime(object) { try object.parse(bytes(data, size), stream, isDiscontinuous: flags.rawValue & 1 != 0) }
    }
}
@_cdecl("AudioFileStreamSeek")
public func seekStream(_ stream: AudioFileStreamID?, _ packet: Int64, _ offset: UnsafeMutablePointer<Int64>?, _ flags: UnsafeMutablePointer<AudioFileStreamSeekFlags>?) -> OSStatus {
    status {
        guard let offset, let flags else { throw AudioError.parameter }
        let place = try object(stream, StreamObject.self).stream.seek(to: packet)
        offset.pointee = place.offset
        flags.pointee = AudioFileStreamSeekFlags(rawValue: place.isEstimated ? 1 : 0)
    }
}
@_cdecl("AudioFileStreamGetPropertyInfo")
public func streamPropertyInfo(_ stream: AudioFileStreamID?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ isWritable: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let value = try object(stream, StreamObject.self).value(property)
        size?.pointee = UInt32(value.size)
        isWritable?.pointee = false
    }
}
@_cdecl("AudioFileStreamGetProperty")
public func streamProperty(_ stream: AudioFileStreamID?, _ property: UInt32, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        let object: StreamObject = try object(stream), value = try object.value(property)
        guard let size, let data else { throw AudioError.parameter }
        if let place = try translated(object.stream, property, data, Int(size.pointee)) { return try PropertyValue.bytes(place).give(size, data) }
        try value.give(size, data)
    }
}
/// None of the properties can be set.
@_cdecl("AudioFileStreamSetProperty")
public func setStreamProperty(_ stream: AudioFileStreamID?, _ property: UInt32, _ size: UInt32, _ data: UnsafeRawPointer?) -> OSStatus {
    status {
        _ = try object(stream, StreamObject.self)
        throw AudioError(kAudioFileStreamError_UnsupportedProperty)
    }
}
@_cdecl("AudioFileStreamClose") public func closeStream(_ stream: AudioFileStreamID?) -> OSStatus { status { try dispose(stream, StreamObject.self) } }
