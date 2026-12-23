import AudioToolbox
import AVFAudioPrivate
import CoreAudio
import Foundation

extension StreamFormat {
    init(_ asbd: AudioStreamBasicDescription) {
        self.init(sampleRate: asbd.mSampleRate, formatID: asbd.mFormatID, flags: asbd.mFormatFlags, bytesPerPacket: asbd.mBytesPerPacket,
                  framesPerPacket: asbd.mFramesPerPacket, bytesPerFrame: asbd.mBytesPerFrame, channels: asbd.mChannelsPerFrame, bits: asbd.mBitsPerChannel)
    }
    var description: AudioStreamBasicDescription {
        AudioStreamBasicDescription(mSampleRate: sampleRate, mFormatID: formatID, mFormatFlags: flags, mBytesPerPacket: bytesPerPacket,
                                    mFramesPerPacket: framesPerPacket, mBytesPerFrame: bytesPerFrame, mChannelsPerFrame: channels, mBitsPerChannel: bits, mReserved: 0)
    }
}
extension AVAudioFormat {
    var stream: StreamFormat { StreamFormat(streamDescription.pointee) }
    var shape: BusShape { BusShape(rate: sampleRate, channels: Int(channelCount)) }
    /// The format that audio of a shape is processed in.
    static func processing(_ shape: BusShape) -> AVAudioFormat {
        if shape.channels <= 2, let format = AVAudioFormat(standardFormatWithSampleRate: shape.rate, channels: AVAudioChannelCount(shape.channels)) { return format }
        return AVAudioFormat(standardFormatWithSampleRate: shape.rate, channelLayout: AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_DiscreteInOrder | UInt32(shape.channels))!)
    }
}

@_cdecl("AVFXCommonFormat")
func commonFormat(_ common: UInt, _ rate: Double, _ channels: UInt32, _ interleaved: Bool, _ out: UnsafeMutablePointer<AudioStreamBasicDescription>) {
    out.pointee = StreamFormat(CommonFormat(rawValue: common) ?? .other, sampleRate: rate, channels: channels, isInterleaved: interleaved).description
}
@_cdecl("AVFXCommonFormatOf")
func commonFormat(of asbd: UnsafePointer<AudioStreamBasicDescription>) -> UInt { StreamFormat(asbd.pointee).common.rawValue }

@_cdecl("AVFXSettingsFormat")
func settingsFormat(_ settings: NSDictionary, _ out: UnsafeMutablePointer<AudioStreamBasicDescription>) {
    func number(_ key: String) -> NSNumber? { settings[key] as? NSNumber }
    var wanted = FormatSettings()
    wanted.formatID = number(AVFormatIDKey)?.uint32Value
    wanted.sampleRate = number(AVSampleRateKey)?.doubleValue
    wanted.channels = number(AVNumberOfChannelsKey)?.uint32Value
    wanted.bits = number(AVLinearPCMBitDepthKey)?.uint32Value
    wanted.isBigEndian = number(AVLinearPCMIsBigEndianKey)?.boolValue ?? false
    wanted.isFloat = number(AVLinearPCMIsFloatKey)?.boolValue ?? false
    wanted.isPlanar = number(AVLinearPCMIsNonInterleaved)?.boolValue ?? false
    out.pointee = wanted.format.description
}
@_cdecl("AVFXLayoutChannels")
func layoutChannels(_ tag: UInt32, _ bitmap: UInt32, _ descriptions: UInt32) -> UInt32 { ChannelLayoutTag.channels(tag: tag, bitmap: bitmap, descriptions: descriptions) }
@_cdecl("AVFXCanonicalLayout")
func canonicalLayout(_ tag: UInt32, _ bitmap: UInt32) -> UInt32 { ChannelLayoutTag.canonical(tag: tag, bitmap: bitmap) }

// MARK: Buffers

extension UnsafePointer<AudioBufferList> {
    var blocks: [UnsafeMutableRawPointer] { UnsafeMutableAudioBufferListPointer(UnsafeMutablePointer(mutating: self)).compactMap(\.mData) }
}
/// Reads and writes the memory of a buffer list in a format. Nothing if it isn't PCM, or the list has too few blocks.
func readSamples(_ list: UnsafePointer<AudioBufferList>, _ format: AVAudioFormat, from start: Int = 0, frames: Int) -> [[Double]]? {
    guard let layout = SampleLayout(format.stream), list.blocks.count >= format.stream.blocks else { return nil }
    return layout.read(list.blocks, from: start, frames: frames)
}
@discardableResult
func writeSamples(_ samples: [[Double]], _ list: UnsafePointer<AudioBufferList>, _ format: AVAudioFormat, at start: Int = 0) -> Bool {
    guard let layout = SampleLayout(format.stream), list.blocks.count >= format.stream.blocks else { return false }
    layout.write(samples, to: list.blocks, at: start)
    return true
}
extension AVAudioPCMBuffer {
    var samples: [[Double]] { readSamples(audioBufferList, format, frames: Int(frameLength)) ?? [] }
    /// A buffer with samples in it, in a format of as many channels.
    convenience init?(_ samples: [[Double]], _ format: AVAudioFormat) {
        self.init(pcmFormat: format, frameCapacity: AVAudioFrameCount(max(1, samples.first?.count ?? 0)))
        frameLength = AVAudioFrameCount(samples.first?.count ?? 0)
        writeSamples(samples, audioBufferList, format)
    }
}
func stamp(_ time: Int64) -> AudioTimeStamp {
    var stamp = AudioTimeStamp()
    (stamp.mSampleTime, stamp.mFlags) = (Double(time), .sampleTimeValid)
    return stamp
}

// MARK: Files

/// The file behind an AVAudioFile.
@objc(AVFXFile) final class FileCore: NSObject {
    private var reader: SoundFileReader?, writer: SoundFileWriter?
    let processing: AVAudioFormat
    @objc let fileFormat: AVAudioFormat
    private let lock = NSLock()

    private init(_ reader: SoundFileReader?, _ writer: SoundFileWriter?, _ fileFormat: AVAudioFormat, _ processing: AVAudioFormat) {
        (self.reader, self.writer, self.fileFormat, self.processing) = (reader, writer, fileFormat, processing)
    }
    private static func formats(_ stream: StreamFormat, _ tag: UInt32?, _ cookie: [UInt8], _ common: UInt, _ interleaved: Bool) -> (AVAudioFormat, AVAudioFormat)? {
        var description = stream.description
        if stream.formatID == kAudioFormatAppleLossless, description.mFramesPerPacket > 0 { description.mFormatFlags = kAppleLosslessFormatFlag_32BitSourceData }
        let layout = AVAudioChannelLayout(layoutTag: tag ?? (stream.channels > 2 ? kAudioChannelLayoutTag_DiscreteInOrder | stream.channels : 0))
        guard let file = AVAudioFormat(streamDescription: &description, channelLayout: layout) else { return nil }
        if !cookie.isEmpty { file.magicCookie = Data(cookie) }
        let kind = AVAudioCommonFormat(rawValue: common) ?? .pcmFormatFloat32
        if let layout { return (file, AVAudioFormat(commonFormat: kind, sampleRate: stream.sampleRate, interleaved: interleaved, channelLayout: layout)) }
        return AVAudioFormat(commonFormat: kind, sampleRate: stream.sampleRate, channels: stream.channels, interleaved: interleaved).map { (file, $0) }
    }

    @objc static func reading(_ url: URL, common: UInt, interleaved: Bool, status: UnsafeMutablePointer<OSStatus>) -> FileCore? {
        do {
            let reader = try SoundFileReader(url)
            guard let (file, processing) = formats(reader.format, reader.layoutTag, reader.cookie, common, interleaved) else { throw SoundFileError.unsupportedFormat }
            return FileCore(reader, nil, file, processing)
        } catch {
            status.pointee = OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? SoundFileError.unknownKind.rawValue)
            return nil
        }
    }
    @objc static func writing(_ url: URL, format: AVAudioFormat, bitRate: Int, common: UInt, interleaved: Bool, status: UnsafeMutablePointer<OSStatus>) -> FileCore? {
        do {
            let writer = try SoundFileWriter(url, format: format.stream, bitRate: bitRate > 0 ? bitRate : nil, layoutTag: format.channelLayout?.layoutTag)
            guard let (file, processing) = formats(writer.format, format.channelLayout?.layoutTag, writer.cookie, common, interleaved) else { throw SoundFileError.unsupportedFormat }
            return FileCore(nil, writer, file, processing)
        } catch {
            status.pointee = OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? SoundFileError.unsupportedFormat.rawValue)
            return nil
        }
    }

    @objc var processingFormat: AVAudioFormat { processing }
    @objc var length: Int64 { lock.withLock { Int64(reader?.length ?? writer?.length ?? 0) } }
    @objc func close() {
        lock.withLock {
            writer?.close()
            writer = nil
        }
    }

    func read(_ start: Int, _ frames: Int) -> [[Double]]? { lock.withLock { try? reader?.read(from: start, frames: frames) } }

    @objc func read(into buffer: AVAudioPCMBuffer, from start: Int64, frames: UInt32) -> OSStatus {
        guard lock.withLock({ reader != nil }) else { return OSStatus(truncatingIfNeeded: SoundFileError.notReadable.rawValue) }
        guard buffer.format.isEqual(processing) else { return kAudio_ParamError }
        guard let samples = read(Int(start), Int(min(frames, buffer.frameCapacity))) else { return kAudio_ParamError }
        buffer.frameLength = AVAudioFrameCount(samples.first?.count ?? 0)
        writeSamples(samples, buffer.audioBufferList, buffer.format)
        return buffer.frameLength == 0 && frames > 0 ? -39 /* eofErr */ : noErr
    }
    @objc func write(from buffer: AVAudioPCMBuffer) -> OSStatus {
        lock.withLock {
            guard let writer else { return OSStatus(truncatingIfNeeded: SoundFileError.notReadable.rawValue) }
            guard buffer.format.isEqual(processing) else { return kAudio_ParamError }
            do { try writer.write(buffer.samples) } catch { return OSStatus(truncatingIfNeeded: (error as? SoundFileError)?.rawValue ?? Int(kAudio_ParamError)) }
            return noErr
        }
    }
}

// MARK: Converting

/// The converter behind an AVAudioConverter.
@objc(AVFXConverter) final class ConverterCore: NSObject {
    private var converter: StreamConverter
    private let input: AVAudioFormat, output: AVAudioFormat
    private var hasEnded = false

    @objc init?(from input: AVAudioFormat, to output: AVAudioFormat, cookie: Data?, bitRate: Int) {
        guard let converter = StreamConverter(from: input.stream, to: output.stream, cookie: [UInt8](cookie ?? Data()), bitRate: bitRate > 0 ? bitRate : nil) else { return nil }
        (self.converter, self.input, self.output) = (converter, input, output)
    }
    @objc var channelMap: [NSNumber] {
        get { converter.channelMap.map { NSNumber(value: $0) } }
        set { converter.channelMap = newValue.map(\.intValue) }
    }
    @objc var downmix: Bool {
        get { converter.isDownmixing }
        set { converter.isDownmixing = newValue }
    }
    @objc var cookie: Data? { output.stream.isPCM || converter.cookie.isEmpty ? nil : Data(converter.cookie) }
    @objc var primingFrames: Int { converter.primingFrames }
    @objc var maximumPacketSize: Int { converter.maximumPacketSize }
    @objc var bitRate: Int { converter.bitRate }
    @objc func reset() {
        converter.reset()
        hasEnded = false
    }

    /// One buffer into another at the same rate.
    @objc func convert(_ buffer: AVAudioPCMBuffer, into other: AVAudioPCMBuffer) -> Bool {
        let samples = converter.mapped(buffer.samples)
        other.frameLength = buffer.frameLength
        return writeSamples(samples, other.audioBufferList, other.format)
    }

    @objc func convert(into buffer: AVAudioBuffer, input block: AVAudioConverterInputBlock) -> Int {
        let pcm = buffer as? AVAudioPCMBuffer, coded = buffer as? AVAudioCompressedBuffer
        let capacity = Int(pcm?.frameCapacity ?? coded?.packetCapacity ?? 0)
        guard capacity > 0 else { return AVAudioConverterOutputStatus.error.rawValue }
        var isDry = false
        while !hasEnded {
            let missing = converter.shortage(for: capacity)
            guard missing > 0 else { break }
            var status = AVAudioConverterInputStatus.haveData
            let given = block(AVAudioPacketCount(missing), &status)
            if status == .haveData, let given {
                if let samples = given as? AVAudioPCMBuffer {
                    guard samples.format.isEqual(input) else { return AVAudioConverterOutputStatus.error.rawValue }
                    if samples.frameLength == 0 { isDry = true; break }
                    converter.push(samples.samples)
                } else if let packets = given as? AVAudioCompressedBuffer {
                    if packets.packetCount == 0 { isDry = true; break }
                    for index in 0..<Int(packets.packetCount) {
                        let place = packets.packetDescriptions?[index]
                        let start = Int(place?.mStartOffset ?? Int64(index * packets.maximumPacketSize)), size = Int(place?.mDataByteSize ?? UInt32(packets.maximumPacketSize))
                        guard start >= 0, start + size <= Int(packets.byteCapacity) else { return AVAudioConverterOutputStatus.error.rawValue }
                        converter.push(packet: Array(UnsafeRawBufferPointer(start: packets.data + start, count: size)))
                    }
                }
            } else if status == .noDataNow {
                isDry = true
                break
            } else {
                hasEnded = true
                converter.end()
            }
        }
        var made = 0
        if let pcm {
            let samples = converter.pull(capacity)
            made = samples.first?.count ?? 0
            pcm.frameLength = AVAudioFrameCount(made)
            writeSamples(samples, pcm.audioBufferList, pcm.format)
        } else if let coded {
            let packets = converter.pull(packets: capacity, bytes: Int(coded.byteCapacity))
            var offset = 0
            for (index, packet) in packets.enumerated() {
                packet.withUnsafeBytes { (coded.data + offset).copyMemory(from: $0.baseAddress!, byteCount: packet.count) }
                coded.packetDescriptions?[index] = AudioStreamPacketDescription(mStartOffset: Int64(offset), mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
                offset += packet.count
            }
            made = packets.count
            coded.packetCount = AVAudioPacketCount(made)
            coded.byteLength = UInt32(offset)
        }
        if isDry { return AVAudioConverterOutputStatus.inputRanDry.rawValue }
        return (made > 0 ? AVAudioConverterOutputStatus.haveData : .endOfStream).rawValue
    }
}
