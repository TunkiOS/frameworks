import AVFoundationPrivate
import Foundation
import MediaCore
import MediaFiles

// MARK: Times

extension MediaTime {
    init(_ time: CMTime) {
        let flags = time.flags.rawValue
        if flags & 1 == 0 { self = .invalid }
        else if flags & 4 != 0 { self = .positiveInfinity }
        else if flags & 8 != 0 { self = .negativeInfinity }
        else if flags & 16 != 0 { self = .indefinite }
        else {
            self.init(value: time.value, timescale: time.timescale)
            (hasBeenRounded, epoch) = (flags & 2 != 0, time.epoch)
        }
    }
    var cm: CMTime {
        let flags: UInt32 = switch kind {
        case .numeric: hasBeenRounded ? 3 : 1
        case .invalid: 0
        case .indefinite: 17
        case .positiveInfinity: 5
        case .negativeInfinity: 9
        }
        return CMTime(value: isNumeric ? value : 0, timescale: isNumeric ? timescale : 0, flags: CMTimeFlags(rawValue: flags), epoch: isNumeric ? epoch : 0)
    }
}
extension MediaTimeRange {
    init(_ range: CMTimeRange) { self.init(start: MediaTime(range.start), duration: MediaTime(range.duration)) }
    var cm: CMTimeRange { CMTimeRange(start: start.cm, duration: duration.cm) }
}

// MARK: Formats

private func code(_ text: String) -> UInt32 { FourCharacterCode(text).rawValue }

@objc(AVFXFormat) final class MovieFormat: NSObject {
    let value: FormatDescription
    init(_ value: FormatDescription) { self.value = value }

    private var picture: VideoFormat? { if case .video(let format) = value { format } else { nil } }
    private var sound: AudioFormat? { if case .audio(let format) = value { format } else { nil } }

    @objc(pictures:width:height:settings:) static func pictures(_ codec: UInt32, width: Int32, height: Int32, settings: Data?) -> MovieFormat {
        MovieFormat(.video(VideoFormat(codec: CodecType(rawValue: FourCharacterCode(rawValue: codec)), width: Int(width), height: Int(height),
                                       color: .bt709, configuration: settings.map { [UInt8]($0) } ?? [])))
    }
    @objc(sound:cookie:) static func sound(_ description: UnsafePointer<AudioStreamBasicDescription>, cookie: Data?) -> MovieFormat {
        let sound = description.pointee, channels = ChannelLayout.standard(channelCount: Int(sound.mChannelsPerFrame))
        if sound.mFormatID == code("lpcm") { return MovieFormat(.audio(.linearPCM(sampleRate: sound.mSampleRate, channelLayout: channels, layout: PCMLayout(sound)))) }
        let codec = sound.mFormatID == code("aac ") ? CodecType.aac : CodecType(rawValue: FourCharacterCode(rawValue: sound.mFormatID))
        let settings = cookie.map { [UInt8]($0) } ?? []
        return MovieFormat(.audio(AudioFormat(codec: codec, sampleRate: sound.mSampleRate, channelLayout: channels, framesPerPacket: Int(sound.mFramesPerPacket),
                                              magicCookie: codec == .aac ? SoundCookie.settings(of: settings) : settings, bytesPerPacket: Int(sound.mBytesPerPacket))))
    }
    @objc var type: UInt32 {
        switch value.mediaType {
        case .video: code("vide")
        case .audio: code("soun")
        case .text: code("text")
        case .metadata: code("meta")
        case .other(let other): other.rawValue
        }
    }
    @objc var codec: UInt32 { value.codec == .aac ? code("aac ") : value.codec.rawValue.rawValue }
    @objc var width: Int32 { Int32(picture?.width ?? 0) }
    @objc var height: Int32 { Int32(picture?.height ?? 0) }
    @objc var horizontalSpacing: Int32 { Int32(max(1, picture?.pixelAspectRatio.horizontal ?? 1)) }
    @objc var verticalSpacing: Int32 { Int32(max(1, picture?.pixelAspectRatio.vertical ?? 1)) }
    @objc var settings: Data? {
        if let sound { return sound.magicCookie.isEmpty ? nil : Data(sound.codec == .aac ? SoundCookie.descriptor(for: sound.magicCookie) : sound.magicCookie) }
        guard let settings = picture?.configuration, !settings.isEmpty else { return nil }
        return Data(settings)
    }
    @objc var settingsName: String? {
        switch picture?.codec {
        case .h264?: "avcC"
        case .hevc?: "hvcC"
        case .av1?: "av1C"
        case .vp9?: "vpcC"
        case .mpeg4Video?: "esds"
        default: nil
        }
    }
    @objc var primaries: Int { Int(picture?.color.primaries.rawValue ?? 2) }
    @objc var transfer: Int { Int(picture?.color.transferFunction.rawValue ?? 2) }
    @objc var matrix: Int { Int(picture?.color.matrix.rawValue ?? 2) }
    @objc var channelLayout: UInt32 {
        let count = UInt32(sound?.channelCount ?? 0)
        return switch count {
        case 0: 0
        case 1: 100 << 16 | 1
        case 2: 101 << 16 | 2
        case 6: 121 << 16 | 6
        default: 147 << 16 | count
        }
    }
    @objc(getDescription:) func getDescription(_ out: UnsafeMutablePointer<AudioStreamBasicDescription>) {
        guard let sound else { return }
        out.pointee = sound.pcm.map { $0.description(rate: sound.sampleRate, channels: sound.channelCount) } ?? AudioStreamBasicDescription(
            mSampleRate: sound.sampleRate, mFormatID: codec, mFormatFlags: 0, mBytesPerPacket: UInt32(sound.bytesPerPacket),
            mFramesPerPacket: UInt32(sound.framesPerPacket), mBytesPerFrame: 0, mChannelsPerFrame: UInt32(sound.channelCount), mBitsPerChannel: 0, mReserved: 0)
    }
}
extension PCMLayout {
    init(_ sound: AudioStreamBasicDescription) {
        let flags = sound.mFormatFlags
        self.init(sampleType: flags & 1 != 0 ? .float : flags & 4 != 0 ? .signedInteger : .unsignedInteger, bitsPerSample: Int(sound.mBitsPerChannel),
                  isInterleaved: flags & 32 == 0, isBigEndian: flags & 2 != 0)
    }
    func description(rate: Double, channels: Int) -> AudioStreamBasicDescription {
        let isPacked = bitsPerSample % 8 == 0, together = UInt32(bytesPerSample * (isInterleaved ? channels : 1))
        let flags: UInt32 = (sampleType == .float ? 1 : 0) | (isBigEndian ? 2 : 0) | (sampleType == .signedInteger ? 4 : 0) | (isPacked ? 8 : 0) | (isInterleaved ? 0 : 32)
        return AudioStreamBasicDescription(mSampleRate: rate, mFormatID: code("lpcm"), mFormatFlags: flags, mBytesPerPacket: together, mFramesPerPacket: 1,
                                           mBytesPerFrame: together, mChannelsPerFrame: UInt32(channels), mBitsPerChannel: UInt32(bitsPerSample), mReserved: 0)
    }
}

// MARK: Pictures

@objc(AVFXPicture) final class MoviePicture: NSObject {
    let value: AVFoundationPrivate.Picture
    init(_ value: AVFoundationPrivate.Picture) { self.value = value }

    @objc(width:height:kind:planes:rows:) static func made(width: Int, height: Int, kind: UInt32, planes: UnsafePointer<UnsafeRawPointer?>, rows: UnsafePointer<Int>) -> MoviePicture? {
        guard let kind = PictureKind(kind) else { return nil }
        var found: [(bytes: UnsafeRawPointer, row: Int)] = []
        for plane in 0..<kind.planeCount {
            guard let bytes = planes[plane] else { return nil }
            found.append((bytes, rows[plane]))
        }
        return AVFoundationPrivate.Picture(width: width, height: height, kind: kind, planes: found).map(MoviePicture.init)
    }
    @objc(knows:) static func knows(_ kind: UInt32) -> Bool { PictureKind(kind) != nil }
    @objc var width: Int { value.width }
    @objc var height: Int { value.height }
    @objc var kind: UInt32 { value.kind.code }
    @objc var planeCount: Int { value.kind.planeCount }
    @objc(copyPlane:to:row:rows:) func copyPlane(_ plane: Int, to bytes: UnsafeMutableRawPointer, row: Int, rows: Int) { value.copyPlane(plane, to: bytes, row: row, rows: rows) }
    @objc(as:width:height:) func converted(to kind: UInt32, width: Int, height: Int) -> MoviePicture? {
        guard let kind = PictureKind(kind) else { return nil }
        return (try? value.converted(to: kind, width: width > 0 ? width : nil, height: height > 0 ? height : nil)).map(MoviePicture.init)
    }
}

extension MoviePicture {
    @objc(turned:) func turned(_ transform: CGAffineTransform) -> MoviePicture {
        (try? value.turned(a: transform.a, b: transform.b, c: transform.c, d: transform.d)).map(MoviePicture.init) ?? self
    }
}
@_cdecl("AVFXLimitedSize")
func limited(_ size: CGSize, _ limit: CGSize) -> CGSize {
    let made = limitedSize(width: Int(size.width), height: Int(size.height), maximum: (limit.width, limit.height))
    return CGSize(width: made.width, height: made.height)
}

// MARK: Samples

@objc(AVFXSample) final class MovieSample: NSObject {
    let value: SampleBuffer, picture: MoviePicture?
    init(_ value: SampleBuffer, picture: MoviePicture? = nil) { (self.value, self.picture) = (value, picture) }

    @objc(data:format:count:sizes:sizeCount:at:decodedAt:lasting:isSync:)
    static func made(_ data: Data, format: MovieFormat?, count: Int, sizes: UnsafePointer<Int>?, sizeCount: Int, at time: CMTime, decodedAt: CMTime, lasting: CMTime, isSync: Bool) -> MovieSample {
        let sizes = (0..<(sizes == nil ? 0 : sizeCount)).map { sizes![$0] }
        return MovieSample(SampleBuffer(content: .data(BlockBuffer(bytes: [UInt8](data))), format: format?.value,
                                        timing: SampleTiming(presentationTime: MediaTime(time), decodeTime: MediaTime(decodedAt), duration: MediaTime(lasting)),
                                        sampleCount: count, sampleSizes: sizes, flags: isSync ? .sync : []))
    }
    @objc var format: MovieFormat? { value.format.map(MovieFormat.init) }
    @objc var data: Data? { value.data.map { Data($0.bytes) } }
    @objc(picture) var shownPicture: MoviePicture? { picture }
    @objc var time: CMTime { value.presentationTime.cm }
    @objc var decodeTime: CMTime { value.timing.decodeTime.cm }
    @objc var duration: CMTime { value.duration.cm }
    @objc var count: Int { value.sampleCount }
    @objc var sizes: [NSNumber] {
        value.sampleSizes.isEmpty ? value.data.map { [NSNumber(value: $0.count)] } ?? [] : value.sampleSizes.map { NSNumber(value: $0) }
    }
    @objc var isSync: Bool { value.flags.contains(.sync) }
    @objc var isHidden: Bool { value.flags.contains(.doNotDisplay) }
}

// MARK: Metadata

extension MetadataName {
    init?(key: Any?, space: String) {
        switch key {
        case let key as String: self.init(space: space, text: key)
        case let key as NSNumber: self.init(space: space, number: UInt32(truncatingIfNeeded: key.int64Value))
        case let key as Data: self.init(space: space, key: [UInt8](key))
        default: return nil
        }
    }
    var object: AnyObject { number.map { NSNumber(value: Int32(bitPattern: $0)) } ?? text as NSString }
}
@_cdecl("AVFXIdentifier")
func identifier(_ key: AnyObject?, _ space: NSString?) -> Unmanaged<NSString>? {
    space.flatMap { MetadataName(key: key, space: $0 as String) }.map { .passRetained($0.identifier as NSString) }
}
@_cdecl("AVFXIdentifierSpace")
func identifierSpace(_ identifier: NSString?) -> Unmanaged<NSString>? {
    identifier.flatMap { MetadataName($0 as String) }.map { .passRetained($0.space as NSString) }
}
@_cdecl("AVFXIdentifierKey")
func identifierKey(_ identifier: NSString?) -> Unmanaged<AnyObject>? { identifier.flatMap { MetadataName($0 as String) }.map { .passRetained($0.object) } }
@_cdecl("AVFXCommonKey")
func commonKey(_ identifier: NSString?) -> Unmanaged<NSString>? {
    identifier.flatMap { MetadataName($0 as String)?.common }.map { .passRetained($0 as NSString) }
}
@_cdecl("AVFXIsForSharing")
func isForSharing(_ identifier: NSString?) -> Bool { identifier.flatMap { MetadataName($0 as String)?.isForSharing } ?? false }
@_cdecl("AVFXSortLanguages")
func sortLanguages(_ tags: NSArray, _ languages: NSArray?) -> Unmanaged<NSArray> {
    .passRetained(Languages.sorted(tags.map { $0 as? String }, preferring: languages as? [String] ?? []) as NSArray)
}
@_cdecl("AVFXLanguageTag")
func languageTag(_ code: NSString?) -> Unmanaged<NSString>? { Languages.tag(code as String?).map { .passRetained($0 as NSString) } }
@_cdecl("AVFXLanguageCode")
func languageCode(_ tag: NSString?) -> Unmanaged<NSString>? { tag.map { .passRetained(Languages.code($0 as String) as NSString) } }
@_cdecl("AVFXReadableTypes")
func readableTypes(_ isMIME: Bool) -> Unmanaged<NSArray> { .passRetained((isMIME ? FileKind.playable : FileKind.readable) as NSArray) }
@_cdecl("AVFXCanPlay")
func canPlay(_ type: NSString?) -> Bool { type.map { FileKind.canPlay($0 as String) } ?? false }

extension MetadataEntry {
    var item: AVMetadataItem {
        let item = AVMutableMetadataItem()
        item.keySpace = AVMetadataKeySpace(rawValue: name.space)
        item.key = name.object as? NSCopying & NSObjectProtocol
        let kind: Int
        switch value {
        case .text(let text): (item.value, kind) = (text as NSString, name.space == "udta" ? 2 : 1)
        case .integer(let number): (item.value, kind) = (NSNumber(value: number), 21)
        case .real(let number): (item.value, kind) = (NSNumber(value: number), 24)
        case .data(let bytes): (item.value, kind) = (Data(bytes) as NSData, 0)
        }
        item.dataType = switch value {
        case .text: "com.apple.metadata.datatype.UTF-8"
        case .integer: "com.apple.metadata.datatype.int64"
        case .real: "com.apple.metadata.datatype.float64"
        case .data: "com.apple.metadata.datatype.raw-data"
        }
        // User data always names a language, and says when it has none.
        if let tag = Languages.tag(language) ?? (name.space == "udta" ? "und" : nil) { item.extendedLanguageTag = tag }
        let space = ["itsk": "com.apple.itunes", "mdta": "com.apple.quicktime.mdta"][name.space] ?? "com.apple.quicktime.udta"
        item.extraAttributes = [.init(rawValue: "dataType"): kind, .init(rawValue: "dataTypeNamespace"): space]
        return item.copy() as! AVMetadataItem
    }
    /// What an item says to a file. Nil for one that has no name or value.
    init?(_ item: AVMetadataItem) {
        guard let space = item.keySpace?.rawValue, let name = MetadataName(key: item.key, space: space), let value = item.value else { return nil }
        let made: MediaTag.Value
        switch value {
        case let text as String: made = .text(text)
        case let number as NSNumber: made = CFNumberIsFloatType(number) ? .real(number.doubleValue) : .integer(number.int64Value)
        case let data as Data: made = .data([UInt8](data))
        case let date as Date: made = .text(ISO8601DateFormatter().string(from: date))
        default: return nil
        }
        self.init(name: name, language: item.extendedLanguageTag, value: made)
    }
}

// MARK: Movies

/// Bytes that a function gives.
private final class LoadedBytes: ByteSource, @unchecked Sendable {
    let count: Int64?, body: (UnsafeMutableRawPointer, Int, Int64) -> Int
    init(_ count: Int64, _ body: @escaping (UnsafeMutableRawPointer, Int, Int64) -> Int) { (self.count, self.body) = (count > 0 ? count : nil, body) }
    func read(into buffer: UnsafeMutableRawBufferPointer, at offset: Int64) throws -> Int {
        guard let bytes = buffer.baseAddress else { return 0 }
        let given = body(bytes, buffer.count, offset)
        guard given >= 0 else { throw MovieFault.missing }
        return given
    }
}
@objc(AVFXLoader) final class MovieLoader: NSObject {
    let source: any ByteSource
    private init(_ source: any ByteSource) { self.source = source }
    @objc(size:read:) static func made(_ size: Int64, read: @escaping (UnsafeMutableRawPointer, Int, Int64) -> Int) -> MovieLoader { MovieLoader(LoadedBytes(size, read)) }
}

@objc(AVFXMovie) final class OpenMovie: NSObject {
    let contents: MovieContents
    init(_ contents: MovieContents) { self.contents = contents }

    @objc(open:loader:fault:) static func open(_ location: String, loader: MovieLoader?, fault: UnsafeMutablePointer<Int>?) -> OpenMovie? {
        do { return OpenMovie(try MovieContents(loader.map { MediaSource($0.source, name: location) } ?? .url(location))) } catch {
            fault?.pointee = error as? MovieFault == .missing ? 1 : 2
            return nil
        }
    }
    @objc lazy var tracks: [OpenTrack] = contents.tracks.map { OpenTrack(self, $0) }
    @objc var duration: CMTime { contents.duration.cm }
    @objc lazy var metadata: [AVMetadataItem] = {
        var entries = contents.metadata
        // Pictures aren't among the tags, as readers keep them apart.
        if let picture = contents.artwork.first, !entries.contains(where: { $0.name.common == "artwork" }) {
            entries.append(MetadataEntry(name: MetadataName(space: "itsk", text: "covr"), value: .data(picture.data.bytes)))
        }
        return entries.map(\.item)
    }()
    @objc var chapterCount: Int { contents.chapters.count }
    @objc(chapter:range:) func chapter(_ index: Int, range: UnsafeMutablePointer<CMTimeRange>?) -> String {
        range?.pointee = contents.chapters[index].range.cm
        return contents.chapters[index].title
    }
}
@objc(AVFXTrack) final class OpenTrack: NSObject {
    /// The movie holds its tracks, and they hold it only weakly.
    private weak var owner: OpenMovie?
    private let contents: MovieContents
    let value: MovieTrack
    init(_ movie: OpenMovie, _ value: MovieTrack) { (owner, contents, self.value) = (movie, movie.contents, value) }

    var source: MovieContents { contents }
    var movie: OpenMovie { owner ?? OpenMovie(contents) }
    @objc var trackID: Int32 { Int32(value.id) }
    @objc var timescale: Int32 { value.info.timescale }
    @objc var type: UInt32 { code(value.type) }
    @objc var format: MovieFormat { MovieFormat(value.info.format) }
    @objc var duration: CMTime { value.duration.cm }
    @objc var pictureDuration: CMTime { value.pictureDuration.cm }
    @objc var isEnabled: Bool { value.info.isEnabled }
    @objc lazy var reorders: Bool = {
        guard case .video = value.info.format, let samples = try? CodedSamples(contents, track: value.id, range: MediaTimeRange(start: .zero, duration: .positiveInfinity)) else { return false }
        for _ in 0..<32 {
            guard let sample = try? samples.next() else { break }
            if sample.timing.decodeTime.isNumeric, sample.timing.decodeTime != sample.presentationTime { return true }
        }
        return false
    }()
    @objc var byteCount: Int64 { value.byteCount }
    @objc var bitRate: Double { Double(value.info.bitRate ?? 0) }
    @objc var rate: Double { value.info.frameRate }
    @objc var volume: Double { value.type == "soun" ? value.info.volume ?? 1 : 0 }
    @objc var language: String? { value.info.language }
    @objc var size: CGSize { CGSize(width: value.size.width, height: value.size.height) }
    @objc var transform: CGAffineTransform {
        guard let matrix = value.info.displayMatrix else { return .identity }
        return CGAffineTransform(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, tx: matrix.x, ty: matrix.y)
    }
    @objc var chapterTrack: Int32 { Int32(value.chapterTrack ?? 0) }
    @objc lazy var metadata: [AVMetadataItem] = value.metadata.map(\.item)
    @objc(sampleTimeAt:) func sampleTime(at time: CMTime) -> CMTime { contents.sampleTime(track: value.id, at: MediaTime(time)).cm }
}
