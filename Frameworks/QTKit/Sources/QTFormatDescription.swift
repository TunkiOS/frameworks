import CoreMedia
import Foundation
import QTKitPrivate

/// The format of media: its kind, its codec, and what its samples look like.
@objc @implementation
extension QTFormatDescription {
    @nonobjc fileprivate final var format: CMFormatDescription?

    @nonobjc convenience init(_ format: CMFormatDescription) {
        self.init()
        self.format = format
    }

    /// The kind of media, as one of the `QTMediaType` constants.
    func mediaType() -> String? { format.map { FourCharacterCode.text(CMFormatDescriptionGetMediaType($0)) } }

    /// The four-character code of the codec.
    func formatType() -> UInt32 { format.map(CMFormatDescriptionGetMediaSubType) ?? 0 }

    /// A line to show people: the codec's name, then a picture's size, or a sound's channels and rate.
    func localizedFormatSummary() -> String? {
        guard let format else { return nil }
        let codec = CMFormatDescriptionGetExtension(format, extensionKey: kCMFormatDescriptionExtension_FormatName) as? String
        var parts = [codec ?? FourCharacterCode.text(formatType()).trimmingCharacters(in: .whitespaces)]
        if let sound = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee {
            parts.append(String(localized: "\(Int(sound.mChannelsPerFrame)) channels", comment: "The number of a sound's channels"))
            parts.append(Measurement(value: sound.mSampleRate / 1000, unit: UnitFrequency.kilohertz)
                .formatted(.measurement(width: .abbreviated, usage: .asProvided)))
        } else if CMFormatDescriptionGetMediaType(format) == kCMMediaType_Video {
            let size = CMVideoFormatDescriptionGetDimensions(format)
            parts.append("\(size.width) \u{D7} \(size.height)")
        }
        return parts.joined(separator: ", ")
    }

    /// The format as a QuickTime sample description, in the machine's byte order.
    func quickTimeSampleDescription() -> Data? {
        guard let format else { return nil }
        var block: CMBlockBuffer?
        switch CMFormatDescriptionGetMediaType(format) {
        case kCMMediaType_Video:
            CMVideoFormatDescriptionCopyAsBigEndianImageDescriptionBlockBuffer(
                allocator: nil, videoFormatDescription: format, stringEncoding: CFStringBuiltInEncodings.macRoman.rawValue,
                flavor: nil, blockBufferOut: &block)
            return block.flatMap { try? $0.dataBytes() }.map(SampleDescription.swapVideo)
        case kCMMediaType_Audio:
            CMAudioFormatDescriptionCopyAsBigEndianSoundDescriptionBlockBuffer(
                allocator: nil, audioFormatDescription: format, flavor: nil, blockBufferOut: &block)
            return block.flatMap { try? $0.dataBytes() }.map(SampleDescription.swapSound)
        default:
            return nil
        }
    }

    /// What the `QTFormatDescription…Attribute` keys give for this format.
    func formatDescriptionAttributes() -> [AnyHashable: Any] {
        guard let format else { return [:] }
        var attributes: [AnyHashable: Any] = [:]
        if CMFormatDescriptionGetMediaType(format) == kCMMediaType_Video {
            let coded = CMVideoFormatDescriptionGetDimensions(format)
            attributes[QTFormatDescriptionVideoEncodedPixelsSizeAttribute] =
                NSValue(size: NSSize(width: Int(coded.width), height: Int(coded.height)))
            for (key, usesCleanAperture) in [(QTFormatDescriptionVideoCleanApertureDisplaySizeAttribute, true),
                                             (QTFormatDescriptionVideoProductionApertureDisplaySizeAttribute, false)] {
                attributes[key] = NSValue(size: CMVideoFormatDescriptionGetPresentationDimensions(
                    format, usePixelAspectRatio: true, useCleanAperture: usesCleanAperture))
            }
        }
        if let sound = CMAudioFormatDescriptionGetStreamBasicDescription(format) {
            attributes[QTFormatDescriptionAudioStreamBasicDescriptionAttribute] =
                NSValue(bytes: sound, objCType: "{AudioStreamBasicDescription=dIIIIIIII}")
            var size = 0
            if let cookie = CMAudioFormatDescriptionGetMagicCookie(format, sizeOut: &size), size > 0 {
                attributes[QTFormatDescriptionAudioMagicCookieAttribute] = Data(bytes: cookie, count: size)
            }
            if let layout = CMAudioFormatDescriptionGetChannelLayout(format, sizeOut: &size), size > 0 {
                attributes[QTFormatDescriptionAudioChannelLayoutAttribute] = Data(bytes: layout, count: size)
            }
        }
        return attributes
    }

    @objc(attributeForKey:)
    func attribute(forKey key: String) -> Any? { formatDescriptionAttributes()[key] }

    /// Lets key-value coding read the attributes by their keys.
    @objc(valueForUndefinedKey:)
    public override func value(forUndefinedKey key: String) -> Any? {
        attribute(forKey: key) ?? super.value(forUndefinedKey: key)
    }

    @objc(isEqualToFormatDescription:)
    func isEqual(to formatDescription: QTFormatDescription) -> Bool {
        guard let format, let other = formatDescription.format else { return self === formatDescription }
        return CMFormatDescriptionEqual(format, otherFormatDescription: other)
    }
}
