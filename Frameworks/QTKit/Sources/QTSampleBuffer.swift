import CoreMedia
import CoreVideo
import Foundation
import QTKitPrivate

/// Samples of media, with their format and times.
///
/// The samples' memory is freed when their use count falls to zero, before the object goes
/// away. The description of the samples stays.
@objc @implementation
extension QTSampleBuffer {
    @nonobjc fileprivate final var buffer: CMSampleBuffer?
    @nonobjc fileprivate final var bytes: UnsafeMutableRawBufferPointer?
    /// A picture, whose pixels are copied only if a program asks for them.
    @nonobjc fileprivate final var pixels: CVPixelBuffer?
    @nonobjc fileprivate final var isCaptured = false
    @nonobjc fileprivate final var bufferList: UnsafeMutablePointer<AudioBufferList>?
    @nonobjc fileprivate final var uses = UseCount()
    @nonobjc fileprivate final let lock = NSRecursiveLock()

    /// Copies the samples of a buffer whose data is in memory, or keeps its picture. The times
    /// of captured ones are by the host's clock.
    @nonobjc convenience init?(_ source: CMSampleBuffer, isCaptured: Bool = false) {
        self.init()
        (pixels, self.isCaptured) = (CMSampleBufferGetImageBuffer(source), isCaptured)
        if let block = CMSampleBufferGetDataBuffer(source) {
            let length = CMBlockBufferGetDataLength(block)
            // Audio units want sound on a 16-byte boundary.
            let copy = UnsafeMutableRawBufferPointer.allocate(byteCount: max(length, 1), alignment: 16)
            bytes = copy
            guard length == 0 || CMBlockBufferCopyDataBytes(
                block, atOffset: 0, dataLength: length, destination: copy.baseAddress!) == noErr else { return nil }
        }
        // Everything but the data: the times, the sizes and the format.
        let count = CMSampleBufferGetNumSamples(source)
        var timings = (try? source.sampleTimingInfos()) ?? []
        var sizes = (try? source.sampleSizes()) ?? []
        guard CMSampleBufferCreate(
            allocator: nil, dataBuffer: nil, dataReady: false, makeDataReadyCallback: nil, refcon: nil,
            formatDescription: CMSampleBufferGetFormatDescription(source), sampleCount: count,
            sampleTimingEntryCount: timings.count, sampleTimingArray: &timings,
            sampleSizeEntryCount: sizes.count, sampleSizeArray: &sizes, sampleBufferOut: &buffer) == noErr else { return nil }
    }

    deinit { freeSamples() }

    @nonobjc private final func freeSamples() {
        bytes?.deallocate()
        bytes = nil
        pixels = nil
        bufferList?.deallocate()
        bufferList = nil
    }

    @nonobjc private final func requireSamples(_ method: StaticString = #function) {
        guard !uses.isInUse else { return }
        NSException(name: .internalInconsistencyException,
                    reason: "\(method) was called after the sample use count fell to zero").raise()
    }

    /// The samples' data. Raises an exception once the samples have been freed. A picture's rows
    /// follow one another without gaps.
    func bytesForAllSamples() -> UnsafeMutableRawPointer? {
        lock.withLock {
            requireSamples()
            if bytes == nil, let pixels { bytes = CapturePicture.rows(of: pixels) }
            return bytes?.baseAddress
        }
    }

    /// The number of bytes of all the samples. Raises an exception once they have been freed.
    func lengthForAllSamples() -> UInt {
        lock.withLock {
            requireSamples()
            if let pixels { return UInt(CapturePicture.length(of: pixels)) }
            return bytes == nil ? 0 : UInt(buffer.map(CMSampleBufferGetTotalSampleSize) ?? 0)
        }
    }

    func formatDescription() -> QTFormatDescription? {
        buffer.flatMap(CMSampleBufferGetFormatDescription).map { QTFormatDescription($0) }
    }

    func duration() -> QTTime { QTTime(buffer.map(CMSampleBufferGetDuration) ?? .invalid) }

    /// When the samples are decoded, which is when they are shown unless they say otherwise.
    func decodeTime() -> QTTime {
        let time = buffer.map(CMSampleBufferGetDecodeTimeStamp) ?? .invalid
        return time.isNumeric ? QTTime(time) : presentationTime()
    }

    func presentationTime() -> QTTime { QTTime(buffer.map(CMSampleBufferGetPresentationTimeStamp) ?? .invalid) }

    func numberOfSamples() -> UInt { UInt(buffer.map(CMSampleBufferGetNumSamples) ?? 0) }

    /// What the `QTSampleBuffer…Attribute` keys give. Only captured samples have any.
    func sampleBufferAttributes() -> [AnyHashable: Any] {
        guard isCaptured, let time = buffer.map(CMSampleBufferGetPresentationTimeStamp), time.isNumeric else { return [:] }
        return [QTSampleBufferHostTimeAttribute: NSNumber(value: CMClockConvertHostTimeToSystemUnits(time))]
    }

    @objc(attributeForKey:)
    func attribute(forKey key: String) -> Any? { sampleBufferAttributes()[key] }

    /// Lets key-value coding read the attributes by their keys.
    @objc(valueForUndefinedKey:)
    public override func value(forUndefinedKey key: String) -> Any? {
        attribute(forKey: key) ?? super.value(forUndefinedKey: key)
    }
}

@objc(QTSampleBuffer_UseCount) @implementation
extension QTSampleBuffer {
    func sampleUseCount() -> UInt { lock.withLock { UInt(uses.count) } }

    /// Keeps the samples' memory until a matching decrement.
    func incrementSampleUseCount() { lock.withLock { uses.increment() } }

    /// Ends one use of the samples' memory, which the last frees.
    func decrementSampleUseCount() {
        lock.withLock { if uses.decrement() { freeSamples() } }
    }
}

@objc(QTAudioSampleBuffer) @implementation
extension QTSampleBuffer {
    /// The sound as a buffer list Core Audio reads, valid as long as the samples are. Every
    /// list is on a 16-byte boundary, whether or not the options ask for it.
    @objc(audioBufferListWithOptions:)
    func audioBufferList(withOptions options: QTSampleBufferAudioBufferListOptions) -> UnsafeMutablePointer<AudioBufferList>? {
        lock.withLock { () -> UnsafeMutablePointer<AudioBufferList>? in
            requireSamples()
            guard let sound = soundFormat, let bytes else { return nil }
            if let bufferList { return bufferList }
            let isPlanar = sound.mFormatID == kAudioFormatLinearPCM && sound.mFormatFlags & kAudioFormatFlagIsNonInterleaved != 0
            let count = isPlanar ? max(Int(sound.mChannelsPerFrame), 1) : 1
            let list = AudioBufferList.allocate(maximumBuffers: count)
            let size = Int(lengthForAllSamples()) / count
            for index in 0..<count {
                list[index] = AudioBuffer(mNumberChannels: isPlanar ? 1 : sound.mChannelsPerFrame, mDataByteSize: UInt32(size),
                                          mData: bytes.baseAddress! + index * size)
            }
            bufferList = list.unsafeMutablePointer
            return bufferList
        }
    }

    /// Describes the packets of sound whose packets differ in size, and returns false for any other.
    @objc(getAudioStreamPacketDescriptions:inRange:)
    func getAudioStreamPacketDescriptions(_ audioStreamPacketDescriptions: UnsafeMutablePointer<AudioStreamPacketDescription>,
                                          in range: NSRange) -> Bool {
        guard let sound = soundFormat, let buffer else {
            NSException(name: .internalInconsistencyException, reason: "The sample buffer does not hold sound").raise()
            return false
        }
        let count = Int(numberOfSamples())
        guard range.location >= 0, range.length >= 0, range.location <= count, range.length <= count - range.location else {
            NSException(name: .rangeException, reason: "The range is outside the sample buffer's samples").raise()
            return false
        }
        guard sound.mBytesPerPacket == 0 else { return false }
        var offset = (0..<range.location).reduce(0) { $0 + CMSampleBufferGetSampleSize(buffer, at: $1) }
        for index in 0..<range.length {
            let size = CMSampleBufferGetSampleSize(buffer, at: range.location + index)
            audioStreamPacketDescriptions[index] = AudioStreamPacketDescription(
                mStartOffset: Int64(offset), mVariableFramesInPacket: 0, mDataByteSize: UInt32(size))
            offset += size
        }
        return true
    }

    @nonobjc private final var soundFormat: AudioStreamBasicDescription? {
        buffer.flatMap(CMSampleBufferGetFormatDescription).flatMap(CMAudioFormatDescriptionGetStreamBasicDescription)?.pointee
    }
}
