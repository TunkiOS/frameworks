import CoreMedia
import CoreMediaPrivate
import CoreVideo
import Foundation

/// The object behind CMFormatDescriptionRef.
final class FormatDescriptionObject: MediaObject {
    let mediaType: CMMediaType
    let subType: FourCharCode
    let extensions: NSDictionary?
    /// What only some types have.
    var dimensions = CMVideoDimensions(width: 0, height: 0)
    var audio: AudioFormat?
    var timeCode: (frame: MediaTime, quanta: UInt32, flags: UInt32)?

    init(_ mediaType: CMMediaType, _ subType: FourCharCode, _ extensions: NSDictionary?) throws(MediaError) {
        if mediaType == 0 { throw .badFormat }
        (self.mediaType, self.subType, self.extensions) = (mediaType, subType, extensions?.copy() as? NSDictionary)
    }

    override class var type: CFTypeID { MediaType.formatDescription }
    override func isEqual(_ other: Any?) -> Bool { (other as? FormatDescriptionObject).map { matches($0) } ?? false }

    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(mediaType)
        hasher.combine(subType)
        hasher.combine(dimensions.width)
        hasher.combine(dimensions.height)
        return hasher.finalize()
    }

    /// Whether two are equal but for some extensions, and some of what is in the dictionary of atoms.
    func matches(_ other: FormatDescriptionObject, ignoring keys: Set<String> = [], atoms: Set<String> = []) -> Bool {
        func rest(_ dictionary: NSDictionary?, without keys: Set<String>) -> NSMutableDictionary {
            let rest = NSMutableDictionary(dictionary: dictionary ?? [:])
            rest.removeObjects(forKeys: Array(keys))
            return rest
        }
        func compared(_ extensions: NSDictionary?) -> NSDictionary {
            let all = rest(extensions, without: keys), name = kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms
            if !atoms.isEmpty, let own = all[name] as? NSDictionary { all[name] = rest(own, without: atoms) }
            return all
        }
        return mediaType == other.mediaType && subType == other.subType && dimensions.width == other.dimensions.width
            && dimensions.height == other.dimensions.height && AudioFormat.areEqual(audio, other.audio)
            && timeCode?.frame == other.timeCode?.frame && timeCode?.quanta == other.timeCode?.quanta && timeCode?.flags == other.timeCode?.flags
            && compared(extensions).isEqual(compared(other.extensions))
    }
}

extension MediaError {
    static let badFormat = MediaError(kCMFormatDescriptionError_InvalidParameter)
}

func format(_ reference: AnyObject?) -> FormatDescriptionObject? { object(reference) }

/// Makes a description and hands it out, after what only its type has was set.
func createFormat(_ out: UnsafeMutablePointer<CMFormatDescription?>, _ mediaType: CMMediaType, _ subType: FourCharCode, _ extensions: NSDictionary?,
                  _ finish: (FormatDescriptionObject) throws(MediaError) -> Void = { _ in }) -> OSStatus {
    create(out, missing: .badFormat) { () throws(MediaError) in
        let format = try FormatDescriptionObject(mediaType, subType, extensions)
        try finish(format)
        return format
    }
}

// MARK: - All descriptions

@c @implementation
public func CMFormatDescriptionGetTypeID() -> CFTypeID { MediaType.formatDescription }

@_cdecl("CMFormatDescriptionCreate") @implementation
public func CMFormatDescriptionCreate(_ allocator: CFAllocator?, _ mediaType: CMMediaType, _ mediaSubType: FourCharCode, _ extensions: CFDictionary?,
                                      _ formatDescriptionOut: UnsafeMutablePointer<CMFormatDescription?>) -> OSStatus {
    createFormat(formatDescriptionOut, mediaType, mediaSubType, extensions)
}

@_cdecl("CMFormatDescriptionEqual") @implementation
public func CMFormatDescriptionEqual(_ formatDescription: CMFormatDescription?, _ otherFormatDescription: CMFormatDescription?) -> Bool {
    CMFormatDescriptionEqualIgnoringExtensionKeys(formatDescription, otherFormatDescription, nil, nil)
}

/// The names that a program gives as a string or an array of them.
private func names(_ value: AnyObject?) -> Set<String> { Set(value as? [String] ?? (value as? String).map { [$0] } ?? []) }

@_cdecl("CMFormatDescriptionEqualIgnoringExtensionKeys") @implementation
public func CMFormatDescriptionEqualIgnoringExtensionKeys(_ formatDescription: CMFormatDescription?, _ otherFormatDescription: CMFormatDescription?,
                                                          _ formatDescriptionExtensionKeysToIgnore: CFTypeRef?,
                                                          _ sampleDescriptionExtensionAtomKeysToIgnore: CFTypeRef?) -> Bool {
    guard let one = format(formatDescription), let other = format(otherFormatDescription) else {
        return formatDescription == nil && otherFormatDescription == nil
    }
    return one === other || one.matches(other, ignoring: names(formatDescriptionExtensionKeysToIgnore),
                                        atoms: names(sampleDescriptionExtensionAtomKeysToIgnore))
}

@_cdecl("CMFormatDescriptionGetMediaType") @implementation
public func CMFormatDescriptionGetMediaType(_ desc: CMFormatDescription) -> CMMediaType { format(desc)?.mediaType ?? 0 }

@_cdecl("CMFormatDescriptionGetMediaSubType") @implementation
public func CMFormatDescriptionGetMediaSubType(_ desc: CMFormatDescription) -> FourCharCode { format(desc)?.subType ?? 0 }

@_cdecl("CMFormatDescriptionGetExtensions") @implementation
public func CMFormatDescriptionGetExtensions(_ desc: CMFormatDescription) -> Unmanaged<CFDictionary>? { format(desc)?.extensions.map(borrowed) }

@_cdecl("CMFormatDescriptionGetExtension") @implementation
public func CMFormatDescriptionGetExtension(_ desc: CMFormatDescription, _ extensionKey: CFString) -> Unmanaged<CFPropertyList>? {
    if isMissing(extensionKey) { return nil }
    return (format(desc)?.extensions?[extensionKey]).map { borrowed($0 as AnyObject) }
}

// MARK: - Muxed media and time codes

@_cdecl("CMMuxedFormatDescriptionCreate") @implementation
public func CMMuxedFormatDescriptionCreate(_ allocator: CFAllocator?, _ muxType: CMMuxedStreamType, _ extensions: CFDictionary?,
                                           _ formatDescriptionOut: UnsafeMutablePointer<CMMuxedFormatDescription?>) -> OSStatus {
    createFormat(formatDescriptionOut, kCMMediaType_Muxed, muxType, extensions)
}

@_cdecl("CMTimeCodeFormatDescriptionCreate") @implementation
public func CMTimeCodeFormatDescriptionCreate(_ allocator: CFAllocator?, _ timeCodeFormatType: CMTimeCodeFormatType, _ frameDuration: CMTime,
                                              _ frameQuanta: UInt32, _ flags: UInt32, _ extensions: CFDictionary?,
                                              _ formatDescriptionOut: UnsafeMutablePointer<CMTimeCodeFormatDescription?>) -> OSStatus {
    createFormat(formatDescriptionOut, kCMMediaType_TimeCode, timeCodeFormatType, extensions) { (format) throws(MediaError) in
        let frame = MediaTime(frameDuration)
        guard frame.isNumeric, frameQuanta != 0,
              [kCMTimeCodeFormatType_TimeCode32, kCMTimeCodeFormatType_TimeCode64, kCMTimeCodeFormatType_Counter32, kCMTimeCodeFormatType_Counter64]
                .contains(timeCodeFormatType) else { throw .badFormat }
        format.timeCode = (frame, frameQuanta, flags)
    }
}

@_cdecl("CMTimeCodeFormatDescriptionGetFrameDuration") @implementation
public func CMTimeCodeFormatDescriptionGetFrameDuration(_ timeCodeFormatDescription: CMTimeCodeFormatDescription) -> CMTime {
    (format(timeCodeFormatDescription)?.timeCode?.frame ?? .invalid).native
}

@_cdecl("CMTimeCodeFormatDescriptionGetFrameQuanta") @implementation
public func CMTimeCodeFormatDescriptionGetFrameQuanta(_ timeCodeFormatDescription: CMTimeCodeFormatDescription) -> UInt32 {
    format(timeCodeFormatDescription)?.timeCode?.quanta ?? 0
}

@_cdecl("CMTimeCodeFormatDescriptionGetTimeCodeFlags") @implementation
public func CMTimeCodeFormatDescriptionGetTimeCodeFlags(_ desc: CMTimeCodeFormatDescription) -> UInt32 { format(desc)?.timeCode?.flags ?? 0 }
