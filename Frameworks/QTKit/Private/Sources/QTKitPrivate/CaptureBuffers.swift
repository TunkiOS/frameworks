#if canImport(CoreMedia)
import CoreMedia
import Foundation
import MediaCore

extension MediaTime {
    init(_ time: CMTime) {
        self = time.isNumeric && time.timescale > 0 ? MediaTime(value: time.value, timescale: time.timescale) : .invalid
    }
}

extension CMTime {
    init(_ time: MediaTime) { self = time.isNumeric ? CMTime(value: time.value, timescale: time.timescale) : .invalid }
}

extension CaptureFormat {
    /// The format of uncompressed media, as Core Media describes it. Its pixels are given by
    /// Core Video's four characters.
    public var formatDescription: CMFormatDescription? {
        switch self {
        case .pictures(let width, let height, let pixels):
            return try? CMFormatDescription(videoCodecType: CMFormatDescription.MediaSubType(rawValue: FourCharacterCode.code(pixels)), width: width, height: height)
        case .sound(let rate, let channels):
            let size = UInt32(channels * 4)
            return try? CMFormatDescription(audioStreamBasicDescription: AudioStreamBasicDescription(
                mSampleRate: Double(rate), mFormatID: kAudioFormatLinearPCM, mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked,
                mBytesPerPacket: size, mFramesPerPacket: 1, mBytesPerFrame: size, mChannelsPerFrame: UInt32(channels), mBitsPerChannel: 32, mReserved: 0))
        }
    }
}

extension CaptureSample {
    /// What a camera or a microphone gave: a picture, or 32-bit sound with its channels side by
    /// side. Its times are by the clock given, and are kept by the host's.
    public init?(_ buffer: CMSampleBuffer, clock: CMClock?, followsLoss: Bool) {
        func host(_ time: CMTime) -> MediaTime { MediaTime(clock.map { CMSyncConvertTime(time, from: $0, to: CMClockGetHostTimeClock()) } ?? time) }
        let time = host(CMSampleBufferGetPresentationTimeStamp(buffer))
        guard time.isNumeric else { return nil }
        if let picture = CMSampleBufferGetImageBuffer(buffer) {
            self.init(CapturePicture(picture), at: time, for: MediaTime(CMSampleBufferGetDuration(buffer)), followsLoss: followsLoss)
            return
        }
        guard let format = CMSampleBufferGetFormatDescription(buffer)?.audioStreamBasicDescription, format.mBitsPerChannel == 32,
              format.mFormatFlags & kAudioFormatFlagIsFloat != 0, format.mFormatFlags & kAudioFormatFlagIsNonInterleaved == 0,
              let block = CMSampleBufferGetDataBuffer(buffer) else { return nil }
        let length = CMBlockBufferGetDataLength(block)
        let samples = [Float](unsafeUninitializedCapacity: length / 4) { target, count in
            count = CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: length / 4 * 4, destination: target.baseAddress!) == noErr ? length / 4 : 0
        }
        guard !samples.isEmpty else { return nil }
        self.init(CaptureSound(rate: Int(format.mSampleRate), channels: Int(format.mChannelsPerFrame), samples: samples), at: time, followsLoss: followsLoss)
    }

    /// It for programs: the pixels given, or its sound. Without either, only its times and format.
    public func sampleBuffer(pixels: CVPixelBuffer?) -> CMSampleBuffer? {
        var timing = CMSampleTimingInfo(duration: CMTime(duration), presentationTimeStamp: CMTime(time), decodeTimeStamp: .invalid)
        switch content {
        case .picture:
            if let pixels {
                guard let format = try? CMFormatDescription(imageBuffer: pixels) else { return nil }
                return try? CMSampleBuffer(imageBuffer: pixels, formatDescription: format, sampleTiming: timing)
            }
            var buffer: CMSampleBuffer?
            CMSampleBufferCreate(allocator: nil, dataBuffer: nil, dataReady: false, makeDataReadyCallback: nil, refcon: nil, formatDescription: format.formatDescription,
                                 sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing, sampleSizeEntryCount: 0, sampleSizeArray: nil,
                                 sampleBufferOut: &buffer)
            return buffer
        case .sound(let sound):
            timing.duration = CMTime(value: 1, timescale: Int32(clamping: sound.rate))
            guard let format = format.formatDescription, let block = try? CMBlockBuffer(length: sound.samples.count * 4),
                  (try? sound.samples.withUnsafeBytes { try block.replaceDataBytes(with: $0) }) != nil else { return nil }
            return try? CMSampleBuffer(dataBuffer: block, formatDescription: format, numSamples: sound.frames, sampleTimings: [timing], sampleSizes: [sound.channels * 4])
        }
    }
}
#endif
