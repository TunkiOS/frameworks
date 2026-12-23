import CoreAudio
import CoreMedia
import CoreMediaPrivate
import Foundation

/// What a description says of audio, in memory that stays where it is since programs get pointers to it.
final class AudioFormat {
    let stream: UnsafeMutablePointer<AudioStreamBasicDescription>
    let list: UnsafeMutablePointer<AudioFormatListItem>
    let cookie: UnsafeMutableRawBufferPointer
    let layout: UnsafeMutableRawBufferPointer

    init(_ stream: AudioStreamBasicDescription, layout: UnsafeRawBufferPointer, cookie: UnsafeRawBufferPointer) {
        func copy(_ bytes: UnsafeRawBufferPointer) -> UnsafeMutableRawBufferPointer {
            let copy = UnsafeMutableRawBufferPointer.allocate(byteCount: bytes.count, alignment: 16)
            copy.copyMemory(from: bytes)
            return copy
        }
        self.stream = .allocate(capacity: 1)
        self.stream.initialize(to: stream)
        self.layout = copy(layout)
        self.cookie = copy(cookie)
        let tag = layout.count >= MemoryLayout<AudioChannelLayoutTag>.size ? layout.loadUnaligned(as: AudioChannelLayoutTag.self)
            : Self.tag(channels: stream.mChannelsPerFrame)
        list = .allocate(capacity: 1)
        list.initialize(to: AudioFormatListItem(mASBD: stream, mChannelLayoutTag: tag))
    }

    deinit {
        stream.deallocate()
        list.deallocate()
        cookie.deallocate()
        layout.deallocate()
    }

    /// The layout that audio has when no one says.
    private static func tag(channels: UInt32) -> AudioChannelLayoutTag {
        switch channels {
        case 1: kAudioChannelLayoutTag_Mono
        case 2: kAudioChannelLayoutTag_Stereo
        default: kAudioChannelLayoutTag_Unknown
        }
    }

    /// The bytes of the layout, or of the one that is meant when there is none.
    private var layoutBytes: Data {
        if !layout.isEmpty { return Data(layout) }
        var implied = Data(count: MemoryLayout<AudioChannelLayout>.size)
        implied.withUnsafeMutableBytes { $0.storeBytes(of: list.pointee.mChannelLayoutTag, as: AudioChannelLayoutTag.self) }
        return implied
    }

    var streamBytes: Data { Data(bytes: stream, count: MemoryLayout<AudioStreamBasicDescription>.size) }

    /// The parts in which two are the same.
    func equalParts(_ other: AudioFormat) -> CMAudioFormatDescriptionMask {
        (streamBytes == other.streamBytes ? kCMAudioFormatDescriptionMask_StreamBasicDescription : 0)
            | (Data(cookie) == Data(other.cookie) ? kCMAudioFormatDescriptionMask_MagicCookie : 0)
            | (layoutBytes == other.layoutBytes ? kCMAudioFormatDescriptionMask_ChannelLayout : 0)
    }

    static func areEqual(_ one: AudioFormat?, _ other: AudioFormat?) -> Bool {
        guard let one, let other else { return one == nil && other == nil }
        return one.equalParts(other) | kCMAudioFormatDescriptionMask_Extensions == kCMAudioFormatDescriptionMask_All
    }
}

private func audio(_ reference: AnyObject?) -> AudioFormat? { format(reference)?.audio }

@_cdecl("CMAudioFormatDescriptionCreate") @implementation
public func CMAudioFormatDescriptionCreate(_ allocator: CFAllocator?, _ asbd: UnsafePointer<AudioStreamBasicDescription>, _ layoutSize: Int,
                                           _ layout: UnsafePointer<AudioChannelLayout>?, _ magicCookieSize: Int, _ magicCookie: UnsafeRawPointer?,
                                           _ extensions: CFDictionary?,
                                           _ formatDescriptionOut: UnsafeMutablePointer<CMAudioFormatDescription?>) -> OSStatus {
    if isMissing(asbd) { return MediaError.badFormat.code }
    func bytes(_ start: UnsafeRawPointer?, _ size: Int) -> UnsafeRawBufferPointer {
        UnsafeRawBufferPointer(start: start, count: start == nil ? 0 : max(size, 0))
    }
    return createFormat(formatDescriptionOut, kCMMediaType_Audio, asbd.pointee.mFormatID, extensions) { format in
        format.audio = AudioFormat(asbd.pointee, layout: bytes(layout, layoutSize), cookie: bytes(magicCookie, magicCookieSize))
    }
}

@_cdecl("CMAudioFormatDescriptionGetStreamBasicDescription") @implementation
public func CMAudioFormatDescriptionGetStreamBasicDescription(_ desc: CMAudioFormatDescription) -> UnsafePointer<AudioStreamBasicDescription>? {
    audio(desc).map { UnsafePointer($0.stream) }
}

@_cdecl("CMAudioFormatDescriptionGetMagicCookie") @implementation
public func CMAudioFormatDescriptionGetMagicCookie(_ desc: CMAudioFormatDescription, _ sizeOut: UnsafeMutablePointer<Int>?) -> UnsafeRawPointer? {
    let cookie = audio(desc)?.cookie
    sizeOut?.pointee = cookie?.count ?? 0
    return cookie.flatMap { $0.isEmpty ? nil : UnsafeRawPointer($0.baseAddress) }
}

@_cdecl("CMAudioFormatDescriptionGetChannelLayout") @implementation
public func CMAudioFormatDescriptionGetChannelLayout(_ desc: CMAudioFormatDescription,
                                                     _ sizeOut: UnsafeMutablePointer<Int>?) -> UnsafePointer<AudioChannelLayout>? {
    let layout = audio(desc)?.layout
    sizeOut?.pointee = layout?.count ?? 0
    return layout.flatMap { $0.isEmpty ? nil : UnsafePointer($0.baseAddress!.assumingMemoryBound(to: AudioChannelLayout.self)) }
}

@_cdecl("CMAudioFormatDescriptionGetFormatList") @implementation
public func CMAudioFormatDescriptionGetFormatList(_ desc: CMAudioFormatDescription,
                                                  _ sizeOut: UnsafeMutablePointer<Int>?) -> UnsafePointer<AudioFormatListItem>? {
    let audio = audio(desc)
    sizeOut?.pointee = audio == nil ? 0 : MemoryLayout<AudioFormatListItem>.size
    return audio.map { UnsafePointer($0.list) }
}

@_cdecl("CMAudioFormatDescriptionGetRichestDecodableFormat") @implementation
public func CMAudioFormatDescriptionGetRichestDecodableFormat(_ desc: CMAudioFormatDescription) -> UnsafePointer<AudioFormatListItem>? {
    audio(desc).map { UnsafePointer($0.list) }
}

@_cdecl("CMAudioFormatDescriptionGetMostCompatibleFormat") @implementation
public func CMAudioFormatDescriptionGetMostCompatibleFormat(_ desc: CMAudioFormatDescription) -> UnsafePointer<AudioFormatListItem>? {
    audio(desc).map { UnsafePointer($0.list) }
}

@_cdecl("CMAudioFormatDescriptionEqual") @implementation
public func CMAudioFormatDescriptionEqual(_ formatDescription: CMAudioFormatDescription, _ otherFormatDescription: CMAudioFormatDescription,
                                          _ equalityMask: CMAudioFormatDescriptionMask,
                                          _ equalityMaskOut: UnsafeMutablePointer<CMAudioFormatDescriptionMask>?) -> Bool {
    equalityMaskOut?.pointee = 0
    guard let one = format(formatDescription), let other = format(otherFormatDescription), let audio = one.audio, let otherAudio = other.audio else {
        return false
    }
    let extensions = (one.extensions ?? [:]).isEqual(other.extensions ?? [:]) ? kCMAudioFormatDescriptionMask_Extensions : 0
    let equal = (audio.equalParts(otherAudio) | extensions) & equalityMask
    equalityMaskOut?.pointee = equal
    return equal == equalityMask
}
